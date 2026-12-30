#!/usr/bin/env bash
# Build models at the same time.   tools/art.sh people lane school ...   then import once
cd "$(dirname "$0")/.."; mkdir -p shots/tmp
for n in "$@"; do "${BLENDER:-/c/Program Files/Blender Foundation/Blender 5.2/blender.exe}" -b --factory-startup -P art/$n.py 2>&1 | grep -E "OBJECTS|Error|error|line [0-9]+|^  " > shots/tmp/art_$n.txt & done; wait
for n in "$@"; do cat shots/tmp/art_$n.txt; done
"${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}" --headless --path godot --import 2>&1 | grep -iE "^(ERROR|SCRIPT ERROR|Parse)" | sort -u | head
