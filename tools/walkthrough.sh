#!/usr/bin/env bash
# Records the automatic player, scene by scene:  tools/walkthrough.sh dream wake busend   -> shots/tmp/rec_<seg>.avi + rec_<seg>.txt
# (wake goes straight on without looking at things: longer than 500 s would pass the 4 GB an avi can hold)
# At most JOBS (3) at a time; a segment over LIMIT (900) real seconds is stopped, by its own process id only.
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; mkdir -p shots/tmp
G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"
JOBS="${JOBS:-3}"; LIMIT="${LIMIT:-900}"
rec() { local s=$1 from=$1 to=$1 log="shots/tmp/rec_$1.txt" t0=$SECONDS
  [ "$s" = busend ] && { from=bus; to=end; }
  "$G" --path godot --resolution 960x720 --windowed --fixed-fps 60 --write-movie "$R/shots/tmp/rec_$s.avi" --script "$R/tests/walkthrough.gd" -- --profile=rec_$s --idle from=$from to=$to lang=vi falls=1 explore=$([ "$s" = wake ] || [ "$s" = c1_lane ] && echo 0 || echo 1) > "$log" 2>&1 &
  local pid=$! win; sleep 1; win=$(cat /proc/$pid/winpid 2>/dev/null); echo "START $s winpid=$win"
  while kill -0 $pid 2>/dev/null; do
    if [ $((SECONDS - t0)) -gt "$LIMIT" ]; then echo "HUNG $s: stopping $win after $LIMIT s"; [ -n "$win" ] && taskkill //T //F //PID "$win"; break; fi
    sleep 2; done
  wait $pid; echo "END $s exit=$? real=$((SECONDS - t0)) s $(grep -a RESULT "$log" || echo 'NO RESULT') script_errors=$(grep -ac 'SCRIPT ERROR' "$log")"; }
for s in "$@"; do while [ "$(jobs -rp | wc -l)" -ge "$JOBS" ]; do sleep 2; done; rec "$s" & sleep 3; done; wait
