#!/usr/bin/env bash
# One headless test on its own.   tools/test1.sh lane_test [arguments]
cd "$(dirname "$0")/.."; f=$1; shift; timeout 300 "${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}" --headless --path godot --fixed-fps ${FPS:-60} --script "$(cygpath -m "$PWD")/tests/$f.gd" -- --profile=t_$f$RANDOM --idle "$@" 2>&1 | grep -vE "RID|Leaked|leaked|never freed|still in use|^ +at: (cleanup|~|free|_|unref)|^$|Godot Engine"
