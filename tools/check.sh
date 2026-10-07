#!/usr/bin/env bash
# Run the headless checks: tools/check.sh [scene|physics]
GODOT="C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
case "${1:-physics}" in
  scene) "$GODOT" --headless --path godot --script res://../tools/check_scene.gd 2>&1 | grep -v "^Godot Engine" ;;
  physics) "$GODOT" --headless --path godot --script res://../tools/physics_test.gd 2>&1 | grep -v "^Godot Engine" ;;
esac
