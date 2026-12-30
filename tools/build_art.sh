#!/usr/bin/env bash
# Rebuild textures, then the building (it reads them), then import.   "model" as argument skips the textures
cd "$(dirname "$0")/.."; [ "$1" = model ] || python art/textures.py
"${BLENDER:-/c/Program Files/Blender Foundation/Blender 5.2/blender.exe}" -b --factory-startup -P art/building.py 2>&1 | grep -E "OBJECTS|Error|error|Traceback|line [0-9]+"
"${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}" --headless --path godot --import 2>&1 | grep -iE "error" | head
