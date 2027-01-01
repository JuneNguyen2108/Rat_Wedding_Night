# Prologue audit, 2026-12-30

## What was wrong, and what was done
| Found | Done |
|---|---|
| All 88 sounds were synthesised, so running, breathing and doors sounded robotic | Replaced with real CC0 recordings, several takes per step and door, room echo per place, distance |
| Nightmare 10 dB louder than the day scenes | Every scene measured and levelled (-22 to -25 LUFS), limiter on the end |
| Only a dorm: no story, people, menu or save | Nine scenes, 12 characters plus students and passengers, menu, settings, save per scene |
| Speaker's name floated far above the line; place names covered captions | One caption block with a dark strip; place names moved to the top |
| The bus mirror did not show the hidden passenger | Geometry corrected: a faceless guest in wedding clothes lifts their head |
| The teacher looked like a man; the phone was held by a yellow block | Ao dai and long hair; a proper hand |

## The prologue
| Scene | Main thing to do | What is wrong in it |
|---|---|---|
| 1 Nightmare | Run down a lane that repeats | Mother's voice, a wedding tent, eyes |
| 2 Dorm morning | Phone call, five tasks | "Tenth night"; a phone message Dung did not send |
| 3 School yard | Tea stall, two talks | A drum too far away |
| 4 Class | Write two characters in chalk | The cat in the print looks at him |
| 5 Letter | Read it, ask the guard, call home | No postman came; four scratches |
| 6 Packing | Fill the bag | Grandfather's brush |
| 7 Station | Sell the watch, buy the ticket | One passenger a week, nobody back |
| 8 Bus | Look in the mirror, read the newspaper | The guest; everybody stares |
| 9 Film | 120 s woodblock print, fourteen lines of lục bát, 100 villagers vanish until one is left, only one name in the credits, title, claws | |

## Changes of 2026-12-30, second round
| Wish | Done |
|---|---|
| Menu | 10 moving backgrounds, 12 s each; footer © Muck Studio - 2027 |
| Nightmare | five different greeters, nods, hands with hallucinations, new scare, match cut to waking |
| Dorm | Vinawind fan repaired by turning, Rạng Đông flask, posters of 2006, notes 75 to 47 |
| School | door ajar, entrance hall, closed yard, start of the class scene is free |
| Movement | stairs at most 3.2 m/s (was 8.0), quieter footsteps, arrow keys as a second stick |
| Blackboard | written by hand, bad writing is wiped and written again |

## Not checked
- Sound by ear. Only loudness, clipping and the frequency picture were measured.
- A weak laptop. All places run above 450 fps on this PC (RTX 3070).
- A person playing it for the first time. A bot played it, and a bot does not get lost or bored.

## Chapter 1, 2026-12-31: what the audits found, and what was done
| Found by | Fault | Done |
|---|---|---|
| Slow bot | Beside the plank he slid into the ditch and never got out | A lid nobody sees at bank height; he stops at the edge and is led on to the plank. `tools/ways.sh` tests it |
| Real keys test | The washing place in the ditch could not be reached | Edge made narrower |
| Menu test | 20 scenes did not fit on one page | Chapter One has its own page in the menu |
| June, playing | At the junction he was thrown through the bus and under the ground; the way was shut and nothing said why; the driver did not answer twice | He was moved per drawn frame (500 a second on the laptop, 60 in the tests). Invisible walls and spoken lines instead, a task "Lấy túi của mình", tests also at 500 |
| Tester | Dũng could leave the junction without his bag; two waits were longer than 15 s | He says "Quên túi rồi." and turns round; the bag can be taken at once; waits 12 s and 15 s. `tests/junction_test.gd` tests it, the wrong road and leaving without tea |
| Director | Black ruts, red squares on the slope, blue puddles, snow-white yard, brick-like asphalt, bare field before the gate | All changed |
| Director | The tea seller looked like a man in a helmet | Grey hair in a bun, no turban |
| Director, not changed | Rice patches with stair edges far away; the village behind the gate is small; writing on the flask is cut by its curve | Seen from far, or part of the style |

The prologue's open questions about the calendar and the twelve cats are answered in `docs/plot/plot_v2.md`.

## Chapter 1 rebuilt, 2026-12-31 (June: ugly land, needless chores, crude houses, no fear, breathing too loud)
| Complaint | Done |
|---|---|
| Land not Vietnamese, plants without reason | Small irregular plots at different stages, bunds, fenced gardens, pond, plants by kind of land (`art/field.py`) |
| Tiled yards, equal houses | Packed earth with broken brick; seven kinds of house, poor and better off (`art/viet.py`, `art/lane_v.py`, `art/ta_house.py`) |
| Too many small tasks | Gone: tea glass, dialling, digging, counting scarecrows, clearing the throat, straw, water, pot, oil and bars by hand. Washing the finger is optional |
| No fear | Eyes that shut when seen, a gate that slams, the blocked lane, something in the house before him, a face at the crack, a blow on the side door, the last look |
| Breathing too loud, no night | Breathing removed as a loop; crickets, frogs, wind, far dogs, owl, bamboo; they stop when something is near |
| Birds and animals | Egrets, drongos, one crow, dragonflies, frogs, bats; fewer towards the village, none in it |

## The night in the house rebuilt, 2027-01-01 (June: scenes 16 to 20 boring, no flow, always dragged back to bed, nothing frightens, the end makes no sense)
| Complaint | Done |
|---|---|
| Chores without a reason | All gone (noodles, bars, water, sweeping round). Every step answers a question he has just heard: who knocks, who eats, who comes in |
| Lying down again and again | He never sleeps. One evening, one hiding place, no jumps in time |
| No flow | One rule runs through all five scenes: five bowls, each scene one is empty; the fifth is his |
| Not frightening | One thing at a time: silence, then a sign, then proof. Five frights, each prepared by its scene; what the player does (calls, moves, turns round, opens) changes them |
| End without logic | The family sits with their backs to him, his bowl has upright chopsticks, his own photograph hangs in the third frame, three matches, the bridal cloth |
| Line lost by the generator | "Quên túi rồi." (CA_27) stood only in the made file; now in `tools/ch1_lines.py` |

`tests/night_test.gd` plays the other choices (turns round, is silent, moves under the bed, turns to the voice). Bots cannot judge fear: June plays and decides.

## The browser demo, 2026-12-31 (June: smooth, no faults, 30 pictures a second on strong and weak computers)
Chrome, 1280 x 960. All 20 scenes were played by the bot in the browser: Vietnamese and English, all three choices, and once without any graphics card. 80 runs, 0 failed at the end (`tools/web_test.sh`).

| Computer | Pictures a second |
|---|---|
| Built-in graphics (Intel UHD 770) | 65 to 268 |
| The same with a processor 6 times slower | 29 to 81, then the picture steps down by itself: 58 to 97 |
| No graphics card at all (Chrome draws with the processor) | 17 to 30 at the lowest step. Playable, not smooth; the page says how to turn hardware acceleration on |

| Fault | Done |
|---|---|
| Writing on the blackboard fell to 15 a second: every dot of chalk was a polygon of its own | Dots cut from one small picture (browser only): 70 and more |
| Every lamp with a shadow drew the room six times | Only the nearest lamp casts one |
| The picture stopped getting lighter at step 3 | 7 steps, quicker; a step that does not help is taken back; the next place starts better if there is room; the choice is remembered |
| The screen shader ran for every point of the window | Once for every point of the small picture |

Open: loading a big place stops the picture for 1 to 3 seconds. Once, with eight pages open and no graphics card, the lesson never answered again; 17 more runs did not repeat it, and the tool now reports such a hang by itself. Not tried: Firefox, Safari.

## The browser demo on a telephone, 2026-12-31
Stick on the left, swipe on the right, buttons for hand, crouch, torch, notes, phone, pause, next, nearer and farther. The page waits until the phone lies on its side and asks for the full screen.

| Check | Result |
|---|---|
| Every scene played with nothing but touches (`tools/touch.sh`, headless) | 0 failed |
| Phone, snake, pause, Continue, crouch by touch | passed |
| Pictures in Chrome as a telephone: 844 x 390, 568 x 320, tablet 1024 x 768; turned upright in play | right; upright pauses the game |
| The browser demo with keyboard and mouse, 20 scenes after the change | 0 failed |
| Found and mended | The put-away list of tasks stuck out beside the picture on wide screens (also in the exe) |

Open: only an imitated telephone was used, no real iPhone or Android. Safari on an iPhone does not let a page take the full screen: there "Add to Home Screen" is needed.

## Lag and crackling on a real telephone, 2026-12-31
June's strong telephone was far too slow and the sound crackled. The imitated telephone had not shown it: a PC takes 15,000 WebGL calls a picture without trouble, a telephone does not.

| WebGL calls for one picture | Before | After |
|---|---|---|
| Dormitory (wake) | 15,654 | 2,726 |
| Field road (c1_road) | 12,000 | 3,475 |
| Village lane (c1_lane) | 12,381 | 2,610 |
| Altar (c1_altar) | 9,629 | 1,702 |

| Fault | Done (browser only) |
|---|---|
| Every texture was a separate order | Models joined, textures in stacks (`tools/web_lean.gd`); a person is one piece, not eleven |
| The stick and buttons were drawn anew in every picture | One sheet of icons; redrawn only when something changes |
| The sun's shadow drew the place again | Off on telephones (level 3 is the best automatic level; Settings, Picture quality, Best brings it back) |
| Small things and doors far away were drawn | Left out when smaller than a few dots |
| Field: too many small beds of plants | Beds twice as wide |
| Crackling: 0.05 s of sound in store | 0.18 s on telephones |

Also new: a small push walks, a full push that is held runs; all icons redrawn; arrows beside every setting (exe, browser, telephone); frame rate display in Settings.
Open: again no real telephone here. The icons of the men, hand and torch follow Google's Material Icons (Apache License 2.0).

## Chapter 2 and the night of Chapter 1, 2027-01-01
Built: scenes 16 to 20 anew (one night, "Five bowls"), scenes 21 to 27 (Chapter 2). Reasons: the two design papers of 2027-01-01.
| Found and mended while testing | |
|---|---|
| Telephone: a tap while looking about opened his eyes, the row of scarecrows threw him back again and again | Only the eye button does it there; after two failures they stay shut until he is through |
| A wrong name could be chosen again without end | It is taken from the list |
| Danger of shut eyes was carried from one place to the next | It falls all the time |
| The maze could hardly be seen; bare cloth | A light goes with him; poles, lanterns, chairs, pennants |
| Hole in the shutter, cat's shadow, family table: shown beside the picture | Light and view set anew |
| Loudness of three scenes -15 to -18 LUFS | -21 to -23; scares about 8 dB over the scene |

Open: bots and pictures cannot tell whether it is frightening. Nobody but June can.

## Scenes 16 to 27 made again, 2027-01-01
June: boring, no challenge, hard to use, cheap and repeated scares, rats and cat not frightening. Plan and reasons: `docs/2027-01-01-hunt-design.md`.
| Found and mended while testing | |
|---|---|
| The cat was a thin toy dog, the rats dolls | Near black, heavy shoulders, short whiskers; long yellow teeth, torn ears, dark patchy fur |
| Under the bed only fur was seen | The snout is lifted: mouth and two teeth |
| Films drawn as a print were speckled, figures were lost in the walls | The small dots are left out, bare paper stands behind the figures |
| The red cloth covered a third of the picture, the umbrella the bride | Cloth in the top quarter; umbrella held upright |
| Two written pages were cut off at the edge, one letter was hidden by a curtain | Letters fit the page; pages hang right before the eye |
| Telephone: black sides, small letters | The picture fills the screen; letters a quarter larger, pages nearer |
| Two scenes could not be finished with touches | The lamp button stays while somebody speaks |
| 134 lines nobody says any more stood in the recording sheets | Removed |

Open: bots and pictures cannot tell whether it is frightening. Nobody but June can.

## The loop, the field and the maze, 2027-01-01
Plan: `docs/2027-01-01-loop-maze-design.md`.
| Found and mended while testing | |
|---|---|
| Who was caught once in the maze could never finish it | The scene listens to the same list again |
| After the houses changed sides, torch and moon no longer lit the walls | Shader turns the surface round when a model is mirrored, in both renderers |
| The film from above showed a broken word | The chalk is lifted over the walls for the film |
| Each of 260 shadows searched the whole trail, 1.4 ms a picture | Once for all: 0.3 ms |
| The film before the field broke, its red print look stayed on | A function of the village was put back |
| New lines had numbers that were taken, wrong subtitles came | Free numbers |
| In the dark of the tent eyes opened only behind him | Some open on the wall before him |
