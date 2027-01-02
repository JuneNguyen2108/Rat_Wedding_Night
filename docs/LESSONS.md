# Lessons: what June said, what went wrong, and what must not happen again

**Read this before you make a new chapter or change an old one.** Part 1 is the short form, part 2 the check list, part 3 to 7 are for looking things up. Add a line whenever June criticises something or a fault costs you more than a few minutes.
Code rules with their reasons stand in `CLAUDE.md` ("Rules learned from faults") and are not repeated here. June's words are shortened and translated.

## 1. The twelve things June has had to say more than once
| | Rule | How often |
|---|---|---|
| 1 | **It is played, not watched.** At least 65 % of a scene in the player's hands. Tell while they walk. Measure: `tools/share.sh <scene>` | Chapter 4 "just a cut scene"; Chapter 3 has the same fault today (part 4) |
| 2 | **Never the same challenge twice.** "Noise: walk, silence: stand" was used in scene after scene and became boring. Look at part 5 first | Chapters 1 and 2 |
| 3 | **No scene, challenge or film without music, ambience and effects.** "Only footsteps", "like a silent play" | 4 reviews in a row |
| 4 | **A scare must be earned and be its own.** Cheap, repeated, the same sound again: worse than none. First silence, then a sign, then proof, then the thing | Chapters 1 and 2, three times |
| 5 | **Everything has a consequence.** Walking about in front of a rat and nothing happens is "unbearably illogical" | Scene 17, 27 |
| 6 | **The player understands the rule and the reason.** Why am I here, what do I do, what went wrong, where does it lead? "I played it several times and still do not get it" | Scenes 20, 24, 27, mechanics of Chapter 2 |
| 7 | **One line of cause and effect through all scenes.** No jumps, no "dragged back to bed again", no ending that has nothing to do with what came before | Scenes 16 to 20, 27 |
| 8 | **No small chores.** A task is there because of the story, not to fill time | Chapter 1, twice |
| 9 | **A chase must feel like one:** drums, breath of the pursuer, picture, pressure. Otherwise "it is the same as walking" | Scenes 20, 23 |
| 10 | **The place is real, and things stand where they have a reason.** Vietnamese, researched, poor and rich mixed; plants only where they grow | Chapter 1 |
| 11 | **Nothing is straight, tiny or the same everywhere.** Tunnels bend, mazes are wide and long enough to react in, houses differ | Maze, drains |
| 12 | **Creatures are seen well or not at all.** No head through the bed frame, no toy cat, no doll rat, no model that has nothing to do with the scene | Scenes 18, 20, 23 |

## 2. Check list
**Before building (on paper, one table per scene):**
- [ ] What does the player want here, what do they do with their hands, what goes wrong, what changes afterwards?
- [ ] One rule per scene, and it is not in part 5. The eye button means something new here
- [ ] The scare: which one, prepared by what, with which new sound (`s_*`)? At most one big one
- [ ] What has the player **really seen** so far? Compare with the scenes in the game, not with the plot paper
- [ ] Which real Vietnamese thing is it built on, and is it right for September 2006?
- [ ] At least 65 % in the player's hands; what is told is told while they move

**While building:**
- [ ] A row in `Snd.SCORE` and `LEVEL`; every shot of `cut()` has its `"hear"`
- [ ] Every text in Vietnamese and English, `_k` for arrow keys, `_t` for telephones; the number of a new line is free
- [ ] Hints short (long ones cover the task paper); the first use of a button is said in words
- [ ] Who fails starts close by, understands why, and can get through at the next try

**Before June sees it:**
- [ ] `tools/check.sh` ALL GREEN, and the new scenes stand in its lists (`human_`, `wrong_`, three runs of the bot)
- [ ] `tools/share.sh`: 65 % or more
- [ ] `tools/mix.sh` -22 to -25 LUFS **and** `tools/quiet.py` under 12 %
- [ ] Pictures of every moment that matters, from the player's eyes: is the creature seen, lit, the right way up? Also as a telephone: `tools/phone_pics.sh`
- [ ] `tests/wrong_test.gd`: every wrong way; `tools/chaos.sh`: random presses; `tools/walkbots.sh`: slow and curious
- [ ] `tools/web.sh`, `tools/web_test.sh play`, `cost` under 3500 calls; after the push `tools/live.sh`
- [ ] Say honestly what no person has tried. Bots cannot tell whether it is frightening or boring

## 3. June's feedback, place by place
### Everywhere
| June said | Rule now |
|---|---|
| E shows up from far away, too many notes | Within 1.15 m only; fewer notes |
| Footsteps and the hero's breath are loud and ugly; they drown the game | Soft steps; never his breathing as a loop |
| Synthesised sounds are robotic | Real CC0 recordings only; the music is our own |
| Q and E got mixed up | Q only for the eyes, E only for using things |
| It is laggy, points flicker near walls | `tools/smooth.sh`; no grain and no trembling corners by day |
| Shift on the stairs: "like The Flash" | Stairs at most 3.2 m/s |
| Stuck after E at the class door; a void behind the walls | Start points clear of every box; nobody may see behind the scenery |
| Look after the small details, check it yourself before showing it | Part 2 |
| The plot paper is only inspiration, more chapters are allowed | The game itself must be logical |

### Prologue
| June said | Rule now |
|---|---|
| Everybody in the village says the same line | Each greeter has an own one |
| He looks at his hands all the time | Exactly twice |
| Mother and creature in one scare make no sense | One fright at a time: she is gone, the player looks round, sees the hair, looks up |
| From the scare to waking up is a jerk | Cuts between scenes need something in common (match cut) |
| A projector in a class of 2006 | Check every object against the year and the place |
| Wants easter eggs of 2006 and some humour | Posters, brands, jokes early on. The fan is the Vinawind with a cage, from June's photo |

### Chapter 1
| June said | Rule now |
|---|---|
| Land, hills, roads and fields ugly, not real, they do not fit together | Research first, then build; plots, bunds, gardens with a reason |
| Plants sprayed everywhere; tiled yards; all houses equal | See `CLAUDE.md`, "Plants and houses" |
| No sound of a Vietnamese village at night | `Snd.air`: frogs, crickets, far dogs; they stop when something is near |
| Birds and nature yes, but few, and right for season and story | `wildlife.gd` |
| 16 to 20: boring, no flow, lying down again and again | One night, one line of events |
| 16: shut eyes show who eats; he follows when you look away | Built (`stalker.gd`) |
| 17: I can walk in front of the rats | Seen from the front is caught |
| 18: see nothing, only steps and prints; shut eyes show the legs | Built (`steps.gd`). The line "he smells of Hanoi" was laughed at: read every line aloud, would a person say it? |
| 18: the head comes through the bed | Look at every creature from the player's eyes |
| 19: villagers of all sizes at the houses | Built |
| 20: no music while being chased; the end has no logic | `flight_music`; the end grows out of the scene |
| Lane: make it harder, a time loop that tempts you to look back | Built. June's own idea, and the turning point: **a rule of the story became the game** |

### Chapter 2
| June said | Rule now |
|---|---|
| Less fun than the prologue, no challenge, mechanics hard to grasp | One clear rule per scene |
| 21: make it a riddle of counting, with the eyes; the clue on a big tree, not on a pole or in the corner of the screen | Built. Who forgets it walks back |
| 22: empty tables, shut eyes show the guests | Built |
| 23: hundreds of cat shadows instead of one demon cat | Built; "much better now" came after this and the loop |
| Maze: a map of its own, its way writes the two characters; then: too small, cannot react, curtains all alike | Wide ways, open curtains lit, shut ones boarded |
| 24: scratching comes from everywhere | A sound that is a clue comes from one place, and nothing covers it |
| 26: film without sound and feeling | Films have music and effects |
| 27: "one of the worst": cat walks round, stand still again, no reason, no link to Chapter 3 | Made again twice. The last scene of a chapter must say what happened and why the next begins |

### Chapter 3
| June said | Rule now |
|---|---|
| Playing the rat is good | Keep: another body, another way to see |
| Tunnels and pipes are straight lines | Bent, with branches and blind ends (`art/tubes.py`) |
| Needs the music of the place **and** of the game | Two layers: ambience and score |
| Is he already fetching the wedding gifts, or is that Chapter 4? | If June has to ask, the game did not say it. Say the goal of a chapter in its first minute |

### Chapter 4
| June said | Rule now |
|---|---|
| The whole chapter is cut scenes | Made again: 38 % to about 75 % |

### Menu, settings, telephone
| June said | Rule now |
|---|---|
| Fonts too basic; must look like art and fit the game | Brush and pen on giấy điệp paper (`CLAUDE.md`) |
| A bar **and** a number | Number only |
| The window shrank when an arrow was pressed | Only the setting itself touches the window |
| Scenes 1, 2, 3, 4 in the menu; the names of the acts do not belong together | "Hồi", named as one rhyme per chapter |
| Telephone: lag, crackling, ugly icons, black sides, walking and running clumsy | `audit.md`, `CLAUDE.md` "Telephones". An imitated telephone on a PC did not show any of this |
| Arrows at every setting | Everywhere |

### What June liked (do more of it)
The time loop in the lane, the surreal field, the maze that writes the characters, cat shadows, shut eyes with a red world, being the rat. Common to all: **the player finds out a strange rule by themselves, and it belongs to the story.**

## 4. Open today (2027-01-02)
**Share of control, measured with `tools/share.sh`** (the bot's figures; a stretch in which the player is held but still acts counts as not free):
| Under 65 % | Fine |
|---|---|
| Ch. 1: `c1_home` 33, `c1_tree` 47, `c1_voice` 49 | `c1_junction` 90, `c1_road` 85, `c1_bridge` 100, `c1_lane` 99, `c1_altar` 68, `c1_chores` 99, `c1_rounds` 87 |
| Ch. 2: `c2_marks` 23, `c2_names` 26, `c2_letters` 27, `c2_tent` 49 | `c2_field` 69, `c2_held` 76, `c2_maze` 78 |
| **Ch. 3: `c3_moon` 21, `c3_bowl` 32, `c3_roof` 32, `c3_village` 39, `c3_letter` 55, `c3_paw` 64** | none |
| none | Ch. 4: 65 to 84 |

`c1_end` (16 s) and `c2_eyes` (18 s) are short passages and do not count. Chapter 3 is the one most likely to be called "a string of cut scenes" next. Remedy: as in `docs/2027-01-02-chapter4-design.md`, section 2b. Ask June before rebuilding it.

**Scare sounds used more than once**, against our own rule (search `"s_` in `godot/scripts/chapter*.gd`; made by `tools/sound_hunt.py`). Not judged yet; the same event seen again (`s_gates` in 20 and 33) may be right:
| Sound | Scenes |
|---|---|
| `s_near` | 16, 17, 19, 21, 25 |
| `s_eyes_open` | 19, 23, 34 |
| `s_gates` | 20, 27, 33 |
| `s_drag` | 23b, 27, 39 |
| `s_pounce` | the chase, 23b |
| `s_chairs` | 18, 22 |
| `s_last` | 20, 27 |
| `s_under` | 18, 39 |
| `s_paw` | 24, 41 |

**Never tried:** the new Chapter 4 by a person; anything of Chapters 2 to 4 on a real telephone; Firefox, Safari; a weak laptop; the sounds by ear.
**Small:** `c1_rounds` 3731 WebGL calls (limit 3500); the browser stops 2 to 5 s at the very end of `c4_ask` and `c4_throat` while the next place loads; `c4_throat` -21.7 LUFS; `c2_names` and `c2_marks` were made quieter and not measured again; `lane_test` at 500 fps fails two lines because the test counts frames.

## 5. Used already: do not use again
| Scene | What the player does | The fright |
|---|---|---|
| Prologue | run down a repeating lane; mend the fan by turning; write with chalk; fill a bag; sell the watch; look in the mirror | hair from above, then the face; the guest in the mirror; the cat in the print looks |
| 11 to 14 | choose a road; plank over the ditch; walk past scarecrows | they stand nearer each time |
| 15 | do not look back: time loop, houses change sides | the band behind, gates |
| 16 | step in the noise, stand in the silence; keep the eye on it | it has left its place |
| 17 | pass behind backs | eyes in the print |
| 18 | lie still, see only prints | the nose at the edge of the bed |
| 19 | keep step in the row, under the cloth | the eyes along the way open |
| 20 | answer, then flee | the cat's face |
| 21 | count people between posts, forward and back | they stand all round |
| 22 | do not move while the guests look; find his name | stools turn |
| 23, 23b | run from the swarm; maze with open and shut curtains | lights out, hundreds of eyes; fall and dragged off |
| 24 | hear where it scratches, bar it | the paw |
| 25, 26 | read and compare | film |
| 27 | four cats, four corners, give names | dragged out of the house |
| 28 | follow smells; climb | the empty bowl |
| 29 | answer with a tail that is too short | |
| 30 | look for the paw at three holes | it reaches in |
| 31 | find the open pipe by the wind, water behind | the flood |
| 32 | listen at gaps, run over the roof | the tile breaks |
| 33 | run after the cat, bite the cloth three times | the thread |
| 34 | tell one eye from two by stepping aside; sneak round a look that moves; hide in a crack | the eye right above him |
| 35 | turn to a sound and jump | the cobra |
| 36 | the button that does not do what you want | silence below |
| 37 | slow blink | the hand at the door |
| 38 | recognise voices at gates | cats on all walls in the lightning |
| 39 | tap to see, and lead the blind thing away with it | the answer from behind |
| 40 | a count that cannot be stopped; run to be too late | the bowl rolls out |
| 41 | tell true things from false by smell; beat a rhythm back | the paw comes down |

## 6. Technical faults that cost time
Not in `CLAUDE.md`, because they are about writing and testing, not about the game.
| Fault | So |
|---|---|
| **A script that does not compile makes tests hang, or even print "0 failed"** | After every change first `tools/lint.sh <script>`; look for `SCRIPT ERROR` in the log too |
| "Cannot infer type" | Write the type when the value comes from a dictionary or `min`/`max`: `var gap: float = ...` |
| A name already taken in the base class or in Godot (`front`, `big`, `_set`, `_wait`) | Search `place.gd`, `story.gd` and the chapter before naming |
| A label or line that exists already | Search all `ch*_ui.py`, `ch*_lines.py`, `lang.gd`. A missing `n_<thing>` also breaks the scene |
| Lines written into the made files (`lines.json`) | Lost at the next run. Write them in `tools/ch<n>_lines.py` |
| A new class, sound or texture is unknown | `"$GODOT" --headless --path godot --import` |
| Comparing two dictionaries with `==` gave an endless loop | `is_same(a, b)` |
| Something was freed while a loop or lambda still used it (`Snd.silence`, leaving a place) | `is_instance_valid()` after every `await` |
| A control of size 0, or positions that are NaN | Set anchors **with** offsets (`set_anchors_and_offsets_preset`) |
| A shader value does not tween | `tween_method` |
| A big replacement cut out five functions nobody missed at first | Compare the list of functions with `git show HEAD:<file>` afterwards |
| New textures in the middle of a generator changed nine others (random numbers) | Always add at the end |
| `place.gd` has Windows line ends, text replacement finds nothing | Work in Python or with Edit |
| A new mode of looking left a red sky behind | Test shutting **and** opening, in every place |
| Chapter 3 changed `flight_music` and silenced Chapter 2 | Chapters inherit from each other: run the older ones too |
| The bot got stuck where a person would not | Last point of a route lies **behind** the trigger; the route starts before the first wait |
| A game fault looked like a bot's fault (and the other way round) | Watch the trace once before mending either |
| Caught eight times in a row at the same place | Who is put back must not stand in the enemy's path |
| LUFS was fine, yet long stretches were mute | `tools/quiet.py`, and the 7 s rule in `play_test.gd` |
| `check.sh` deletes `shots/tmp/check_*.txt` | Write own logs somewhere else |
| Picture tests with wrong names hang for 90 s | Names of views: `tools/shots.sh`, head of the file |
| Twelve games drawing at once restarted the graphics driver | Few windows at a time; nothing else while videos are recorded |
| Vietnamese in Python output breaks | `python -X utf8` |
| The path of this folder has a space | Quote everything; in Git Bash `cygpath -m` for Godot and Python |
| A web picture of the page showed only the loading bar | `tools/live.sh` waits for it |

## 7. Mistakes in the way of working
| What happened | So |
|---|---|
| Scenes were shown because all tests were green, and June found them boring | Green means "it works", never "it is good". Say so |
| The same complaint (sound) came back four times, because only the named scene was mended | When June names one fault, look for it in **all** scenes, older ones too |
| June's words were read too literally or not asked about ("Markdown" was the sign ©) | Ask in one line when a word can mean two things |
| Something was called a cause before it was measured | Measure first, then explain |
| Two sessions changed the same folder | `git status` first; undo only your own files, by name |
| A stranger's e-mail stood in the sound credits before a push | Look through the changes for private data before every commit |
| Long waits without a word | Say in one line what is running; run slow things side by side |
| Useful scripts lay only in a temporary folder | What is used twice goes into `tools/` |
| Commit and push | Only when June says so; then to both branches (`docs/HANDOVER.md`) |

**How June likes it:** simple words, short, small tables, in the language June writes in (mostly Vietnamese). "Pick the best" means: take the recommended choice and go on. A new chapter or a big rebuild is asked about first, with a recommendation. Few tokens: work with local scripts and one joined picture, no needless agents.
