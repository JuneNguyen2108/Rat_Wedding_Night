#!/usr/bin/env bash
# All headless checks at the same time: the dorm block, the menus, and a bot that plays from the nightmare to the end (vi and en, all answers).
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; mkdir -p shots/tmp; ALL="$1"
G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
t() { n=$1; f=$2; shift 2; timeout 560 "$G" --headless --path godot --fixed-fps 60 --script "$R/tests/$f.gd" -- --profile=check_$n --idle "$@" 2>&1 | grep -E "PASS|FAIL|RESULT|stuck|SCRIPT ERROR|ERROR: no|Parse Error|at: .*gd" | uniq > shots/tmp/check_$n.txt; }
export -f t; export G R
# The bot's game is cut at the scenes: every part ends by entering the next scene, so what is left over is still looked for at each change.
JOBS="walk dorm_test walk
look dorm_test look
menu menu_test
move move_test
arrows arrow_test"
[ -f tests/pad_test.gd ] && JOBS="$JOBS
pad pad_test"
for v in "vi 0" "en 1" "vi 2"; do set -- $v; for q in "dream dream" "wake wake" "school class" "letter night" "pack station" "bus end"; do JOBS="$JOBS
$1$2_${q% *} play_test lang=$1 pick=$2 from=${q% *} to=${q#* }"; done; done
rm -f shots/tmp/check_*.txt
echo "$JOBS" | xargs -P "${CHECK_JOBS:-10}" -L 1 bash -c 't "$@"' _
BAD=0; for n in $(echo "$JOBS" | cut -d' ' -f1); do [ "$(grep -c RESULT shots/tmp/check_$n.txt 2>/dev/null)" = 1 ] || { echo "FAIL  $n gave no result (crashed or ran out of time)"; BAD=1; }; done
[ "$ALL" = all ] && cat shots/tmp/check_*.txt || grep -hE "FAIL|RESULT|ERROR|Parse Error|stuck" shots/tmp/check_*.txt
[ $BAD = 0 ] && ! grep -qE "FAIL|SCRIPT ERROR|Parse Error" shots/tmp/check_*.txt && echo "ALL GREEN" || { echo "NOT GREEN"; exit 1; }
