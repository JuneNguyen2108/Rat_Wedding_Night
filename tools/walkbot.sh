#!/usr/bin/env bash
# One headless bot.   tools/bot.sh <name> from=dream to=wake lazy=1 ...   (several at once are fine, each name has its own save file)
cd "$(dirname "$0")/.."; R="$(cygpath -m "$PWD")"; n=$1; shift; mkdir -p shots/tmp
timeout ${LIMIT:-100} "${GODOT:-C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe}" --headless --path godot --fixed-fps 60 --script "$R/tests/walkthrough.gd" -- --profile=walk_$n --idle "$@" 2>&1 | grep -E "PASS|FAIL|RESULT|SCRIPT ERROR|ERROR: [a-zA-Z]|Parse Error|at: .*gd|heard|trace" | uniq > shots/tmp/walk_$n.txt
