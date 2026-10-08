#!/usr/bin/env bash
# Windows build (M6): tools/build_windows.sh  ->  build/RatWeddingNight/ (exe + pck + add-on DLLs) and build/RatWeddingNight.zip
# Needs the Godot 4.7.2 export templates in %APPDATA%/Godot/export_templates/4.7.2.stable/ (windows_*_x86_64.exe).
GODOT="C:/Users/LucyS/Downloads/Godot_v4.7.2-stable_win64.exe/Godot_v4.7.2-stable_win64_console.exe"
cd "$(dirname "$0")/.."
OUT="build/RatWeddingNight"
rm -rf "$OUT" build/RatWeddingNight.zip
mkdir -p "$OUT"
"$GODOT" --headless --path godot --export-release "Windows" "../$OUT/DamCuoiLangChuot.exe" 2>&1 | grep -iE "error|export" | grep -v "^Godot Engine" | head -20
[ -f "$OUT/DamCuoiLangChuot.exe" ] || { echo "EXPORT FAILED"; exit 1; }
cp docs/ASSETS.md "$OUT/CREDITS.md"
cat > "$OUT/README.txt" <<'EOF'
Đám cưới Làng Chuột / Rat Village Wedding
=========================================
Start: double-click DamCuoiLangChuot.exe (Windows 10/11, 64-bit; any GPU with Vulkan or DirectX 12).
The first start measures your computer and picks a graphics preset (Settings > Graphics to change it).

Controls (Settings > Controls to change them)
  WASD move, mouse look        Shift run         C crouch
  Space jump (hold against wood, cloth or rope = climb; Space + C = slide down)
  E pick up / read / talk (hold = drag)          Q throw
  F lantern     M map     J notes     Esc pause

Saves: %APPDATA%/Godot/app_userdata/Dam cuoi Lang Chuot/
Credits: CREDITS.md (all assets are CC0 or public domain; fonts are OFL).
EOF
(cd build && powershell -NoProfile -Command "Compress-Archive -Path 'RatWeddingNight' -DestinationPath 'RatWeddingNight.zip' -Force")
ls -la "$OUT"
du -sh "$OUT" build/RatWeddingNight.zip
