# Handover (2027-01-02): start here on a new computer

**The game:** Vietnamese retro horror, first person, Godot 4.7.2 + Blender 5.2. Dũng, a Hanoi student in September 2006, gets a letter from home and goes back to a village that has emptied. The prologue, Chapter 1 ("Thư Về / The Letter Home"), Chapter 2 ("Rạp Cưới Không Người / The Wedding Tent With No One In It"), Chapter 3 ("Con Chuột Đuôi Cụt / The Rat With Half a Tail") and Chapter 4 ("Đứa Thứ Một Trăm / The Hundredth") are built and playable from start to end. Chapter 5 is not designed yet: one day in which Cộc and Dũng take the six gifts back.

## Read in this order
| | File | What it is |
|---|---|---|
| 1 | `README.md` | Install and play |
| 2 | `CLAUDE.md` | Rules, commands, how the code fits together, faults to avoid |
| 2b | `docs/LESSONS.md` | **June's feedback on every chapter, a check list, what was used already, faults that cost time.** Before any new or changed scene |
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
| `c1_lane` | `village.gd`, `art/lane_v.py`, `art/village.py` | The wedding band behind him; who looks back stands at the village gate again and the houses have changed sides; seven lures; the torch dies and the lane is blocked |
| `c1_home`, `c1_altar`, `c1_chores`, `c1_rounds`, `c1_voice` | `house.gd`, `village.gd`, `hunt.gd`, `beast.gd` | The rats' wedding, one night: a guest at the tray; Mum's note and the key; under the bed while they count bowls; in the row itself, under a red cloth; the cat takes its gifts |
| `c1_end` | `field.gd`, `omen.gd` | Led along the field at night under the cloth; the wind lifts it, they walk over his head; goes straight on into Chapter 2 |

## Scenes 16 to 27: shut eyes
Q (telephone: the eye button) shuts his eyes: the world turns red and shapes are seen that open eyes cannot see (`lids.gd`). Each scene uses it for another purpose: table and reasons in `docs/2027-01-02-eyes-design.md` (it replaces `hunt-design`, `chapter1-night-design` and `chapter2-design`, kept as history).
The lane and the maze: `docs/2027-01-01-loop-maze-design.md`.
| Scene | Place | Main thing to do |
|---|---|---|
| `c2_field` | `field.gd`, `omen.gd` | The clue is carved on a banyan tree and stands nowhere else: count the people between the posts with shut eyes, forward, back, forward, until the gate is there |
| `c2_tent` | `tent.gd`, `art/tent.py` | An empty tent; with shut eyes every stool is taken, and they look round. Find the table with his name, then the altar |
| `c2_eyes` | tent | He turns round: hundreds of cats |
| `c2_maze` | `maze.gd`, `art/maze_plan.py` | The maze whose right way writes 迎婚; lit curtains are open, white boards shut |
| `c2_held` | `house.gd` | It scratches at one place: hear or see where, bar it |
| `c2_letters`, `c2_marks` | house | Three letters, the claw marks; films 2 to 5 |
| `c2_names` | altar | Four lamps with four shadows, each cat asks for its name; the right name keeps its lamp burning. The fifth, one-eyed, asks who stands up for it; he is dragged out; the film goes into the eye of Cộc |

## Chapter 3: seven nights as a rat
Design: `docs/2027-01-02-chapter3-design.md`. Story code: `chapter3.gd`. Lines: `docs/chapter3_script.csv`.
| Scene | Place | Main thing to do |
|---|---|---|
| `c3_bowl` | hollow, house | Smell three memories, climb to the empty bowl |
| `c3_village` | `burrow.gd`, `art/burrow.py` | The village under the floor of the đình, reached by bent tunnels; the chief, old Mót behind the coin door, Lụa |
| `c3_paw` | house, hollow | Take the incense; the paw of the cat through three holes |
| `c3_letter` | `drain.gd`, `art/drain.py` | The letter through 17 bent drains (blind ones, loops, a chain up a shaft) before the water, up to the yellow box |
| `c3_roof` | roof of the đình | Listen to two cats that count, run |
| `c3_moon` | the lane | The cat drags Dũng away; bite through the cloth |

## Chapter 4: the one-eyed cat tells

Made again the same evening so that it is played and not watched (38 % to about 75 % of the time in the player's hands): section 2b of `docs/2027-01-02-chapter4-design.md` goes before the older table.
Design: `docs/2027-01-02-chapter4-design.md`. Story code: `chapter4.gd`. Lines: `docs/chapter4_script.csv`. People's talk reaches a cat only as dots; 2 + 3 beats is "Tuyết ơi. Ăn cơm không?".
| Scene | Place | Main thing to do |
|---|---|---|
| `c4_ask` | `cave.gd`, `art/cave.py`; Cộc | Forty pairs of eyes (`stares.gd`): find the one that stays single from every side |
| `c4_field` | field; Hắc Tuyền | Turn to the rustle and jump; with shut eyes sounds draw rings (`rings.gd`). The cobra takes his right eye |
| `c4_roof` | `forge.gd`, `art/forge.py` | He wants to jump; every press is one line of the oath |
| `c4_warm` | kitchen; the white cat | Shut the eyes slowly and Tí comes nearer |
| `c4_gates` | lane | Find the four men by their sounds and sit down before their gates |
| `c4_throat` | cave without light | Tap; go where three taps answer, never four |
| `c4_count` | lane | Ninety-nine lamps go out, looked at or not; the seventy-fourth is Tí |
| `c4_name` | cave; Cộc | Give the beat back, then find the words that fit it |

Players who rush, never shut their eyes or are slow: `tests/hunt_test.gd`. Who takes every wrong way: `tests/wrong_test.gd`.

Story code of Chapter 1: `journey.gd` (the way there), `chapter1.gd` (the house). Lines: `docs/chapter1_script.csv`; labels: `tools/ch1_ui.py`.
Answers kept for later chapters: `looked_back`, `chien`, `turned_back`, `called_dad`, `turned` (times he looked behind him in the yard), `opened_door`.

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

**Menu:** `menu.gd`, prints `art/menu_prints.py`, the name of the game `art/menu_title.py`; fonts Protest Revolution and Charm; the names of the acts are a rhyme. **Music:** `tools/score2.py`, `Snd.SCORE`.

**Next steps:** 1. June plays scenes 16 to 41 and says what is wrong. 2. Ask June whether Chapter 3 (and `c2_letters`, `c2_marks`, `c2_names`) should be made more playable like Chapter 4: the player holds only 21 to 64 % of Chapter 3 (`docs/LESSONS.md`, part 4). 3. Design Chapter 5 and show it to June before building. 4. Voices of Chapters 1 to 4 (`docs/chapter<n>_script.csv`).

## Chapter 5: what the game has already promised
Card at the end of Chapter 4: "Chương Năm: Sáu Món Lễ / The Six Gifts". The plot (`plot_v2.md`, from "Chương 5") tells it as six nights; **that no longer fits**. What the player has heard (scene 41, lines M8_19 to M8_24; scene 33, R6_20):
| Fixed | Where |
|---|---|
| One day only: from the morning after the fourteenth night to the cockcrow of the next night | R6_20, M8_24 |
| The six gifts go **back** to those they were taken from; without them the gate takes nothing | M8_21 |
| The gifts: pair of carp, rooster, red parasol, horns and drums, two sticks of incense, bride and groom | `plot_v2.md` "Sáu món lễ", R2_08 |
| The two sticks were taken by Cộc himself, from the altar of the Tạ house | scene 30 |
| Dũng lies in his own house, held by four strips of paper. The black cat cannot touch them; Cộc has teeth | M8_22, M8_23 |
| The name "Tuyết" must be called by a human hand, or the gate does not hear it. So Dũng must be freed, and he calls **one** name; the four cats of scene 27 are free already | M8_22, design of Chapter 4, section 6 |
| The black cat lies across the mouth of the deep cave and holds the three-legged one until then | M8_24 |
| Ninety-nine people died although the hundredth had a name all along: the question Chapter 6 must answer | scene 41 |

Not decided: whose eyes (Cộc, Dũng or both), who gets each gift back, what the one rule of each scene is. Answers of the player that may come back: below.

## Git, and the demo page
Commit and push only when June says so. Then to both branches:
```bash
git add -A && git commit            # on game-reboot, after ALL GREEN and a look for private data
git push origin game-reboot         # the workflow "Web demo to GitHub Pages" builds the page (some minutes)
git fetch origin; H=$(git rev-parse HEAD); G=$(git rev-parse origin/GPT-Reboot)
T=$(git merge-tree --write-tree $G $H)   # stops with a list if there is a conflict: then merge by hand
C=$(git commit-tree $T -p $G -p $H -m "Merge game-reboot: ..."); git push origin $C:refs/heads/GPT-Reboot
tools/live.sh                       # when the page is built: does it open?
```
Never push to `main` or `godot-3d`. `gh` is not signed in; the state of the workflow can be read at `https://api.github.com/repos/JuneNguyen2108/Rat_Wedding_Night/actions/runs?per_page=2`. Page: https://junenguyen2108.github.io/Rat_Wedding_Night/

## Small leftovers in the prologue
- Class: the character 婚 on the board is slightly cut at its right edge when seen from the seat.
- The sweet jars (tea stall) and the fuse box (dorm) are hard to aim at.
- Brand names and logos (Vinawind, Rạng Đông, Manchester United, World Cup, Chuyện của Pao, Bức Tường and others) are drawn as easter eggs: clear the rights before selling the game.
- Nightmare and night scene measure about -18 and -16 LUFS because of their scares; the day scenes are inside -22 to -25, class about -25.
- `tools/mix.sh film`: the new film's loudness was measured in the video files, not inside the game.

## What the author wants
- Short answers, small tables, one step at a time, a question before a big rebuild.
- Real recordings for sound effects. Synthesised ones were rejected as robotic. The music is our own (`tools/score.py`, `score2.py`). No scene, challenge or film without music, ambience and effects.
- Everything in Vietnamese and English. The author records the voices later (`voice/README.txt`).
- Dense, realistic, researched places, not empty rooms.
- The only name in the credits is Nguyen Ngoc Dung. "June" in the plot draft is the same person.
- Images and people are our own. Other games (Bloodwash, Pho Anh Hai) are inspiration for the mood only; copy nothing.

## Large and old files
| What | Where |
|---|---|
| Original recordings | `sound_src/` (needed only to change sounds; the finished ones are in `godot/audio`). The catalogue is packed in `tools/sound_catalogue.zip` |
| Videos | `video/`. The walkthrough is one small file per scene: `video/dien_thoai/` (`tools/walkthrough_phone.sh`). The long films were deleted on 2027-01-02 at June's wish; `tools/walkthrough_video.sh` can make them again, but GitHub refuses files over 100 MB |
| First drafts of the prologue | `docs/archive/early_prologue/`, history only |
| Test pictures (`shots/tmp`) | Not stored; the tools make them again |
| The older games | Branches `main` (web) and `godot-3d` (first Godot version). Reference only |
