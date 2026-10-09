#!/usr/bin/env bash
# Run the headless checks: tools/check.sh [scene|physics|core|player|addons]
GODOT="C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
case "${1:-physics}" in
  scene) "$GODOT" --headless --path godot --script res://../tools/check_scene.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  physics) "$GODOT" --headless --path godot --script res://../tools/physics_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  core) "$GODOT" --headless --path godot --script res://../tools/core_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  player) "$GODOT" --headless --path godot --script res://../tools/player_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  ui) "$GODOT" --headless --path godot --script res://../tools/ui_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  enemy) "$GODOT" --headless --path godot --script res://../tools/enemy_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  world) "$GODOT" --headless --path godot --script res://../tools/world_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  ch1) "$GODOT" --headless --path godot --script res://../tools/ch1_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  ch2) "$GODOT" --headless --path godot --script res://../tools/ch2_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  sound) "$GODOT" --headless --path godot --script res://../tools/sound_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  walls) "$GODOT" --headless --path godot --script res://../tools/wall_probe.gd -- --profile=test "${@:2}" 2>&1 | grep -E "^\[|SEE-THROUGH|GAP|RESULT|did not load|SCRIPT ERROR" ;;
  route) "$GODOT" --headless --path godot --script res://../tools/route_test.gd -- --profile=test 2>&1 | grep -v "^Godot Engine" ;;
  addons) "$GODOT" --headless --path godot --script res://../tools/check_addons.gd -- --profile=test 2>&1 | grep -E "PASS|FAIL|RESULT" ;;
esac
