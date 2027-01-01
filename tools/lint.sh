#!/usr/bin/env bash
# Do these scripts parse and type-check? (Autoloads are unknown here, so only parse errors count.)   tools/lint.sh house chapter1
cd "$(dirname "$0")/.."; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
out=$(for n in "$@"; do (timeout 40 "$G" --headless --path godot --check-only --script "res://scripts/$n.gd" 2>&1 | grep -A1 -E "Parse Error" | sed "s/^/$n: /") & done; wait)
if [ -z "$out" ]; then echo "LINT OK $*"; else echo "$out"; exit 1; fi
