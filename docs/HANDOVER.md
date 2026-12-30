# Handover (2026-12-30): start here on a new computer

**The game:** Vietnamese retro horror, first person, Godot 4.7.2 + Blender 5.2. Dũng, a Hanoi student in September 2006, gets a letter from home and goes back to a village that has emptied. The prologue is finished and playable. Chapter 1 is designed on paper only.

## Read in this order
| | File | What it is |
|---|---|---|
| 1 | `README.md` | Install and play |
| 2 | `CLAUDE.md` | Rules, commands, how the code fits together, faults to avoid |
| 3 | `.claude/skills/viet-retro-horror-style/SKILL.md` | The look: day, night, colours, triangles, textures |
| 4 | `docs/plot/plot_draft.md` | The whole story, 6 chapters (original: `plot_draft.docx`) |
| 5 | `docs/2026-12-29-prologue-design.md`, `docs/2026-12-30-nightmares-and-film-design.md` | What the prologue is and why |
| 6 | `docs/audit.md` | What was wrong, what was fixed, what was never checked |
| 7 | The Chapter 1 papers below | Only when Chapter 1 starts |

Where the finished prologue and the plot draft differ, the prologue wins (the hero is Dũng, not Lãm).

## Chapter 1: where it stopped
| Paper | State |
|---|---|
| `docs/2026-12-30-plot-check.md` | Done. Section 2 lists the story decisions only the author can make |
| `docs/2026-12-30-chapter1-design-draft.md` | A proposal, written before the two papers around it were finished. Not matched to them yet |
| `docs/2026-12-30-village-research.md` | Written, not reviewed. Its section 0 answers the draft's section 14 |
| `docs/reference/terrain/` | Drawings and the scripts that make them. The explaining document was never written |
| `docs/reference/village/` | 30 photographs to look at, with sources and licences. Not for use as textures |

**Next steps:** 1. fix the small leftovers. 2. Write the terrain document and review the village one. 3. Match the design draft to all of them. 4. Give the author one short list of decisions. 5. Brainstorm. Build nothing of Chapter 1 before the author has chosen.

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
| Videos | `video/`. The walkthrough is in five parts because GitHub refuses files over 100 MB |
| First drafts of the prologue | `docs/archive/early_prologue/`, history only |
| Test pictures (`shots/tmp`) | Not stored; the tools make them again |
| The older games | Branches `main` (web) and `godot-3d` (first Godot version). Reference only |
