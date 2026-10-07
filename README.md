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

## Status

| Done | Next |
|---|---|
| Chapter 2 house (shell, 3 doors with mouse gaps, pillars, roof frame, tiled roof) | Player controller (mouse scale), climbing, stamina, health |
| 25 props: altar + offerings, chairs, tea table, plank bed, wardrobe, sacks, broom, plank, portraits, plaque, couplets, tea set, lanterns | Cat and heron characters, AI |
| 60 collision bodies generated on import | Yard, drain and fence; Chapter 1 and 3 environments |
