# The eyes: scenes 16 to 27 made again (2 January 2027)

June played the night and wrote eleven points of criticism. In short: bring back shutting the eyes (the red world of the old game, in which strange shapes are seen), stop using "noise: walk, silence: stand" everywhere, nothing may stand in front of a rat without a consequence, every chase needs music and panic, every film needs sound, and the reason for each scene must be understood. This paper replaces the "one rule" of `2027-01-01-hunt-design.md`.

## The button
Q (telephone: the eye button) shuts or opens the eyes. `lids.gd` turns the world red and thick, hides what the scene names, and shows the shapes (`ghost.gdshader`) that open eyes cannot see. Every scene uses it for another purpose, so no challenge is played twice.

| Scene | What the player does | What the eyes are for | What goes wrong |
|---|---|---|---|
| 16 Five bowls | creeps through the room while it eats; noise: step, silence: stand | shut: a rat sits and eats; open: nobody is there | he moves in the silence or looks away with open eyes: it leaves its place, comes nearer (`stalker.gd`), kills him, and he begins at the door |
| 17 Two pictures | crosses the room in which the rats search, behind their backs | shut: where they are and where they look | seen from the front: caught |
| 18 Under the bed | lies still | open: only steps, and prints that appear (`steps.gd`); shut: the legs before his face | moves while the nose is at the edge |
| 19 The rats' wedding | walks in the row | shut: the people of the village, tall, small and bent, stand in the houses and at the gates | out of step |
| 20 The cat takes the gift | answers, then runs | none, he needs his feet | the cat catches up; drums, horn and cry in three layers follow the distance (`flight_music`) |
| 21 Count the people | finds the right row: forward, back, forward, by counting posts | shut: people stand between the posts; their number is the number of steps | a wrong count: the field begins again |
| 22 The tent with no one in it | finds the table with his own name, then the altar | open: food and empty stools; shut: every stool is taken, and they turn their heads | he moves or looks round while they look at him: dragged away. Who never shuts his eyes never knows why |
| 23 Lights out | turns round: hundreds of cats; runs | none | |
| 23b Write it again | the maze, wider and longer than before; lit curtains are open, white boards are shut | none | the swarm is the music: the nearer, the more instruments |
| 24 Bar the doors | bars the one place at which it scratches | shut: it is seen through the wall | too late: it comes in |
| 25 Fourteen letters, 26 Claw marks | reads, compares | films with music and real sounds | |
| 27 Who stands up for it? | four cats sit in four corners and ask for their names | shut: which cat sits where | a wrong name: it comes one corner nearer |

The last film of scene 27 goes into the eye of Cộc at the gate. Chapter 3 begins behind it.

## Rules kept
- Nothing waits longer than 18 s without a hint; the first use of the button is always asked for in words.
- Who is caught begins near by, except in scene 16, where June wants the beginning of the scene.
- Shut eyes cost no time and no life. Most tests therefore check both: `odd=bare` never shuts his eyes, `odd=rush` never stands, `odd=slow` never runs.
