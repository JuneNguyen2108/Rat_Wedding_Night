#!/usr/bin/env bash
# Can every path of the field be walked, both ways, also near its edges?   tools/ways.sh
cd "$(dirname "$0")/.."; timeout 110 "${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}" --headless --path godot --fixed-fps 60 --script "$(cygpath -m "$PWD")/tests/ways_test.gd" -- --profile=w1 --idle 2>&1 | grep -E "PASS|FAIL|RESULT|SCRIPT|at:.*gd"
