#include "flutter_window.h"

#include <optional>

#include "flutter/generated_plugin_registrant.h"

// Kiji arrancó con Windows (`--startup`): la ventana no se muestra; Dart deja el ícono en la
// bandeja. Abrir Kiji otra vez (o tocar el ícono) la muestra.
static bool StartedWithWindows() {
  const wchar_t* command_line = ::GetCommandLineW();
  return command_line != nullptr && ::wcsstr(command_line, L"--startup") != nullptr;
}

FlutterWindow::FlutterWindow(const flutter::DartProject& project)
    : project_(project) {}

FlutterWindow::~FlutterWindow() {}

bool FlutterWindow::OnCreate() {
  if (!Win32Window::OnCreate()) {
    return false;
  }

  RECT frame = GetClientArea();

  // The size here must match the window dimensions to avoid unnecessary surface
  // creation / destruction in the startup path.
  flutter_controller_ = std::make_unique<flutter::FlutterViewController>(
      frame.right - frame.left, frame.bottom - frame.top, project_);
  // Ensure that basic setup of the controller was successful.
  if (!flutter_controller_->engine() || !flutter_controller_->view()) {
    return false;
  }
  RegisterPlugins(flutter_controller_->engine());
  media_controls_ = std::make_unique<MediaControls>(flutter_controller_->engine()->messenger(), GetHandle());
  app_icon_ = std::make_unique<AppIcon>(flutter_controller_->engine()->messenger(), GetHandle());
  spatial_audio_ = std::make_unique<SpatialAudio>(flutter_controller_->engine()->messenger());
  SetChildContent(flutter_controller_->view()->GetNativeWindow());

  flutter_controller_->engine()->SetNextFrameCallback([&]() {
    if (!StartedWithWindows()) this->Show();
    // Avisa a otra instancia que esta ya dibujó su primer cuadro (no está trabada).
    HANDLE ready = ::CreateEventW(nullptr, TRUE, FALSE, kFirstFrameEvent);
    if (ready) ::SetEvent(ready);
  });

  // Si el primer cuadro tarda (algo se trabó antes de dibujar), la ventana igual aparece a los
  // 1,5 s con el fondo oscuro de Kiji, en vez de quedar un proceso invisible.
  if (!StartedWithWindows()) ::SetTimer(GetHandle(), kShowTimerId, 1500, nullptr);

  // Flutter can complete the first frame before the "show window" callback is
  // registered. The following call ensures a frame is pending to ensure the
  // window is shown. It is a no-op if the first frame hasn't completed yet.
  flutter_controller_->ForceRedraw();

  return true;
}

void FlutterWindow::OnDestroy() {
  media_controls_ = nullptr;
  app_icon_ = nullptr;
  spatial_audio_ = nullptr;
  if (flutter_controller_) {
    flutter_controller_ = nullptr;
  }

  Win32Window::OnDestroy();
}

LRESULT
FlutterWindow::MessageHandler(HWND hwnd, UINT const message,
                              WPARAM const wparam,
                              LPARAM const lparam) noexcept {
  // Give Flutter, including plugins, an opportunity to handle window messages.
  if (flutter_controller_) {
    std::optional<LRESULT> result =
        flutter_controller_->HandleTopLevelWindowProc(hwnd, message, wparam,
                                                      lparam);
    if (result) {
      return *result;
    }
  }

  if (media_controls_ && media_controls_->HandleMessage(message, wparam, lparam)) {
    return 0;
  }

  switch (message) {
    case WM_FONTCHANGE:
      flutter_controller_->engine()->ReloadSystemFonts();
      break;
    case WM_TIMER:
      if (wparam == kShowTimerId) {
        ::KillTimer(hwnd, kShowTimerId);
        this->Show();
        return 0;
      }
      break;
  }

  return Win32Window::MessageHandler(hwnd, message, wparam, lparam);
}
