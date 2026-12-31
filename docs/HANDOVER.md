# Handover (2026-12-31): start here on a new computer

**The game:** Vietnamese retro horror, first person, Godot 4.7.2 + Blender 5.2. Dũng, a Hanoi student in September 2006, gets a letter from home and goes back to a village that has emptied. The prologue and Chapter 1 ("Thư Về / The Letter Home") are built and playable from start to end. Chapter 2 is not started.

## Read in this order
| | File | What it is |
|---|---|---|
| 1 | `README.md` | Install and play |
| 2 | `CLAUDE.md` | Rules, commands, how the code fits together, faults to avoid |
| 3 | `.claude/skills/viet-retro-horror-style/SKILL.md` | The look: day, night, colours, triangles, textures |
| 4 | `docs/plot/plot_v2.md` | The whole story, 6 chapters, with the holes closed (94 changes, listed at its end). Made by `docs/plot/make_v2.py` from the untouched draft `plot_draft.md` / `.docx` |
| 5 | `docs/2026-12-29-prologue-design.md`, `docs/2026-12-30-nightmares-and-film-design.md` | What the prologue is and why |
| 6 | `docs/audit.md` | What was wrong, what was fixed, what was never checked |
| 7 | The Chapter 1 papers below | When something in Chapter 1 is changed |

Where the built game and the plot differ, the game wins (the hero is Dũng, not Lãm).

## Chapter 1: what is built
| Scene | Place | Main thing to do |
|---|---|---|
| `c1_junction` | `junction.gd`, `art/junction.py` | Take the bag, drink tea, one phone message, find the right road |
| `c1_road`, `c1_tree`, `c1_bridge` | `field.gd`, `art/field.py` | Landslide, rice, scarecrows that come nearer, birds, plank, kapok tree, smashed shrine, village gate |
| `c1_lane` | `village.gd`, `art/lane_v.py`, `art/village.py` | The wedding band behind him; looking back has a price; eyes behind a gate; the torch dies and the lane is blocked |
| `c1_home`, `c1_altar`, `c1_chores`, `c1_rounds`, `c1_voice` | `house.gd`, `art/ta_house.py` | Light, altar, noodles, locking up, the procession, the voice at the door |
| `c1_end` | `earth_page.gd` | The white field, card "Chương Hai" |

Story code: `journey.gd` (the way there), `chapter1.gd` (the house). Lines: `docs/chapter1_script.csv`; labels: `tools/ch1_ui.py`.
Answers kept for later chapters: `looked_back`, `chien`, `turned_back`.

The papers behind it:
| Paper | State |
|---|---|
| `docs/2026-12-30-chapter1-design-draft.md` | Second version, matched to the three papers below. Section 12: the 21 decisions, all final |
| `docs/2026-12-30-chapter1-method.md` | How the research was done, how Chapter 1 is built, prologue faults to avoid |
| `docs/2026-12-30-plot-check.md` | Done. Faults in the plot and how to repair them |
| `docs/2026-12-30-village-research.md` | Reviewed. Houses, objects, rituals, people, build list. Section 9: what is not proved |
| `docs/2026-12-30-terrain-research.md` | Land, distances, sun and moon, rice, plants, weather, how to build it |
| `docs/reference/terrain/` | Drawings to scale and the scripts that make them |
| `docs/reference/village/` | 30 photographs to look at, with sources and licences. Not for use as textures |

**Next steps:** 1. The author plays Chapter 1 and says what is wrong. 2. Record the voices of Chapter 1 (`docs/chapter1_script.csv`). 3. Chapter 2, from `plot_v2.md`.

## Small leftovers in the prologue
- Class: the character 婚 on the board is slightly cut at its right edge when seen from the seat.
- The sweet jars (tea stall) and the fuse box (dorm) are hard to aim at.
- Brand names and logos (Vinawind, Rạng Đông, Manchester United, World Cup, Chuyện của Pao, Bức Tường and others) are drawn as easter eggs: clear the rights before selling the game.
- Nightmare and night scene measure about -18 and -16 LUFS because of their scares; the day scenes are inside -22 to -25, class about -25.
- `tools/mix.sh film`: the new film's loudness was measured in the video files, not inside the game.

## What the author wants
- Short answers, small tables, one step at a time, a question before a big rebuild.
- Real recordings for sound effects. Synthesised ones were rejected as robotic. The music is our own (`tools/score.py`).
- Everything in Vietnamese and English. The author records the voices later (`voice/README.txt`).
- Dense, realistic, researched places, not empty rooms.
- The only name in the credits is Nguyen Ngoc Dung. "June" in the plot draft is the same person.
- Images and people are our own. Other games (Bloodwash, Pho Anh Hai) are inspiration for the mood only; copy nothing.

## Large and old files
| What | Where |
|---|---|
| Original recordings | `sound_src/` (needed only to change sounds; the finished ones are in `godot/audio`). The catalogue is packed in `tools/sound_catalogue.zip` |
| Videos | `video/`. The walkthrough is in five parts because GitHub refuses files over 100 MB. One small file per scene, for a telephone: `video/dien_thoai/` (`tools/walkthrough_phone.sh`) |
| First drafts of the prologue | `docs/archive/early_prologue/`, history only |
| Test pictures (`shots/tmp`) | Not stored; the tools make them again |
| The older games | Branches `main` (web) and `godot-3d` (first Godot version). Reference only |
