#ifndef RUNNER_SPATIAL_AUDIO_H_
#define RUNNER_SPATIAL_AUDIO_H_

#include <flutter/binary_messenger.h>
#include <flutter/encodable_value.h>
#include <flutter/method_channel.h>

#include <condition_variable>
#include <memory>
#include <mutex>
#include <thread>

// Sonido 8D en Windows (1.0): mueve el volumen del oído izquierdo y del derecho de las sesiones de audio de ESTE proceso
// (IChannelAudioVolume), sin tocar mpv ni el volumen de otras apps. La misma vuelta que en Android (`Spatial8D` en
// SoundEffects.kt): 8 s, y solo baja, nunca sube. Canal `kiji/spatial`: "available" y "set" (bool). "set" en false responde
// cuando los dos oídos ya quedaron parejos: Windows recuerda esos volúmenes, y no pueden quedar corridos al cerrar.
class SpatialAudio {
 public:
  explicit SpatialAudio(flutter::BinaryMessenger* messenger);
  ~SpatialAudio();

 private:
  void Set(bool on);
  void Run();

  std::unique_ptr<flutter::MethodChannel<flutter::EncodableValue>> channel_;
  std::thread worker_;
  std::mutex mutex_;
  std::condition_variable wake_;
  bool on_ = false;
  bool quit_ = false;
  // Pendiente de dejar los oídos parejos (se apagó, o todavía no hubo sesión donde hacerlo).
  bool dirty_ = false;
};

#endif  // RUNNER_SPATIAL_AUDIO_H_
