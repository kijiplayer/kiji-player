#!/bin/sh
# Música inventada (tonos y ruido) para la prueba de SMB: sh tool/qa_smb_musica.sh <carpeta>. Necesita ffmpeg.
set -eu
dir="$1"
album="$dir/Marea/Faro de vidrio"
other="$dir/Corazón & Compañía/Año #1"
mkdir -p "$album" "$other"
gen() { # segundos, frecuencia, archivo, opciones…
  s="$1"; f="$2"; out="$3"; shift 3
  ffmpeg -hide_banner -loglevel error -y -f lavfi \
    -i "aevalsrc='0.25*sin(2*PI*t*($f+40*sin(t/3)))+0.03*(random(0)-0.5)|0.25*sin(2*PI*t*($f*1.5))+0.03*(random(1)-0.5)':s=44100:d=$s" "$@" "$out"
}
gen 90 220 "$album/01 - Marea baja.flac" -sample_fmt s16
gen 60 330 "$album/02 - Linternas.mp3" -b:a 192k
gen 60 262 "$album/03 - Terciopelo.ogg" -c:a libvorbis -q:a 5
gen 70 294 "$album/04 - Orilla.m4a" -c:a aac -b:a 160k -movflags +faststart
gen 10 392 "$other/01 - Canción ñandú (50%).wav"
echo "No es música" > "$album/leeme.txt"
sha256sum "$album/01 - Marea baja.flac" | cut -d' ' -f1 > "$dir.sha256"
