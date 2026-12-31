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
