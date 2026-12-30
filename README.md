# Đám cưới Làng Chuột / Rat Village Wedding

A Vietnamese retro horror game in first person, made with Godot 4.7.2 and Blender 5.2. The prologue is playable; Chapter 1 is being designed.

## Play or work on another computer
1. Install Godot 4.7.2 (standard version).
2. Get this project with `git clone`.
3. Open Godot, choose **Import**, pick `godot/project.godot`. The first opening takes a few minutes because Godot prepares the files.
4. Press **F5** to play.

On Windows you can also put `Godot.exe` beside `PLAY.bat` and double-click `PLAY.bat`.

## Only needed to change models, sounds or run the checks
| Need | For |
|---|---|
| Blender 5.2 | `tools/art.sh` (set `BLENDER` to its path if it is somewhere else) |
| Python 3.10 with numpy, scipy, pillow, soundfile | textures, sound, music |
| Git Bash, ffmpeg | scripts in `tools/`, videos (set `GODOT` to the Godot console program) |
| `python tools/fetch_sounds.py` | downloads the original recordings again (370 MB, not stored here) |

Not stored here: videos (`tools/film_video.sh` makes them), test pictures (`shots/tmp`), original recordings.

How everything fits together: `CLAUDE.md`. Story and designs: `docs/`. Sound credits: `docs/SOUND_CREDITS.md`.
