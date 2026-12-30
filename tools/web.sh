#!/usr/bin/env bash
# The demo for the browser, into web/ (not in git).   tools/web.sh        build it, then open it here: tools/web.sh play
# First time on a computer: python tools/web_templates.py <templates.tpz on the Godot release page> "$APPDATA/Godot/export_templates/4.7.2.stable"
cd "$(dirname "$0")/.."; mkdir -p web
if [ "$1" = play ]; then echo "Open http://127.0.0.1:8060 in Chrome or Edge; Ctrl+C here ends it."; python -m http.server 8060 --bind 127.0.0.1 --directory web; exit; fi
G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
"$G" --headless --path godot --import > /dev/null 2>&1
OUT="$(cygpath -m "$PWD" 2>/dev/null || pwd)/web/index.html"; rm -f web/index.pck
"$G" --headless --path godot --export-release "Web demo" "$OUT" 2>&1 | grep -E "SCRIPT ERROR|Parse Error|ERROR: .*(xport|emplate)"
[ -s web/index.pck ] && [ -s web/index.wasm ] && du -sh web || { echo "NO WEB BUILD"; exit 1; }
