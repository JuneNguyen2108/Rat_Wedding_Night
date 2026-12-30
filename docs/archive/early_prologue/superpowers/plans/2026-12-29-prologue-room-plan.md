# Prologue, steps 1 and 2: player, look and dorm room

**Goal:** A walkable dorm room in the new look, morning to night, for Albert to approve the level of detail.
**Spec:** `../specs/2026-12-29-prologue-design.md` (sections 4, 5, 6.3, 6.6, 8, 10). Steps 3 to 7 get their own plan after approval.
**Method:** built directly in one session. New project: `C:\Users\LucyS\Dam_Cuoi_Lang_Chuot`. The old game is not changed.

## Constraints
- 4:3 picture, 3D at 480x360, nearest enlargement, light dither. Text stays at full resolution.
- Textures 128 to 256 px, no normal maps, all drawn by our own script. No downloads.
- Room 4 x 7 m, 200+ objects, 30+ to inspect. No bare wall wider than 1 m.
- One value `Mood.night` (0 to 1) drives light, fog, screen wear and sound. One scene, never a night copy.
- Vietnamese and English complete. 60 frames per second on an ordinary laptop.

## Files
| File | Job |
|---|---|
| `art/textures.py` | Draws every texture into `godot/art/tex/` |
| `art/kit.py`, `art/dorm.py` | Blender in the background: builds `godot/art/dorm.glb`, with corner shading in vertex colours and `-convcolonly` boxes |
| `godot/shaders/psx.gdshader`, `screen.gdshader` | Surface look; dither and tape wear |
| `godot/scripts/mood.gd` | Autoload: `night: float`, signal `changed(night)` |
| `godot/scripts/player.gd` | `look(rel)`, walk, run, crouch, torch, `target` (what is looked at) |
| `godot/scripts/dorm.gd` | Materials, lights, fan, sound for the room |
| `godot/scripts/main.gd` | Low-resolution view, captions, pause, keys |
| `godot/data/dorm_look.json` | Object to inspect: node, name and text in vi and en |
| `tests/dorm_test.gd` | Headless checks |

## Tasks
- [x] 1. Project, look shaders, Mood, player
- [x] 2. Textures
- [x] 3. Room model
- [x] 4. Room scene: light, sound, inspecting, captions in two languages
- [ ] 5. Checks and pictures: every item below passes, then Albert decides

## Checks
Count of objects and inspectable things; texture sizes; both languages filled; the player walks the aisle, cannot leave the room
or pass through beds; every inspectable thing can be reached by the look ray; Mood changes light, fog and sound;
bare wall under 1 m (from pictures); frames per second.

## Easy to get wrong
Alt-tab frees the mouse; a window that is not 4:3 gets black bars, not a stretched picture; the language can change while a
caption is up; standing up under a bunk; pressing E on nothing.
