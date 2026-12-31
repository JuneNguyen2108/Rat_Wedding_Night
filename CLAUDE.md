# Đám cưới Làng Chuột: the rebuild (Godot 4.7.2 + Blender 5.2)
New here, or on a new computer: read `docs/HANDOVER.md` first. Style guide: `.claude/skills/viet-retro-horror-style/SKILL.md`. Whole plot: `docs/plot/plot_v2.md` (made by `make_v2.py`; the draft stays untouched).
Vietnamese retro horror, first person. Story and scenes: `docs/2026-12-29-prologue-design.md`; all lines: `docs/prologue_script.csv`, `docs/chapter1_script.csv`.
The old games (branches `godot-3d` and `main`; on the laptop `../Rat_Wedding_Night_3D`, `../Rat_Wedding_Night`) are reference only; never change them from here.
The owner is Nguyen Ngoc Dung (June; called Albert below). Albert likes short answers, small tables, one step at a time, and is asked before big rebuilds.

## Rules
- 3D is drawn at 480 x 360 and enlarged without smoothing; text is full resolution. Textures 256 px at most (5 m walls: 512), no normal maps.
- Small places, very many different objects. No bare wall wider than 1 m.
- `Mood.night` (0 day to 1 night) drives light, fog, screen, sound. One scene per place, never a night copy.
- Every text is Vietnamese and English. Captions only until Albert's voice files arrive.
- Art is made by scripts in `art/` (one per place, `people.py`, `items.py`, `film.py`; `textures*.py`; `kit.py` and `parts.py` are the tools). Never edit a `.glb` by hand.
- Sounds are real CC0 recordings, cut and layered by `tools/build_sound.py` (cast list `tools/sound_cast.txt`, names in `godot/data/sounds.json`, credits `docs/SOUND_CREDITS.md`). No synthesised effects: Albert rejected them on 2026-12-30. The music is ours (`tools/score.py`).
- Voice recordings go to `voice/vi/<id>.mp3`, `voice/en/<id>.mp3`; captions follow their length by themselves.
- Blender runs in the background (`blender -b`), not in Albert's open window.

## Commands
Run them in Git Bash. On another computer set `GODOT` (the console program) and, if needed, `BLENDER` first; see `README.md`.

| | |
|---|---|
| Play | `PLAY.bat` |
| Rebuild one or more models | `tools/art.sh people bus` |
| Rebuild the dorm (and all textures) | `tools/build_art.sh` (`model` skips the textures) |
| All checks, side by side (under 1 minute; `CHECK_JOBS=6` on a weaker computer) | `tools/check.sh` (last line must be ALL GREEN) |
| The bot plays a scene, with pictures | `tools/play.sh pics from=wake to=wake lang=vi pick=0` |
| Pictures of a place | `tools/shots.sh station all 0.1` (saved in `shots/tmp`) |
| Loudness of the real mix | `tools/mix.sh wake station` (aim -22 to -25 LUFS) |
| Opening film as mp4 | `tools/film_video.sh` (`video/intro_vi.mp4`, `intro_en.mp4`) |
| Stills of film shots | `tools/film_look.sh out.jpg "10+12 40+41" [cols]` |
| The whole Godot app as one small video per scene, to watch on a telephone (`video/dien_thoai/`, list in its README) | `tools/walkthrough_phone.sh`; after a change only `tools/walkthrough_phone.sh c1_road` |
| The game played with nothing but touches (headless) | `tools/touch.sh`, `tools/touch.sh wake pack` |
| How evenly the picture moves, flicker near walls | `tools/smooth.sh` (20 s) |
| Browser demo, into `web/` (then `tools/web.sh play`: http://127.0.0.1:8060) | `tools/web.sh` |
| Bot plays the browser demo in a hidden Chrome, or measures it | `tools/web_test.sh`; `tools/web_test.sh bench 6 gpu 0,3,5 field,house` (how to: head of the file) |
| What each part of a picture costs in the browser (ms, orders to the graphics card) | `tools/web_test.sh cost 4 gpu wake,c1_road 3` |
| The buttons for telephones, redrawn into `godot/art/ui/touch.svg` | `python art/touch_icons.py` |
| Flashes in a video (limit 3 a second) | `python tools/flashes.py video.mp4` |
| A slow, curious player plays, to find places to get stuck | `tools/walkbots.sh wake pack` (no picture), `tools/walkthrough.sh` (records video) |

## How the game is put together
| | |
|---|---|
| `main.gd` | picture, input, menu, pause; `open(place)`, `play(scene)` |
| `story.gd` | the whole prologue, one function per scene: dream, wake, school, class, letter, night, pack, station, bus, film, end |
| `journey.gd`, `chapter1.gd` | Chapter 1: the way to the village; the night in the house |
| `place.gd` | base of every place (lane, dorm, school, classroom, station, bus, film, junction, field, village, house, earth_page) |
| `person.gd`, `items.gd`, `phone.gd`, `mirror.gd`, `stroke_pad.gd`, `hud.gd`, `menu.gd` | people, held things, phone with snake, true mirrors, chalk writing, captions and tasks, menus |
| `snd.gd` | all sound; `LEVEL` = loudness per scene |
Extra start options: `--scene=bus`, `--bench`, `--profile=name` (own save file), `--idle` (tests: no menu, no pause when the window loses focus).

Rules learned from faults:
- No scene may wait on the player without a hint: 18 s without progress shows one. Forced waiting is 15 s at most.
- Every scene starts with `clean()`, so no blur, tilt, sound or colour is left over from the scene before.
- Engine physics interpolation is off. `player.gd` `neck` carries the eyes between two steps; turning is never smoothed. Move him unseen with `carry()`, elsewhere with `put()`.
- By day no grain and no trembling corners (they made walls flicker); both come with `Mood.night`.
- In the nightmare he looks at his hands exactly twice: just before the world gives way, and after the blink that ends it.
- The nightmares use `Mood.trip` (0 to 1: the picture swims) as well as `Mood.night`.
- The film is drawn at 960 x 720 (`main.fine(true)`); everything else stays 480 x 360. It is 120 s: `film.gd` CUTS and `score.py` film() share the same times, change both. Time 999 is the still print on the menu wall.
- The only name in the credits is Nguyen Ngoc Dung (no studio, no school). The menu footer is "© Muck Studio - 2027" (his choice, 2026-12-30).
- After `build_sound.py` always import before recording, or the old sound is recorded. `tools/heard.py` checks that a film has music all the way, also on a telephone's loudspeaker (above 350 Hz).
- `check.sh` is green only when it prints ALL GREEN. `tests/fall_test.gd` looks for holes in the floor; `player.gd` puts him back when he falls out of the world.
- Things that must be read from the front (boards, windows, mirrors) get `"front"` in their entry; `player.pick()` then ignores them from behind.
- `player.gd`: kerbs and platforms up to 32 cm are stepped on; when several things overlap, `pick()` takes the one looked at most directly. Nothing can be pressed from farther than `NEAR` (1.15 m over the ground); an entry may carry its own `"near"`.
- No "hold E": hand work goes through `Story.work()` and `handwork.gd` (turn, drag, pull, rub, aim). The blackboard is judged (`stroke_pad.gd` strict), two rejections at most.
- Everything must also work without a mouse (Settings, Arrow keys: `Player.stick`; `main._arrows`; UI texts have a twin `<name>_k`). `tests/arrow_test.gd` presses real keys. Never put an `if` behind another `if` on one line before an `elif`: it swallows the `elif`.
- The browser version is only a quick demo for Albert and friends (his choice, 2026-12-30); the real game is Godot and the exe. Never lower the exe for it: web-only code sits behind `Place.web`, `OS.has_feature("web")` (`web_demo.gd`) or `CURRENT_RENDERER` (`web.gdshaderinc`). `.github/workflows/web-demo.yml` puts it on GitHub Pages from `game-reboot`.
- Telephones (browser demo only): `fingers.gd` is the stick on the left, the swipe on the right and the buttons beside the picture; `data/phone.js.txt` asks for a phone lying on its side and the full screen before play. Everything hangs on `Save.touch` (start option `--touch`); without it the game is the same as before. A new kind of screen or task needs its mode in `Fingers`, its text in `Lang.TOUCH`, and `tools/touch.sh`.
- While `tools/walkthrough*.sh` records, start nothing else that draws: twelve games at once restarted the graphics driver and killed six recordings (2026-12-31).
- A telephone is slow at orders to the graphics card, not at dots: aim under 3500 WebGL calls a picture (`tools/web_test.sh cost`). `tools/web.sh` therefore builds from a copy whose models `tools/web_lean.gd` has joined (textures in stacks, a person in one piece; shaders `lean_*`); `Place.scene()` takes the twin from `res://lean/`. `godot/` and the exe never contain them. Load every model through `Place.scene()`.
- `fingers.gd`: small push walks, at the rim for 0.3 s runs. It redraws only when something changes; never draw there every frame.
- Telephones get 0.18 s of stored sound (`tools/web.sh`), or it crackles at every slow picture.
- Settings: every row is made by `Menu._setting(key)` with an arrow at each side; a new setting needs its key in `_keys()`, its text in `Lang.UI`, its value in `Save` and `_value`.
- `web_demo.gd` lowers the picture in 7 steps for weak computers (and one lamp at most throws a shadow). The browser draws every circle by itself: many dots go through one small picture (`stroke_pad.gd` `_dot`). `OmniLight3D` dual paraboloid does not exist there.
- Open country: a place with `allowed(Vector3)` keeps the player near its paths and lets the tests search it. `tools/ways.sh` walks every path of the field both ways; `tools/test1.sh lane_test` checks the price of looking back.
- The ditch in the field has an invisible lid at bank height (`art/field.py`): nobody can get stuck in it. Do the same for any other hole with steep sides.
- Never move the player per drawn frame (`tick`, `_process`) without `dt`: the laptop draws 500 pictures a second, the bots 60. It threw June through the bus and under the ground. To stop him use `Place.wall()` and a spoken line. Test with `FPS=500 tools/test1.sh junction_test`, `FPS=500 tools/human.sh c1_road`.
- A property's setter does not run for its default value (the house was black because of it): set it once in `_ready`.
- Labels of Chapter 1 are in `tools/ch1_ui.py`; run it with `python -X utf8` after a change.
- The table fan is a Vinawind / Điện cơ Thống Nhất with a cage (his photo), not the "con cóc".

- Plants and houses of Chapter 1 stand where they have a reason: rice only in plots, low grass where people walk, gardens behind fences, bamboo on boundaries, areca before and bananas behind a house. Kinds of house are in `art/viet.py` (`house`, `home`: rom, gachvo, cap4, go, ba, bep, chuong); the lane is `art/lane_v.py`; materials `art/textures_viet.py`. Yards are packed earth with broken brick, never tiles.
- Animals (`wildlife.gd`): a few, only what a valley without people has in early September; none after the bridge. No kites, smoke, herds or sparrows.
- Outdoor and night sound is `Snd.air(beds, calls)`. When something is near, the insects stop: `Snd.hold_breath()`, then `Snd.sing()`. Never his own breathing as a loop.
- `eyes.gd`: pairs of eyes at knee height are all that is ever shown of them; they shut when looked at. A jump scare is at most about 8 dB over the scene (measure with `tools/mix.sh`).
- Before the village gate only the story's own actions need E; anything else he does while walking.

## Sub agents (Albert's plan has few tokens: spend as little as possible)
- The main Claude does all the building. The two sub agents only check: `qa-tester` (behaviour), `art-director` (pictures).
- Call one only when Albert asks, or after a big change (new place or scene, collisions, many models). After a small change the main Claude runs `tools/check.sh` itself.
- One at a time, one round: give it under 10 lines (what changed, which place, which files). No second review of a small fix. No other sub agents.
- Pictures for `art-director`: the main Claude takes them, joins 4 per sheet (`python tools/sheet.py shots/tmp/sheet.jpg 2 a.png b.png c.png d.png`), passes the path and does not open them itself. 4 sheets at most.

## Block B4 (researched from photos of real Hanoi dormitories and khu tập thể, September 2006)
| Place | What |
|---|---|
| 2nd floor | corridor 24 m x 2.1 m; 204 (5 x 8 m, hero's room), 203 (enter, TV and cards), 202 (sealed, look in: wedding sign, red light at night), 205 (padlocked, look in), wash room with tank, trough, 4 squat toilets, 1 bath stall |
| Stairs | walk down to the ground floor and yard, up to the 3rd floor; 4th floor gate locked |
| Ground, yard | guard's hatch, notice board, bicycles, trees, benches, power pole; rooms on the ground and 3rd floors are shut |
Origin = middle of 204, second floor z 0, storey 3.4 m. All objects of one place are joined to one mesh `zone_<place>`; only things named in
`godot/data/dorm_look.json` stay separate. `Dorm.PLACES` gives each place its own light layer. Doors: entries with `"act": "door"`.
Speed: `--bench` (all places over 450 fps on an RTX 3070; weak laptop not measured).

## Status
2026-12-30: full prologue built, from the nightmare to the opening film and the Chapter One card. See `docs/audit.md`.
2026-12-31: Chapter 1 built, from the junction to the white field; plot holes closed in `plot_v2.md`. Later that day Chapter 1 was rebuilt after his criticism (land, lane, house, sound, scares, fewer chores). Next: see `docs/HANDOVER.md`.
