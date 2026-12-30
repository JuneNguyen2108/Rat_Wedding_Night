# Chapter 1 "Thư Về / The Letter Home": design draft

Status: **decided**, 2026-12-30. The author left all choices to the picks in section 12. Second version, matched to the plot check, the village research and the terrain research. Nothing is built yet. How it is built: `2026-12-30-chapter1-method.md`.
Source: plot draft, Chương 1. The finished prologue wins where they differ (list in §13).
**NEW** = not in the plot. Each NEW thing says why. "Pick" = what I would choose.

Contents: 1 Summary · 2 Big decisions · 3 Flow · 4 Fear curve · 5 Player abilities · 6 People · 7 Places and map · 8 Things to discover ·
9 Sound and music · 10 Build list · 11 Risks and tests · 12 Decisions · 13 Changes from the plot · 14 Facts, checked

## 1. One page

**What it is about.** Dũng comes home after three years. Everybody is gone, but nothing looks like flight: rice in the bowls, nappies folded.
He keeps finding a sensible reason. The village keeps taking the reason away. By the end he lies under a blanket like a child of seven.

**The one idea to protect:** the player walks in by their own choice. No push, no cut-scene at the gate. In Chapter 4 a cat explains why:
"nó phải tự bước qua cổng làng, bằng chân nó, không ai dắt, sau khi trời tối."

| | Player feels | Because |
|---|---|---|
| Start (0–5 min) | Relief, a little fun, a small itch | Tea stall, a rude driver, a boy who drums on a stool |
| Middle (5–20 min) | "Where is everyone?" then real hurry | Ripe rice nobody cuts, light going, then a wedding band behind the back |
| End (20–36 min) | Trapped in the safest place he knows | Every home chore works, and none of them helps |

**Length: about 36 minutes** on the main path, about 45 with every optional thing. Why:
- Under 25 minutes the empty village has no time to feel wrong. The plot needs a slow road before a loud night.
- Over 45 minutes a walk with no fail state goes flat. Chapter 2 is also in this house, so the house must not be used up.
- The prologue is 25–30 minutes, so Chapter 1 is a little longer and has one long night.

| Place | Minutes | Light |
|---|---|---|
| A. Ngã ba Mường Khoang (junction) | 4.5 | White afternoon, 15:50 |
| B. Road, landslide, rice field, ditch | 4.5 | White, then grey |
| C. Cây gạo and the broken shrine | 3 | Dusk |
| D. Cầu đá and cổng làng | 2.5 | The last light goes |
| E. Village lane | 2.5 | Night, red glow far off |
| F. The Tạ house, yard and kitchen | 19 | Oil lamp |

**The five big decisions** (details in §2)

| | Question | My pick |
|---|---|---|
| 1 | How open is the village? | A free outside by daylight, a short lane by night, one full house |
| 2 | How does night fall? | It follows the player's progress. The last light goes on the bridge |
| 3 | First threat: can it catch you? | It cannot kill. Looking back has a price you see at once, and is remembered for Chapter 2 |
| 4 | What does 2006 give us? | One living junction with one bar of signal, then the phone dies in the lane |
| 5 | Where does it end? | On the scratching beside his ear, then a cut to the white field that opens Chapter 2 |

**Rules for the whole chapter**
- Not shown: any rat, any cat, any body, yellow eyes, the whisper "Đừng có quay đầu lại". The last two belong to Chapter 2.
- Sound comes before sight. Often there is no sight.
- Every strange thing has a real cause, written in §6. The player does not get it. We must know it.
- Everything Dũng says is reasonable. That is the horror. He never says "ma" (ghost).

## 2. Big decisions

### Decision 1: how free is the village?
| | Option | For | Against |
|---|---|---|---|
| A | Corridor: road, gate, lane, house. All else closed | Cheap, exact timing | Feels like a film set |
| **B (pick)** | Wide outside by day (field, tree, shrine, bridge). At night a 45 m lane with 7 other gates, 3 yards you can look into. Then one complete house | Free when it is safe, narrow when it is not. Small places can be dense | Must stop the player from walking to the đình |
| C | Open village, all 22 yards | Strongest "nobody is here" | Very large build. In Chapter 5 Dũng stops entering after the fifth house because of what is inside. Opening them now spoils that |

The other houses stay shut in Chapter 1 for a story reason, not a game reason. Dũng: "Nhà người ta, tối rồi ai lại vào." / "You don't walk into people's houses at night."

### Decision 2: how the 6 km and the night work
| | Option | For | Against |
|---|---|---|---|
| **A (pick)** | He walks. Fade at a milestone, start again at the landslide, at the last hairpin above the field. Night follows **distance walked** and tasks | Nobody is late, nobody waits. A slow player sees as much as a fast one | A player who runs cannot arrive in daylight |
| B | A xe ôm drives him to the landslide, and turns the bike round before he gets off | Very good small gesture, fast | A ride scene, a vehicle, one more actor. The plot wants him alone |
| C | A real clock. Run and you may arrive in daylight | Fair | The whole story needs him inside after dark. We would have to cheat at the end |

With A, he tries: he says he must hurry, and the task page says "Vào làng trước khi trời tối". He fails by one bridge. That failure is the story.
Real light for that day (terrain document, section 5): the rock walls take the sun from the bridge at 16:40, sunset is 18:11, dark by 18:59. "Trời tối như người ta kéo một cái chăn."

### Decision 3: the first threat
| | Option | For | Against |
|---|---|---|---|
| A | Nothing can touch him (pure plot) | Simple | After 10 minutes the player knows they are safe |
| **B (pick)** | **Price, not death.** While the band is behind you, looking back costs something you see at once. At home, wrong acts make the night worse. No game over | Keeps the plot's rule: "cho phép quay đầu một lần và không trừng phạt". Pressure without repeating scenes | Needs careful sound so the player understands |
| C | Hide or be caught, restart at a checkpoint | Clear stakes | A thing that catches you must be seen. The plot shows nothing until the dream. Restarting kills fear |

How B counts: `looked_back` 0–4 and `opened_door` yes or no are saved. Chapter 2 uses them (for example: how soon the eyes appear).

### Decision 4: the letter, the phone, 2006
| | Option | For | Against |
|---|---|---|---|
| A | Phone already dead at the junction | Pure isolation | Throws away the charger he forgot in the prologue |
| **B (pick)** | One bar at the junction: one message, one call. Then only a torch. It dies in the lane, 20 m from home | Three clear steps of loss: people, signal, light | One more prop to handle |
| C | Phone lasts all night and rings | Easy scares | A ringing dead phone breaks "không có quái vật vô cớ" |

The letter is always in his pocket (Tab). Its lines come back as his own thought at the right moment. He breaks them in order: after dark, then looking back.

### Decision 5: where the chapter ends
| | Option | For | Against |
|---|---|---|---|
| **A (pick)** | As in the plot: voice, silence, scratching at the ear, eyes shut. Hard cut to the colourless field. Card "Chương Hai" | Quiet and unbearable. The cut has no transition, as the plot asks | The last scare is a small sound. Headphones matter |
| B | Ends on "Đừng mở cửa." | Best line in the chapter | Loses the claw, which joins the envelope to Chapter 6 |
| C | Ends after the dream and the eyes (Chapter 2 §4) | Bigger bang | Chapter 1 becomes 45+ minutes and Chapter 2 starts empty |

### Two smaller decisions
| Question | Options | Pick |
|---|---|---|
| Does he meet living people at the start? | Nobody but the driver (plot) / a tea stall | **Tea stall. NEW.** Emptiness needs people to compare with. It also teaches the rule once, from a real person |
| Can the player refuse to enter? | No / turn back and get a short true ending | **Yes. NEW, cheap.** See D4. It proves the offering is willing |

## 3. Flow

Times are for a normal player. "Stuck" = what happens after 18 s without progress, or on the wrong way. Forced waiting is never above 12 s.
Lines are drafts. Vietnamese first, English caption after.

### A. Ngã ba Mường Khoang · 15:50 · 4.5 min · driver, bà Lượt, Chiến · Mood.night 0.05

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| A1 | 25 | Gets off. The black of the film becomes a door | White light, wet road, limestone hills. Engine ticking. Eyes adjust | | Bus is now empty. The woman with the chickens got off long ago, as she said | |
| A2 | 35 | Asks the driver to go further | He rolls tobacco, does not look | **Dũng:** Bác cho cháu vào tận cầu đá được không? Cháu trả thêm. / *Could you take me to the stone bridge? I'll pay.* **Tài xế:** Làng nào? / *Which village?* **Dũng:** Bồ Hóng. | His fingers stop. One beat. Then go on. **Tài xế:** Tôi đến ngã ba. / *I go to the junction.* Ask again: same words, same speed | Do not talk to him: after 18 s he says the last line by himself |
| A3 | 20 | Takes his bag from the step | Bus leaves. Bags shake on the roof, get smaller | | The engine dies away. For 3 s there is no other sound. Then a spoon in a glass: the stall | |
| A4 | 60 | Tea stall. Sits on a low stool, drinks | Bà Lượt pours green tea. Chiến, 9, drums on a stool with one chopstick: bụp, bụp. Double beat | **Bà Lượt:** Về đâu hả cháu? / *Where are you headed, child?* **Dũng:** Cháu về Bồ Hóng ạ. **Bà Lượt:** ... Uống đi cho nóng. / *... Drink while it's hot.* | She fills the glass until it runs over and does not notice | Leaves without talking: she calls him once. He can still go |
| A5 | 40 | Phone buzzes: one bar. Reads a message | From HAI, no accents: "Den noi chua? 3h sang nay may lai nhan tin. Van 2 chu: DUNG VE." / *There yet? You texted again at 3 am. Same two words: DONT GO.* | **Dũng:** Mình có nhắn đâu. / *I never sent that.* | NEW. Pays off the message in the prologue. His own sleeping hand warned him twice | No interest: goes on, the message stays in the phone |
| A6 | 50 | Task: "Gọi nhà văn hóa xã". Dials | The dial tone in his ear. Then an old phone rings **behind him**, in the locked hall beside the stall | **Bà Lượt:** Mấy hôm nay nó cứ kêu. / *It keeps ringing, these last days.* **Dũng:** Sao không ai nhấc hả bà? / *Why does nobody pick up?* **Bà Lượt:** Nhấc thì phải có đứa chạy vào gọi. Giờ không đứa nào chạy nữa. / *Pick up, and some child has to run in and fetch them. No child will run now.* | NEW. Those calls were his. In the prologue he listened to this phone ring. Now he stands beside it. People heard him and let it ring | After 12 s he hangs up himself |
| A7 | 45 | Talks to Chiến. *Choice:* "Trong ấy vắng lắm à?" / "Em gõ nhịp gì đấy?" | Chiến does not stop drumming | **Dũng:** Trong ấy vắng lắm à? / *Is it empty in there?* **Chiến:** Không. Đông lắm. / *No. It's very crowded.* · or **Dũng:** Em gõ nhịp gì đấy? / *What beat is that?* **Chiến:** Nhịp cưới. / *The wedding beat.* | **Bà Lượt:** Hôm nọ nó chạy vào gọi người. Nó ra được, vì nó ra trước khi tối. / *The other day he ran in to fetch someone. He got out because he got out before dark.* | Skip him: she says her line when Dũng stands up |
| A8 | 15 | Goes. The road sign: BỒ HÓNG 6 km | She stands up to look at the sky, not at him | **Bà Lượt:** Thấy tối thì quay ra. Đừng tiếc. / *If it gets dark, turn round. Don't be sorry.* | The drumming stops when he passes the sign. He does not turn; the player may | Other two roads: "Đường ấy ra huyện." and a soft wall |

**Fade** on the milestone, 1.5 s. New card: "Còn 2 km. 17:10".

### B. The road in · 17:10 · 4.5 min · nobody · night 0.10 to 0.30

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| B1 | 45 | Landslide at the last hairpin, 8 m above the field. Red mud over the road, tyre marks that end in it. Pushes the bag under a fallen bamboo, crouches after it | White lime line across the road. A board: "VÙNG CÓ DỊCH. HẠN CHẾ QUA LẠI. UBND XÃ MƯỜNG KHOANG" / *Disease area. Restricted.* | **Dũng:** Dịch cúm gà thôi mà. / *Just bird flu.* **Dũng:** Sạt từ bao giờ mà không ai xúc? / *How long has this been down? Nobody's cleared it?* | NEW. Pays off "đường sạt" (newspaper) and sets up "một đợt dịch" in Chapter 6. A fair excuse for the empty road. In truth there was no new outbreak in 2006, so the board is a lie or a mistake: somebody wanted the road shut | Hint: crouch key |
| B2 | 60 | Comes round the bend: the valley opens | 30 mẫu of gold rice, terraces, limestone wall, power poles **with no wires** | **Dũng:** Mới đầu tháng Chín mà đã chín rạp? ... Sao chưa ai gặt? / *Flat with ripeness, and it's only the start of September? ... Why has no one cut it?* | Ripe a month too early. No birds over it. The field is already in shadow; the hills behind him still glow. The only insects are far behind him | |
| B3 | 50 | Puts the bag down (E) and shades his eyes: slow zoom. Looks at each scarecrow; each one looked at rings very softly | Six scarecrows wrapped in new red cloth, neck to foot, tied with banana string. All the same | **Dũng:** Một... hai... Sáu con. Quấn y như nhau. / *One... two... Six. All wrapped the same.* **Dũng:** Vải điều. Vải này để phủ đồ quý mà. / *Good red cloth. You cover precious things with it.* | Wind: the six cloths swell at the same moment. **The rice does not move** | Not found in 20 s: he counts them himself |
| | 1.5 | **Short fade** at the foot of the slope: 233 m of field are skipped. The light is lower when it comes back | | | | |
| B4 | 45 | Walks the bank | Half a sheaf cut, a sickle stuck in the bank, a nón, a water flask, one plastic sandal. All set down, not dropped | | The sickle is the shape of Mẹ's letter D. If he looks: "Chữ của mẹ." / *Mum's letter.* | Steps into the rice: slow mud, he climbs back |
| B5 | 25 | Passes one scarecrow, 3 m from the bank | The cloth on this one is torn from the bottom, small bites. Behind it the bamboo post has scratches in groups | **Dũng:** Chuột gặm. / *Mice.* | NEW detail from Chapter 5: Cộc took this cloth two nights ago. The post has **8** groups. Look 3 s and he counts them. No comment | Optional |
| B6 | 45 | The ditch where he caught cá cờ. Kneels, washes the red ink off his finger (rub, `handwork.gd`) | Water clear to the bottom. No fish. The ink runs out in one thin red thread and waves like a fin | **Tí (memory, 4 years old):** Cá đám cưới! Con nào cũng mặc áo đỏ! / *Wedding fish! They're all in red!* | The water clears. The ink on his finger is **still there** | After 3 rubs it goes on by itself |

### C. Cây gạo · 18:00 · 3 min · grandfather's voice (memory) · night 0.30 to 0.45

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| C1 | 25 | Walks up. A small prompt: "[E] Hắng giọng" / *Clear your throat* | The great tree. The first thing that looks as he remembers | **Dũng:** E hèm. ... Ba năm rồi vẫn thế. / *Three years and I still do it.* | The hill gives the sound back **one beat late and a little lower** | Walks past without it: his throat does it by itself ten steps later |
| C2 | 30 | Finds the nail at head height, takes the red paper | Rain-soaked giấy điều. Two characters can still be read: 迎婚 | **Dũng:** Nghênh hôn. Hai chữ hôm qua mình chép trên bảng. / *Welcome the bride. I copied these on the board yesterday.* | Four scratches across the paper, three and one | Not seen: the paper flaps, a small sound |
| C3 | 45 | Memory. Sepia, no fear. A stick in the hand, bare earth. Writes 人 (NHÂN), two strokes | A hand with three short fingers guides his. Smell caption: [Mùi thuốc lào] | **Ông nội:** Chữ này là NHÂN. Người. / *This is NHÂN. A person.* **Dũng 7 tuổi:** Nhà mình có dán chữ nghênh hôn không ông? / *Do we put up "welcome the bride" too?* **Ông nội:** ... Nhà mình thì dán chữ khác. / *... Our house puts up a different word.* | NEW as play, the talk is the plot's. The player learns NHÂN, needed in Chapter 6 | Hand finishes the stroke after 18 s |
| C4 | 20 | Back. Red dust on his palm | The sun has been behind the rock wall for an hour. Now the sky fades too. Colour goes out of the field; the red cloths keep theirs | **Dũng:** Nhanh lên. Trước khi tối. / *Quick. Before dark.* | Task: "Vào làng trước khi trời tối" | |
| C5 | 60 | *Optional.* Path behind the thorny dứa dại to the shrine | Only a stone base. Broken brick still sharp and clean. A sledgehammer mark. Four empty slots. A burnt smell. A saucer, licked clean | **Dũng:** Miếu đâu rồi? / *Where's the shrine?* | NEW here (from Chapter 4). A wet notice: "bài trừ hủ tục", signed Trưởng thôn Chánh Hợi | Optional |

### D. Cầu đá and cổng làng · 18:30 · 2.5 min · nobody · night 0.45 to 0.80

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| D1 | 35 | Through the gap in the thorny hedge, down to the bridge (9 m, three spans of stone slabs) | First sight of the village. Light falls with every step over 39 m, all gone at the far end of the bridge. The stream | **Dũng:** Giờ này phải thấy đèn chứ. / *You should see lamps by now.* | Black roofs, no lamp, no smoke, no dog. He lights the phone torch: one battery bar | |
| D2 | 20 | Stands | From the far end of the village: one horn. Then a hand drum, double beat. A gong, a little lame | **Dũng:** ... Kèn. / *... A horn.* | The band plays **ahead** of him, warm and in tune | |
| D3 | 25 | Listens | Same tune as the hum on the bus | **Dũng:** Nhịp đôi. Nhịp cưới. ... Có đám cưới! Thảo nào chẳng ai ở đồng. / *Double beat. Wedding beat. ... It's a wedding! No wonder the fields are empty.* He laughs once | The only real relief in the chapter. The music under the scene opens for 10 s | |
| D4 | 20+ | **The choice.** Nothing takes control. Letter line on screen as his thought: "Đừng vào làng sau khi trời tối." | Two brick pillars, a beam with four worn words | *If he waits 15 s:* **Dũng:** Mẹ lo hão. Cả làng đang ăn cỗ kia kìa. / *Mum worries over nothing. The whole village is at the feast.* | **Walk in:** E1. **Walk back 60 m:** see below | No hint pushes him in. The task page only says "Về nhà" |
| D5 | 5 | Crosses the line on his own feet | The band jumps **one step** louder, not gradually. Frogs, stream and wind stop in the same instant | | As if a door opened. The ink on his finger is wet again (NEW) | |

**The ending "Không về" (NEW, optional, 40 s).** Walk back past the tree without stopping. Crickets return, then stars. **Decide first:** the plot check says the road should lead back to the bridge (1.7), and Mẹ's line "qua cầu rồi cũng thấy mình đứng ở cổng". Then this ending is a dream: he wakes on the bridge. Text: "Dũng đi bộ sáu cây số trong đêm.
Không ai gọi cậu lại." / *Dũng walked six kilometres in the dark. Nobody called him back.* Then a tray, five bowls, and one drumbeat. Text: "Làng thiếu một." / *The village is one short.*
The player is put back on the bridge. It costs a fade and one close-up, and it makes the entry a real choice.

### E. The lane · 18:55 · 2.5 min · nobody seen · night 0.80 to 0.95

It is the lane of the first nightmare, now real: same bend, same gates, mud. The player should think "I have run here".

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| E1 | 25 | Walks | Far off, at the đình, a low red shape. It does not flicker. Small shadows move in it, and one tall thing like a parasol | **Dũng:** Sao... đứa nào cũng thấp thế? / *Why... are they all so short?* | Nobody in it is as tall as a grown person | |
| E2 | 10 | | The band is no longer ahead. It is **behind** him, in the two gate pillars | Thought, from the letter: "Cứ đi. Đừng quay đầu lại." | The rule of the chapter begins | |
| E3 | 60 | Walks 45 m: "Nhà thứ tư, bên trái." / *Fourth house, on the left.* Counts gates in the dark | Swept earth, a broom against a post, a fresh swept arc. Behind one shut door a sweetish smell: caption [Mùi gì ngòn ngọt] | **Dũng:** Chắc nhà này nấu cỗ. / *They must be cooking for the feast.* | The swept arcs were made by many small tails. The smell is what it is. Nothing is explained | See "looking back" |
| E4 | 10 | Low battery: three beeps | The band stops **dead** for one second. It listened. Then it goes on, closer | | NEW. Teaches "nó nghe" before Chapter 2 says it. The torch dies | |
| E5 | 25 | Feels along the gate posts. The right one has a carved cross (E, touch) | His own finger on the mark. Behind him feet, many, soft | **Dũng:** Vết mình khắc. Bố đánh cho một trận. / *I carved that. Dad gave me a beating for it.* | Gate opens. He is home. The band stays outside the gate | Wrong gate: barred. "Không phải. Thứ tư cơ." |

**Looking back in the lane** (camera turned more than 110° from the way he walks, band behind)

| Look | What he sees | Price |
|---|---|---|
| 1st | Nothing. An empty lane and the gate. The music goes quiet, politely | None. This is the free one |
| 2nd | His own footprints in the mud. Inside each print, many tiny ones | Every yard door that stood ajar is now shut |
| 3rd | The red glow is at the village gate, 30 m away, knee high | The torch dies now, before the beeps |
| 4th | Too dark to see. Right behind him one small cough, a child's | Nothing more happens. The number is saved |

**Wrong way, towards the đình.** The nearer he gets, the quieter it is. At 60 m past his gate the red goes out. Dũng: "Tắt rồi à?" / *They've put it out?*
Then it lights again, behind him, by his own house. There is no wall. In front of him is only black, and he turns by himself after 6 m of it.

### F1. Inside · 19:00 · 5 min · nobody · night 0.95, lamp

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| F1 | 15 | Pushes the door. It is not locked | Hinge: "óooc". Cold air | **Dũng:** Mẹ ơi! Con về rồi! / *Mum! I'm home!* | September, a tiled house that baked all day, and his breath shows | |
| F2 | 25 | Black. Feels along the wall for the niche with the matches. Strikes one (short drag) | A circle of light as wide as a hand. 10 s, then it burns his fingers | **Dũng:** Vẫn để chỗ cũ. / *Still in the same place.* | **Teaches matches** | The hand finds the niche after 18 s |
| F3 | 30 | Second match. Lifts the lồng bàn on the table | Five bowls, five pairs of chopsticks. Rice dried hard as gravel, grey with old mould. Morning glory black and dry. It has stood there **one month**. A white ring in the soup bowl. No smell, no flies | **Dũng:** Dọn rồi. Chia ra bát rồi. Mà không ai ăn. / *Laid out. Served. And nobody ate.* | He counts: "Năm bát. Nhà có bốn người... Chắc có khách." / *Five bowls. Four people at home... They must have had a guest.* | |
| F4 | 20 | Finds the oil lamp, lights it, carries it | The light does not shine. It pushes the dark back two metres and the dark stays there looking | | **Teaches the lamp**: carry, put down. A second lamp is on the altar | |
| F5 | 90 | Task "Tìm mọi người": four sleeping places in any order | **Bố mẹ:** blanket folded, a tin box under the bed behind the seed jar ("Đồ của mẹ." / *Mum's things.* He leaves it). **Chị Thắm:** basket, nappies washed, dried, folded in a stack. **Tí:** mat, an exercise book face down, a blue marble in the corner. **Window side:** a bed made up for nobody: his own | **Dũng:** Tã? ... Chị Thắm đẻ rồi à? / *Nappies? ... Thắm had the baby?* **Dũng:** Mẹ vẫn trải giường cho mình. / *Mum still makes my bed.* | No case missing, no bag gone. The wall calendar has stopped at **Saturday 5 August** (12/7) | Hint names the next place |
| F6 | 75 | Kitchen, across 3 m of yard under a roof. Lights the stove with rice straw, fills the pot from the jar, cooks Long's noodles, eats | The one warm place. Fire, steam, a full stomach. A hollow in the ash as big as a sleeping cat, with white hairs | **Dũng:** Mì của thằng Long. Cứu mạng thật. / *Long's noodles. He really did save my life.* | **Rest point.** Uses the gift from the prologue. Beside the stove stands an almost empty rice basket (cót): "Cạn đáy rồi. Còn mỗi trấu." / *Down to the bottom. Only husks.* It gives no other sign | Skip eating: allowed, he takes the pot of water only |

### F2. The altar · 19:40 · 2 min · night 0.95

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| G1 | 30 | Lifts the lamp to the altar | Bronze gone black. Ash with small deep holes: every stub has been **pulled out**. Not one stick | **Dũng:** Mẹ thắp ngày hai lần. Chưa bỏ hôm nào. / *Mum lights it twice a day. Never missed one.* | Plucked, not forgotten. The reasonable story breaks here for the first time | |
| G2 | 25 | Opens the small tin: three sticks. Tries to light one | The match goes out. And the next. And the next. No wind | **Dũng:** Còn đúng ba nén. ... Thôi, để mẹ. / *Only three left. ... I'll leave them for Mum.* | NEW. There must still be three in Chapter 5 | Skip: he closes the tin |
| G3 | 25 | Looks at the photos | Ông nội: hands on knees, three fingers short. Bà nội: smiling. **Dũng:** "Hai." He counts again: "Hai." | **Dũng:** Tất nhiên là hai. / *Of course it's two.* | He was afraid to find more. The player feels it before he says it | |
| G4 | 30 | Lowers the lamp: light goes flat across the wood | Two parallel tracks in the dust, edge to photos and back, worn by many nights. One grain of rice under bà nội's frame | *(no line)* | **Teaches slanted light** for Chapter 2. Hold on the grain for 4 s. Then: feet in the yard | After 18 s his hand lowers the lamp |

### F3. The yard · 19:50 · 1.5 min · night 1.0

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| H1 | 20 | Runs to the door | Many feet on earth: slippers, bare feet, cloth on cloth. A giggle, somebody says "suỵt". Something heavy changes shoulders. Shadows pass the gap under the door | **Dũng:** Bố! Mẹ ơi! / *Dad! Mum!* | They are home. The player wants it too | Does not go: the feet wait at the step until he moves |
| H2 | 25 | Opens | **Empty yard.** Moon through cloud. Mortar, persimmon tree (cây cậy), one shirt on the line. Not one footprint: swept | | The yard gate is barred **from the inside**. He did not bar it | |
| H3 | 20 | Calls (E) | His voice goes out into the village and nothing holds it | **Dũng:** Có ai không? ... Tí! Tí ơi! / *Anyone? ... Tí!* | Thought: "Tối rồi, đừng gọi tên trẻ con." / *Never call a child's name after dark.* Too late | No call: he calls once himself |
| H4 | 15 | On the doorstep: a chipped bowl, two pieces of burnt rice | | **Dũng:** Thằng Tí lại cho mèo ăn. / *Tí's been feeding a cat again.* | NEW here, from Chapter 4 §13. A smile now. Unbearable later | Optional |
| H5 | 10 | Goes in, bars the door, leans his back on it | 5 s of his own heart | | **JUMP 1.** One drum, bụp — bụp, on the other side of the same plank. The picture jumps with the wood | |

### F4. "What a sensible person does" · 20:15 · 2.5 min · night 0.9

Tasks in any order. Every one is a lesson for later, and a comfort. His sentences are all true and all useless.

| # | s | Task | How | Said | Hidden use |
|---|---|---|---|---|---|
| I1 | 25 | Cài then: front door, back door, two windows | Put the bar in its slots | **Dũng:** Đám cưới ở đình, âm vọng lại. / *It's the wedding. Sound carries.* | Chapter 2: every bar is out, and nothing opens |
| I2 | 30 | Tra dầu bản lề (oil the hinge) | Front door, then kitchen door. Lamp oil, a chicken feather, swing it until it is quiet | **Dũng:** Mẹ bảo mỗi năm một lần. Chẳng năm nào ai tra. / *Mum said it every year. Nobody ever did it.* | **NEW, important.** See J5 |
| I3 | 15 | Châm cả hai đèn (light both lamps) | One on the table, one by the altar | **Dũng:** Nhà lâu không ở thì lạnh. / *An empty house gets cold.* | Two lamps go out in Chapter 2 |
| I4 | 15 | Lấy dao rựa của bố | From behind the food cabinet | | Not a weapon. It lies beside the mat |
| I5 | 20 | Trải chiếu ở gian giữa, nằm xuống | Mat, blanket, look at the roof | **Dũng:** Mai sáng họ về. / *They'll be back in the morning.* | |

If the free thing in his bag is the **marble**: he puts it by Tí's blue one. **Family photo**: the boy in it holds the fifth bowl. Dũng looks at the tray and says nothing.
**His own brush**: he writes 人 in the dust. About 15 s each, only one per player.

### F5. Seven rounds · 22:00 to 01:00 · 5.5 min · night 0.9 to 1.0

The band walks round the house. Always clockwise as he lies: gate, yard, kitchen side, back, altar side. Round 1 was H1.
The player always has something to do. Gaps between rounds: 8 to 12 s, shorter each time.

| Round | s | What passes | Player does | Said | Wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| J2 (2nd) | 60 | Slower. A parasol scrapes a branch. A man coughs twice: old, wet | Gets up, pulls the bar, opens | **Dũng:** Bố? ... Bố! | Bố's cough, 18 years of nights. Yard empty, **bar still in its place on the outside gate**. Then **JUMP 2:** the whole band bursts out **behind him, inside, at the altar**. He turns: two lamps, tray, nothing moved. It is outside again | Stays down: the cough comes to the door itself. No second jump then, only the band inside, soft. That is worse |
| J3 (3rd) | 40 | Faster | Does not open. Leans in to a gap in the window board (E in, E out) | **Dũng:** Không mở nữa. / *I'm not opening it again.* | He sees dust rising, leaves moving, the shirt lifted from below. A red dome goes by **below the sill**, knee high. He never sees who carries it | No peek: the red light slides through the gaps over the wall |
| J4 (4th) | 40 | Behind the house, by the kitchen | Puts his hand on the back door bar and leans on it (press forward) | | Earth is pushed in under the door by something small and busy. When he puts the lamp down there, it stops | The earth makes a small heap. It is still there after |
| J5 (5th) | 50 | The band falters and is quiet. Over it, **on the roof**: one tile, then another. Heavy, slow, the **other way round** | Shields the flame: moves his hand to the side the wind comes from | **Dũng:** Mèo thôi. / *Just a cat.* | True, and not a comfort. Something bigger walks above the small ones, and they are afraid of it. In the quiet: a dry "óc... óc..." from the kitchen. **He oiled the hinge.** **Dũng:** Mình tra dầu rồi mà. / *But I oiled it.* | Lamp out: he lights it again, no loss |
| J6 (6th) | 40 | Quick, close, all round, inside the wall | Lies down, pulls the blanket up (E) like at seven | *(memory, bà nội)* Ông bà ăn rồi. Ông bà phù hộ cho cháu. / *The old ones have eaten. They'll look after you.* | Red light runs round the room through every gap, one after another. The shadow of a parasol crosses the wall, as big as a real one | Stays standing: his knees fold after the round |

### F6. The voice · about 01:00 · 1.5 min

| # | s | Player does | Sees and hears | Said | What changes, what is wrong | Stuck or wrong way |
|---|---|---|---|---|---|---|
| K1 | 15 | Lies | 7th round. It stops at the door. Drum alone, very low | **Mẹ:** Dũng. Dũng ơi. | Low, quick, like someone afraid to be heard | |
| K2 | 10 | May get up and take hold of the bar | | **Mẹ:** Mở cửa cho mẹ. / *Open the door for me.* | One drum. Two. Three | |
| K3 | 10 | Is holding the bar, or is not | Same voice, same place | **Mẹ:** Đừng mở cửa. / *Don't open the door.* | Which one was Mẹ? We never say in this chapter | |
| K4 | 20 | **Leaves it shut:** the drum stops. **Opens it:** moon, empty yard, and Mẹ's slippers on the step, side by side, toes pointing in | | *(opens)* **Dũng:** Mẹ... | No attack. The plot promises punishment in Chapter 2. Saved as `opened_door`. After 6 s he shuts it, bars it and lies down | No input: this is the "shut" path. No hint is shown here |

### F7. The claw · 1 min

| # | s | Player does | Sees and hears | What changes | Stuck |
|---|---|---|---|---|---|
| L1 | 10 | Lies under the blanket | **Total silence.** The band, the "óc" from the kitchen, all of it | The first real silence since the gate | |
| L2 | 20 | "[E] Nhắm mắt" / *Shut your eyes*. One press, they stay shut | A small scratching on the earth floor, inside, a hand from his ear. Three together. One apart | If he presses again they open: the lamp, the floor, four fresh lines as wide as a hand. Nobody. The scratching waits until the eyes close | Eyes close by themselves after 8 s |
| L3 | 6 | | Breathing gets slow | | |
| L4 | 15 | **Hard cut, no fade.** Standing on the field bank. No bag. No colour but the red cloth. One step, and it makes no sound | Card: **CHƯƠNG HAI / Rạp Cưới Không Người** | Chapter 1 ends | |

Time check: A 290 s, B 275, C 180, D 105, E 130, inside 255, altar 110, yard 90, tasks 105, rounds 270 with gaps, voice 55, claw 51. That is about 32 minutes of written beats.
Walking between beats and looking about add about 4. Total about 36.

## 4. Fear curve

| Minute | Scene | Fear, 0 to 10 |
|---|---|---|
| 0 | A1–A4 bus, tea | █ 1 |
| 3 | A6–A8 phone, Chiến | ███ 3 |
| 5 | B1–B2 landslide, valley | ██ 2 |
| 7 | B3 six scarecrows | ████ 4 |
| 9 | B4–B6 sickle, ditch | ██ 2 |
| 10 | C cây gạo | ███ 3 |
| 12 | D1 no lamps | ████ 4 |
| 13 | D3 'it is a wedding!' | █ 1 |
| 14 | D5 the line | ██████ 6 |
| 15 | E lane, band behind | ███████ 7 |
| 17 | F1–F4 dark, tray | █████ 5 |
| 19 | F5 empty beds | ████ 4 |
| 21 | F6 noodles | █ 1 |
| 22 | G altar | █████ 5 |
| 24 | H1–H4 yard | ██████ 6 |
| 25 | H5 JUMP 1 | █████████ 9 |
| 26 | I chores | ██ 2 |
| 29 | J2 cough, JUMP 2 | ██████████ 10 |
| 30 | J3 gap | ███████ 7 |
| 31 | J4 earth under the door | ██████ 6 |
| 32 | J5 roof, hinge | ████████ 8 |
| 33 | J6 all round | ████████ 8 |
| 34 | K the voice | █████████ 9 |
| 35 | L silence, claw | ██████████ 10 |

| Scare | Set up | Pay-off |
|---|---|---|
| Phone rings in the locked hall | Two unanswered calls in the prologue | A6 |
| Six cloths move, the rice does not | Red scarecrows in the film | B3, explained in Chapter 5 |
| Late echo of his cough | His habit at the tree | C1. A sound that answers |
| Band jumps one step at the gate | Relief 40 s before | D5 |
| They are all too short | The film's shrinking shadows | E1 |
| Band stops to listen | The forgotten charger | E4 |
| **Jump 1:** drum on the door | Child's name after dark, five quiet seconds, back on the wood | H5 |
| **Jump 2:** band inside the house | He trusts Bố's cough and opens | J2 |
| The hinge he already oiled | A cosy chore, I2 | J5. Real answer in Chapter 6 |
| "Mở cửa" / "Đừng mở cửa" | The two calls of the first nightmare | K2, K3 |
| Scratching, 3 + 1 | Envelope, print, red paper | L2 |

Two jumps only, both with a sound the player already knows. Both are blows on drum or horn, not screams: the prologue used the scream.
Rests: the tea (A4), the wedding logic (D3), the noodles (F6), the chores (I1–I5). After J5 there is no more rest.

## 5. What the player can do

| Reused from the prologue | Used for |
|---|---|
| Walk 1.7, run 3.4, crouch, step up | Road, landslide |
| Look, use, take, turn a thing in the hand | Paper, tin, bowl |
| Hand work (turn, drag, pull, rub, aim). **No "hold E"** (project rule) | Wash, stove, oil, bars, match |
| Talk, choose | Bà Lượt, Chiến |
| Phone: call, message, torch | Junction to lane |
| Write strokes | 人 with grandfather |
| Task page, hints after 18 s, letter in the pocket | All |

**Three new things**

| New | Taught | Later | Failure |
|---|---|---|---|
| **Do not look back.** While the band is behind him | D4 letter line, then one free look in E | Heart of Chapter 2 and 6 | Never death. The prices in §3 E. |
| **Match and oil lamp.** Carry, put down, shield, low light shows scratches | F2 match, F4 lamp, G4 low light | Chapter 2 scratches, all letters | A match lasts 10 s, the box never empties. Lamp out = light it again |
| **Doors by hand.** Bar in, bar out, eye to the gap | I1 calm, J2 afraid, J3 gap | Chapter 2 escape room | Opening is always allowed and always answered |

Not in: health, stamina, combat, inventory grid, hiding places, mini-map. The dao rựa is comfort, not a weapon.

## 6. People, and what is really going on

| Who | Look | Voice | Hides | When |
|---|---|---|---|---|
| **Tài xế** (plot) | 50s, faded blue shirt, tobacco tin | Flat, tired, same words twice | That he has said this sentence many times | A1–A3 |
| **Bà Lượt** (NEW) | 60s, brown northern blouse (áo cánh nâu), black trousers, black scarf (khăn mỏ quạ), black teeth | Warm, slow. Stops in the middle of things | She sent Chiến in the other day and will not forgive herself | A4–A8. She closes at dark: her shutter is heard as he leaves |
| **Chiến** (NEW) | 9, too big school shirt, one chopstick | Clear, no fear at all | What he saw. He tells the truth and nobody asks properly | A4–A8 |
| **Ông nội Khảm** (memory) | A hand, a sleeve, three short fingers | Low, tobacco | "Chữ khác" | C3 |
| **Bà nội Đoan** (memory) | Photo, voice | Soft, laughing | Who really ate the rice | J6, photo |
| **Tí** (memory) | Voice only, small | 4 years old, then older | | B6 |
| **Mẹ, Bố** | Never seen. Cough, voice, slippers | The voice actor of the prologue must do both lines of Mẹ in one take | | J2, K |

Bà Lượt and Chiến can use the bodies of two prologue villagers with new faces and clothes.

**The truth table (for us only, never told in this chapter)**

| Player meets | Real cause |
|---|---|
| The band, footsteps, giggle, "suỵt", red dome, tiny prints, swept earth | 342 rats of Đụn Rạ practising the wedding, seven rounds a night (Chapter 5) |
| Red shape at the đình | Their small practice tent. Mist makes the glow large. The real thing is "bằng cái nón úp" |
| Bố's cough, one of Mẹ's lines, the late echo | The taken ones, or cat shadows that use their voices (plot check 1.4 allows both). "Chúng chỉ cần làm một việc: khiến người ta quay đầu lại" |
| The other line of Mẹ | Open. Pick: **"Đừng mở cửa" is Mẹ** (question 4) |
| Steps on the roof | Hắc Tuyền and Tam Chân |
| Dry "óc... óc..." | **Thắm's baby in the cót in the kitchen.** Its worn voice is "như một cái bản lề khô" (Chapter 6) |
| Tracks and rice grain on the altar, scratches on the envelope and post box | Cộc |
| Scratch at his ear | One of the small cats that became shadows. **Not Cộc:** in Chapter 5 he spends this night under the đình, and is surprised the night after to smell a person in this house |
| Six posts with scratches | Tam Chân's register: 24, 21, 18, 16, 12, 8 |
| Yard gate barred from inside, cold house | The spell on the house. In Chapter 5 the doors are held by red paper on the inside |

**Rule to agree on (plot check P10):** 3 + 1 marks as wide as a finger = Cộc. As wide as a hand = a cat, and then **not** in the 3 + 1 pattern, or a friend's sign becomes a monster's. Then every scratch in the game can be read by a careful player.

## 7. Places

Detail rule as in the prologue: small, dense, no bare wall over 1 m, nothing repeated side by side.

### Map and walking times (1.6 m/s, no stops)

Real positions: `docs/reference/terrain/plan_chapter1.png`. The whole land is built and visible; the fade only cuts the crossing.

```
 A  JUNCTION 25 x 20 m                 (separate place)
    [bus stop]--[tea stall][hall]--[sign 6 km] ==> fade, 4 km

 B  landslide 0 m, last hairpin, valley view, all six scarecrows
      |  76 m slope
    foot of the slope ==> short fade, 233 m of field skipped
      |  58 m bank path
    one scarecrow (3 m off the bank)
      |  50 m
    ditch, 41 m along it
      |  12 m
 C  cây gạo 237 m ---- side path ---- shrine base behind dứa dại
      |  46 m, gap in the thorny hedge: the light begins to fall
 D  cầu đá 9 m, stream below
      |  17 m
    CỔNG LÀNG 327 m  =============== line: after dark
      |
 E  [1 L][1 R] [2 L][2 R] [3 L][3 R]          45 m
    [HOME, 4 L]  [4 R]
      |  60 m, then the red goes out
      :  90 m, never reached
    sân đình (about 200 m from the gate, as in the plot)
```

| From, to | Metres | Seconds |
|---|---|---|
| Bus to stall, stall to sign | 12 + 15 | 17 |
| Landslide to the foot of the slope | 76 | 48 |
| Field bank to cây gạo | 161 | 101 |
| Cây gạo to the gate | 90 | 56 |
| Gate to home | 45 | 28 |
| Yard gate to door | 9 | 6 |
| Longest line inside the house | 10 | 6 |

### A. Junction, 25 x 20 m
**Objects (36):** bus stop pole, milestone, three-arm sign, yellow post box on an iron post, tea table, 5 plastic stools (all different wear), thermos, glass jar of peanut sweets, tray of glasses,
bamboo pipe, tobacco box, bunch of small bananas, tarpaulin with a patch, bamboo bed, charcoal stove, kettle, basket of dry tea, oilcloth, radio in a plastic bag, calendar for 2006, phone card poster (invented),
bird flu poster, commune hall with loudspeaker, locked door with chain, window with one broken pane, dusty telephone, call log, bicycle without a chain, pile of roof tiles, two hens, one dog asleep, ditch, wet banana trees,
power pole and transformer, schoolbag, one chopstick, puddles.
**Light:** white sky, no shadow, green hills. No night version. **Sound:** kettle, radio with a weak signal, hens, far chain saw, a passing motorbike, Chiến's beat.

### B. Road and field, 76 + 161 m, 4 to 8 m wide in reach; the rest is backdrop
**Objects (34):** red mud slope, broken bamboo, root plate, lime line, notice board, rope with red rags, old tyre marks that end, buffalo prints that end, sheaf half cut, sickle, nón, flask, sandal, carrying pole,
two baskets, bundle of banana string, whetstone, six scarecrows, cọc tre with marks, power poles without wires, cement bags gone hard, terrace steps, bank path, plank over the ditch, eel trap (empty), broken glass jar,
water hyacinth, snail eggs, thorny dứa dại, wild taro, grave mounds in the field, small incense pot (empty), kilometre stone, backdrop of rock wall and Núi Trọc.
**Light by day:** white, flat, gold rice. **At dusk:** blue-grey, the red cloth stays bright. **Sound:** insects behind him only, water, cloth, his shoes. No birds.

### C. Cây gạo and shrine, 20 x 20 m
**Objects (25):** trunk three people wide with thorns lower down, buttress roots, old lime pots hung on a root, iron nail, red paper, second older nail holes, dry pods, stone seat worn smooth, bottle with old flowers, ash, bench of one plank,
path, dứa dại wall, shrine base, broken bricks, tile pieces, four slots, burnt wood end with half a carved stroke, notice, stone step, saucer, spider thread, hammer handle, grass of another colour in one patch, view of the field.
**Light:** no sun. The tree is a dark shape on a bright yellow-grey sky. Green leaves, **no red flowers** in September. **Sound:** leaves, the late echo, nothing else.

### D. Bridge and gate, 9 m + 17 m
**Objects (22):** three spans of stone slabs, low worn kerb, one carved beast without a face, moss, washing stone, a shirt left on the washing stone, soap dish, bamboo pole, stream, ferns, two brick pillars, lime plaster falling, concrete beam with four words
(two readable), date of building, loudspeaker without a wire, iron hook, torn red paper corners on both pillars, culture village plate, broken lamp bracket, wheel ruts, bamboo hedge, gate bar on the ground.
**Light:** falls from 0.45 to 0.80 between the hedge and the far end of the bridge (39 m). **Sound:** stream, frogs, first horn. All cut at the line.

### E. Lane, 45 m in use, 3.6 m wide, 60 m more in the dark
**Objects (38):** 8 gates of 8 kinds (wood, bamboo, tin, brick, bed frame, bicycle rims, hedge, none), laterite and mud walls, straw stack, pig pen (empty), dog chain without a dog, broom, swept arcs, wheelbarrow, bicycle with a fish trap,
rain jar, gourd frame, bean poles, half-made basket, stool on its side, child's kite in a tree, chalk game on the ground, clothes pole, seed corn under the eaves, duck feeder, hoe, whetstone, brick pile, fertiliser sacks, areca palms, betel vine,
number plates, meeting board, old slogan, lamp niche, burnt-out hurricane lamp, puddles, tiny prints, Dũng's own prints.
**Light:** torch, then the red glow and a little moon. **Sound:** band; under it nothing.

### F. The Tạ house, 9.5 x 5.5 m, plus yard 12 x 9 m, kitchen 4 x 3 m
**Main room (40):** front door in two leaves, **high threshold**, bar, niche and matches, bamboo table and four chairs, food cabinet (normally in the kitchen: here because the kitchen roof leaks, one line says so), tray with five bowls, lồng bàn, fly cover, two oil lamps, altar, bronze set, incense bowl, tin with three sticks, cup set, two photos, dry betel,
old fruit plate, scroll, calendar stopped on one day (which day: question 3), wall clock stopped, school certificates of Dũng in a row (three years of dust on the newest), Bố's plane and saw, wood shavings, spirit bottle, bamboo pipe,
radio with dead batteries, nón, raincoat, fishing basket, slippers in pairs, rat trap with a weak spring, sleeping mat, blanket, dao rựa, door gap, window boards, roof tiles with one glass tile, spider web, rice grain, dust tracks.
**Rooms (30):** bed of Bố and Mẹ, folded blanket, seed jar, tin biscuit box (seen, not opened), clothes rope, wedding photo with a clean square beside it; Thắm's basket, stack of nappies, bamboo bath, bottle of oil, leaves for washing, tiny hat, blanket with a needle still in it,
calendar with a circle; Tí's mat, exercise book, blue marble, slingshot, bottle tops, glass jar (new), ink pot, paper boat, drawing of a white cat; Dũng's made bed, old school shoes, cardboard box of books, his exam paper, mosquito net, hook, comb.
**Kitchen (26):** three-stone stove, pots black with soot, rice straw, firewood, water jar, coconut scoop, ash heap with a round hollow, white hairs, cót on four stones, husks, fish sauce jar, salt pot, garlic string, drying rack, knives, board, chillies dried hard, pickles jar,
basket, broom, tripod, old rat hole, trap place, bench, tin of pork fat, plastic basin.
**Yard (20):** stone mortar, persimmon tree, washing line, one shirt, water jar, well ring, chicken coop with its door open, gate of gỗ trám, inner bar, carved cross, wood pile, saw horse, half-sawn plank, swept earth, chipped bowl, burnt rice, areca, tool hook with an empty place, moon in the jar, step.
**Light:** lamp 2 m, moon through cloud, red from the gaps. Moon: 92 % full, rose 16:29, stands 48° high in the south at 22:00, sets 03:44, so clouds are needed to keep the yard dark, and one gap in the clouds is a tool for us.
**Sound:** lamp flame, wood, a mouse (one), tiles, the "óc", the band.

This is the house of Chapters 2, 3, 5 and 6. Build it once, at full quality. The gap behind the food cabinet, the hole under the altar and the roof beam must be real, because in Chapter 3 the player goes through them.

## 8. Things to discover (all optional)

| Where | Thing | Now it looks like | Later |
|---|---|---|---|
| A | Post box with small 3 + 1 scratches on the iron post | Rust, a bird | Chapter 3: Cộc climbed it with the letter |
| A | Call log through the broken pane: the last lines are all "Bồ Hóng, không nhấc" / *did not pick up* | Lazy office | The commune knew |
| B | Two fishing lines pulled tight, seen from the slope at the đình pond | Someone fishing | Chapter 5, night 1 |
| B | Post with 8 groups of marks | Mice, children | Chapter 5: 24+21+18+16+12+8 = 99 |
| B | Grass of another colour beside the ditch, at (60, 15) | Damp ground | Chapter 6: Vằn's grave, east corner |
| C | Shrine base, four slots, notice | An old custom ended | Chapters 2 and 4 |
| C | Burnt wood with half a carved name | Rubbish | Chapter 4: they burnt four names |
| E | Child's chalk game, last square not finished | Play | How fast it was |
| E | A path of single rice grains crossing the lane | A torn sack | Chapter 5, night 2: the rooster's road |
| E | Far off, once, a rooster at the wrong hour | Village | Chapter 5: it stands at the đình |
| F | Dũng's certificates, dusted once, long ago | Shame | Bố dusted them. He never said |
| F | Tí's drawing: a white cat by a stove, with the words "Bạn em" / *My friend* | Cute | Chapter 4 |
| F | Hollow in the ash, white hairs | A stray | Chapter 4: Tuyết's warm place |
| F | Chipped bowl with burnt rice | Tí feeds a cat | Chapter 4 §13. The hardest object in the game |
| F | Thắm's calendar, a circle and no name written | A birth | Chapters 2 and 6: the child without a name |
| F | Rat trap with a weak spring, a dry bit of tail | Old trap | Chapter 3: Cộc's tail |
| F | The clean square beside the wedding photo | Something was taken down | Chapter 2: the two ID photos |

No counter and no "17 of 17". A thing found is only a line from Dũng, and a memory for later.

## 9. Sound and music

Rule: the band is four real layers (horn, drum, gong, thin high tone) that can stand anywhere. It is out of tune only when it is close.

| Have already (prologue) | Need new (real CC0 recordings) |
|---|---|
| wedding_horn, wedding_drum, wedding_gong, near_drum, far_drum | Hand-played trống cơm, soft and close |
| step_mud, step_dirt, step_bare, step_slipper | Many small feet, 3 distances, in one group |
| match, boil, crockery, door_creak, cloth, sweep, cough | A better old man's cough, wet, two takes |
| dog, rooster, chickens, bus_idle, bus_start, moto_pass, tea_pour, sip | Kettle, valley wind, rice in wind, cloth in wind |
| lane_dead, lane_drip, cicadas, mountain, rain | Stream, frogs, oil lamp flame, wooden bar in and out |
| phone_ring, phone_dial, phone_low, phone_line | Old rotary phone bell in an empty room |
| mouse, scurry, heart, breath_low, breath_ear, kids, laugh | Roof tile under weight, earth pushed under a door, small claw on earth, straw fire |
| | **The "óc" sound:** a dry wooden hinge, recorded so it can also be heard as a voice. Two versions |

| Music | Where |
|---|---|
| None | A. Only the radio |
| "Đường về": one low string, one plucked note at a time | B, C |
| The band, happy version, opens under D2–D3 | D |
| No music in the house | The band is the music. Silence is the other instrument |
| Bà's lullaby, hummed, 12 s, once | J6 |

Silences to protect: A3 (3 s), D5 (everything but the band), E4 (1 s), H5 (5 s), L1 (10 s). Not one sound in them, not even room tone.
Loudness: same targets as the prologue. Jump 1 and 2 are 8 to 10 dB over the scene, with the limiter.

## 10. Build list

**Step 0, the smallest slice worth building: "Căn nhà lúc 22 giờ" (about 6 minutes of play).**
One grey room with a door, a window, a lamp and the band moving round it. Play I5, J2, J3, J5, K, L with the sounds we have. No art, no village.
If this is not frightening in grey, no amount of rice field will save the chapter. If it is, everything else is preparation for it.

| Step | Build | Reuse | Size |
|---|---|---|---|
| 0 | Fear slice above | player, hud, snd, `Lane.band` | S |
| 1 | Split `story.gd`: common tools (say, use, hold, inspect, hints) in a base, prologue and chapter 1 as two files. Save knows the chapter | All of it | S |
| 2 | Match, lamp, bars, gap | `hold`, `hinge`, `carry`, torch light | M |
| 3 | The Tạ house, yard, kitchen, full detail. **You approve the detail level here** | `kitchen.py`, `parts.py`, `kit.py`, textures | L |
| 4 | House scenes F1–F7 complete | Slice from step 0 | L |
| 5 | Lane and gate, look-back rule | `lane.py`, `Lane._look_back`, mist, red light | M |
| 6 | Bridge, tree, field, landslide, falling light | `Mood`, station and school trees | L |
| 7 | Memory scene with 人 | `stroke_pad.gd` | S |
| 8 | Junction, bà Lượt, Chiến, driver | `people.py`, school tea stall, `phone.gd`, bus model | M |
| 9 | Optional things, "Không về" ending, saved choices | | S |
| 10 | Sound pass, bot play, slow-player bot, test with people | `tools/check.sh`, `walkbots.sh`, `mix.sh` | M |

Order reason: fear first, then the house (most reused place), then outwards. The junction is last because it is the least risky.

## 11. Risks and how to test

| Risk | Test or fix |
|---|---|
| The road is a boring walk | Something new every 15 to 20 m. Time players from B1 to D1: over 7 minutes or running all the way means cut |
| Band is annoying after ten minutes | It is fully quiet in G, H2, I, and between rounds. Ask testers when they wanted it off |
| Player does not notice "behind" with laptop speakers | Test with speakers, cheap earphones, headphones. Caption shows a side: "[Kèn trống, phía sau]" |
| Players look back at once because games teach that | Good. The first one is free |
| Seven rounds feel like repeats | Every round has another place, another act and another speed. If two testers describe two rounds the same way, cut one: J4 first |
| The baby is guessed too early | Ask testers after J5: "What made that sound?" More than one in five says "a baby" means make it drier |
| Dũng looks stupid | He must act before the player shouts at him. Watch for "why doesn't he just..." |
| Too dark on bad screens | Brightness setting with a test picture of the lamp. Bot pictures at 0.9 and 1.0 |
| Field is slow on a weak laptop | Rice near the path as cards, far as painted planes. Bench it before adding detail |
| Child and animal suffering | Never shown. Signs only: a bowl, white hairs, a saucer |
| Customs shown wrongly | Check §14 with the research and with one older person from the region |

Fear test: 5 people, alone, headphones, evening, filmed hands only. Ask two things: "When did you want to stop?" and "What was outside the door?"
A good result: five different answers to the second question.

## 12. Decisions (all final)

One list for all papers. "PC" = plot check. On 2026-12-30 the author accepted every pick below.

**Must be known before Chapter 1 is built**

| # | Question | My pick | Where |
|---|---|---|---|
| 1 | Calendar | Leap month. The family vanished on **5 August** (12/7), one month ago. Bowls, dust and calendar follow | PC 1, 1.1 |
| 2 | Where are the 99? | No bodies. Clothes lie flat where people stood | PC 6 |
| 3 | How long was Dũng away? | Three years | PC P13 |
| 4 | The road | Landslide at the last hairpin, one short fade over the field, 327 m on foot | Terrain 4 |
| 5 | Village open or closed? | Free outside by day, short lane at night, one full house | §2.1 |
| 6 | Can anything catch him? | No. Looking back has a price, never death | §2.3 |
| 7 | Tea stall with bà Lượt and Chiến | Yes | §2 |
| 8 | "Không về" at the gate | Yes, as a dream: he wakes on the bridge | §3 D |
| 9 | Which line is really Mẹ? | "Đừng mở cửa" | F6 |
| 10 | The oiled hinge is really the baby | Yes | J5 |
| 11 | Scratch at the ear | A cat, wide marks, not Cộc's sign | PC P10 |
| 12 | Phone | One bar at the junction, dies in the lane | §2.4 |
| 13 | End of the chapter | Scratch at the ear, then the white field | §2.5 |

**Can wait, but later chapters need them**

| # | Question | My pick | Where |
|---|---|---|---|
| 14 | Ending maths | He writes only his own name, then calls Hạt | PC 2 |
| 15 | How does he know the rule? | One sentence in Mẹ's note | PC 3 |
| 16 | How does the baby live? | No name, so days do not count for him | PC 4 |
| 17 | When was the contract broken? | 36 years ago; Tam Chân knew, Hắc Tuyền did not | PC 5 |
| 18 | "Willing" | Three steps: walk in, stay to the full moon, sign | PC 7 |
| 19 | The boy with the snake; the father | The boy was Dũng. The cough names the father | PC 8 |
| 20 | Twelve cats, four names | Three in each hole, one name for each corner | PC 9 |
| 21 | Why smash the shrine in 2006? | The "làng văn hóa" title and a road | Village 4 |

Voice: can the same person whisper both lines of Mẹ (K1 to K3) in one take?

## 13. Where this differs from the plot

| Plot | Here | Why |
|---|---|---|
| Lãm, 1990s, July | Dũng, September 2006 (leap 7th month) | Follow the finished prologue |
| Letter chapter, Hanoi, 11-hour bus | Already in the prologue. Chapter 1 starts at §2 of the plot, when he gets off | Your rule: the story starts at the bus |
| Sold the watch for the ticket, commune phone nobody answers | Kept as they were in the prologue | |
| Nobody at the junction | Bà Lượt and Chiến **NEW** | People first, then nobody |
| 6 km on foot | Fade over 4 km, landslide and lime line **NEW** | Fits the newspaper and Chapter 6 |
| Six scarecrows all wrapped | The sixth is bitten **NEW** | Cộc took its cloth before this day (Chapter 5, night 3) |
| Shrine is not mentioned | Optional ruin **NEW here** | Sets up Chapters 2 and 4 |
| He knows Thắm came home to give birth from a letter that is years old | He finds out from the nappies | The date cannot be right, and finding out is stronger |
| He opens the door, calls, goes in | Chipped bowl on the step **NEW here** | Chapter 4 leaves it there |
| No food | He cooks Long's noodles **NEW** | A warm rest before the night, uses the prologue |
| No sticks in the bowl | Also three in a tin | Chapter 5 needs exactly three |
| Hinge that nobody oils | He oils it, and still hears a hinge **NEW** | Baby, Chapter 6 |
| Rounds 3 to 7 are one sentence | Each has its own event **NEW** | It must be played, not told |
| Steps on the roof only in Chapter 3 | Round 5 **NEW here** | Two sizes of danger |
| He does not open for Mẹ | The player may. Empty yard, slippers **NEW** | A choice that is remembered |
| He falls asleep | Player keeps the eyes shut **NEW** | No waiting without something to do |

The dates now fit well. Arrival is lunar 13, the wedding is lunar 15, and Chapter 5 says he sees daylight "sau ba mươi sáu giờ". From the evening of the 13th to the morning of the 15th is 36 hours.

**A gift from the real sky.** On the wedding night, 7 September 2006, there really was a partial lunar eclipse. Its middle was at 18:51 UTC, which is **01:51 on 8 September in Vietnam**.
A small bite out of the full moon, seen across Asia. That is worth a scene in Chapter 6. Source: https://en.wikipedia.org/wiki/September_2006_lunar_eclipse

## 14. Facts, checked

Details and sources: village research section 0, terrain research.

| Fact used here | Answer |
|---|---|
| House 9.5 x 5.5 m, tile roof | Good |
| Walls | Earth with **straw** on a bamboo lattice |
| Food cabinet in the main room | Unusual, so the leaking kitchen roof explains it |
| Mirror turned to the wall | **Dropped**, no Vietnamese source |
| Do not call names after dark (H3) | Real ghost-month rule |
| **Do not look back, even if somebody calls you** | Real ghost-month rule |
| Slippers with the toes towards the sleeper (K4) | Real ghost-month fear |
| Throat at the kapok tree | No source: his family's habit |
| Double beat wedding, triple funeral | No source: grandfather's rule |
| Horn and drum at night | To most people today this means a **funeral**. Nobody corrects Dũng |
| Commune phone, signal at the junction | Believable |
| Bird flu board | No new outbreaks in the first eight months of 2006: the board is a lie or a mistake |
| Rice ripe on 5 September | Too early for most fields. He says so (B2) |
| Limestone and midlands together | Works at the border of the two |
| Persimmon tree (cây cậy) | A rat's parasol is knee high: use a low bean frame in J2 for the scraping sound |
| Sun and moon | Calculated again with the hills, terrain section 5 |

Still open: `NEAR` is 1.15 m, so every object in §7 must stand within reach of a place where he can stand. Everything must also work without a mouse.
