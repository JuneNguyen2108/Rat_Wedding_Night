# The lane that begins again, the field that bows, the maze that is written (2027-01-01)
June's seven wishes after playing the remade Chapter 2. Approved: "Pick the best".

## 1. Keys
E only uses things. Q only covers the lamp. The right mouse button does nothing. Shutting his eyes stays out of the game.

## 2. The field (`omen.gd`; `c1_end`, `c2_field`)
| Metres along way b | What happens |
|---|---|
| from the start | The sky turns red and breathes, one breath to a bar of the drum (100 beats a minute) |
| from 77 | Two rows of electric poles bend down to him as he comes, iron groans |
| 84 | Over his head hangs the same road, the other way up; they walk there with lanterns and a red box |
| 95, twice | The road is folded: he is moved back 12 m (two poles). Poles stand every 6 m, so nothing he sees moves. The pole with the red rag comes again; the second time every pole has one |
| 97 | The cat crosses |
At the end of Chapter 1 the wind lifts the cloth from his eyes just as he looks up.

## 3. The lane (`village.gd` `mirror()`, `journey.gd` `_again`, `_on_the_way`, `_lure`)
Looking back (more than 110 degrees) puts him at the village gate again, turned by half a circle: he goes on turning and it turns out to be forwards. The two rows of houses have changed places.
| Looks | His gate | Hint after 18 s |
|---|---|---|
| 0 | fourth on the left | fourth on the left |
| 1, 2 | the other side each time | something about the houses is different |
| 3 and more, or the wrong fourth gate tried | the same | says plainly left or right |
Seven lures, each once: bare feet, his mother's voice, a second shadow beside his own, a false hint "someone holds your shirt", "you've walked past the house", a false hint "you dropped the photo", an old woman. None after five looks. Nobody has to look back: who walks on gets home in one go.
His own gate always has the X and is called "fourth gate" when looked at. His footprints from the last time go before him.

## 4. The cats (`shades.gd`, `tools/shadow_cats.gd`)
Up to 260 shadows (130 in the browser) drawn from the real cat, in one order to the graphics card: on cloth, roof and floor. They prowl; in the silence they sit and all eyes open. No cat is there that could throw them.

## 5. The maze (`maze.gd`, `slate.gd`, `art/maze_plan.py` -> `data/maze.json`; scene `c2_maze`)
- Its own place. The right way is, point for point, the 18 strokes of 迎婚 from `stroke_pad.gd`, 23 cm to a dot: 204 m. In at the first stroke, out at the last.
- False ways: 130 (499 m), 51 dead ends, 21 rings, 11 curtains sewn shut, some rings lead back to the right way.
- A stroke counts when he walks it from beginning to end; chalk lies behind him. At its end hangs a black cloth: the chalk is lifted, the next stroke begins behind it. A wrong black cloth leads back to the beginning of his own stroke.
- Help: the small slate (strokes done, this one faint, red dot where it begins), a smear of chalk on the next right curtain. It becomes a whole white hand when he has been lost for some seconds or has been caught.
- They follow on his own trail. Running gains 0.55 m/s on them; standing or going astray lets them come. Each death makes them 15% slower.
- Caught: he falls, they stand round him, something drags him away by the feet, ten nails in the earth. From the first stroke again.
- At the end the picture rises: he has written the invitation.

## 6. Sound (`tools/sound_maze.py`, `tools/score.py`)
Real CC0 recordings. Burial music of our own at 144 beats: drum, horn, crying; louder and faster with every stroke and when they are near.

## Tests
`tests/lane_test.gd` (looks back four times, tries the wrong gate, measures the walls on both sides), `tests/maze_test.gd` (stands still, goes astray, wrong black cloth, then all 18 strokes; `shots=folder` for pictures).
