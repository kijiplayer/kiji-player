/// En Linux Kiji no lleva WebView: el paquete de pub.dev (beta) pide WPE WebKit 2.50 o más nuevo, que ni Ubuntu ni Fedora
/// traen, y sin él Kiji no abriría. Este paquete vacío ocupa su lugar para que el resto compile. Kiji nunca crea una WebView
/// en Linux (`hasWebView` en lib/utils/webview_host.dart): sin ella no hay inicio de sesión ni traducción en el dispositivo.
class NoLinuxWebView {
  static void registerWith() {}
}
