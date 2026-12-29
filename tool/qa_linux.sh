#!/bin/bash
# Prueba Kiji para Linux dentro de una distribución (contenedor con pantalla y sonido virtuales). Datos inventados.
#   bash tool/qa_linux.sh <AppImage de Kiji> <AppImage con las pruebas, o «-»> <carpeta de salida> [pruebas…]
# Los paquetes que instala son los que cualquier escritorio ya trae (OpenGL, X, sonido) y los de medir.
set -u
kiji="$(realpath "$1")"; pruebas="$([ "$2" = - ] || realpath "$2")"; mkdir -p "$3"; out="$(realpath "$3")"; shift 3
fallas=0
. /etc/os-release
echo "== $PRETTY_NAME =="

if command -v dnf > /dev/null; then
  dnf install -y -q xorg-x11-server-Xvfb xdotool ImageMagick mesa-dri-drivers mesa-libGL mesa-libEGL libglvnd-gles \
    pulseaudio pulseaudio-utils dbus-daemon python3 fontconfig dejavu-sans-fonts findutils procps-ng hicolor-icon-theme alsa-lib \
    > "$out/paquetes.log" 2>&1 || dnf install -y --allowerasing xorg-x11-server-Xvfb xdotool ImageMagick mesa-dri-drivers \
    mesa-libGL mesa-libEGL libglvnd-gles pulseaudio pulseaudio-utils dbus-daemon python3 findutils procps-ng alsa-lib >> "$out/paquetes.log" 2>&1
else
  apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends xvfb xdotool imagemagick libgl1 libegl1 libgles2 \
    libgl1-mesa-dri pulseaudio pulseaudio-utils dbus dbus-x11 python3 fontconfig fonts-dejavu-core procps ca-certificates \
    libasound2-plugins > "$out/paquetes.log" 2>&1
fi || { tail -n 20 "$out/paquetes.log"; echo "No se pudieron instalar los paquetes"; exit 1; }

# Sin GTK, mpv ni la bandeja instalados: todo eso tiene que venir en el AppImage.
echo "Del sistema: $(ldconfig -p | grep -cE 'libgtk-3|libmpv|libkeybinder|appindicator') librerías de GTK, mpv, bandeja o atajos"

export HOME="$(mktemp -d)" XDG_RUNTIME_DIR="$(mktemp -d)" DISPLAY=:99 LIBGL_ALWAYS_SOFTWARE=1 APPIMAGE_EXTRACT_AND_RUN=1
export LANG=es_ES.UTF-8
chmod 700 "$XDG_RUNTIME_DIR"
Xvfb :99 -screen 0 1400x900x24 > "$out/xvfb.log" 2>&1 &
eval "$(dbus-launch --sh-syntax 2> /dev/null || dbus-daemon --session --fork --print-address=1 | sed 's/^/export DBUS_SESSION_BUS_ADDRESS=/')"
# El bus del sistema (cualquier PC con Linux lo tiene): el aviso de cambios de red lo usa, y sin él cada prueba fallaba.
mkdir -p /run/dbus && dbus-daemon --system --fork || echo "Sin bus del sistema"
pulseaudio --start --exit-idle-time=-1 --disallow-exit > "$out/pulse.log" 2>&1
sleep 2
pactl load-module module-null-sink sink_name=nula > /dev/null && pactl set-default-sink nula || echo "Sin sonido virtual"

# Los procesos de Kiji, por su ejecutable: el AppImage la abre con otro nombre (AppRun.wrapped).
kijis() { for p in /proc/[0-9]*; do case "$(readlink "$p/exe" 2> /dev/null)" in */kiji_player) echo "${p#/proc/}" ;; esac; done; }
cerrar() { kill $(kijis) 2> /dev/null; sleep 2; kill -9 $(kijis) 2> /dev/null; }
mal() { echo "FALLA: $1"; fallas=$((fallas + 1)); }

# 1. Kiji tal como se publica: abre, dibuja y sigue abierta; abrirla otra vez no abre una segunda.
"$kiji" > "$out/kiji.log" 2>&1 &
abierta=0
for _ in $(seq 60); do
  if xdotool search --onlyvisible --name Kiji > /dev/null 2>&1; then abierta=1; break; fi
  sleep 1
done
[ $abierta = 1 ] || mal "la ventana no apareció en 60 s"
sleep 12
import -window root "$out/kiji.png" 2> /dev/null || mal "sin captura"
colores=$(identify -format '%k' "$out/kiji.png" 2> /dev/null || echo 0)
echo "La captura tiene $colores colores"
[ "$colores" -gt 200 ] || mal "la ventana está vacía"
[ -n "$(kijis)" ] || mal "Kiji se cerró sola"
timeout 25 "$kiji" > "$out/segunda.log" 2>&1
[ $? = 0 ] || mal "abrirla otra vez no se fue enseguida (tiene que mostrar la que ya está)"
ventanas=$(xdotool search --onlyvisible --name Kiji 2> /dev/null | wc -l)
[ "$ventanas" -le 1 ] || mal "quedaron $ventanas ventanas"
grep -E 'error while loading|undefined symbol|cannot open shared' "$out/kiji.log" && mal "falta una librería"
cerrar
ls "$HOME/.local/share" 2> /dev/null

# 2. Las pruebas de la app, una por una, grabando la salida de sonido en la primera.
[ -n "$pruebas" ] || exit $((fallas > 0))
export KIJI_PRUEBAS=1
for prueba in "${@:-linux}"; do
  export TMPDIR="$(mktemp -d /tmp/kiji.XXXXXX)" QA_PRUEBA="${prueba%%:*}" QA_PARTE=""
  case "$prueba" in *:*) QA_PARTE="${prueba#*:}" ;; esac
  registro="$out/${prueba//[:\/]/-}.log"
  # Rayos X arma sus canciones con ffmpeg. Se instala recién aquí (por eso va al final): trae librerías que el AppImage debe llevar.
  if [ "$prueba" = rayos_x ]; then { dnf install -y -q ffmpeg-free || apt-get install -y -qq ffmpeg; } >> "$out/paquetes.log" 2>&1; fi
  if [ "$prueba" = linux ]; then parec -d nula.monitor --format=s16le --channels=1 --rate=8000 > "$out/salida.raw" & grabadora=$!; fi
  inicio=$SECONDS
  # Con la pantalla dibujada por software, Debian 12 y Ubuntu 22.04 tardan casi el doble en esta.
  tope=900; [ "$prueba" = casos_dificiles ] && tope=1500
  timeout "$tope" "$pruebas" > "$registro" 2>&1 &
  pid=$!
  fin="sin terminar"
  while kill -0 $pid 2> /dev/null; do
    if grep -qE 'All tests (passed!|skipped)' "$registro"; then fin="bien"; break; fi
    if grep -q 'Some tests failed' "$registro"; then fin="con fallas"; break; fi
    sleep 1
  done
  grep -qE 'All tests (passed!|skipped)' "$registro" && fin="bien"
  cerrar
  echo "$prueba: $fin ($((SECONDS - inicio)) s)"
  if [ "$fin" != bien ]; then mal "$prueba"; grep -E 'Expected|Actual|TestFailure|EXCEPTION|Exception|error' "$registro" | head -n 20; tail -n 15 "$registro"; fi
  if [ "$prueba" = linux ]; then
    kill $grabadora
    python3 - "$out/salida.raw" <<'P' || mal "no salió sonido"
import array, sys
d = array.array('h', open(sys.argv[1], 'rb').read())
fuerte = sum(1 for i in range(0, len(d) - 800, 800) if max(map(abs, d[i:i + 800])) > 1000) / 10
print(f'Sonido en la salida: {fuerte:.1f} s de {len(d) / 8000:.1f} s')
sys.exit(fuerte < 5)
P
  fi
done
echo "== $PRETTY_NAME: $fallas fallas =="
exit $((fallas > 0))
