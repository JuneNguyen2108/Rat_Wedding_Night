@echo off
rem Double-click to play. On another computer, set GODOT to your Godot 4.7.2 program, or put Godot.exe beside this file.
if not defined GODOT if exist "%~dp0Godot.exe" set "GODOT=%~dp0Godot.exe"
if not defined GODOT set "GODOT=C:\Users\LucyS\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" echo Godot 4.7.2 was not found. See README.md.& pause & exit /b 1
start "" "%GODOT%" --path "%~dp0godot"
