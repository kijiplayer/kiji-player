#include "spatial_audio.h"

#include <audioclient.h>
#include <audiopolicy.h>
#include <flutter/standard_method_codec.h>
#include <mmdeviceapi.h>
#include <windows.h>
#include <winrt/base.h>

#include <algorithm>
#include <chrono>
#include <cmath>
#include <utility>
#include <vector>

namespace {

using Clock = std::chrono::steady_clock;
using std::chrono::milliseconds;

constexpr double kPi = 3.14159265358979323846;
constexpr double kPeriodMs = 8000.0;
constexpr double kDepthDb = -14.0;
constexpr double kBehindDb = -2.0;
constexpr milliseconds kTick{20};
// Cada cuánto se buscan sesiones nuevas (otra canción en la mezcla, otra salida de audio).
constexpr milliseconds kRescan{1000};
// En pausa nadie oye el giro: se mira de vez en cuando.
constexpr milliseconds kIdle{250};

// Ganancia (0 a 1) de cada oído: paneo de igual potencia, normalizado para no subir nunca. Igual que `gainsAt` en Kotlin.
std::pair<float, float> GainsAt(double elapsed_ms) {
  const double angle = 2 * kPi * std::fmod(elapsed_ms, kPeriodMs) / kPeriodMs;
  const double pan = std::sin(angle);
  const double left = std::cos((pan + 1) * kPi / 4);
  const double right = std::sin((pan + 1) * kPi / 4);
  const double top = (std::max)(left, right);
  const double floor = std::pow(10.0, kDepthDb / 20);
  const double behind = std::pow(10.0, kBehindDb * (1 - std::cos(angle)) / 2 / 20);
  return {static_cast<float>((std::max)(floor, left / top) * behind),
          static_cast<float>((std::max)(floor, right / top) * behind)};
}

struct Session {
  winrt::com_ptr<IAudioSessionControl> control;
  winrt::com_ptr<IChannelAudioVolume> volume;
  UINT32 channels = 0;
};

// Las sesiones de audio de este proceso, en todas las salidas activas.
std::vector<Session> OwnSessions(IMMDeviceEnumerator* enumerator) {
  std::vector<Session> found;
  winrt::com_ptr<IMMDeviceCollection> devices;
  if (FAILED(enumerator->EnumAudioEndpoints(eRender, DEVICE_STATE_ACTIVE, devices.put()))) return found;
  UINT device_count = 0;
  devices->GetCount(&device_count);
  for (UINT d = 0; d < device_count; ++d) {
    winrt::com_ptr<IMMDevice> device;
    if (FAILED(devices->Item(d, device.put()))) continue;
    winrt::com_ptr<IAudioSessionManager2> manager;
    if (FAILED(device->Activate(__uuidof(IAudioSessionManager2), CLSCTX_ALL, nullptr, manager.put_void()))) continue;
    winrt::com_ptr<IAudioSessionEnumerator> sessions;
    if (FAILED(manager->GetSessionEnumerator(sessions.put()))) continue;
    int session_count = 0;
    sessions->GetCount(&session_count);
    for (int s = 0; s < session_count; ++s) {
      Session session;
      if (FAILED(sessions->GetSession(s, session.control.put()))) continue;
      const auto details = session.control.try_as<IAudioSessionControl2>();
      DWORD process = 0;
      if (!details || details->GetProcessId(&process) != S_OK || process != ::GetCurrentProcessId()) continue;
      session.volume = session.control.try_as<IChannelAudioVolume>();
      if (!session.volume || FAILED(session.volume->GetChannelCount(&session.channels))) continue;
      if (session.channels >= 2) found.push_back(std::move(session));
    }
  }
  return found;
}

bool IsPlaying(const Session& session) {
  AudioSessionState state = AudioSessionStateInactive;
  return SUCCEEDED(session.control->GetState(&state)) && state == AudioSessionStateActive;
}

// El estéreo sale por los dos primeros canales; en 5.1 y 7.1, los pares de atrás acompañan. Centro y subwoofer quedan quietos.
void Apply(const Session& session, float left, float right) {
  for (UINT32 channel = 0; channel < session.channels; ++channel) {
    if ((channel == 2 || channel == 3) && session.channels != 4) continue;
    session.volume->SetChannelVolume(channel, channel % 2 == 0 ? left : right, nullptr);
  }
}

}  // namespace

SpatialAudio::SpatialAudio(flutter::BinaryMessenger* messenger) {
  channel_ = std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
      messenger, "kiji/spatial", &flutter::StandardMethodCodec::GetInstance());
  channel_->SetMethodCallHandler([this](const auto& call, auto result) {
    if (call.method_name() == "available") {
      // IChannelAudioVolume existe desde Windows Vista: alcanza con que el sistema tenga servicio de audio.
      result->Success(flutter::EncodableValue(
          winrt::try_create_instance<IMMDeviceEnumerator>(__uuidof(MMDeviceEnumerator)) != nullptr));
      return;
    }
    if (call.method_name() == "set") {
      const auto* on = std::get_if<bool>(call.arguments());
      Set(on != nullptr && *on);
      result->Success();
      return;
    }
    result->NotImplemented();
  });
}

SpatialAudio::~SpatialAudio() {
  Set(false);
  {
    std::lock_guard<std::mutex> lock(mutex_);
    quit_ = true;
  }
  wake_.notify_all();
  if (worker_.joinable()) worker_.join();
}

void SpatialAudio::Set(bool on) {
  std::unique_lock<std::mutex> lock(mutex_);
  if (on == on_) return;
  on_ = on;
  if (on) dirty_ = true;
  if (!worker_.joinable()) worker_ = std::thread(&SpatialAudio::Run, this);
  wake_.notify_all();
  // Al apagar, se espera a que los oídos queden parejos (o a que se sepa que no hay sesión): como mucho 300 ms.
  if (!on) wake_.wait_for(lock, milliseconds(300), [this] { return !dirty_; });
}

void SpatialAudio::Run() {
  const bool com = SUCCEEDED(::CoInitializeEx(nullptr, COINIT_MULTITHREADED));
  {
    const auto enumerator = winrt::try_create_instance<IMMDeviceEnumerator>(__uuidof(MMDeviceEnumerator));
    std::vector<Session> sessions;
    Clock::time_point scanned{};
    double elapsed = 0;
    auto last = Clock::now();
    std::unique_lock<std::mutex> lock(mutex_);
    while (!quit_ && enumerator) {
      if (!on_ && !dirty_) {
        sessions.clear();
        wake_.wait(lock, [this] { return quit_ || on_; });
        scanned = {};
        elapsed = 0;  // Siempre empieza de frente, con los dos oídos parejos.
        last = Clock::now();
        continue;
      }
      const bool on = on_;
      lock.unlock();

      const auto now = Clock::now();
      if (!on || now - scanned >= kRescan) {
        sessions = OwnSessions(enumerator.get());
        scanned = now;
      }
      bool playing = false;
      if (on) {
        for (const auto& session : sessions) playing = playing || IsPlaying(session);
        // El giro avanza con la música: en pausa se queda donde estaba.
        if (playing) elapsed += (std::min)(100.0, std::chrono::duration<double, std::milli>(now - last).count());
        const auto [left, right] = GainsAt(elapsed);
        for (const auto& session : sessions) Apply(session, left, right);
      } else {
        for (const auto& session : sessions) Apply(session, 1.0f, 1.0f);
      }
      last = now;

      lock.lock();
      if (!on && !on_ && !sessions.empty()) {
        dirty_ = false;
        wake_.notify_all();
        continue;
      }
      // Apagado sin ninguna sesión todavía: se vuelve a mirar hasta poder dejarla pareja.
      const auto pause = on ? (playing ? kTick : kIdle) : kRescan;
      wake_.wait_for(lock, pause, [this, on] { return quit_ || on_ != on; });
    }
  }
  if (com) ::CoUninitialize();
}
