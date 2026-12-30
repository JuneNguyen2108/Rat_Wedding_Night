@echo off
rem Double-click to play. On another computer, put the Godot 4.7.2 program (Godot...exe) beside this file, or set GODOT to its path.
if not defined GODOT for %%F in ("%~dp0Godot*.exe") do set "GODOT=%%~fF"
if not defined GODOT set "GODOT=C:\Users\LucyS\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe"
if not exist "%GODOT%" echo Godot 4.7.2 was not found. See README.md.& pause & exit /b 1
if not exist "%~dp0godot\.godot\imported" echo First start: preparing the files, this takes a few minutes...& start "" /wait "%GODOT%" --headless --path "%~dp0godot" --import
start "" "%GODOT%" --path "%~dp0godot"
