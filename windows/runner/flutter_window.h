#ifndef RUNNER_FLUTTER_WINDOW_H_
#define RUNNER_FLUTTER_WINDOW_H_

#include <flutter/dart_project.h>
#include <flutter/flutter_view_controller.h>

#include <memory>

#include "app_icon.h"
#include "media_controls.h"
#include "spatial_audio.h"
#include "win32_window.h"

// Evento con nombre que se activa cuando Kiji dibuja su primer cuadro (lo mira otra instancia
// para saber si esta quedó trabada).
inline constexpr const wchar_t kFirstFrameEvent[] = L"Local\\KijiPlayer.PrimerCuadro";

// Temporizador que muestra la ventana aunque el primer cuadro se demore.
inline constexpr UINT_PTR kShowTimerId = 0x4B4A;

// A window that does nothing but host a Flutter view.
class FlutterWindow : public Win32Window {
 public:
  // Creates a new FlutterWindow hosting a Flutter view running |project|.
  explicit FlutterWindow(const flutter::DartProject& project);
  virtual ~FlutterWindow();

 protected:
  // Win32Window:
  bool OnCreate() override;
  void OnDestroy() override;
  LRESULT MessageHandler(HWND window, UINT const message, WPARAM const wparam,
                         LPARAM const lparam) noexcept override;

 private:
  // The project to run.
  flutter::DartProject project_;

  // The Flutter instance hosted by this window.
  std::unique_ptr<flutter::FlutterViewController> flutter_controller_;

  // Controles multimedia de Windows (SMTC).
  std::unique_ptr<MediaControls> media_controls_;

  // Ícono de la ventana a juego con el estilo (canal `kiji/icon`).
  std::unique_ptr<AppIcon> app_icon_;

  // Sonido 8D (canal `kiji/spatial`).
  std::unique_ptr<SpatialAudio> spatial_audio_;
};

#endif  // RUNNER_FLUTTER_WINDOW_H_
