#!/usr/bin/env bash
# Pictures of scenes as a telephone shows them (19.5:9, with the buttons), played by the bot, side by side.   tools/phone_pics.sh 60 c4_ask c4_name
# First the seconds each scene may take, then the scenes (4 at most at once). Every BEAT-th step is a picture (BEAT=40), BLINK=1: he shuts his eyes now and then. Saved in shots/tmp/phone_<scene>/.
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"; S=$1; shift
for s in "$@"; do D=shots/tmp/phone_$s; mkdir -p $D; rm -f $D/play_*.png
  (timeout $S "$G" --path godot --fixed-fps 60 --disable-vsync --resolution 1300x600 --audio-driver Dummy --script "$R/tests/play_test.gd" -- --touch --profile=phone_$s --idle from=$s to=$s lang=vi pick=${PICK:-0} "shots=$R/$D" ${BEAT:+beat=$BEAT} ${BLINK:+blink=1} > $D/log.txt 2>&1) & done; wait
for s in "$@"; do echo "$s: $(ls shots/tmp/phone_$s/*.png 2>/dev/null | wc -l) pictures in shots/tmp/phone_$s"; grep -E -A1 "SCRIPT ERROR|FAIL|Parse" shots/tmp/phone_$s/log.txt | sort | uniq -c | head -4; done
