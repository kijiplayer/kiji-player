#!/bin/sh
# AppImage de Kiji para Linux (beta). Se corre después de `flutter build linux` y lleva adentro lo que Kiji necesita (GTK, mpv,
# bandeja y atajos): abre en cualquier distribución con glibc igual o más nueva que la de donde se compiló (Ubuntu 22.04).
#   sh tool/appimage.sh dist/Kiji-Player-x86_64.AppImage [build/linux/x64/release/bundle]
# Necesita: curl, file, patchelf, libmpv, librsvg2-dev (lo pide el complemento de GTK) y desktop-file-utils.
set -eu

out="$(realpath -m "${1:-dist/Kiji-Player-x86_64.AppImage}")"
bundle="${2:-build/linux/x64/release/bundle}"
work="build/linux/appimage"
appdir="$work/AppDir"
id="io.github.kijiplayer.kiji"

[ -x "$bundle/kiji_player" ] || { echo "Falta $bundle/kiji_player: compila antes con flutter build linux --release"; exit 1; }

rm -rf "$appdir"
mkdir -p "$appdir/usr/bin" "$appdir/usr/lib" "$(dirname "$out")"
# El ejecutable busca lib/ y data/ a su lado.
cp -r "$bundle"/. "$appdir/usr/bin/"

cat > "$work/$id.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Kiji Player
Comment=Music player: local music and YouTube Music, no ads, no tracking
Comment[es]=Reproductor de música: tu música y YouTube Music, sin anuncios ni rastreo
Exec=kiji_player
Icon=$id
Categories=AudioVideo;Audio;Player;
StartupWMClass=$id
Terminal=false
EOF

# linuxdeploy no acepta íconos de más de 512.
if command -v convert > /dev/null; then
  convert assets/branding/kiji_logo_1024.png -resize 512x512 "$work/$id.png"
else
  echo "Falta ImageMagick (convert)"; exit 1
fi

get() {
  [ -x "$work/$1" ] || { curl -fsSL --retry 5 --retry-all-errors -o "$work/$1" "$2"; chmod +x "$work/$1"; }
}
get linuxdeploy-x86_64.AppImage https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-x86_64.AppImage
get linuxdeploy-plugin-gtk.sh https://raw.githubusercontent.com/linuxdeploy/linuxdeploy-plugin-gtk/master/linuxdeploy-plugin-gtk.sh

# media_kit abre libmpv al arrancar (no está enlazada): se agrega a mano, con sus dependencias.
mpv="$(ldconfig -p | sed -n 's/.*libmpv\.so\.[12] .*=> //p' | head -n 1)"
[ -n "$mpv" ] || { echo "Falta libmpv"; exit 1; }

# En contenedores no hay FUSE: las herramientas se descomprimen y corren.
export APPIMAGE_EXTRACT_AND_RUN=1 ARCH=x86_64 DEPLOY_GTK_VERSION=3 NO_STRIP=1
set -- --appdir "$appdir" --executable "$appdir/usr/bin/kiji_player" --library "$mpv" \
  --desktop-file "$work/$id.desktop" --icon-file "$work/$id.png" --plugin gtk
for so in "$bundle"/lib/*.so; do
  case "$so" in */libapp.so) ;; *) set -- "$@" --deploy-deps-only "$appdir/usr/bin/lib/$(basename "$so")" ;; esac
done
PATH="$(realpath "$work"):$PATH" "$work/linuxdeploy-x86_64.AppImage" "$@"
# media_kit prueba primero «libmpv.so»: que encuentre siempre la de adentro y no una del sistema.
ln -sf "$(basename "$mpv")" "$appdir/usr/lib/libmpv.so"

# linuxdeploy deja afuera librerías que supone en cualquier sistema (libharfbuzz, libusb…), pero no siempre están: sin ellas Kiji
# no abría. Se llevan aparte, cada una en su carpeta, y solo se usan las que falten en el sistema. Nunca la libc ni las de video.
sueltas="$appdir/usr/sueltas"
mkdir -p "$sueltas"
find "$appdir/usr" -path "$sueltas" -prune -o -type f \( -name '*.so*' -o -name kiji_player \) -print | while read -r f; do ldd "$f" 2> /dev/null || true; done |
  sed -n 's/^[[:space:]]*\([^ ]*\) => \(\/[^ ]*\) (.*/\1 \2/p' | sort -u | while read -r name path; do
  case "$path" in *"/AppDir/"*) continue ;; esac
  case "$name" in
    ld-linux* | libc.so* | libm.so* | libdl.so* | libpthread.so* | librt.so* | libresolv.so* | libutil.so* | libnsl.so* | libnss_* | libanl.so*) continue ;;
    libGL* | libEGL* | libOpenGL* | libdrm* | libgbm* | libglapi* | libvulkan* | libva* | libvdpau* | libOpenCL* | libasound*) continue ;;
  esac
  [ -e "$appdir/usr/lib/$name" ] && continue
  mkdir -p "$sueltas/$name"
  cp -L "$path" "$sueltas/$name/$name"
  # Lo que ella necesita puede estar entre las de adentro: sin esto no lo busca ahí.
  chmod u+w "$sueltas/$name/$name"
  patchelf --set-rpath '$ORIGIN/../../lib' "$sueltas/$name/$name"
done
echo "Librerías de respaldo: $(ls "$sueltas" | tr '\n' ' ')"
mkdir -p "$appdir/apprun-hooks"
cat > "$appdir/apprun-hooks/kiji-sueltas.sh" <<'EOF'
# Librerías de respaldo: solo las que este sistema no tiene.
kiji_hay="$(/sbin/ldconfig -p 2> /dev/null || ldconfig -p 2> /dev/null || true)"
if [ -n "$kiji_hay" ]; then
  for kiji_dir in "$APPDIR"/usr/sueltas/*/; do
    kiji_dir="${kiji_dir%/}"
    case "$kiji_hay" in *"${kiji_dir##*/} "*) ;; *) export LD_LIBRARY_PATH="${LD_LIBRARY_PATH:+$LD_LIBRARY_PATH:}$kiji_dir" ;; esac
  done
fi
EOF

OUTPUT="$out" LDAI_OUTPUT="$out" "$work/linuxdeploy-x86_64.AppImage" --appdir "$appdir" --output appimage
ls -l "$out"
