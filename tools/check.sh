#!/usr/bin/env bash
# All headless checks at the same time: the dorm block, the menus, and a bot that plays from the nightmare to the end (vi and en, all answers).
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; mkdir -p shots/tmp; ALL="$1"
G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
t() { n=$1; f=$2; shift 2; r=60; case "$1" in fps=*) r=${1#fps=}; shift;; esac; timeout 560 "$G" --headless --path godot --fixed-fps $r --script "$R/tests/$f.gd" -- --profile=check_$n --idle "$@" 2>&1 | grep -E "PASS|FAIL|RESULT|stuck|SCRIPT ERROR|ERROR: no|Parse Error|at: .*gd" | uniq > shots/tmp/check_$n.txt; }
export -f t; export G R
# The bot's game is cut at the scenes: every part ends by entering the next scene, so what is left over is still looked for at each change.
JOBS="walk dorm_test walk
look dorm_test look
menu menu_test
move move_test
arrows arrow_test"
[ -f tests/pad_test.gd ] && JOBS="$JOBS
pad pad_test"
# The red line and the stairs of "Bóng đè"; then every scene with nothing but real keys and clicks.
JOBS="$JOBS
thread thread_test
lane lane_test
junction junction_test
junction_fast junction_test fps=500
ways ways_test
night_turn night_test odd=turn from=c1_rounds to=c1_rounds
night_silent night_test odd=silent from=c1_chores to=c1_chores
night_moves night_test odd=moves from=c1_chores to=c1_chores
night_ear night_test odd=ear from=c1_voice to=c1_voice
c2_eyes_open eyes_test odd=open from=c2_eyes to=c2_eyes
c2_eyes_turn eyes_test odd=turn from=c2_eyes to=c2_eyes
c2_eyes_stand eyes_test odd=stand from=c2_eyes to=c2_eyes
c2_eyes_walk eyes_test odd=walk from=c2_eyes to=c2_eyes
c2_row_peek eyes_test odd=peek from=c2_field to=c2_field
c2_row_long eyes_test odd=long from=c2_field to=c2_field
c2_tent_long eyes_test odd=long from=c2_tent to=c2_tent
c2_letters_long eyes_test odd=long from=c2_letters to=c2_letters"
for q in dream wake school class letter night pack station bus c1_junction c1_road c1_tree c1_bridge c1_lane c1_home c1_altar c1_chores c1_rounds c1_voice c1_end c2_field c2_tent c2_eyes c2_held c2_letters c2_marks c2_names; do JOBS="$JOBS
human_$q human_test lang=vi explore=0 from=$q to=$q"; done
for v in "vi 0" "en 1" "vi 2"; do set -- $v; for q in "dream dream" "wake wake" "school class" "letter night" "pack station" "bus end" "c1_junction c1_junction" "c1_road c1_road" "c1_tree c1_tree" "c1_bridge c1_lane" "c1_home c1_altar" "c1_chores c1_chores" "c1_rounds c1_rounds" "c1_voice c1_end" "c2_field c2_field" "c2_tent c2_eyes" "c2_held c2_held" "c2_letters c2_letters" "c2_marks c2_names"; do JOBS="$JOBS
$1$2_${q% *} play_test lang=$1 pick=$2 from=${q% *} to=${q#* }"; done; done
rm -f shots/tmp/check_*.txt
echo "$JOBS" | xargs -P "${CHECK_JOBS:-10}" -L 1 bash -c 't "$@"' _
BAD=0; for n in $(echo "$JOBS" | cut -d' ' -f1); do [ "$(grep -c RESULT shots/tmp/check_$n.txt 2>/dev/null)" = 1 ] || { echo "FAIL  $n gave no result (crashed or ran out of time)"; BAD=1; }; done
[ "$ALL" = all ] && cat shots/tmp/check_*.txt || grep -hE "FAIL|RESULT|ERROR|Parse Error|stuck" shots/tmp/check_*.txt
[ $BAD = 0 ] && ! grep -qE "FAIL|SCRIPT ERROR|Parse Error" shots/tmp/check_*.txt && echo "ALL GREEN" || { echo "NOT GREEN"; exit 1; }
