#!/usr/bin/env bash
# Records the real mix of each scene (the bot plays) and measures it.   tools/mix.sh wake station ...
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"; mkdir -p shots/tmp
for s in "$@"; do (timeout 400 "$G" --path godot --resolution 320x240 --fixed-fps 60 --write-movie "$R/shots/tmp/mix_$s.avi" --script "$R/tests/play_test.gd" -- --profile=mix_$s --idle from=$s to=$s film=1 > shots/tmp/mix_$s.txt 2>&1
  ffmpeg -y -v error -i shots/tmp/mix_$s.avi -vn shots/tmp/mix_$s.wav; rm -f shots/tmp/mix_$s.avi)& done; wait
for s in "$@"; do echo "$s $(ffmpeg -v info -i shots/tmp/mix_$s.wav -af ebur128=peak=true -f null - 2>&1 | grep -E 'I:|LRA:|Peak:' | tail -3 | tr -s ' \n' ' ')"; done
