#!/usr/bin/env bash
# One picture of every shot of the opening film.   tools/film_look.sh out.jpg "3+5.5+8 28+32+36"   (each group runs side by side)
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; G="${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}"; k=0; F=""
for g in $2; do d=shots/tmp/film$k; mkdir -p $d; rm -f $d/film_*.png; F="$F $d"; timeout 80 "$G" --path godot --resolution 960x720 --audio-driver Dummy -- --profile=film$k "--film=$R/$d,$g" 2>&1 | grep -E "SCRIPT ERROR|SHADER ERROR|Parse|at: .*gd" | sort | uniq -c & k=$((k+1)); done; wait
python tools/sheet.py "$1" ${3:-3} $(for d in $F; do ls $d/film_*.png; done)
