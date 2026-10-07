#!/usr/bin/env bash
# Render a Godot scene to a PNG:  tools/shot.sh scenes/preview/ext_3q.tscn out.png [width height] [-- game args...]
# FRAMES=n (default 5) renders more frames first (particles, tweens).
# Uses Godot's movie-maker mode (a few frames so lights/shadows settle), keeps the last frame.
GODOT="C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
PROJ="C:/Users/LucyS/Rat_Wedding_Night_3D/godot"
SCENE="$1"; OUT="$2"; W="${3:-1280}"; H="${4:-720}"; shift 4 2>/dev/null; FRAMES="${FRAMES:-5}"
TMP="$(mktemp -d)"
"$GODOT" --path "$PROJ" "res://$SCENE" --resolution "${W}x${H}" --write-movie "$TMP/f.png" --fixed-fps 30 --quit-after "$FRAMES" -- "$@" 2>&1 | grep -iE "error|warning|script" | head -20
LAST="$(ls "$TMP"/f0*.png 2>/dev/null | tail -1)"
if [ -n "$LAST" ]; then cp "$LAST" "$OUT"; echo "saved $OUT"; else echo "NO FRAME"; fi
rm -rf "$TMP"
