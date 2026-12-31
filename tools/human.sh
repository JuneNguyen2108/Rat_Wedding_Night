#!/usr/bin/env bash
# Every scene with real key presses and clicks only, side by side, headless.   tools/human.sh            or: tools/human.sh wake night
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"; mkdir -p shots/tmp; export R G
h() { timeout 560 "$G" --headless --path godot --fixed-fps ${FPS:-60} --script "$R/tests/human_test.gd" -- --profile=human_$1 --idle from=$1 to=$1 explore=0 $TRACE 2>&1 | grep -E "PASS|FAIL|RESULT|SCRIPT ERROR|Parse Error|at: .*gd|trace" | uniq > shots/tmp/human_$1.txt; }; export -f h
S="${*:-dream wake school class letter night pack station bus}"; echo $S | tr ' ' '\n' | xargs -P "${CHECK_JOBS:-8}" -I{} bash -c 'h {}'
for s in $S; do echo "== $s"; cut -c1-240 shots/tmp/human_$s.txt | head -${N:-20}; done
