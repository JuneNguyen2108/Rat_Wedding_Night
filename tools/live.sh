#!/usr/bin/env bash
# Opens the public demo page in a hidden Chrome of its own, waits until it has loaded, and photographs language page, home and settings.   tools/live.sh [address]
# Do this after every push to game-reboot, when the workflow "Web demo to GitHub Pages" is done. Pictures: shots/tmp/live_1.png to live_3.png
cd "$(dirname "$0")/.."; mkdir -p shots/tmp; U="${1:-https://junenguyen2108.github.io/Rat_Wedding_Night/}"
C="${CHROME:-C:/Program Files/Google/Chrome/Application/chrome.exe}"; D="$(cygpath -m "$(mktemp -d)")"
node --experimental-websocket tools/live.mjs "$C" "$(cygpath -m "$PWD")/shots/tmp" "$U" "$D"; rm -rf "$D" 2>/dev/null; ls shots/tmp/live_*.png
