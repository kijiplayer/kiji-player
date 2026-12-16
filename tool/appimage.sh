#!/bin/sh
# AppImage DE PRUEBA de Kiji para Linux (no se publica). Se corre después de `flutter build linux --release`:
#   sh tool/appimage.sh dist/Kiji_Player-x86_64.AppImage
# Mete la carpeta `bundle` de Flutter en un AppDir con su .desktop y su ícono, y la empaqueta con appimagetool.
# Límite conocido: usa GTK, mpv y WPE WebKit del sistema (no los lleva adentro), como el .tar.gz.
set -eu

out="${1:-dist/Kiji_Player-x86_64.AppImage}"
bundle="build/linux/x64/release/bundle"
appdir="build/linux/AppDir"

[ -x "$bundle/kiji_player" ] || { echo "Falta $bundle/kiji_player: compila antes con flutter build linux --release"; exit 1; }

rm -rf "$appdir"
mkdir -p "$appdir" "$(dirname "$out")"
cp -r "$bundle"/. "$appdir"/
cp assets/branding/kiji_logo_1024.png "$appdir/kiji-player.png"
cat > "$appdir/kiji-player.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Kiji Player
Comment=Music player: local music and YouTube Music, no ads, no tracking
Exec=kiji_player
Icon=kiji-player
Categories=AudioVideo;Audio;Player;
Terminal=false
EOF
cat > "$appdir/AppRun" <<'EOF'
#!/bin/sh
here="$(dirname "$(readlink -f "$0")")"
exec "$here/kiji_player" "$@"
EOF
chmod +x "$appdir/AppRun"

tool="build/linux/appimagetool"
if [ ! -x "$tool" ]; then
  curl -fsSL -o "$tool" https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
  chmod +x "$tool"
fi
# Sin FUSE en contenedores: que appimagetool se descomprima y corra.
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$tool" --no-appstream "$appdir" "$out"
echo "AppImage de prueba: $out"
