# Đám cưới Làng Chuột: the rebuild (Godot 4.7.2 + Blender 5.2)
New here, or on a new computer: read `docs/HANDOVER.md` first. **Before making or changing any scene read `docs/LESSONS.md`**: June's feedback on every chapter, a check list, the challenges and scares already used, and the faults that cost time. Add to it whenever June criticises something. Style guide: `.claude/skills/viet-retro-horror-style/SKILL.md`. Whole plot: `docs/plot/plot_v2.md` (made by `make_v2.py`; the draft stays untouched). It is only inspiration (June, 2027-01-02): the game may have more chapters and may differ, as long as the story in the game itself is logical.
Vietnamese retro horror, first person. Story and scenes: `docs/2026-12-29-prologue-design.md`; all lines: `docs/prologue_script.csv`, `docs/chapter1_script.csv`, `docs/chapter2_script.csv`, `docs/chapter3_script.csv`, `docs/chapter4_script.csv`.
The old games (branches `godot-3d` and `main`; on the laptop `../Rat_Wedding_Night_3D`, `../Rat_Wedding_Night`) are reference only; never change them from here.
The owner is Nguyen Ngoc Dung (June; called Albert below). Albert likes short answers, small tables, one step at a time, and is asked before big rebuilds.

## Rules
- 3D is drawn at 480 x 360 and enlarged without smoothing; text is full resolution. Textures 256 px at most (5 m walls: 512), no normal maps.
- Small places, very many different objects. No bare wall wider than 1 m.
- `Mood.night` (0 day to 1 night) drives light, fog, screen, sound. One scene per place, never a night copy.
- Every text is Vietnamese and English. Captions only until Albert's voice files arrive.
- Art is made by scripts in `art/` (one per place, `people.py`, `items.py`, `film.py`; `textures*.py`; `kit.py` and `parts.py` are the tools). Never edit a `.glb` by hand.
- Menu, settings, chapters (`menu.gd`): giấy điệp paper, two hands of writing, `Menu.brush()` (Protest Revolution: names and headings, from 40 px up) and `Menu.pen()` (Charm: everything that is chosen), an oil lamp that goes to the choice. The name of the game is a picture (`art/menu_title.py`). A chapter is a woodblock print (lines only, colours when chosen), its scenes are acts: "Hồi III. Gốc gạo đầu làng". The names of the acts are a rhyme (vè): four syllables each, two and two rhyme (I with II, III with IV), and read from top to bottom they tell the chapter; the English ones rhyme the same way. A new act must keep that. Never show scene numbers in the game. A new chapter needs a row in `Menu.book()`, a print in `art/menu_prints.py` and `scenes<n>` in `ch<n>_ui.py`. The figures in the prints come from `tools/menu_prints.gd` (head of the files).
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
| All checks, side by side (about 2 minutes; `CHECK_JOBS=6` on a weaker computer) | `tools/check.sh` (last line must be ALL GREEN) |
| The bot plays a scene, with pictures | `tools/play.sh pics from=wake to=wake lang=vi pick=0` |
| Pictures of a place | `tools/shots.sh station all 0.1` (saved in `shots/tmp`) |
| Loudness of the real mix | `tools/mix.sh wake station` (aim -22 to -25 LUFS), then `python -X utf8 tools/quiet.py shots/tmp/mix_wake.wav` (share of time nearly mute: under 12 %) |
| Share of a scene that is played, not watched (aim 65 %) | `tools/share.sh c4_ask c4_field` |
| Somebody presses everything at random | `tools/chaos.sh c4_name` |
| Pictures as a telephone shows them | `tools/phone_pics.sh 60 c4_ask` (seconds, then scenes) |
| Photograph the public demo page after a push | `tools/live.sh` |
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
| `chapter2.gd` | Chapter 2: the field, the wedding tent, the written maze, the locked house |
| `chapter3.gd` | Chapter 3: seven nights as the rat Cộc (`docs/2027-01-02-chapter3-design.md`); `burrow.gd`, `drain.gd`, `scent.gd`, `paws.gd` |
| `chapter4.gd` | Chapter 4: the one-eyed cat tells (`docs/2027-01-02-chapter4-design.md`); `cave.gd`, `forge.gd`, `stares.gd` (pairs of eyes), `rings.gd` (sounds that can be seen), `catpaws.gd` |
| `lids.gd`, `steps.gd`, `stalker.gd` | shut eyes and what they see; prints that appear; the thing that comes nearer when he looks away |
| `omen.gd`, `maze.gd`, `slate.gd`, `shades.gd` | the surreal field; the maze whose right way is 迎婚 and its slate; hundreds of cat shadows (`docs/2027-01-01-loop-maze-design.md`) |
| `hunt.gd`, `beast.gd`, `tent.gd` | noise and silence, being caught (below); rats and cat, boned and moved by code (`art/beasts.py`); the tent |
| `place.gd` | base of every place (lane, dorm, school, classroom, station, bus, film, junction, field, village, house, tent, maze, earth_page, burrow, drain) |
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
- Telephones (browser demo only): the picture fills the whole screen (`main._widen`, up to 2.34:1; the exe stays 4:3); `fingers.gd` is the stick on the left, the swipe on the right and the buttons over the picture; `data/phone.js.txt` asks for a phone lying on its side and the full screen before play. Everything hangs on `Save.touch` (start option `--touch`); without it the game is the same as before. A new kind of screen or task needs its mode in `Fingers`, its text in `Lang.TOUCH`, and `tools/touch.sh`.
- While `tools/walkthrough*.sh` records, start nothing else that draws: twelve games at once restarted the graphics driver and killed six recordings (2026-12-31).
- A telephone is slow at orders to the graphics card, not at dots: aim under 3500 WebGL calls a picture (`tools/web_test.sh cost`). `tools/web.sh` therefore builds from a copy whose models `tools/web_lean.gd` has joined (textures in stacks, a person in one piece; shaders `lean_*`); `Place.scene()` takes the twin from `res://lean/`. `godot/` and the exe never contain them. Load every model through `Place.scene()`.
- `fingers.gd`: small push walks, at the rim for 0.3 s runs. It redraws only when something changes; never draw there every frame.
- The browser stops for about 2 s when a person is drawn for the first time in a place; `main._speck()` does that while it is still dark. `tools/web_test.sh play` prints in its log a line LONG for every stop over 0.25 s, with scene and step; look there before blaming the game (the bot's own search for a way was one).
- Telephones get 0.18 s of stored sound (`tools/web.sh`), or it crackles at every slow picture.
- Settings: every row is made by `Menu._setting(key)` with an arrow at each side, and shows its number only (no bar: June, 2027-01-02); a new setting needs its key in `_keys()`, its group in `_group()`, its text and its explanation `h_<key>` in `Lang.UI`, its value in `Save` and `_value`.
- Only the setting "full screen" may touch the window (`Save._window()`): it was made small by every press of an arrow. `tests/window_test.gd` checks it in a real window (start it without `--headless`).
- `web_demo.gd` lowers the picture in 7 steps for weak computers (and one lamp at most throws a shadow). The browser draws every circle by itself: many dots go through one small picture (`stroke_pad.gd` `_dot`). `OmniLight3D` dual paraboloid does not exist there.
- Open country: a place with `allowed(Vector3)` keeps the player near its paths and lets the tests search it. `tools/ways.sh` walks every path of the field both ways; `tools/test1.sh lane_test` checks the price of looking back.
- The ditch in the field has an invisible lid at bank height (`art/field.py`): nobody can get stuck in it. Do the same for any other hole with steep sides.
- Never move the player per drawn frame (`tick`, `_process`) without `dt`: the laptop draws 500 pictures a second, the bots 60. It threw June through the bus and under the ground. To stop him use `Place.wall()` and a spoken line. Test with `FPS=500 tools/test1.sh junction_test`, `FPS=500 tools/human.sh c1_road`.
- A property's setter does not run for its default value (the house was black because of it): set it once in `_ready`.
- Labels of Chapter 1 and 2 are in `tools/ch1_ui.py`, `ch2_ui.py`, `ch3_ui.py`, `ch4_ui.py`, lines in `ch1_lines.py` to `ch4_lines.py` (then `make_text.py`); run them with `python -X utf8` after a change. A label with the ending `_t` is for telephones, `_k` for arrow keys.
- **From scene 16 on he can shut his eyes** (Q, on a telephone the eye button; `lids.gd`, `docs/2027-01-02-eyes-design.md`; June ordered it back on 2027-01-02): the world turns red and thick, and shapes are seen that open eyes cannot see. Every scene uses this for another purpose. "Noise: walk, silence: stand" (`hunt.gd`) is used in scenes 16 to 20 only. Never play the same challenge twice, never let him walk past a creature without a consequence, no chase without `flight_music`, no film without music and sound, and every scene must say what it is for.
- **No scene, challenge or film without music, ambience and effects** (June, 2027-01-02). `Snd.SCORE` gives every scene its piece with three layers (`tools/score2.py`; `Snd.tension()` raises them); a new scene needs a row there and in `LEVEL`. Every shot of `cut()` gets a `"hear": [[second, sound, place or null, dB]]`. `play_test.gd` fails from 7 s without music. Also measure with `tools/mix.sh`.
- Scene 21: the clue stands only on the banyan tree (`field.gd` `banyan()`), no note, no hint on the screen; who forgets it walks back.
- Chapter 3 tunnels are bent: `art/tubes.py` makes them, `Place.gallery()` their walls, `data/drain.json` and `burrow.json` the way. In the drains everything has its distance from the beginning (`drain.gd` `where()`, `spot()`), so the flood follows the pipe. `tests/wrong_test.gd` takes every wrong way.
- Shapes of the shut eyes are made with `lids.ghost(kind, at, yaw, pose, tall, {near, far})`; what must vanish goes into `hide`. In Chapter 3 the same button means smelling (`scent.gd`). `player.small()` makes him a rat; for a thing he uses while he hangs on something use `_hang(id)`.
- Chapter 4: when E works anywhere use `_press(text, callable)`; `verb` is the prompt ("-": none), `aim_at` and `may` tell the bots where to look and when. Animals have neither telephone nor torch (`player.beast`). A cat's head is found with `Beast.head_at()` after about 0.6 s in its pose, never guessed. `main.screen` `blind` darkens the right side. Two passages of the cave need 0.9 rad between their mouths, or the wall of one shuts the other.
- Chapter 4 was first "a string of cut scenes" (June, 2027-01-02): 38 % of the time in the player's hands, now about 75 %. A scene should give the player at least 65 %. What is told is told while he walks: `_tell([ids])` shows lines and returns at once, `say()` stops him and is for key moments only. An E that works everywhere needs a shortest pause between two presses, or mashing it roars.
- A start or return point must lie clear of every collision box: one inside a stool made the flight of scene 30 impossible.
- Every scare has its own sound (`s_*`, `tools/sound_hunt.py`) and is used once; creatures are seen clearly only at chosen moments. A rat that looks at somebody lifts its nose by `Beast.chin`, or one sees only the top of its head.
- Films inside the game: `await cut([shots])` in `chapter1.gd`. Drawn as a print (`ink`) they need `_paper()` behind the figures. What must fill a wide telephone picture goes through `main.cover()`.
- Pages he reads hang in a node scaled 0.4 right before the eye (`Story.inspect`), so no curtain can cover them.
- The cat is seen black, as a shadow, or as eyes; whole in the light only in the films and in scene 23.
- The lane (`c1_lane`) begins again when he looks back; `Village.mirror()` swaps the houses. Past his own gate he may turn (`_past`), or who tried the wrong fourth gate could never reach the right one. In the world a gate's side is `side * hand`. Mirrored models need the line with `determinant` in their shader, or they are dark on the lit side; bodies get a twin, they cannot be mirrored.
- The maze is made by `art/maze_plan.py` from the strokes in `stroke_pad.gd`; change the strokes, then run it again. Lists that signals write into must be emptied, never replaced (who was caught once could not get out).
- A new line or label: first look whether its number is free in all `ch*_lines.py`; a taken one silently shows the old text.
- The filming bot looks back twice in the lane and is caught once in the maze (`falls=1`, `tests/walkthrough.gd`), so the videos show both. Tests may not name game classes (`is Village`): they load before the autoloads.
- Tests that open a window set `root.unfocusable = true`, or June's keys reach the game.
- The table fan is a Vinawind / Điện cơ Thống Nhất with a cage (his photo), not the "con cóc".

- Plants and houses of Chapter 1 stand where they have a reason: rice only in plots, low grass where people walk, gardens behind fences, bamboo on boundaries, areca before and bananas behind a house. Kinds of house are in `art/viet.py` (`house`, `home`: rom, gachvo, cap4, go, ba, bep, chuong); the lane is `art/lane_v.py`; materials `art/textures_viet.py`. Yards are packed earth with broken brick, never tiles.
- Animals (`wildlife.gd`): a few, only what a valley without people has in early September; none after the bridge. No kites, smoke, herds or sparrows.
- Outdoor and night sound is `Snd.air(beds, calls)`. When something is near, the insects stop: `Snd.hold_breath()`, then `Snd.sing()`. Never his own breathing as a loop.
- `eyes.gd`: before the house, pairs of eyes at knee height are all that is shown of them; they shut when looked at. A jump scare is at most about 8 dB over the scene (measure with `tools/mix.sh`).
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
2026-12-31: Chapter 1 built, from the junction to the white field; plot holes closed in `plot_v2.md`. Later that day Chapter 1 was rebuilt after his criticism (land, lane, house, sound, scares, fewer chores). 
2027-01-01: scenes 16 to 27 made, disliked (boring, unclear, cheap scares) and made again the same day around one rule: `docs/2027-01-01-hunt-design.md`. The papers "chapter1-night-design" and "chapter2-design" are history. Later that day, after he liked it better: the lane as a time loop, the surreal field, cat shadows, the maze (`docs/2027-01-01-loop-maze-design.md`).
2027-01-02: scenes 16 to 27 made again around shut eyes after his eleven points; Chapter 3 (scenes 28 to 33) built. Later that day, after his five points: score and effects everywhere, scene 27 made again, the banyan tree, bent drains and burrows, the new menu. In the evening: Chapter 4 (scenes 34 to 41), made again the same night so that it is played and not watched; new menu. `docs/LESSONS.md` written for the next session.
Next: see `docs/HANDOVER.md`.
