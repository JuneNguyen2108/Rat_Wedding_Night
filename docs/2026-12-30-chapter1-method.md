# Chapter 1: how it is built (method)

Status, 2026-12-30: research and design finished, all 21 decisions final (section 12 of the design draft). **No Chapter 1 code or art exists yet.**
Papers: `2026-12-30-chapter1-design-draft.md` (flow, lines, places), `-plot-check.md` (faults and repairs), `-village-research.md` (objects, customs), `-terrain-research.md` (land, light, distances). General rules: `../CLAUDE.md`.

## How the research was done
1. The plot was checked for holes against itself, the calendar of 2006 and the finished prologue. Every fault has its smallest repair.
2. Village and customs: written sources and photographs. What could not be proved is listed as such (village paper, section 9; terrain paper, section 12).
3. The land was drawn to scale by a script (`reference/terrain/terrain_plan.py`), so distances, sight lines, sun and moon are calculated, not guessed.
4. Photographs are for looking only, never textures.
5. The papers were then matched to each other. If two disagree, the design draft wins.

## How it is built
| | |
|---|---|
| Order | Fear first in one grey night room, then the Tạ house, then outwards: lane, bridge and field, junction (draft, section 10) |
| Code | The common story tools move to a base; prologue and Chapter 1 are separate files. The save file knows the chapter |
| Places | One scene per place. `Mood.night` (0 to 1) changes light, fog, screen and sound; no night copies |
| Art | Blender scripts in `art/`, one per place, reusing `kit.py`, `parts.py`, `kitchen.py`, `people.py` |
| Text | Vietnamese and English together, captions only until the voices are recorded |
| Sound | Real CC0 recordings through `tools/build_sound.py`, nothing synthesised |

After each big step: `tools/check.sh` must say ALL GREEN, `qa-tester` plays it, `art-director` looks at the pictures, and the faults are fixed before the next step.

## Prologue faults that must not come back
| Fault | Rule for Chapter 1 |
|---|---|
| Player stuck at a step (breathing) | A hint after 18 s, forced waiting 15 s at most, a test with a player who does nothing |
| The bot passes, a person cannot | Also test with real walking, aiming and clicking; check height and side of every trigger |
| Things hard to aim at | Large target boxes; nothing important smaller than a hand |
| Sounds like a robot, or too loud | Real recordings; each scene at -22 to -25 LUFS |
| Flicker by day, bare or open walls | No grain by day, no bare wall wider than 1 m, `tests/fall_test.gd` |
| Leftovers from the scene before | Every scene starts with `clean()` |
| Captions covered or cut | Look at every line in both languages |
| Works only with a mouse | `tests/arrow_test.gd` for every new hand movement |
