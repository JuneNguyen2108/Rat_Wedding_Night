# Đám cưới Làng Chuột / Rat Village Wedding

A Vietnamese retro horror game in first person, made with Godot 4.7.2 and Blender 5.2. The prologue is playable; Chapter 1 is being designed.

## Play on another computer
1. Install [Git](https://git-scm.com) and download Godot 4.7.2 (standard version, Windows 64-bit) from [godotengine.org](https://godotengine.org/download/archive/).
2. Get the project:
   ```
   git clone -b game-reboot --single-branch https://github.com/NgocDungNguyen/Rat_Wedding_Night.git
   ```
3. Unzip Godot and put its `.exe` files beside `PLAY.bat`.
4. Double-click `PLAY.bat`. The first start takes a few minutes, because Godot prepares the files.

The download is large (videos and recordings). To let an AI assistant install everything, use the prompt in `docs/SETUP_PROMPT.md`.

To look inside or change things: open Godot, choose **Import**, pick `godot/project.godot`. **F5** plays the game.

## Only needed to change models, sounds or run the checks
| Need | For |
|---|---|
| Blender 5.2 | `tools/art.sh` |
| Python 3.10, then `pip install -r requirements.txt` | textures, sound, music |
| ffmpeg | videos and sound measuring |
| Git Bash (comes with Git) | all scripts in `tools/` |
| `python tools/fetch_sounds.py` | gets new or missing original recordings (`sound_src/`) |

In Git Bash, tell the scripts where the programs are (use your own paths):
```
export GODOT="C:/Godot/Godot_v4.7.2-stable_win64_console.exe"
export BLENDER="/c/Program Files/Blender Foundation/Blender 5.2/blender.exe"
tools/check.sh
```
`check.sh` takes about 6 minutes and must end with `ALL GREEN`.

## Where to read
| | |
|---|---|
| `docs/HANDOVER.md` | **Start here:** what is done, what comes next |
| `CLAUDE.md`, `AGENTS.md` | Rules for working on the game, also for AI assistants |
| `docs/plot/` | The whole story |
| `docs/` | Designs, research, sound credits |
| `.claude/skills/` | The visual style guide and tool notes |

Videos: `video/intro_vi.mp4`, `video/intro_en.mp4`, and the whole walkthrough in five parts in `video/walkthrough_full/`. To watch on a telephone, one small file per scene: `video/dien_thoai/README.md`.
Not stored here: test pictures (`shots/tmp`).
