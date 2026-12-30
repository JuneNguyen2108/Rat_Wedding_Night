---
name: "blender-game-tools"
description: "Prepare models for games in Blender: retopology, UVs and textures, animation retargeting, export to Godot."
---

# Blender game tools

Checked December 2026.

## Add-ons

- https://github.com/ksami/QRemeshify (GPLv3, Blender 4.2+): remeshes messy models, such as AI output, into quads. Last updated 2024. Install the release zip from disk. Decimate dense meshes first.
- https://github.com/franMarz/TexTools-Blender (Blender 3.2+): UV and texture tools, in the UV editor.
- https://github.com/Rokoko/rokoko-studio-live-blender (LGPL): retargets animations between skeletons. Needs internet during installation.

## Model to game

1. Keep a copy of the original.
2. Fix topology, then UVs, then textures.
3. Set scale and origin, apply transforms.
4. Rig and retarget if it moves.
5. Export glTF (`.glb`) and check it in Godot.