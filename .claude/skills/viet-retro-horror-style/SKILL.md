---
name: "viet-retro-horror-style"
description: "Art direction for a first-person Vietnamese retro horror game: warm comedic PS1 days, VHS horror nights. Use for its characters, scenes, shaders or concept art."
---

# Viet retro horror style

A mix the user chose from two concept images: everyday life by day, VHS horror by night. Same places and same people in both; the change is what frightens. Keep all characters and places original (the mood was inspired by Pho Anh Hai and Bloodwash, the content must not copy them).

Use with `godot-retro-horror` for the PSX shaders and level tools, and `blender-game-tools` for modelling.

## Shared look (day and night)

| Part | Target |
|---|---|
| View | First person, 4:3 |
| Characters | About 500-1,500 triangles, flat shading, visible facets, blocky hands |
| Faces | One painted or photo-based texture on a simple head |
| Textures | 128-256 px, nearest filtering, no normal maps |
| Render | Low resolution (start at 480x360), upscaled with nearest filtering, light dither |
| Setting | Ordinary Vietnamese places: pho shop, village lane, home |
| Props | Steel counter, broth pot, plastic stools, metal tables, wall fan, chili jar, square wall tiles |

## Day and night

| Part | Day (warm, a bit funny) | Night (wrong, quiet) |
|---|---|---|
| Light | Low golden sun from windows, soft bounce | One sickly green fluorescent tube, deep shadows |
| Palette | `#23160F` `#523A27` `#755A40` `#8C7254` `#BD9D71` | `#0D0C0B` `#1C1D17` `#3F3B29` `#575843` `#93987A` |
| Accents | Blue and teal stools, green shirt, red chili | Only the tube, the steam and one red item |
| Air | Warm steam | Cold steam, fog in the doorway |
| Screen | Dither only | Scanlines, tape noise, slight color bleed, vertex and texture wobble |
| Faces | Relaxed, awkward smile | Blank fixed stare, head a little puffy, eyes on the player |
| Sound | Street, bowls, chatter | Fan, boiling pot, long silences |

## Build it in Godot

- One scene per place. Do not duplicate it for night.
- Drive the change with one value from 0 (day) to 1 (night): light color and energy, fog density, post-process strength, face texture, audio mix.
- Let night creep in: change one small thing first (a stool moved, a stare), then the light, then the screen effects.
- Keep text and the interface readable when the screen effects are on.

## Concept art prompts

Base, for both:

> In-game screenshot of an original first-person indie 3D game, retro low-poly PlayStation 1 style, [PLACE] in a northern Vietnamese village, [CHARACTER]. Very low polygon models with flat facets, small pixelated textures, nearest-neighbor filtering, face painted flat on the texture, low render resolution. No text, logos or interface.

Add for day:

> Early evening, golden window light, warm steam, everyday comedic mood, mild awkward smile.

Add for night:

> Late night, one sickly green fluorescent tube, deep shadows, fog at the doorway, worn VHS tape, strong scanlines and tape noise, blank unsettling stare, not smiling, no gore.

## First references

Higgsfield jobs (seedream_5_5): day `bdf93032-9623-4238-9c4e-1dd7e8cb315a`, night `2729dc76-d96e-409b-a658-1d7f785cddce`. Use them for mood, color and layout, not detail level: both are smoother and richer than a real PS1-style build. The night image is also too friendly and has little VHS wear, so push those two points.