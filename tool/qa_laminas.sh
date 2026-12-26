#!/bin/bash
# Resumen de una salida de tool/qa_android.dart en la nube: una lámina por combinación (todas sus pantallas juntas, para
# revisarlas de un vistazo) y, en la página de la corrida, los errores y los textos cortados.
#   bash tool/qa_laminas.sh salida
out="$1"
summary="${GITHUB_STEP_SUMMARY:-/dev/stdout}"
if compgen -G "$out/visual/*/" > /dev/null; then
  command -v montage > /dev/null || { sudo apt-get update -q && sudo apt-get install -yq --no-install-recommends imagemagick; } > /dev/null
  mkdir -p "$out/laminas"
  for dir in "$out"/visual/*/; do
    montage "$dir"*.png -tile 13x -geometry 220x+4+4 -background '#444' -quality 80 "$out/laminas/$(basename "$dir").jpg"
  done
fi
{
  for f in "$out"/visual/*.json; do
    [ -f "$f" ] || continue
    echo "- **$(basename "$f" .json)**: $(jq -r '(.errores | length | tostring) + " errores, " + ([.problemas[] | length] | add // 0 | tostring) + " avisos"' "$f")"
    jq -r '.errores[:5][] | "    - " + .' "$f"
  done
  for f in "$out"/registros/*.log; do
    [ -f "$f" ] || continue
    if grep -q 'All tests passed!' "$f"; then echo "- ✅ $(basename "$f" .log)"; else
      echo "- ❌ $(basename "$f" .log)"; echo '```'; grep -aE 'Expected|Actual|no pasó|\[E\]|FATAL|Exception' "$f" | cut -c1-220 | head -20; echo '```'
    fi
    if grep -aqi 'impeller.*validation' "$f"; then echo "    - ⚠️ «Impeller validation» en $(basename "$f" .log)"; fi
  done
} >> "$summary"
