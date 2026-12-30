# Đám cưới Làng Chuột / Rat Village Wedding: Prologue design

Status: draft for Albert's approval, 2026-12-29. Nothing is built yet.
Story source: `Đám cưới chuột plot draft.docx`. This document covers the prologue only; Chapter 1 starts where it ends.

## 1. Intent

The player meets Dũng in an ordinary, slightly funny student life, learns the controls through chores, and then leaves
that life on a bus. The horror works because the ordinary part feels real first.

| | |
|---|---|
| Goals | Teach every basic control. Make the player like Dũng. Plant the clues of Chapters 1 and 2. End on a strong title |
| Length | 25–30 minutes, plus a 1-minute film |
| Not in this part | The village by day, cats, mice as characters, chases with a fail state, combat |
| It fails if | Rooms feel empty, chores feel like a checklist, or the newspaper gives away the Chapter 2 reveal |

## 2. Decisions

| By Albert | |
|---|---|
| Rebuild from the start, new visuals (Viet retro horror) | Small places, as much detail as possible |
| Hero is named Dũng (was Lãm), a Hanoi university student | Order: nightmare, call, dorm, class, letter, packing, bus, film |
| Mobile phones exist | Modern student uniform |
| Captions only; Albert adds MP3 voices later | Full Vietnamese and English versions |
| Director: Nguyen Ngoc Dung - RMIT | Studio: Muck Studio |
| Title card is only "Đám cưới Làng Chuột" + the English title | Film shows the Muck Studio credit |

| My calls (change any) | Why |
|---|---|
| **The year is 2006** | See §3 |
| English title "Rat Village Wedding" | Already used in the project |
| Invented school "Trường Đại học Văn hóa Hà Thành", own badge | A real school should not appear in a horror game without permission. Check the name is unused before release |
| Hero's full name Tạ Văn Dũng, 22, final year | Keeps the Tạ family of the draft |
| Friend on the phone: Hải, medical student | A reason to ask about sleep and dreams |
| Grandfather's object: an old writing brush | Names and writing are the power in this story |

## 3. Time: September 2006

- 2006 is a **Bính** year (Bính Tuất). The grandfather's note says "rằm tháng Bảy năm Bính", so it fits.
- The seventh lunar month came **twice** in 2006. The village forgot the first full moon (8 August). The ritual waits for
  the second one: **Thursday 7 September 2006**. This is calculated, and its first month matches published calendars.
- Cheap mobile phones were already normal for students. The village has no signal and no mains electricity.
- Rice is ripe in September, as Chapter 1 needs.

| Date | Lunar (leap 7th month) | Event |
|---|---|---|
| Mon 4 Sept | 12 | Nightmare, class, letter |
| Tue 5 Sept | 13 | Packing, bus. Chapter 1 begins late that afternoon |
| Thu 7 Sept | 15 | Full moon, the wedding |

This removes the arrival-date clash in the draft. Monday 4 September was probably a day off after National Day (to
check), so the class is a make-up class: a half-empty campus explains the small crowd.
The postmark day stays smudged until the writer fixes the dates of the mother's letters.

## 4. Look

- First person, 4:3 picture, 3D drawn at 480x360 and enlarged without smoothing, light dither. Text and menus stay sharp.
- Characters 500–1,500 triangles, flat faces, one painted face texture. Textures 128–256 px, no normal maps.
- One value from 0 (day) to 1 (night) drives light, fog, screen wear, faces and sound in every scene.

| Scene | Value | Light |
|---|---|---|
| Nightmare | 1.0 | Black lane, red glow, tape noise |
| Dorm morning, class | 0.0 | Low gold sun, dust |
| Dorm evening | 0.3 to 0.6 | One green fluorescent tube that flickers |
| Next morning, station | 0.1 | Pale grey morning |
| Bus | 0.2 to 0.7 | White sky, then the forest shades the windows |

**Detail rule.** Detail comes from many small, different objects, not from smooth models. Each room is finished only when:
no bare wall wider than 1 m; every surface has things on it; nothing repeats side by side without a change in dirt, angle
or colour; corners, sockets, cables, stains and wear are modelled or painted; printed paper is readable up close.

| Place | Size | Loose or placed objects | Things to use or inspect |
|---|---|---|---|
| Village lane (dream) | 40 m, loops | 80+ | 0 |
| Dorm room | 4 x 7 m | 200+ | 30+ |
| Corridor, wash area, stairs | 20 m | 100+ | 8 |
| School yard, tea stall | 15 x 20 m | 120+ | 10 |
| Classroom | 7 x 9 m | 150+ | 12 |
| Station corner | 15 x 20 m | 150+ | 12 |
| Bus interior | 2.2 x 8 m | 120+ | 12 |

**Dũng and the school uniform.** White polo, red collar and sleeve edges, two buttons, embroidered badge (7 cm) on the left
chest; dark trousers; red-and-white zip jacket; student card on a red cord. The badge is new: a bronze-drum sun above an open
gate. The red and white come from clothing shops that sell uniforms for Hanoi University of Culture. No official rule was found.

## 5. Controls taught

| Control | Taught by |
|---|---|
| Move, look, run | Nightmare |
| Interact, pick up, turn an object in the hand | Alarm, fan, letter |
| Phone: calls, messages, small torch | Hải's call; the torch in the dorm evening |
| Task list (a page in Dũng's notebook, not a floating marker) | Morning chores |
| Talk, choose an answer | Roommates, Hạnh, teacher |
| Carry and place | Books, packing |
| Look back | Bus window mirror; nothing punishes it yet |

No health, no stamina, no death. In the nightmare the player cannot win or lose.

## 6. Scenes

### 6.1 Nightmare (2–3 min)
Black screen. Wedding drum, double beat: bụp, bụp. Dũng stands in a wet village lane at night.
- Villagers run past him the other way: blurred, faces never clear. One drops a sandal, one drops a bowl.
- The horn and drums circle him. They are always behind him, whichever way he faces.
- Doors slam shut one after another as he reaches them. The lane loops; each loop has fewer people and more red light.
- Mother, far then near: "Dũng ơi!" / "Dũng ơi, đừng về!" / "Dũng ơi, về với mẹ!" The two calls contradict each other.
- Last loop: silence, an empty lane, a small red marquee at the end. Whisper at the ear: "Đừng có quay đầu lại."
- Turning round or walking on both end the same way: two yellow points low to the ground, then the phone alarm.
Plants: the red marquee, the contradiction and the whisper of Chapter 2.

### 6.2 Waking and the call (2 min)
Top bunk, 6:10. The alarm is the phone (invented brand, small torch, two battery bars left). Hải calls.

> **Hải:** Dậy chưa ông tướng? Giọng như người chết trôi thế.
> **Dũng:** Vừa dậy. Lại mơ.
> **Hải:** Lại cái làng đấy à? Lần thứ mấy rồi?
> *(choice)* **Dũng:** "Đêm thứ chín." / "Tao không đếm."
> **Hải:** Vẫn mẹ mày gọi?
> **Dũng:** Vẫn gọi. Nhưng lần này gọi hai câu. Một câu bảo về. Một câu bảo đừng về.
> **Hải:** ... Mày gọi về nhà chưa?
> **Dũng:** Làng tao làm gì có sóng. Gọi nhà văn hóa xã thì không ai nhấc máy.
> **Hải:** Tao học y chứ không học thầy cúng. Ngủ sớm, bớt cà phê. Thứ Bảy qua tao khám cho, tính giá sinh viên.
> **Dũng:** Mày mới năm tư.
> **Hải:** Thì mới tính giá sinh viên!

### 6.3 Dorm morning (5–6 min)
Eight bunks, two roommates present. **Tuấn** sleeps through everything. **Long** is boiling noodles with a forbidden immersion coil.

| Task | How it plays | Humour or clue |
|---|---|---|
| Plug in the phone | Find a free socket among tangled plugs | Long's coil trips the power once |
| Fix the fan | Turn a screw, bend wire, spin the blade | From the draft: Dũng fixes things like his father |
| Wash | Tap in the wash area; wait for the water | Mirror: first look at Dũng's face |
| Find notebook, textbook, student card | Under Tuấn, in the tin trunk, in Long's noodle box | "Sách của tao mà mày kê nồi à?" |
| Dress | Uniform from the line on the corridor | |

Optional: marble in the trunk (his little brother Tí's), a photo of the family with the father folded out of sight, a snake game
on the phone, wall newspapers, guard's logbook, a mouse hole with one grain of rice beside it.

> **Long:** Đêm qua mày hét to lắm. Hét "mẹ ơi".
> **Dũng:** Tao xin lỗi.
> **Long:** Xin lỗi gì. Thằng Tuấn còn chẳng dậy. Cháy nhà nó cũng không dậy.

### 6.4 School and tea stall (3 min)
A short walk through the yard, half empty after the holiday. **Bà Thơm** sells tea; **Hạnh** saves him a seat.

> **Bà Thơm:** Mặt mũi thế kia, tối qua lại thức à? Uống chén trà nóng, bà không tính tiền.
> **Hạnh:** Cậu nộp đề cương chưa? Đề tài về làng mình ấy.
> **Dũng:** Tớ đổi đề tài rồi.
> **Hạnh:** Ơ, sao thế? Làng cậu có lệ gì hay lắm mà.
> *(choice)* **Dũng:** "Lệ ấy bỏ rồi." / "Tớ không nhớ nữa."

### 6.5 The class (5 min)
Subject: Nghi lễ vòng đời (life-cycle rites). **Cô Vân** writes a heading on the board; the player turns the pages of the textbook on his desk (E) and reads along. No projector (June's decision, 2026-12-30).
Whoever keeps looking at Hạnh beside him makes her turn, blush and tease him (`SHY` in `story.gd`, P5_30 to P5_37).

| Page | Content | Later meaning |
|---|---|---|
| 1 | Kinh: betel offering, bride procession, incense at the ancestors' altar | The altar |
| 2 | Dao: spirits may follow the bride on the road, so a ritual master drives them off before she enters | A wedding can bring something home |
| 3 | H'Mông: if the door is shut, the matchmaker sings "Xin mở cửa"; on leaving, nobody may look back | **Doors open by words; do not look back** |
| 4 | Ghost marriage in China: one or both partners are dead | The soul-calling wedding |
| 5 | Đông Hồ print "Đám cưới chuột": mice bring fish and a bird to a cat | The whole game in one picture |

The player copies two characters on the board stroke by stroke: 迎婚, NGHÊNH HÔN.

> **Cô Vân:** Các em nhìn góc tranh. Con mèo ngồi đấy. Theo các em, nó được mời, hay nó tự đến?
> *(choice)* **Dũng:** "Được mời ạ." / "Tự đến ạ." / "Nó đến đòi nợ ạ."
> **Cô Vân:** Cô dạy hai mươi năm, chưa ai trả lời giống ai. Nhưng để ý nhé: lũ chuột sợ, mà vẫn cưới.
> **Cô Vân:** Đám cưới nào cũng là một lời gọi. Gọi tên hai người trước tổ tiên. Vấn đề là ai nghe thấy.

The print is a school chart she pulls down out of its case. The room goes quiet. For one second the cat in the print looks at the camera. No sound, no comment from anyone.

### 6.6 The letter (4 min)
Evening. The room is empty; a note says Long and Tuấn are at the internet café. The letter lies on Dũng's pillow.
The guard says nobody delivered any post today.
The player turns the envelope: no stamp, a red oval with lines like skin, a smudged postmark "Bưu cục Mường Khoang", four
scratches on the edge (three together, one apart). Smell is shown as text: hương trầm cháy dở.

> Dũng ơi về nhà.
> Về trước rằm. Về trước khi quá muộn.
> Đừng vào làng sau khi trời tối.
> Nếu nghe tiếng kèn trống thì cứ đi, đừng quay đầu lại.
> Mẹ.
>
> *(paler ink, squeezed in at the bottom)* Mang theo cái gì của ông nội.

The mother's capital D is shaped like a sickle laid down. The wall calendar shows the 15th of the leap month in three days.
Dũng calls the commune phone: it rings, no answer. He lies down. The tube goes off by itself. One drumbeat, far away.

### 6.7 Packing and the station (4–5 min)
Tasks: sweep under the bunk, fold the blanket, empty the bin, return Long's bowl, pack five things (the bag has six
places, so one free choice is remembered later), find the grandfather's brush in the trunk. The charger stays in Long's socket;
the player may notice it, but Dũng will not go back for it. The phone will die in Chapter 1.

At the station: read the departure board, sell the wristwatch to pay for the ticket, buy bread or water, find the right bus among three.

> **Người bán vé:** Mường Khoang? Tuyến ấy còn mỗi chuyến này. Tuần sau bỏ.
> **Dũng:** Sao lại bỏ hả chị?
> **Người bán vé:** Không có khách về. Mà lạ, cũng chẳng có khách ra.

### 6.8 The bus (4 min)
Last row, beside a woman with a cage of chickens. Passengers doze. Dũng can reread the letter.
1. The chickens stop making noise, all at once. Eyes open, blinking.
2. Someone in front hums the wedding tune. Each passenger he looks at is asleep, mouth closed.
3. In the driver's mirror one seat looks taken. Looked at directly, it is empty, and a folded newspaper lies on it.
4. The newspaper is torn through the village name.

> **PHÁT HIỆN MỘT LÀNG KHÔNG CÒN NGƯỜI Ở HUYỆN MƯỜNG KH—**
> Người đi rừng cho biết nhà cửa còn nguyên, cơm còn trên mâm, nhưng không gặp một ai. Ban đêm nghe có tiếng kèn trống
> như đám cưới. Đoàn kiểm tra chưa vào được do đường sạt. Tên làng là B—

> **Dũng:** ... Không phải. Trên ấy thiếu gì làng.

The engine starts, the station slides away, and the horn of the bus holds one note until it becomes the wedding horn. Cut to film.

The torn name makes the player suspect while Dũng can still deny it. The real answer stays in Chapter 2.

## 7. Intro film (60 seconds)

Rendered from the game's own scenes in the same look, with worn tape. No characters are explained, no faces of the dead.

| Time | Picture | Text on screen |
|---|---|---|
| 0–6 | Bus from above on a mountain road, white sky | |
| 6–12 | Hands wrapping a scarecrow in red cloth, seen from behind | Muck Studio logo, "Muck Studio presents" |
| 12–18 | Four bowls of rice being filled, then a fifth | A game by Nguyen Ngoc Dung |
| 18–25 | Grandfather's hand, three short fingers, writing on sand | Concept and game design: Nguyen Ngoc Dung |
| 25–32 | Feet of a procession, much too small, passing a door | Art direction: Nguyen Ngoc Dung |
| 32–39 | Red paper with four scratches, pulled off a nail | Produced by Muck Studio |
| 39–46 | A cat's paw rising slowly, as in the print | **Directed by Nguyen Ngoc Dung - RMIT** |
| 46–52 | The print itself; the drum stops | |
| 52–60 | Black | **ĐÁM CƯỚI LÀNG CHUỘT** / Rat Village Wedding |

The director credit comes last, just before the title, as in most films. The film picture has no text in it: the game draws
the credits on top, so one film serves both languages. Tools and sound licences are listed on the Credits page in the menu.

Music is one piece that starts as the bus engine and builds to the full wedding band, then stops dead before the title.
The film can be skipped after the first viewing. The bright squid logo is shown in two colours, so it suits the mood.

## 8. Sound

Sound leads the picture. Every room has its own bed: fan, street, dripping tap, chatter, chalk, engine. The wedding band is
one recording split into drum, horn and gong so it can move around the player. All sounds need a clear free licence and a credit.

**Captions and voice.** Albert records the voices later as MP3. Until then every spoken line is a caption only.
- The player picks Vietnamese or English at the start and can change it in Settings. The two versions are complete: talk, tasks,
  letter, newspaper, sound captions and credits. Printed letters stay Vietnamese in the picture, with the translation as a caption.
- Every line has an id in `docs/prologue/prologue_script.csv`, which is also the recording sheet.
- To add a voice, drop `<id>.mp3` in `voice/vi/` or `voice/en/`. The caption then lasts as long as the recording. A missing file
  is fine: the caption stays up for a time based on its length.
- Screams, drums and room sounds are sound effects, not voice, so they are in from the first build.

## 9. Approaches

| | Way | Trade-off |
|---|---|---|
| **A (picked)** | New Godot project; old game untouched and used only as reference | Slower start, clean result, no old look or story left in it |
| B | Keep the old project's systems | Faster, but built around a 6 cm mouse and realistic graphics |
| C | New story on the old maps | Fastest; human chapters and the retro look would suffer |

Albert chose a full rebuild (A).

## 10. How it is built

- New folder and git repository beside this one, Godot 4.7, PC. One scene per place, no copies for night.
- Models come from Blender scripts, textures are made for this game, exported as `.glb`.
- All text in one Vietnamese and English table. Dialogue and tasks are data files, so the script can change without code.
- Must hold 60 frames per second on an ordinary laptop. Progress is saved at the start of each scene.

| Step | Result to check |
|---|---|
| 1 | Player controls, screen look, day and night value in a grey room |
| 2 | **Dorm room, fully detailed**, morning and evening. Albert approves the level of detail here |
| 3 | Phone, talk, tasks, object inspection; scenes 6.2, 6.3 and 6.6 playable |
| 4 | School, tea stall, classroom |
| 5 | Station and bus |
| 6 | Nightmare |
| 7 | Film, title, sound pass, full playthrough |

Done when a new player finishes without help, every scene meets the detail rule in §4, and all tests pass.

## 11. Still open

1. Writer: dates of the mother's letters, and why only four of twelve buried cats have names.
2. (Answered: June is the author's own nickname, no extra credit.)

## 12. Sources

- Dao wedding: https://baophapluat.vn/phong-tuc-cuoi-hoi-doc-dao-cua-cac-dan-toc-tren-trien-nui-post412334.html
- H'Mông wedding: https://vnexpress.net/phong-tuc-cuoi-hoi-doc-dao-cua-nguoi-h-mong-2931665.html
- Kinh wedding: https://vovworld.vn/vi-VN/sac-mau-cac-dan-toc-viet-nam/dam-cuoi-cua-nguoi-kinh-1117115.vov5
- Ghost marriage: https://en.wikipedia.org/wiki/Chinese_ghost_marriage
- Uniform (shop pages): https://dongphuchaianh.com/dong-phuc-dai-hoc-van-hoa-ha-noi-phong-cach-nang-dong-tre-trung/ and https://gaohouse.vn/dong-phuc-dai-hoc-van-hoa-ha-noi
- Dorm life (1990s): https://vietnamnet.vn/co-mot-thoi-ky-tuc-thit-bay-com-no-483332.html
- Student phones: https://tinhte.vn/thread/2685277
- Bloodwash tasks and evidence: https://scorpioofshadows.com/post/bloodwash
