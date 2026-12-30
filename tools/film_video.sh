#!/usr/bin/env bash
# The opening film as a video in both languages: video/intro_vi.mp4, video/intro_en.mp4
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"; mkdir -p video shots/tmp
"$G" --headless --path godot --import > /dev/null 2>&1      # or the old music is recorded
one() { "$G" --path godot --resolution 1440x1080 --windowed --fixed-fps 30 --write-movie "$R/shots/tmp/intro_$1.avi" --script "$R/tests/movie.gd" -- --profile=movie_$1 --idle lang=$1 > shots/tmp/movie_$1.txt 2>&1
  ffmpeg -y -v error -i shots/tmp/intro_$1.avi -c:v libx264 -crf 25 -maxrate 2600k -bufsize 5200k -preset slow -pix_fmt yuv420p -c:a aac -b:a 224k -movflags +faststart video/intro_$1.mp4 && rm shots/tmp/intro_$1.avi; ffprobe -v error -show_entries format=duration,size -of csv=p=0 video/intro_$1.mp4; }
one vi & one en & wait
python tools/heard.py video/intro_vi.mp4 video/intro_en.mp4
