#!/usr/bin/env bash
# How evenly the picture moves and how much it flickers near walls (needs a window; five small ones at once, about 20 s).   tools/smooth.sh [move dorm school classroom station]
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
for k in ${@:-move dorm school classroom station}; do timeout 120 "$G" --path godot --resolution 960x720 --fixed-fps 165 --disable-vsync --audio-driver Dummy --script "$R/tests/smooth_test.gd" -- --profile=smooth_$k --idle only=$k 2>&1 | grep -E "RESULT|SCRIPT ERROR|Parse|at: .*gd" & done; wait
