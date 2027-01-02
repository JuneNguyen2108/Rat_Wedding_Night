#!/usr/bin/env bash
# Every scene played with nothing but touches, as on a telephone, side by side, headless.   tools/touch.sh            or: tools/touch.sh wake night
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"; mkdir -p shots/tmp; export R G
h() { timeout ${LIMIT:-560} "$G" --headless --path godot --fixed-fps ${FPS:-60} --script "$R/tests/touch_test.gd" -- --profile=touch_$1 --idle --touch from=$1 to=$1 explore=0 $TRACE 2>&1 | grep -E "PASS|FAIL|RESULT|SCRIPT ERROR|Parse Error|at: .*gd|trace" | uniq > shots/tmp/touch_$1.txt; }; export -f h
S="${*:-dream wake school class letter night pack station bus c1_junction c1_road c1_tree c1_bridge c1_lane c1_home c1_altar c1_chores c1_rounds c1_voice c2_field c2_tent c2_eyes c2_maze c2_held c2_letters c2_marks c2_names c3_bowl c3_village c3_paw c3_letter c3_roof c3_moon c4_ask c4_field c4_roof c4_warm c4_gates c4_throat c4_count c4_name}"; echo $S | tr ' ' '\n' | xargs -P "${CHECK_JOBS:-8}" -I{} bash -c 'h {}'
for s in $S; do echo "== $s"; cut -c1-240 shots/tmp/touch_$s.txt | tail -${N:-8}; done
