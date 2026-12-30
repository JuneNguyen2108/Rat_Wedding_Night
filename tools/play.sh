#!/usr/bin/env bash
# Play the prologue by itself.   tools/play.sh from=dream to=wake lang=vi pick=0        with pictures: tools/play.sh pics from=letter to=letter
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"; mkdir -p shots/tmp
if [ "$1" = pics ]; then shift; timeout 900 "$G" --path godot --resolution 960x720 --fixed-fps 60 --disable-vsync --audio-driver Dummy --script "$R/tests/play_test.gd" -- --profile=play_$$ --idle "shots=$R/shots/tmp" "$@"
else timeout 900 "$G" --headless --fixed-fps 60 --path godot --script "$R/tests/play_test.gd" -- --profile=play_$$ --idle "$@"; fi 2>&1 | grep -E "^trace|PASS|FAIL|RESULT|lines heard|SCRIPT ERROR|ERROR: no|at: .*\.gd|Parse" | uniq
