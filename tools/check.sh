#!/usr/bin/env bash
# All headless checks at the same time: the dorm block, the menus, and a bot that plays from the nightmare to the end (vi and en, all answers).
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; mkdir -p shots/tmp
G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
t() { n=$1; f=$2; shift 2; timeout 560 "$G" --headless --path godot --fixed-fps 60 --script "$R/tests/$f.gd" -- --profile=check_$n --idle "$@" 2>&1 | grep -E "PASS|FAIL|RESULT|stuck|SCRIPT ERROR|ERROR: no|Parse Error|at: .*gd" | uniq > shots/tmp/check_$n.txt; }
t look dorm_test look & t walk dorm_test walk & t menu menu_test & t vi0 play_test lang=vi pick=0 & t en1 play_test lang=en pick=1 & t vi2 play_test lang=vi pick=2 & wait
[ "$1" = all ] && cat shots/tmp/check_*.txt || grep -hE "FAIL|RESULT|ERROR|Parse Error|stuck" shots/tmp/check_*.txt
[ "$(grep -hc RESULT shots/tmp/check_*.txt | paste -sd+ | bc 2>/dev/null || cat shots/tmp/check_*.txt | grep -c RESULT)" = 6 ] && ! grep -qE "FAIL|SCRIPT ERROR" shots/tmp/check_*.txt && echo "ALL GREEN" || { echo "NOT GREEN"; exit 1; }
