---
name: "godot-retro-horror"
description: "PS1-style retro horror or retro FPS in Godot: low-res shaders and Quake-style level building. Use for retro or horror looks."
---

# Godot retro horror

Checked December 2026.

## Tools

- https://github.com/MenacingMecha/godot-psx-style-demo (MIT): PS1 shaders for Godot 4. Last updated 2023, so test on the current version.
- https://github.com/func-godot/func_godot_plugin (MIT): turns Quake `.map` files into Godot scenes.
- https://github.com/TrenchBroom/TrenchBroom (GPL): the level editor.

## Shader setup

Copy `shaders/` into the project, add the `precision_multiplier` float shader global (above 0, at most 1), and set up the dither viewport shader as in the demo.

## Design

- Low-poly models, small textures, nearest filtering.
- Build fear with darkness, sound and pacing before adding monsters.
- Make one short scary room first and test it on someone.