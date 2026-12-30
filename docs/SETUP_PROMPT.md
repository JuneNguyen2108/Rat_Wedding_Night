# Prompt for a new computer
Open Claude Code (or another AI assistant that can run commands) in the cloned folder and paste this:

```text
This is my Godot horror game "Đám cưới Làng Chuột", cloned from GitHub (branch game-reboot). This is a new Windows PC. Set everything up so I can play the game and keep developing it here.

1. Read docs/HANDOVER.md, CLAUDE.md and README.md first and follow their rules.
2. Check that the clone is complete: `git status` is clean, the branch is game-reboot, and `git fsck` reports no errors.
3. Check what is already installed, then install only what is missing. Use exactly these versions. Newer ones exist, but do not use them, because they can change the project files:
   - Git for Windows with Git Bash: `winget install --id Git.Git -e`
   - Godot 4.7.2 standard, not .NET: https://github.com/godotengine/godot/releases/download/4.7.2-stable/Godot_v4.7.2-stable_win64.exe.zip . Unzip it and put both .exe files beside PLAY.bat.
   - Blender 5.2 (any 5.2.x): `winget install --id BlenderFoundation.Blender -e --version 5.2.3`
   - Python 3.10: `winget install --id Python.Python.3.10 -e`, then `py -3.10 -m pip install -r requirements.txt`
   - ffmpeg: `winget install --id Gyan.FFmpeg -e`
   Get programs only from winget or their official sites. Open a new terminal after installing, so the new programs are found.
4. Set two user environment variables: GODOT = full path of Godot_v4.7.2-stable_win64_console.exe, and BLENDER = full path of blender.exe. The scripts in tools/ call `python`, so in Git Bash make sure `python --version` says 3.10.
5. Prepare the game files: run "$GODOT" --headless --path godot --import and wait for it to finish.
6. In Git Bash, test each part:
   - `tools/check.sh` takes about 6 minutes or more. Its last line must be ALL GREEN.
   - `python -c "import numpy, scipy, PIL, soundfile"` gives no error.
   - `"$BLENDER" --version` says 5.2.
   - `ffmpeg -version` works.
   - `python tools/fetch_sounds.py` ends with the same number twice ("... clips ... on disk"). The recordings are already in sound_src, so it should download little or nothing.
7. Start PLAY.bat once and confirm that the game window opens.
8. Run `git status`. If these steps changed any project file, show me the change. Do not commit or push it.

Rules: do not change the game, do not start Chapter 1, and do not touch the branch GPT-Reboot. If something fails, find the cause and fix the setup, not the game. Ask me before anything that needs an administrator password or money.

At the end give me a small table: each program, its version, OK or not OK, plus the last line of check.sh. Then tell me in three lines what the next step for the game is, from docs/HANDOVER.md.
```

For the other branch, clone `GPT-Reboot` and swap the two branch names in the prompt.
