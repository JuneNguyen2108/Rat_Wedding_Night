#!/usr/bin/env bash
# The demo for the browser, into web/ (not in git).   tools/web.sh        build it, then open it here: tools/web.sh play
# First time on a computer: python tools/web_templates.py <templates.tpz on the Godot release page> "$APPDATA/Godot/export_templates/4.7.2.stable"
cd "$(dirname "$0")/.."; mkdir -p web
if [ "$1" = play ]; then echo "Open http://127.0.0.1:8060 in Chrome or Edge; Ctrl+C here ends it."; python -m http.server 8060 --bind 127.0.0.1 --directory web; exit; fi
G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
# built from a copy with lighter models (tools/web_lean.sh): godot/ itself, and with it the exe, stays as it is
C="$(mktemp -d)"; trap 'rm -rf "$C"' EXIT; (cd godot && tar cf - --exclude=shader_cache .) | tar xf - -C "$C"; W="$(cygpath -m "$C" 2>/dev/null || echo "$C")"
"$G" --headless --path "$W" --import > /dev/null 2>&1
bash tools/web_lean.sh "$W" || exit 1
"$G" --headless --path "$W" --import > /dev/null 2>&1
OUT="$(cygpath -m "$PWD" 2>/dev/null || pwd)/web/index.html"; rm -f web/index.pck
"$G" --headless --path "$W" --export-release "Web demo" "$OUT" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|ERROR: .*(xport|emplate)"
# a telephone gets a longer store of sound (0.18 s): one slow picture no longer tears a hole in it
sed -i "s#^const GODOT_CONFIG = .*#&\nif (navigator.maxTouchPoints > 0 \&\& matchMedia('(pointer: coarse)').matches) GODOT_CONFIG.args = ['--audio-output-latency', '180'].concat(GODOT_CONFIG.args);#" web/index.html
grep -q "audio-output-latency" web/index.html || { echo "NO SOUND STORE"; exit 1; }
[ -s web/index.pck ] && [ -s web/index.wasm ] && du -sh web || { echo "NO WEB BUILD"; exit 1; }
