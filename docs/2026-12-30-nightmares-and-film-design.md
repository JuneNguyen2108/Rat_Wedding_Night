# Two nightmares, the waking, and the opening film (design, waiting for approval)

Replaces 6.1, the start of 6.2, and section 7 of `2026-12-29-prologue-design.md`. Adds a new scene between the letter and packing.

## Why

Playtest feedback: the nightmare has no rush and no horror, and it ends on two eyes; the breathing after waking lasts almost a
minute; the film is boring and its lettering looks amateur.

What was wrong:

- Nightmare: strange from the first second, so there was nothing normal to lose. Three nearly equal loops. No screen effect
  except tape noise.
- The two low yellow eyes and the whisper "Đừng có quay đầu lại" are the climax of the dream in Chapter 2 of the plot. The
  prologue was spending them early. Both are removed from the prologue (the warning stays in the letter).
- Waking: `breath_low` is attached to the player's camera and never stopped, and the scene waits for the player to find the phone.
- Film: seven unrelated objects, 6 to 7 seconds each, nearly still. Close-ups of blocky hands. Credits placed like subtitles.
  Plain white title on black.

## Goals

- Nightmare 1 frightens through loss of control, and ends with a real jump scare.
- Nightmare 2 frightens in another way: quiet, awake, and the player does the terrible thing himself.
- The film has one idea from first to last frame, and the lettering belongs to the picture.

Not goals: blood and gore, showing the rats or the cat, explaining the plot, fail states.

## The three approaches considered

| | Approach | For | Against |
|---|---|---|---|
| A | Same lane, more effects and a scare at the end | Fast | The dream is still one note, only louder |
| **B (chosen, my proposal)** | Two opposite dreams: loud, drunk, outside / silent, clear, inside | Each keeps its own fear; the second cannot be predicted from the first | One new scene, more art |
| C | One long dream cut in two | Less art | The second night repeats the first |

## Nightmare 1: "Con đường" (about 2 min 30 s)

> **Changed on 2026-12-30 after June played it (this wins over the table):** the picture stays clear until he looks at his hands (66 m), then everything gives way. A blink ends the illusion; he looks at his hands once more and runs home. After the masked crowd he turns back and sees Mum's head come round, gasps, blinks, and she is gone. The player looks round himself; when hair hanging in the air comes into view the eyes go up and the face drops at him.

Fear: *I am losing my head.* Steps follow distance walked, so a slow player is not left behind and a runner is not cheated.

| # | About | Player sees | Player hears | Player does |
|---|---|---|---|---|
| 1 Normal | 0:00–0:20 | Dusk after rain. Warm lanterns, kitchen smoke, a neighbour sweeping. Clean picture, no tape noise. | Frogs, a dog, children laughing. A wedding far away, in tune, happy. Mum from a kitchen: "Dũng ơi, về ăn cơm!" | Walks. Dũng: "Mình về rồi à?" |
| 2 One thing is off | 0:20–0:45 | The same neighbour sweeps again, further on. Then again. Her smile does not change. Walls breathe very slowly. Lights leave a short trail. | Footsteps arrive half a beat after the feet. The band slows a little. The children's laugh repeats exactly. | Walks past her three times |
| 3 Drunk | 0:45–1:15 | Horizon rolls, double vision, the end of the lane moves away as he walks. Villagers run at him with long trails. One wears a papier-mâché rat mask. | Band clearly louder, bending out of tune. Doors slam in rhythm. "Chạy đi!" Heartbeat. | Runs; his steps drift to one side |
| 4 The trip | 1:15–1:50 | Bricks flow. Damp stains become faces, only at the edge of view. Red 囍 papers multiply over every wall. The puddles reflect a crowd that is not in the lane. Everyone now wears the mask. | Band all around, very loud. Mum left ear: "Đừng về!" Mum right ear: "Về với mẹ!" | Runs. If he looks back, a small red procession stands completely still. Each look, it is closer: 20 m, 12, 6, 2 |
| 5 Sober | 1:50–2:10 | Everything stops in one frame. No effects, perfectly clear. The lane of step 1. One open door, warm kitchen, Mum by the stove with her back to him, filling a bowl. | One cricket, the pot, the spoon. Mum, kindly: "Vào ăn cơm đi con." | Walks in himself. Presses E: "Mẹ ơi." |
| 6 False alarm | 2:10–2:18 | Behind him a bowl rolls in. In the doorway stands the whole masked crowd, silent, not moving. | The bowl spinning to a stop | Turns to look, turns back |
| 7 The scare | 2:18–2:22 | Mum's place is empty. Nothing for 1.5 to 2.5 s (random). Then her face, upside down, a hand's width away: jaw far too wide, black eyes. A hand with three long scratches and one short one closes over the lens. | True silence, then human scream, cat scream and wedding horn in one hit | Nothing. Control is taken only for this second |
| 8 Fall | 2:22–2:25 | He drops backwards through the floor and lands in the bunk. Hard cut. | The hit is cut off, body on wood, one gasp | |

The thing that uses Mum's voice returns in Chapter 1 ("Mở cửa cho mẹ" / "Đừng mở cửa"), so the scare plants it. The hand plants
the four scratches on the envelope.

### The hallucination effect

One value `trip` from 0 to 1, separate from `night`. Alcohol effects arrive first, hallucinogen effects after.

| `trip` | Added |
|---|---|
| 0.0–0.2 | Colours a little too rich, walls breathe about 1–2 % |
| 0.2–0.5 | Horizon roll up to 6°, slow double image, light trails (last frame kept and faded), late footsteps |
| 0.5–0.8 | Surfaces flow, lane stretches (camera moves back while the lens narrows), walking drifts, colour edges separate |
| 0.8–1.0 | Faces in stains, repeated 囍, hue moves between red and sick green, whole picture pulses with the drum |

Walls breathe in the surface shader (real geometry), the rest is in the screen shader. Captions stay sharp and still.

## Waking (12 s, then the call)

| Time | |
|---|---|
| 0 s | He jerks in the bunk. Breathing, close and fast. |
| 2 s | "... Lại mơ. Đêm thứ chín rồi." |
| 5 s | Breathing slows. "Mẹ đứng trong bếp. Mà... không phải mẹ." |
| 9 s | Breathing fades out. "Cái mặt nạ ấy... mình thấy ở đâu rồi?" |
| 12 s | The phone rings: HẢI. The hint "E: nghe máy" stays until he answers. |

The separate alarm step is removed. The call keeps its lines; the lines that repeat these thoughts are cut. If the player does
nothing, the call is answered after 10 s, so nobody can get stuck.

## Nightmare 2: "Bóng đè" (about 3 min)

Monday night, after the letter, before packing. Fear: *I am awake, and I am the one doing this.* "Bóng đè" is the Vietnamese name
for sleep paralysis: something sits on your chest. No drunk effects at all: cold, sharp, still. Built in the dormitory the player
already knows.

| # | About | Player sees | Player hears | Player does |
|---|---|---|---|---|
| 1 Lights out | 0:00–0:15 | Bunk, letter under the pillow, empty bag. Eyes close. | Fan, Tuấn snoring, a far motorbike. "Mai mình về. Một hôm thôi rồi đi." | |
| 2 Bóng đè | 0:15–0:55 | 3:00. Same room. He cannot move, only look. The blanket sinks in four small places, one after another, climbing to his chest. Nothing is there. | The fan slows. The snoring stops. Something purrs, very low. | Looks. His eyes close by themselves four times; each time one thing has changed: door open; wet prints on the floor; Long standing with his face to the wall; a red thread tied round his finger |
| 3 The thread | 0:55–1:35 | The weight lifts. The thread runs down the bunk and out. Corridor: every door is now a village door with a red 囍. | His own bare feet. Behind each door the same person sleeps and breathes. | Follows the thread. Can open one door: his own room, himself asleep, the blanket pressed down on the chest |
| 4 The stairs | 1:35–2:00 | He goes down. Second floor. Down. Second floor. Down. Second floor. | Phone rings in his pocket. Hải: "Dũng, dậy đi. Mày đang đi đâu đấy?" The last word is in Mum's voice | Walks, answers |
| 5 The guest book | 2:00–2:35 | The guard's desk with a red cloth. The guard has his back turned. An open book, all pages full of names in brush writing, one empty line. An old brush. | Pages. The wedding band, very far, waiting. The guard: "Ký vào đi cháu. Nhà gái đợi." | Writes his own name, DŨNG, stroke by stroke, the same way as 迎婚 in class. If he refuses, his hand starts without him |
| 6 The mirror | 2:35–2:55 | The last stroke turns red. The lobby mirror: Dũng in a groom's red clothes. The reflection is one second late. Then it stops copying him. It smiles. | The band starts, close, in tune. Reflection: "Tao về trước nhé." | Can only step back. The reflection steps forward |
| 7 The scare | 2:55–3:00 | Light off (one second). Light on: the reflection is no longer in the mirror. It stands on this side, face to face, wearing the rat mask. | Silence, then one drum blow and his own scream | |
| 8 He walked | 3:00–3:15 | Grey morning. He is not in bed. He is standing at the locked stair gate, barefoot. Red ink on his finger. | Long: "Mày đứng đây nửa tiếng rồi đấy. Gọi không thưa." | Goes back to pack |

Next morning he opens the tin trunk and finds the same brush he used in the dream.
Plants: names open doors; the offering must be willing; he loses his name at the end; something with four small feet came to him.
The number of names in the book is not shown and nobody counts them, so Chapters 4 to 6 keep their secret.

## Opening film: "Bản khắc" (first version, 75 s; replaced the same day by the 120 s film, see `film.gd` CUTS and `film_plates.py` VERSE)

**One idea: the film is a Đông Hồ print being made.** A Đông Hồ print takes one wood block for each colour, and the black lines come
last. Every drum blow is a block hitting paper. Each blow stamps a flat picture, the camera goes into it, and it becomes a real place.
When the black block falls, we see what the picture was all along.

Rules: one transition only (the block). The camera always moves. No shot longer than 5 s except the title. No blocky hands in
close-up; people appear as shadows, backs and silhouettes. Lettering is printed, painted, carved or sewn in the scene. The credits
stay until they can be read twice.

| Time | Colour | Picture | Lettering |
|---|---|---|---|
| 0–7 | none | Black. Breath of a workshop: water, brush, wood. Light slides over paper full of shell dust. A block comes down: BỤP | Muck Studio squid printed in red ink on the paper. "giới thiệu" beneath |
| 7–12 | Red | The paper is a red cloth; it lifts and is a wedding tent roof. Under it, two hundred legs of plastic chairs, no people | |
| 12–17 | Red | The bus from the last scene crosses the terraces, low camera, red scarecrows passing close to the lens | "Một trò chơi của Nguyen Ngoc Dung", painted on a road sign the bus passes |
| 17–22 | Red | Red thread pulled through needle, door, gate, field. The camera flies along it | |
| 22–26 | Yellow | Candle flame. A hundred joss sticks light one after another | |
| 26–31 | Yellow | A long feast table, steam rising, camera gliding low over the bowls. The chopsticks are all laid the wrong way, as for the dead | "Ý tưởng, thiết kế và mỹ thuật: Nguyen Ngoc Dung", written on the red invitations standing on the plates |
| 31–35 | Yellow | A lamp turns. Shadows of a wedding procession walk round the wall. People, carrying umbrellas and horns | |
| 35–39 | Green | The village lane of the dream, day. Doors shut one by one towards the lens, on the drum | "Sản xuất: Muck Studio", printed over the crack where the last two doors meet |
| 39–44 | Green | Wind through ripe rice at night. Something low moves through it, straight to us. Only the rice moves | |
| 44–53 | All | The band doubles in speed. Fast cuts, 0.5 to 1 s each: needle, umbrella opening, brush, door bar, mask, candle, spoon, eye hole of a mask, bus horn, chair falling | |
| 53–57 | Black | The lamp again. Same shadows, but the lamp comes nearer the ground and the shadows shrink: ears, tails. They were never people | "Đạo diễn: Nguyen Ngoc Dung - RMIT", carved in the wood block, filling with black ink |
| 57–61 | Black | The black block falls. The whole print Đám cưới chuột, finished. The music stops dead. In the corner where the cat should sit, there is only empty paper | |
| 61–70 | | Silence. The title block falls, one blow: **ĐÁM CƯỚI LÀNG CHUỘT**, red, filling the frame. Ink still wet. Then four scratches tear through paper and title, three long and one short | Title, with "Rat Village Wedding" beneath |
| 70–75 | | White mountain light comes through the tears. The camera goes through the longest one. Bus brakes, door opens | Leads to the "Chương Một" card |

### Lettering

- Title drawn as a custom woodcut: thick and thin strokes, knife marks, uneven ink, the accents carved as part of the letters.
  A lock-up on two lines with CHUỘT largest and its last stroke running out as a tail. Not a font typed on a black screen.
- Credits use one brush/woodcut family and one rhythm: printed on the beat, then the ink soaks in. Never a slide or a fade.
- Same words in English are printed as their own blocks, not a smaller subtitle.
- Four credits instead of six: the same name in four cards in a row reads as a student film. Each job is still credited.

## Sound (all three)

- Band: louder from the first minute of Nightmare 1. It starts about 6 dB above now and ends as the loudest thing in the dream. Real horn, drum and
  gong recordings, bent and slowed live. It is in tune only when things are safe or when it has won.
- Rising tension: an endless rising tone under steps 3 and 4, stopped, not faded, at step 5.
- Silence is a cue. Before each scare every sound stops, including room tone.
- Scares: about 10 to 12 dB over the scene, short, with a limiter. Loud enough to jump, not to hurt.
- Mum's lines, the reflection and Hải can take the user's voice files as before.

## Safety and comfort

- No more than three flashes in one second, no full-screen red flash.
- New setting "Giảm hiệu ứng ảo giác / Reduce dizziness": no roll, no double image, weaker flow. The story and the scares stay.
- Short warning before the first dream: flashing images, dizziness, sudden loud sounds.

## New art needed

Mum (front, back, scare face), papier-mâché rat mask, village kitchen, neighbour with broom, groom's clothes for Dũng, guest book and
brush, village doors for the dormitory corridor, print workshop, feast table, shadow lamp, wood blocks, woodcut title and credits (VN and EN).

## Order of work

1. Waking fix. 2. Hallucination effect in the lane. 3. Nightmare 1 with its art and sound. 4. Nightmare 2. 5. Film. 6. Full test in both
languages, pictures, loudness, new video files.

## Checks

The bot plays both dreams walking, running, looking back and doing nothing. Pictures at every step. Waking takes 10 to 15 s and
`breath_low` is gone when the phone rings. Flash count and loudness are measured. The jump itself can only be judged by a person.

## Open for the writer

1. Mum's face in the scare. 2. Nightmare 2 lets the player write his own name. 3. Four credits instead of six.
