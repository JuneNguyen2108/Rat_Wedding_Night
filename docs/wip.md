> **History.** Written on 2026-12-30; everything in it is committed since. What is open today: `docs/LESSONS.md`, part 4.

# Third round, 2026-12-30 (June's play-through). Not committed
| Asked | Built | Where |
|---|---|---|
| Hands only twice, blink after the illusion, then run home | yes | `story.gd` `_too_many`, `_snap`, `_sober`, `_two_again` |
| Mum turns her head, he gasps, blinks, she is gone; he looks round, sees hair, face | yes | `story.gd` `_dream` 7-8, `_gasping`, `_hair` |
| No projector: board headings and a textbook to turn | yes | `classroom.gd` `heading`, `turn_page`, `chart`; `art/textures_places.py lesson` |
| Hạnh turns, blushes, teases | yes | `story.gd` `_shy`, `psx.gdshader` `blush` |
| Lag, flicker near walls | measured and fixed | `player.gd` `neck`, `screen.gdshader`, `body.gdshaderinc`, `tools/smooth.sh` |

`tools/smooth.sh` before and after: turning uneven 0.29 to 0.04, mouse delay 1-3 frames to 0 (at 165 fps), pixels flickering while he stands still 1.5-5.1 % to 0-0.1 %.

# Work in progress, 2026-12-30: second round on the prologue
Nothing is committed (branch `game-reboot`). `tools/check.sh`: 24 results, no FAIL, last line ALL GREEN.

## Asked for, and built
1. Menu: 10 changing backgrounds, footer "© Muck Studio - 2027": `menu.gd`
2. Nightmare: 5 greeters, nods, hands twice, new scare, cut to waking: `story.gd`, `lane.gd`, `hands.gd`, `shaders/hands.gdshader`
3. Dorm: Vinawind fan with cage (Albert's photo), Rạng Đông flask, posters of 2006: `art/room204.py`, `art/textures.py`
4. Fewer notes, E only within 1.15 m: `godot/data/*_look.json`, `NEAR` in `player.gd`
5. School: door ajar, entrance hall, no voids; free start in class: `art/school.py`, `art/classroom.py`, `school.gd`, `classroom.gd`
6. Stairs with Shift: 3.2 m/s at most, was 8.0: `player.gd`
7. New footsteps and scare sounds: `tools/build_sound.py`, `snd.gd`
8. Funny lines and easter eggs, vi and en: `docs/prologue_script.csv`
9. Arrow keys turn the view (Settings): `main.gd` `_arrows`, `player.gd` `stick`
10. Hand work instead of "hold E", judged blackboard: `handwork.gd`, `stroke_pad.gd`, `story.gd`

Tests: new `move_test`, `arrow_test`, `pad_test`; changed `play_test`, `menu_test`, `walkthrough`; `check.sh` runs in parts side by side.

## Unfinished
- No edit is half done. Not tried by a person: sounds by ear, feel of the mouse work, look speed of the arrow keys.
- Not looked at in a picture: the menu subtitle after its font change; the stair hall view `sh2`.

## Known faults and doubts
- Loudness (aim -22 to -25 LUFS): nightmare about -18, night about -16 (both were so before), class about -25.
- A walkthrough recording showed 11 flashes a second in the dorm (309-324 s). The part seen was the bot turning fast past the window bars; 322-324 s was not looked at. The nightmare and waking measured 1.0.
- Calling `main.play()` for several scenes in one run gave many "Nonexistent function 'far'" errors. Seen only in a throwaway test script; not examined.
- Some tree leaves show bright green streaks from the side.
- Real brand names and logos need permission before the game is sold.
- `.claude/agents/` and the "Sub agents" part of `CLAUDE.md` were not written by this session.
