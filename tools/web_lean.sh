#!/usr/bin/env bash
# Makes a copy of the project light enough for telephones (tools/web_lean.gd). Used by web.sh and web_test.sh; never on godot/ itself.   tools/web_lean.sh <copy of godot/>
HERE="$(cd "$(dirname "$0")" && (pwd -W 2>/dev/null || pwd))"; P="$1"; [ -d "$P" ] && [ "$(cd "$P" && pwd)" != "$(cd "$HERE/../godot" && pwd)" ] || { echo "a copy of the project, please"; exit 1; }
G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
run() { "$G" --headless --path "$P" "$@" 2>&1 | grep -E "^lean:|SCRIPT ERROR|Parse Error"; }
rm -rf "$P/lean"; [ -d "$P/.godot/imported" ] || run --import
run --script "$HERE/web_lean.gd" -- --idle pack; run --import; run --script "$HERE/web_lean.gd" -- --idle join
[ -s "$P/lean/items.scn" ] || { echo "NO LEAN MODELS"; exit 1; }
# the heavy models stay out of the download
L=$(cd "$P/lean" && ls *.scn | sed 's#\(.*\)\.scn#art/\1.glb#' | tr '\n' ',' | sed 's/,$//'); sed -i "s#^exclude_filter=.*#exclude_filter=\"$L\"#" "$P/export_presets.cfg"
