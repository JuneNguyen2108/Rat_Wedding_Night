# Rebuild design: Chapters 1–2 (Godot 4) — DRAFT for Albert's approval

Decisions (2026-10-07): full rebuild of Ch1 + Ch2 in Godot · **CC0 assets only** · must run on **low/medium laptops** (quality presets) ·
**both levels redesigned** (this document). The story beats stay as before (Ch1 betrothal + tribute task, Ch2 steal the boiled chicken).

## 1. Look and tech

| Topic | Choice | Why |
|---|---|---|
| Renderer | Forward+ with presets Low / Medium / High / Ultra, auto-picked on first boot from a 5 s benchmark | One build for every PC |
| Lighting | **Baked LightmapGI** for the static world (realistic bounce light, almost free at runtime) + few real-time lights (candles, lantern, moon) | Best realism per cost on laptops |
| Night mood | Moonlight + blue fog, warm candle pools, glowing lantern, fireflies, dust motes, drifting incense smoke | Horror = darkness + small warm lights |
| Effects by preset | Low: no SSAO, shadows only from the moon, FSR 1 upscaling 67 %, no volumetric fog (height fog instead). Medium: SSAO, 2 shadowed lights, FSR 77 %. High: volumetric fog, SSR on wet ground, more grass. Ultra: SDFGI instead of lightmaps for dynamic light, full res | Same game, scaled effects |
| Colour | ACES tonemap + custom colour grade (cold blue shadows, red/gold accents of Tết), film grain, vignette (as in the trailer) | Ties to the trailer |
| Assets | Poly Haven + ambientCG (PBR textures, HDRI, scanned rocks/plants/wood), Kenney + Quaternius (simple props, animated animals as base). Vietnamese pieces (altar, đình roof, couplets, jars) modelled in Blender with those textures | CC0, sellable, no credits needed |
| Godot add-ons (MIT) | **Terrain3D** (sculpted terrain, ground texture painting), **ProtonScatter** (grass, rice straw, leaves, pebbles), **LimboAI** (cat behaviour trees + state machines) | Pro tools, free |
| Characters | Mouse arms/paws seen in first person; rats (NPC) and cats rigged in Blender with animations (idle, walk, run, pounce, swipe, sleep, groom) | Real animation instead of static parts |
| Mouse scale | Unchanged: eye 7 cm, the world is real size — a cat is a giant, a jar is a tower | The core feel |

## 2. Shared gameplay (port everything from the web game, then improve)

| System | Rule |
|---|---|
| Move | Walk / sprint (stamina) / crouch / jump 12 cm / **climb** rough surfaces (wood, cloth, straw, brick) by holding Space; glazed jars, metal and plaster are too slippery |
| Stamina, health | As the web game: sprint 20/s, climb 15/s; health 100, cat swipe −34, falls over 0.5 m hurt; regen; rice crumbs +30 |
| Carry / drag | Small items in the mouth (E). Heavy items (the chicken) are **dragged**: slow, no climbing, loud scraping on tiles, quiet on mats/straw |
| Light | Lantern (F): you see, cats see you twice as far. Candle and lamp pools are "lit zones" |
| Hide | Crouch in grass/straw, under baskets/carts/beds, behind jars = hidden unless a cat is very close |
| Noise | Footsteps by surface (tile loud, mat quiet, water splashy), knocked props (real physics), dragging |
| Cats (LimboAI) | Patrol → Suspicious (stops, ears turn, sniffs) → Investigate (walks to the sound) → Chase → Search the area → back to patrol. Sleepers wake on loud noise. Cats can't fit through mouse gaps; they can jump onto furniture |
| Tutorial | Shown by doing, with small paper-note prompts — no text walls |
| Checkpoints / save | Autosave at checkpoints; Continue; chapter select |
| Notes | 3 lore pages per chapter (what happened to the human village) |
| Cut-scenes | Đông Hồ-style woodblock panels, voice slots for later |

## 3. Chapter 1 · Mùng 1 · Lời hứa hôn / The Betrothal (~20–25 min)

Setting: the rat hamlet lives inside the roots of the giant banyan at the edge of the dead human village. Tý must cross the village
to the communal house (**đình**), where the ritual-teller Thầy Cúng waits.

```
  [5 ĐÌNH courtyard] ← incense = safe
          ↑
  [4 MARKET ruins] — stalls, upturned baskets, cat scout #2 (optional route)
          ↑
  [3 BAMBOO LANE + ditch] — cat scout #1 patrols, grass + straw + cart to hide
          ↑ (gate gap: crouch)  ◆ checkpoint
  [2 VILLAGE WELL SQUARE] — open, moonlit, sprint across
          ↑ (root tunnel)
  [1 BANYAN ROOT HAMLET] — start, safe, tutorial
```

| # | Area | What happens | Teaches |
|---|---|---|---|
| Intro | Cut-scene, 5 panels | Dead village; rat hamlet under the banyan; Tý loves cô Út; the betrothal to cậu Cả; the elder gives the tribute task | |
| 1 | **Banyan root hamlet** — tiny rat houses of bark and paper, wedding lanterns being hung, rats at work (animated NPCs) | Meet cô Út briefly on a root bridge (story moment). Elder hands over the lantern. Climb roots to reach the tunnel | Move, look, jump, climb, lantern |
| 2 | **Village well square** — cracked flagstones, the well, an overturned ox cart, a broken house front | Cross the open square: sprint between cover. Crouch under a fallen door. Knock over a cup → see the noise ring | Sprint + stamina, crouch, noise |
| 3 | **Bamboo lane** — narrow lane between bamboo hedges, a ditch with water, straw piles, a cart | **Cat scout #1** walks the lane. Hide in grass/straw/under the cart, wait, move behind it. ◆ checkpoint at the gate | Hiding, cat states |
| 4 | **Market ruins** — empty stalls, scattered baskets, a fallen sign | Two routes: low (between baskets, cat scout #2 sleeping) or high (along stall roofs, climb). Rice crumbs. Note 2 | Route choice, sleepers, health |
| 5 | **Đình courtyard** — stone dragons, incense burner, the big tiled roof, moonlight | Safe zone (cats hate incense). Thầy Cúng → end cut-scene: the four tributes; "take the chicken from the Lý family altar" | |

## 4. Chapter 2 · Mùng 3 · Con gà trống / The Rooster (~25–30 min)

Setting: the Lý family compound — a bigger, richer place than before: main house (nhà trên), separate **kitchen house** (nhà ngang),
front yard with well and coop, back garden with banana trees and a fish pond. The altar still holds the Tết feast — and its candles
are **freshly lit**, though no human lives here (foreshadowing).

```
            BACK GARDEN (pond, banana, pig sty)  ← escape route option
                 |                 |
   [KITCHEN HOUSE]——back door——[MAIN HOUSE: bedroom | ALTAR HALL | storeroom]
     sleeping cat, stove          rafters above (high route)
                 |                 |
            FRONT YARD (well, coop, haystack, cart, 2 guard cats)
                       |
                 [DRAIN under the wall] ← start / exit
```

| # | Area | What happens | Teaches / tests |
|---|---|---|---|
| Intro | Cut-scene, 4 panels | The Lý house; the feast on the altar; someone lit the candles | |
| 1 | **Front yard** | Two guard cats on different patrols. Cover: haystack, cart, jars, coop, grass, straw. Two ways into the buildings | Ch1 skills under pressure |
| 2a | **Kitchen house** (route A) | Warm and lit by the stove; a cat **sleeps** by the fire. Sneak across on the quiet mats, climb the shelf, go through the back door gap. Rice crumbs. Note 1 | Light + sleeping cat |
| 2b | **Veranda** (route B) | Climb the tile ramp, crouch under the main door. Faster but the yard cats can see you on the steps | Risk vs speed |
| ◆ | Checkpoint inside the main house | | |
| 3 | **Main house** | Bedroom and storeroom on the sides (side routes, Note 2), altar hall in the middle. Reach the altar: **low route** (plank → tea table → broom → altar) or **high route** (climb the pillar → rafters → drop onto the altar cloth) | Climbing, route choice |
| 4 | **Altar** | The chicken is too heavy to carry: push it off the altar. **Physics puzzle**: drag the straw mat (or a cushion) under the altar first → quiet landing; onto bare tiles → loud thud, the house cat wakes and searches. ◆ checkpoint. Note 3 behind the portrait | Physics + noise |
| 5 | **Escape** | Drag the chicken (slow, no climbing). The main door is now too narrow with the chicken → go out through the kitchen or the storeroom drain to the back garden, round the pond, back to the yard drain while the cats search | Pressure, everything combined |
| End | Cut-scene | A red thread tied round the chicken's leg — "the first tribute" | |

## 5. Build order (each step = playable, committed, shown to Albert)

| Step | What | Shown as |
|---|---|---|
| 1 | Add-ons + asset pipeline + quality presets + **look test** (a corner of the yard at full quality) | Screenshots on Low and High → Albert approves the look |
| 2 | Player controller complete (climb, stamina, health, carry/drag, lantern, footsteps, HUD) + menus/saves | Test room |
| 3 | Cat model + animations + LimboAI behaviour | Test yard with one cat |
| 4 | Chapter 1 map, tutorial, scout cats, notes, cut-scenes | Playable Ch1 |
| 5 | Chapter 2 map (new compound), puzzles, escape, cut-scenes | Playable Ch2 |
| 6 | Sound, polish, performance pass on a low-end preset, Windows `.exe` export | Installable build |

The current Chapter 2 scene, models and tests stay in git history as reference; models that fit (altar, offerings, furniture) are
upgraded with the new textures instead of thrown away.

## 6. Open points for Albert

1. Approve this layout (or change areas/routes).
2. The chicken puzzle and drag mechanic (§4.4) — OK?
3. Names still placeholders: Tý, cô Út, cậu Cả, Thầy Cúng, ông Trưởng làng.
