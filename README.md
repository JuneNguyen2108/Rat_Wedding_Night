# Đám cưới Làng Chuột — 3D version (Godot 4 + Blender)

Branch `godot-3d`. This is the **from-scratch 3D rebuild** of the game in Godot 4.7 with models made in Blender.
The playable web version lives on the `main` branch (folder `Rat_Wedding_Night`) and is **not touched** by anything here.

## Layout

| Path | What |
|---|---|
| `godot/` | The Godot project. Open this folder in Godot (Project Manager → Import → `godot/project.godot`) |
| `godot/assets/models/*.glb` | Exported models (house, furniture, offerings), real size in metres. Collision shapes are baked in as `…-colonly` nodes |
| `godot/assets/textures/*.png` | Generated textures (floor tile, plaster, wood, roof tile, brick, straw mat, portraits) |
| `godot/scenes/chapter2_house.tscn` | The assembled Chapter 2 house: shell, doors, altar and offerings, wall decor, furniture, lanterns, lights |
| `godot/scenes/preview/*.tscn` | Camera + night lighting wrappers used to inspect the house (not game content) |
| `blender/scripts/` | Python scripts that build every model (run in Blender through the Blender MCP) |
| `blender/blend/` | Saved `.blend` files |
| `tools/` | `make_scenes.py` (writes the `.tscn` files from a placement table), `shot.sh` (render a scene to PNG), `check_scene.gd` |
| `docs/previews/` | Rendered screenshots from Godot |

## Conventions

| Topic | Rule |
|---|---|
| Units | Metres. The player mouse is ~6 cm tall, eye height 7 cm; furniture is real size |
| Axes | Blender (x, y, z) → Godot (x, z, −y). A model's front faces −Y in Blender = +Z in Godot |
| Origin | Centre of the base (the hanging lantern's origin is its hanging point) |
| Collision | Any node named `*-colonly` becomes a static physics body. Dynamic props (cups, plate, chicken, oranges) get rigid bodies later |
| Houses | `house_ch2` origin = centre of the front edge of the raised floor; floor top at z = 0.25 |

## How to rebuild

1. Blender open with the **MCP for Blender** add-on connected.
2. Run in Blender (via the MCP): `textures.make_all()` (textures), `props.build_and_export()` (all furniture and props), `house.build_and_export()` (house shell).
3. `python tools/make_scenes.py` rewrites the scenes. Then `godot --headless --path godot --import`.
4. `tools/shot.sh scenes/preview/int_altar.tscn docs/previews/int_altar.png` to look at it.

## Play the Windows build

`tools/build_windows.sh` -> `build/RatWeddingNight.zip` (about 260 MB). Unzip, double-click `DamCuoiLangChuot.exe`.
Controls and credits are in the `README.txt` / `CREDITS.md` next to it.

## Run it in Godot

1. Godot 4.7: Project Manager -> Import -> `godot/project.godot`.
2. **F5** starts the game (`scenes/main.tscn`): language, graphics check, menu, new game. Chapters 1 and 2 are the new village
   (chapter 2 = the Lý compound west of the well square). WASD move · Shift sprint · C crouch · Space jump (hold against wood/brick = climb) ·
   E pick up / read (hold = drag) · F lantern · Esc pause · M map · J notes.
3. `scenes/lab/look_test.tscn` (F6): weather and quality test (1-4, W, B, L, C keys). `scenes/lab/test_course.tscn` (F6): every move.
4. Old prototype: `scenes/chapter2_play.tscn` (first Chapter 2 house).

## Status

Plan: `docs/GAME_REQUIREMENTS.md` (milestones M1–M6).

| Done | |
|---|---|
| M1: CC0 assets (Poly Haven), Terrain3D / LimboAI / ProtonScatter, Low–Ultra presets, rain / storm / fog / Blood Moon | |
| M2: full mouse controls (climb, swim, stamina, health, carry, drag, hide, lantern, noise), HUD, menus, settings, saves, difficulty, Vietnamese + English | |
| M3: animated cats with real AI (patrol, hear, see, chase, swipe, search), village ghosts, ma trơi, mousetraps, cage traps, fire ants, falling objects, Blood Moon gaze. Try `scenes/lab/test_yard.tscn` (F6) | |
| M4: **Chapter 1 playable**: the connected village on real terrain (banyan hamlet, well square, bamboo lane, market, đình), rats to talk to, tutorial, notes, red threads, Đông Hồ cut-scenes | |
| M5: **Chapter 2 playable**: the Lý compound (alley, yard, house, kitchen, garden), the altar climb from real furniture, push the chicken off, storm, drag it out | |
| M6: CC0 / public-domain sounds and music, Low preset lighter, Windows build | Next: Chapters 3–6 (not started) |
| Prototype Chapter 2 house and yard (kept as reference) | |

See `docs/CHAPTER2_LEVEL.md` for the full inventory.
