# Đám cưới Làng Chuột / Rat Village Wedding — Game Requirements (Godot rebuild)

Version 1.0 · 2026-10-07 · branch `godot-3d` · **the single source of truth** for the rebuild (replaces `DESIGN_CH1_CH2.md`).
Requirement IDs (e.g. `MOV-3`) are used in commits and tests. Status of each milestone is tracked in §14.

---

## 1. Vision

| Item | Requirement |
|---|---|
| Pitch | First-person stealth horror. You are a 6 cm servant mouse in a dead Vietnamese village during Tết, gathering tributes for the cats so the rat wedding can happen — and slowly discovering the wedding is a sacrifice |
| Pillars | **Tiny in a giant world** (real-scale houses, a cat is a monster) · **Hide, don't fight** (until the finale) · **Everything is physical** (push, knock, drag, noise) · **Vietnamese folk horror** (Đông Hồ print, Tết, taboos, ma trơi) |
| Inspiration | Đông Hồ print "Đám cưới chuột"; Slender / Amnesia / Little Nightmares / Grounded for scale |
| Platform | Windows PC (keyboard + mouse; gamepad later). Linux/macOS later |
| Engine | Godot 4.7, Jolt physics, GDScript. Models from Blender scripts (`blender/scripts/`) |
| Languages | Vietnamese and English (text, subtitles, menus); voice slots for later |
| Length | 6 chapters × 20–35 min. This rebuild delivers **Chapters 1 and 2 fully**, Ch3–6 later |
| Web version | Stays on `main` (Rat_Wedding_Night). **Never touched** from this branch |

## 2. Story (unchanged; names are placeholders)

| Element | Requirement |
|---|---|
| Player | **Tý**, a servant mouse. Loves **cô Út**, the bride rat |
| Conflict | Her father **ông Trưởng làng** gives her to **cậu Cả nhà Thử** (the groom) |
| Tradition | Each year the rats give tributes to the cats so the cats leave the wedding alone. Tý must collect them |
| Villain | **Ông Mèo**, the cat demon. Humans killed his daughter; he slaughtered the human village (why it is empty) |
| Twist | Ritual-teller **Thầy Cúng** told him a sacrifice of a virgin rat couple revives the dead. The wedding is the trap; the tributes are the ritual ingredients |
| Goal | Uncover the scheme, save cô Út, defeat Ông Mèo |
| Chapters | Ch1 Mùng 1 betrothal · Ch2 Mùng 3 rooster (boiled chicken) · Ch3 Mùng 5 fish · Ch4 Mùng 7 betel + wine, overhear the ritual · Ch5 Mùng 9 betrayal, rescue · Ch6 Mùng 10 wedding procession, boss |
| Still open | Ending type (one tragic vs several), which twists are canon, ghost humans canon (see `ENM-4`), final names, studio name, final title |

## 3. World — one connected village

| ID | Requirement |
|---|---|
| WLD-1 | The whole game is **one village made of areas joined by paths**. Every new area starts or ends at a join with an area the player already knows. No dead ends |
| WLD-2 | The player can **walk back to any unlocked area at any time** (missed notes, crumbs, red threads) |
| WLD-3 | Each join is a squeeze point (tunnel, gate gap, drain, fence hole, ditch) so the next area **streams in** while the player crawls through. Only the current area + its neighbours are in memory |
| WLD-4 | A chapter **unlocks** its new area; until then the join is blocked by something believable (wired gate, water, rubble) |
| WLD-5 | Every night starts at home (banyan hamlet). Old areas keep that night's weather, moon and patrols |
| WLD-6 | Area state is saved: moved props, opened doors, collected items |
| WLD-7 | Paper map (M) fills in as areas are discovered; shows the current objective area, not the exact path |

```
                                     (Ch3) FLOODED RICE FIELD ─ (Ch4) RIVER BANK / CAT TEMPLE ...
                                                |  ditch
  BANYAN ROOT HAMLET ── root tunnel ── WELL SQUARE ── bamboo lane ── MARKET RUINS ── ĐÌNH COURTYARD
   (home, Ch1 start)                       |                              |
                                       Lý alley (gate gap)          back alley (fence hole)
                                           |                              |
                                  LÝ FRONT YARD ── kitchen / main house ── LÝ BACK GARDEN (pond)
                                                 (Ch2)
```

## 4. Player (the mouse)

| ID | Requirement | Value |
|---|---|---|
| MOV-1 | Real scale, first person | Eye 7 cm, body capsule r 1.6 cm × 6 cm, mass 30 g |
| MOV-2 | Walk / sprint / crouch / crawl | 0.55 / 1.4 / 0.25 m/s; crouch height 3.4 cm (fits under 4.5 cm gaps) |
| MOV-3 | Jump (Space) | ~12 cm hop |
| MOV-4 | **Climb**: hold Space facing a rough surface (wood, cloth, straw, brick, bark, rope) = climb straight up, pull over the top | 0.25 m/s; glazed jars, metal, plaster, glass = slippery (can't) |
| MOV-5 | Swim (Ch3+) | Slow, stamina drain, 0 stamina = drowning damage |
| MOV-6 | Head bob, paw view model, footstep sounds by surface | tile / wood / mat / dirt / grass / water |
| STA-1 | **Stamina** 100: sprint −20/s, climb −15/s, jump −12, swim −8/s; regen +18/s after 1 s rest | Empty → exhausted (no sprint/climb) until 30 |
| HP-1 | **Health** 100: cat swipe −34 (by difficulty), fall > 0.5 m hurts (scales with height), drowning | Regen after 7 s out of danger (by difficulty); rice crumbs +30 |
| HP-2 | Death → retry from the last checkpoint (or rules of the difficulty) | |
| CAR-1 | Carry small items in the mouth (E): slower walk, no sprint | Items up to 50 g |
| CAR-2 | **Drag** heavy items (E hold): 0.15 m/s, no climb/jump, loud on hard floors, quiet on mats/straw | Ch2 chicken |
| LIT-1 | Lantern (F): lights 2 m around; cats see you ×2 farther; can be blown out by storm gusts | |
| HID-1 | Hidden = crouched inside grass/straw, under baskets/carts/beds, or in deep shade with the lantern off. Shown by a vignette + eye icon | Cats only notice a hidden mouse at < 0.5 m |
| NOI-1 | Every action makes noise (radius in metres): crouch 0.3 · walk 1 · sprint 3 · land from a fall 2–5 · drag on tiles 4 · knocked props by physics (mass × impact speed) | Shown as rings on Easy/Medium |
| INT-1 | Interact (E): read notes, pick up, open small latches, talk to NPC rats | |

## 5. Enemies, ghosts and obstacles

| ID | Type | Behaviour |
|---|---|---|
| ENM-1 | **Cat scout** (patrol) | Patrol path → Suspicious (stops, ears, sniff) → Investigate (walks to the noise) → Chase → Swipe → Search the area → back to patrol. Jumps onto furniture; cannot pass mouse gaps. Hearing + sight cone + line of sight (cover blocks it) |
| ENM-2 | **Guard cat** (sits) | Head sweeps; leaves its post only when it sees or hears something |
| ENM-3 | **Sleeping cat** | Breathes/purrs. Wakes on noise above a threshold, then searches |
| ENM-4 | **Hồn làng** (village ghosts) — canon (Albert, 2026-10-08) | Pale human shapes from the slaughtered village, walking their old routes. Harmless to touch, but passing through one chills you (stamina −40) and it **wails**, alerting cats nearby. They avoid incense |
| ENM-5 | **Ma trơi** (will-o'-wisps) | Drifting green lights; standing in their glow lights you up (cats see you from far) |
| ENM-6 | **Heron** (Ch3, water) | Sees only movement; freeze to be safe |
| ENM-7 | **Ông Mèo** (Ch6 boss; presence earlier) | Multi-phase boss; in Blood Moon nights his **gaze** marks you (see MOON-2) |
| OBS-1 | Spring mousetraps (bẫy) | Snap = damage + loud noise; visible bait. Can be triggered with a thrown pebble |
| OBS-2 | Bamboo cage traps | Close the exit; you must climb out the top (stamina) before a cat comes |
| OBS-3 | Fire-ant trails (kiến lửa) | Damage over time when crossed; go around or over |
| OBS-4 | Falling / rolling objects | Unstable stacks you can knock down (noise) or that fall on you (damage) |
| OBS-5 | Water (ditch, pond, puddles) | Swim (Ch3+) or go around; splashing is loud |
| OBS-6 | Light pools (candles, lamps, wisps, lightning) | You are visible from far in them |

## 6. Difficulty — Easy / Medium / Hard / Hell (new)

Chosen at New Game. Can be **lowered** any time; **raised** only at the start of a chapter. **Hell** unlocks after finishing any
chapter on Hard. Achievements/notes are the same on every level; Hell gives a special red-ink title.

| Setting | Easy | Medium | Hard | Hell |
|---|---|---|---|---|
| Cat speed | 80 % | 100 % | 115 % | 130 % |
| Cat sight distance / cone | 2.5 m / 30° | 3.5 m / 38° | 4.5 m / 45° | 6 m / 55° |
| Cat hearing (× noise radius) | 0.7 | 1.0 | 1.3 | 1.6 |
| Time before a cat reacts to seeing you | 1.5 s | 0.8 s | 0.4 s | instant |
| Search time after losing you | 6 s | 12 s | 20 s | 35 s, calls other cats |
| Extra cats per area | − (fewer) | 0 | +1 | +2 |
| Sleeping cats | sleep deeply | normal | light sleepers | none sleep |
| Cat swipe damage | 20 | 34 | 50 | 100 (one hit) |
| Health regen | after 4 s | after 7 s | after 12 s | none |
| Stamina drain | ×0.7 | ×1.0 | ×1.2 | ×1.4 |
| Ghosts (ENM-4) / wisps | few, slow | normal | more, faster | many; ghosts **follow** you briefly |
| Traps (OBS-1–3) | few, highlighted | normal | more, hidden bait | many, some moved each retry |
| Blood Moon nights | only when the story says so | story | story + random 25 % | **every night** |
| Blood Moon gaze interval | 150 s | 90 s | 70 s | 45 s |
| Checkpoints | all + autosave every area | all | fewer (one per area) | chapter start only |
| HUD help | noise rings, objective marker, cat alert arrows | noise rings, alert arrows | alert sound only | no HUD except health/stamina when changing |
| Rice crumbs | many | normal | few | none |

## 7. Weather and moon

| ID | Weather | Look | Gameplay |
|---|---|---|---|
| WEA-1 | Clear | Moon, blue fog, fireflies, dust | Normal |
| WEA-2 | Rain | Rain streaks, splashes, puddles, wet shiny ground, roof drips | Cats hear at ×0.5; cats shelter under eaves/roofs (dry places dangerous); climbing wet surfaces stamina ×1.5; puddles slow + splashy |
| WEA-3 | Storm | Heavy rain, wind, bamboo and lanterns sway, lightning, thunder | **Lightning**: 0.5 s full light — a cat facing you sees you at ×3 distance; a rumble warns 2 s before. **Thunder** masks all noise for ~3 s. Gusts push light props and can blow out the lantern |
| WEA-4 | Fog | Thick ground fog | Everyone sees half as far (you and cats); sounds carry the same |
| WEA-5 | Weather can change during a night (scripted per chapter) | | |
| MOON-1 | Normal moon | Blue-white | Normal |
| MOON-2 | **Blood Moon** (Trăng Máu) | Red moon, red fog, heartbeat, whispers | No cat sleeps; cats +20 % speed, +30 % sight. **Ông Mèo's gaze** every N s (by difficulty): moon pulses, screen reddens, growl warns 3 s; if you are in the open (not in shade/cover) you are **marked** and nearby cats come. No health regen; incense safe zones burn out faster; fake sounds. **Reward:** red-thread collectibles + Blood Moon-only notes |
| MOON-3 | Night schedule | Ch1 clear → drizzle · Ch2 rain → storm · Ch3 fog/drizzle · Ch4 storm + Blood Moon · Ch5 rain + Blood Moon · Ch6 storm + Blood Moon | Plus difficulty rules (§6) |
| MOON-4 | **Đêm Trăng Máu** replay | Any finished chapter can be replayed with Blood Moon + storm | |

## 8. Chapter 1 · Mùng 1 · Lời hứa hôn / The Betrothal (20–25 min)

Weather: clear → light drizzle at the đình. Moon: normal.

| # | Area | What happens | Teaches |
|---|---|---|---|
| Intro | Cut-scene, 5 panels | Dead village; the rat hamlet under the banyan; Tý loves cô Út; her betrothal to cậu Cả; the elder gives the tribute task | |
| 1 | **Banyan root hamlet** (safe) — rat houses of bark and paper, wedding lanterns going up, NPC rats working | Meet cô Út on a root bridge. Elder gives the lantern. Climb the roots to the tunnel | Move, look, jump, climb, lantern, talk |
| 2 | **Village well square** — cracked flagstones, well, overturned ox cart, broken house fronts | Cross the open square between cover; crouch under a fallen door; knock a cup → see the noise ring; first village ghost walks past (no cat) | Sprint + stamina, crouch, noise, ghosts |
| 3 | **Bamboo lane** — bamboo hedges, ditch, straw piles, a cart, 1 spring trap | **Cat scout #1** patrols. Hide, wait, sneak behind it. ◆ checkpoint at the gate | Hiding, cat states, traps |
| 4 | **Market ruins** — stalls, baskets, fallen sign, fire-ant trail | Low route (baskets, sleeping cat #2) or high route (stall roofs, climbing). Rice crumbs. Note 2 | Routes, sleepers, health |
| 5 | **Đình courtyard** (safe: incense) — stone dragons, incense burner, big tiled roof | Thầy Cúng → end cut-scene: the four tributes; "take the chicken from the Lý family altar" | |

Joins: hamlet ↔ well square (root tunnel) · well square ↔ bamboo lane · lane ↔ market · market ↔ đình · well square → Lý alley
(locked until Ch2) · market → back alley (locked until Ch2) · lane ditch → rice field (locked until Ch3). Notes: 3. Red threads: 3.

## 9. Chapter 2 · Mùng 3 · Con gà trống / The Rooster (25–30 min)

Weather: rain → **storm** once the chicken leaves the altar. Moon: normal. The altar candles are **freshly lit**, though no human
lives here (foreshadowing).

```
            BACK GARDEN (pond, banana, pig sty) ── fence hole → market back alley
                 |                 |
   [KITCHEN HOUSE]——back door——[MAIN HOUSE: bedroom | ALTAR HALL | storeroom]   (rafters above)
     sleeping cat, stove           |
                 |                 |
            FRONT YARD (well, coop, haystack, cart, 2 guard cats)
                       |
                 [DRAIN] ← Lý alley ← well square
```

| # | Area | What happens | Teaches / tests |
|---|---|---|---|
| Intro | Cut-scene, 4 panels | The Lý house, the Tết feast still on the altar, someone lit the candles | |
| 1 | **Front yard** | 2 guard cats + rain (they hide under the eaves). Cover: haystack, cart, jars, coop, grass, straw, baskets. Two ways in | Ch1 skills under pressure |
| 2a | **Kitchen house** | Warm stove light; a cat sleeps by the fire. Quiet mats, climb the shelf, back-door gap. Crumbs. Note 1 | Light + sleeper |
| 2b | **Veranda** | Tile ramp, crouch under the main door. Faster but visible to the yard cats | Risk vs speed |
| ◆ | Checkpoint in the main house | | |
| 3 | **Main house** | Bedroom + storeroom side routes (Note 2, traps), altar hall in the middle. The altar and its cabinet are **lacquered (sơn mài): too slippery to climb**, so the mouse has to find a way up using what a real family keeps in the altar room at Tết (see §9.1) | Climbing, routes |
| 4 | **Altar** | The chicken is too heavy to carry: push it off. Drag the straw mat under first → quiet; bare tiles → loud thud wakes the house cat — or wait for a **thunder clap**. ◆ checkpoint. Note 3 behind the portrait | Physics + noise + weather |
| 5 | **Escape** (storm) | Drag the chicken (slow, no climbing). The main door gap is too narrow with it → out through the kitchen or the storeroom drain to the back garden. Lightning can expose you; thunder covers dragging. Home via the yard drain or the garden fence hole | Everything combined |
| End | Cut-scene | A red thread tied round the chicken's leg — "the first tribute" | |

### 9.1 Reaching the altar (redesigned 2026-10-08, Albert: "jump from lower objects to higher ones, nothing placed just for the mouse")

Rules used: the mouse hops **12 cm** up, climbs only **rough** surfaces (raw wood, cloth, sacking, straw, rope), and lacquered
or glazed things are too slippery. Every step is an object that belongs in a Vietnamese altar room during Tết.

| Route | Steps (height of each top) | Why it is believable | Difficulty |
|---|---|---|---|
| **A · The Tết table (main)** | Floor → **rice sack** leaning on the sập (climb sacking, 0.50 m) → **sập gụ** platform (hop, 0.52 m) → **folded blankets and pillows** on the sập (climb cloth, 0.72 m) → hop across a 10 cm gap onto the **tủ chè** cabinet top (0.80 m; its top is raw wood, its sides lacquered) → **stack of bánh chưng** tied with bamboo string on the cabinet (climb the string, 1.05 m) → hop onto the **altar top** (1.10 m) | The sập, tủ chè and bánh chưng stack are standard Tết furniture and offerings in front of / beside the altar | Medium: 6 steps, one gap jump |
| **B · The altar cloth (short cut)** | Floor → a **fallen incense box** (8 cm) → hop up to the **hem of the embroidered altar cloth (y môn)** hanging 18 cm above the floor → climb the cloth (1.10 m) | The cloth hangs from the altar top; you only notice the hem is reachable if you look | Quick but the climb is long: needs full stamina; in the candle light |
| **C · The roof beam (hard)** | Climb the **raw wooden house pillar** next to the altar (2.6 m) → walk the **cross beam** → slide down the **cord of the hanging lantern** over the altar → drop 25 cm onto the altar | Pillars, beams and lanterns are part of every old house | Hard: most stamina, a cat below can see you on the beam |
| Coming down with the chicken | The chicken is too heavy to carry: **push it off** the altar. First drag the straw mat (or a sập cushion) underneath for a quiet landing, or wait for a thunder clap. The mouse goes down route A or B backwards | | |

The old prototype's plank and broom ramps are removed in the rebuilt Chapter 2 (M5). Exits for the dragged chicken: the storeroom drain (0.32 x 0.24 m) to the back garden, then a broken slat in the garden fence (0.34 m) into the market.

## 10. Menus, save, settings

| ID | Requirement |
|---|---|
| UI-1 | First boot: language picker (Tiếng Việt / English), then a 5 s benchmark that picks the quality preset |
| UI-2 | Main menu over a live 3D scene of the hamlet: Continue · New Game (difficulty) · Chapters · Settings · Credits · Quit ("Hẹn gặp lại" card, then exit) |
| UI-3 | Pause (Esc): Resume · Map · Notes · Settings · Restart from checkpoint · Main menu |
| UI-4 | HUD: minimal; health + stamina appear only when they change; hidden/visible eye; objective line; per difficulty (§6) |
| UI-5 | Notes journal, map (WLD-7), collectibles count |
| SAV-1 | Autosave at checkpoints and area joins; one slot per difficulty + Continue; chapter select for finished chapters |
| SET-1 | Graphics: preset, resolution, scale + FSR, brightness, FOV, motion blur, film grain, shadow/fog/grass quality, V-sync, frame cap |
| SET-2 | Controls: sensitivity, invert Y, rebind every key, toggle/hold crouch |
| SET-3 | Audio: master, music, effects, ambience, voice; subtitles on/off, size |
| SET-4 | Accessibility: reduce flashes (lightning), colour-blind safe alert colours, camera shake off, Blood Moon red tint strength |

## 11. Look, audio, art

| ID | Requirement |
|---|---|
| ART-1 | Realistic PBR at real scale, night horror. Cold blue moonlight, warm candle/lantern pools, red/gold Tết accents, film grain + vignette as in the trailer |
| ART-2 | Vietnamese specifics modelled in Blender: tiled roofs, đình, altar, couplets, Tết offerings, jars, bamboo, banyan, Đông Hồ-style details |
| ART-3 | Characters rigged and animated in Blender: mouse paws (first person), NPC rats in wedding clothes, cats (idle, walk, run, pounce, swipe, sleep, groom, sniff), ghosts (walk, wail) |
| ART-4 | Cut-scenes: Đông Hồ woodblock-style panels (paper texture, ink, flat colours), click to advance, Esc to skip |
| AUD-1 | Ambience per area and weather (rain on tiles vs leaves, thunder, wind in bamboo, crickets, geckos) |
| AUD-2 | Cats: purr, meow, hiss, growl; ghosts: wail, whisper; Blood Moon heartbeat; chase music; distant wedding kèn tune |
| AUD-3 | 3D positional audio; occlusion (muffled through walls) on Medium+ |
| AUD-4 | All sounds CC0 (or recorded/generated); credits file kept anyway |

## 12. Technical

| ID | Requirement |
|---|---|
| TEC-1 | **Runs on low/medium laptops.** Targets: Low = 30 fps at 1280×720 (FSR) on Intel Iris Xe / UHD 620, 8 GB RAM. Medium = 60 fps 1080p on GTX 1650. High/Ultra for stronger GPUs |
| TEC-2 | Forward+ renderer; **baked LightmapGI** for static lighting; real-time lights limited (moon + ≤ 4 shadowed on Medium) |
| TEC-3 | Presets: Low (no SSAO/volumetric fog, height fog, moon shadows only, FSR 67 %, sparse grass) · Medium (SSAO, FSR 77 %) · High (volumetric fog, SSR on wet ground, dense grass) · Ultra (SDFGI, full res) |
| TEC-4 | Area streaming (WLD-3), LODs on big models, occlusion culling, texture size per preset (1K/2K) |
| TEC-5 | Physics: Jolt, cm-scale settings (slop 1 mm, 120 ticks/s), PropBody for loose items, sleeping bodies |
| TEC-6 | Add-ons (MIT): **Terrain3D** (terrain + texture painting), **ProtonScatter** (grass, straw, leaves, pebbles), **LimboAI** (behaviour trees + state machines for cats/ghosts) |
| TEC-7 | Assets **CC0 only**: Poly Haven, ambientCG, Kenney, Quaternius. Each source logged in `docs/ASSETS.md` |
| TEC-8 | Automated headless tests (`tools/check.sh`) for physics, player moves, cat senses, difficulty values, saves; must stay green |
| TEC-9 | Export: Windows `.exe` + `.pck`, under 2 GB; later Steam/itch.io |

## 13. Out of scope for this rebuild

Chapters 3–6 maps (only their joins are blocked in), the Ông Mèo boss fight, voice acting, gamepad, multiple endings (until Albert decides).

## 14. Milestones (each one playable, committed, shown to Albert before the next)

| M | Content | Done when |
|---|---|---|
| M1 ✅ | Add-ons, asset pipeline, presets, **look test**: one yard corner in clear / rain / storm / Blood Moon | Screenshots on Low and High approved by Albert; Low ≥ 30 fps on the benchmark |
| M2 ✅ | Player complete (MOV, STA, HP, CAR, LIT, HID, NOI, INT), HUD, menus, settings, saves, difficulty select | Test course: every move works; tests green |
| M3 ✅ | Cats + ghosts + wisps + traps with LimboAI, animations, difficulty table, weather/moon rules | Test yard: one cat per state, rain/storm/Blood Moon rules verified by tests |
| M4 ✅ | World streaming + joins + map; **Chapter 1** all areas, tutorial, notes, cut-scenes | Ch1 playable start to end on all 4 difficulties |
| M5 ✅ | **Chapter 2** compound (new), chicken puzzle, drag, storm escape, joins back to Ch1 | Ch2 playable start to end; can walk back to Ch1 areas |
| M6 ✅ | Sound pass, polish, performance on Low, Windows export | Installer/zip Albert can share |

## 15. Decisions needed from Albert (non-blocking for M1)

2. Character names (Tý, cô Út, cậu Cả, Thầy Cúng, ông Trưởng làng).
3. Ending type (one tragic / several).
4. Studio name and final title for the menu.
