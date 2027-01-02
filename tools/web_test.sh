#!/usr/bin/env bash
# Plays the browser demo in a hidden Chrome (needs Chrome and Node 20 or newer). It works on a copy; the project and web/ stay as they are.
#   tools/web_test.sh                                      every scene, eight at a time (about 4 minutes); "0 failed" behind each
#   tools/web_test.sh play "wake:wake bus:bus" en 1 6 gpu  some scenes, language, choice, a processor 6 times slower, gpu or soft (no graphics card)
#   tools/web_test.sh bench 6 gpu 0,3,5 field,house        pictures per second by place and level of web_demo.gd
#   tools/web_test.sh cost 6 gpu wake,c1_road 2            what each part of a picture costs (milliseconds, calls to the graphics card)
cd "$(dirname "$0")/.."; ROOT="$(cygpath -m "$PWD" 2>/dev/null || pwd)"; export ROOT
G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
MODE="${1:-play}"; case "$MODE" in bench) MAIN=web_bench;; cost) MAIN=web_cost;; *) MAIN=play_test;; esac
W="${WEBTEST:-${TMPDIR:-/tmp}/rwn_web}/$MODE"; T="$W/game"; O="$W/out"; mkdir -p "$T/tests" "$O"; M="$(cygpath -m "$W" 2>/dev/null || echo "$W")"; export M
if [ -z "$SKIP_BUILD" ]; then
  (cd godot && tar cf - --exclude=shader_cache .) | tar xf - -C "$T"
  for t in play_test human_test lane_test junction_test menu_test; do cp "tests/$t.gd" "$T/tests/"; done
  [ -n "$FAT" ] || tools/web_lean.sh "$M/game" | grep -E "$LEAN|FAIL|ERR|NO "
  printf 'class_name WebBot\n' | cat - "tests/$MAIN.gd" > "$T/tests/web_bot.gd"
  printf '[gd_scene format=3]\n[node name="none" type="Node"]\n' > "$T/none.tscn"
  sed -i 's#^run/main_scene=.*#run/main_scene="res://none.tscn"\nrun/main_loop_type="WebBot"#' "$T/project.godot"
  "$G" --headless --path "$M/game" --import 2>&1 | grep -E "SCRIPT ERROR|Parse Error" | head -5
  "$G" --headless --path "$M/game" --export-release "Web demo" "$M/out/index.html" 2>&1 | grep ERROR | head -5
  [ -s "$O/index.pck" ] || { echo "NO WEB BUILD"; exit 1; }
fi
PORT="${PORT:-8071}"; python -c 'import sys,functools,http.server as h; h.ThreadingHTTPServer.request_queue_size=128; h.ThreadingHTTPServer(("127.0.0.1",int(sys.argv[1])),functools.partial(h.SimpleHTTPRequestHandler,directory=sys.argv[2])).serve_forever()' "$PORT" "$M/out" > /dev/null 2>&1 & SERVER=$!; trap 'kill $SERVER' EXIT; sleep 1; export PORT
page() { sed "s/\"args\":\[\]/\"args\":[\"--\",\"--profile=t\",\"--idle\"$2]/" "$O/index.html" > "$O/$1.html"; }
if [ "$MODE" = bench ]; then
  page "b$PORT" ",\"levels=${4:-0,3,5}\",\"places=${5:-all}\",\"secs=${6:-1.2}\""
  FREE=1 node --experimental-websocket --no-warnings tools/web_bot.mjs $((PORT+1000)) "http://127.0.0.1:$PORT/b$PORT.html" "$M/out/b$PORT" 170 "${2:-1}" "${3:-gpu}" | grep -E "NOT FIN|EXC|SCRIPT|SHADER" | cut -c1-200
  grep -hE "BENCH|web demo" "$O/b$PORT.log" | sed 's/^[0-9]*s //'
elif [ "$MODE" = cost ]; then
  i=0; for q in $(echo "${4:-wake,c1_road,c1_lane,c1_altar}" | tr , ' '); do i=$((i+1)); (page "k$q" ",\"scenes=$q\",\"level=${5:-2}\",\"touch=1\""; FREE=1 node --experimental-websocket --no-warnings tools/web_bot.mjs $((PORT+1000+i)) "http://127.0.0.1:$PORT/k$q.html" "$M/out/k$q" 170 "${2:-6}" "${3:-gpu}" | grep -E "NOT FIN|EXC|SCRIPT|SHADER" | cut -c1-300; grep -hE "BENCH" "$O/k$q.log" | sed 's/^[0-9]*s BENCH//') ; done
else
  ALL="class:class night:night dream:dream c1_rounds:c1_rounds wake:wake c1_junction:c1_junction bus:bus c1_voice:c1_end letter:letter c1_altar:c1_altar pack:pack c1_lane:c1_lane c1_home:c1_home c1_road:c1_road c1_tree:c1_tree c1_bridge:c1_bridge c2_field:c2_field c2_tent:c2_tent c2_eyes:c2_eyes c2_maze:c2_maze c2_held:c2_held c2_letters:c2_letters c2_marks:c2_marks c2_names:c2_names c3_bowl:c3_bowl c3_village:c3_village c3_paw:c3_paw c3_letter:c3_letter c3_roof:c3_roof c3_moon:c3_moon c4_ask:c4_ask c4_field:c4_field c4_roof:c4_roof c4_warm:c4_warm c4_gates:c4_gates c4_throat:c4_throat c4_count:c4_count c4_name:c4_name station:station c1_chores:c1_chores school:school film:end"
  i=0; for q in ${2:-$ALL}; do i=$((i+1)); a=${q%:*}; page "s_$a" ",\"from=$a\",\"to=${q#*:}\",\"lang=${3:-vi}\",\"pick=${4:-0}\""; echo "$((PORT+1000+i)) $a"; done \
  | THR="${5:-1}" CARD="${6:-gpu}" xargs -P "${CHECK_JOBS:-8}" -L 1 bash -c 'node --experimental-websocket --no-warnings tools/web_bot.mjs $0 "http://127.0.0.1:$PORT/s_$1.html" "$M/out/$1" "${MAX:-300}" $THR $CARD "$M/out/$1.png"'
fi
