#!/usr/bin/env bash
# Buduje strone LegendaryOS (HackerScript, use <mode:website>) do katalogu dist/ (albo $1).
#   ./build.sh            -> dist/  (minify + prerendering, jesli jest Node z jsdom)
#   SSR=0 ./build.sh      -> bez prerenderingu
#   ./build.sh dist --dev -> dodatkowe flagi hackerc trafiaja na koniec
set -euo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")"
OUT="${1:-dist}"; shift || true
command -v hackerc >/dev/null || { echo "Brak hackerc w PATH. Pobierz: https://github.com/HackerOS-Linux-System/HackerScript/releases (v0.7)"; exit 1; }
FLAGS=(--minify)
if [[ "${SSR:-1}" != "0" ]] && command -v node >/dev/null && node -e "require('jsdom')" 2>/dev/null; then FLAGS+=(--ssr)
else echo "UWAGA: bez prerenderingu (potrzebne: node + 'npm i jsdom' obok projektu)"; fi
rm -rf "$OUT"
hackerc website cmd/main.hcs -o "$OUT" "${FLAGS[@]}" "$@"
# statyczny <title> kompilator bierze z nazwy pliku wejsciowego (main) - podmieniamy na wlasciwy
sed -i 's#<title>main</title>#<title>LegendaryOS</title>#' "$OUT/index.html"
echo "OK: $OUT/index.html  (podglad: python3 -m http.server -d $OUT)"
