"""The lines of Chapter 4 -> docs/chapter4_script.csv, the recording sheet. Then run tools/make_text.py.
People's talk reaches a cat only as a beat: dots. The key of the chapter is 2 + 3 = "Tuyết ơi. Ăn cơm không?" (M4, M7, M8)."""
import csv, os
CO, HT, TU, CA, TI, TO = "Cộc", "Hắc Tuyền / The black cat", "Tuyết / The white cat", "Mèo ba chân / The three-legged cat", "Bàn Tay nhỏ / The small Hand", "Bàn Tay lớn / A grown Hand"
T, S, C = "[việc / task]", "[tiếng / sound]", "[thẻ / card]"
U = f"""
M1_01 | {CO} | Hang mèo sau núi Trọc. Chuột làng tao chưa con nào lên đây mà về. | The cats' cave, behind Bald Hill. No rat of ours ever went up there and came back.
M1_02 | {CO} | Miêu Chủ của chúng nó chỉ còn một mắt. Phải hỏi đúng con ấy. | Their lord has only one eye left. He is the one I must ask.
M1_03 | {CO} | Bốn mươi đôi mắt. Tao cần một con mắt lẻ. | Forty pairs of eyes. I need the odd one.
M1_04 | {CO} | Nhìn nghiêng thì đôi nào cũng thành lẻ. Bước sang bên mà nhìn lại. | Seen from the side, every pair is an odd one. Step aside and look again.
M1_05 | {CO} | Hai mắt. Nó chỉ quay nghiêng. | Two eyes. It was only looking sideways.
M1_06 | {CO} | Chúng nó ngồi gần hơn rồi. | They are sitting closer now.
M1_07 | {CO} | Này. Ông là Miêu Chủ? | You there. Are you their lord?
M1_08 | {HT} | Mày đang giẫm lên chân ta. | You are standing on my paw.
M1_09 | {CO} | Đứa thứ một trăm là mèo. Tên nó là gì? | The hundredth is a cat. What is its name?
M1_10 | {HT} | Nó là con gái ta. Nó không có tên. Vì thế mới thành chuyện. | She is my daughter. She has no name. That is how all this began.
M1_11 | {HT} | Ba trăm năm nay chưa có chuột nào dám lên hỏi. Ngồi xuống. Ta kể một lần. | In three hundred years no rat has dared to come and ask. Sit. I will tell it once.
M1_12 | {HT} | Bắt đầu từ con mắt. | It starts with the eye.
M1_13 | {CO} | Ba con ngồi dưới đất. Thấy đủ hai mắt là nó đang nhìn mình. | Three of them sit on the ground. If I can see both eyes, it is looking at me.
M1_14 | {CO} | Khe này nó không chui vừa. | It can't fit into this crack.
M2_01 | {HT} | Mười lăm năm trước. Ta còn đủ hai mắt. | Fifteen years ago. I still had both eyes.
M2_02 | {HT} | Mèo gọi người là Bàn Tay. Ta với Bàn Tay có khế ước: giữ đồng, không ăn lúa, không hại Bàn Tay. | We cats call people Hands. We have a pact with the Hands: guard the field, eat no rice, harm no Hand.
M2_03 | {HT} | Đứng yên mà nghe. Xoay cho tới khi nó ở ngay trước mặt. Rồi vồ. | Stand and listen. Turn until it is right in front of you. Then pounce.
M2_04 | {HT} | Một. | One.
M2_05 | {HT} | Hai. Đêm nào cũng thế, bốn mùa lúa liền. | Two. Every night the same, four harvests long.
M2_06 | {HT} | Hụt. Nghe cho kỹ đã. | Missed. Listen first.
M2_07 | {HT} | Mất một vạt lúa. Đêm sau ta giữ lại từ đầu. | A strip of rice lost. The next night I began again.
M2_08 | {HT} | Hổ mang. Mèo không đánh hổ mang: thắng một lần, chết một lần. | A cobra. Cats don't fight cobras: you win once and you die once.
M2_09 | {HT} | Cạnh nó có một Bàn Tay nhỏ. | And beside it, a small Hand.
M2_10 | {TI} | ● ●   ● | ● ●   ●
M2_11 | {HT} | Không ai bảo ta nhảy. Trong khế ước không có điều ấy. | Nobody told me to jump. It is not in the pact.
M2_12 | {HT} | Nó về nhà ăn cơm. Nó không biết gì hết. | It went home to supper. It never knew.
M2_13 | {HT} | Con rắn lấy của ta bên phải. Từ giờ mày chỉ thấy những gì ta thấy. | The snake took my right side. From now on you see only what I see.
M3_01 | {HT} | Tháng Sáu năm nay. Mưa. Ta đi tuần thì nghe tiếng con gái ta, ở nhà thợ rèn. | June, this year. Rain. I was on my round when I heard my daughter, at the blacksmith's.
M3_02 | {HT} | Dưới chỗ ngói hở có bốn Bàn Tay. Ta không thấy mặt. Nhưng tiếng thì ta nhớ. | Under the gap in the tiles there are four Hands. I can't see their faces. But I remember the sounds.
M3_03 | {HT} | Một đứa ho. Một đứa gõ búa. Một đứa cười. Một đứa rít điếu. | One coughs. One hammers. One laughs. One smokes a water pipe.
M3_04 | {HT} | Nó ở ngoài sân. Trong cái chum. Năm bước thôi. | She is out in the yard. In the big jar. Five steps, no more.
M3_05 | {HT} | Giữ đồng. | Guard the field.
M3_06 | {HT} | Không ăn lúa. | Eat no rice.
M3_07 | {HT} | Không hại Bàn Tay. | Harm no Hand.
M3_08 | {HT} | Ta đã giữ đúng lời. Đến tiếng cuối cùng. | I kept my word. Down to the last sound.
M3_09 | {HT} | Sáng ra, trong chum có một mảng trắng. | In the morning there was something white in the jar.
M3_10 | {HT} | Ta tha nó về hang. Một nghìn bảy trăm bước, giữa ban ngày. Ta không núp. | I carried her home. Seventeen hundred steps, in broad daylight. I did not hide.
M4_01 | {HT} | Ba ngày ta nằm cạnh nó. Lông nó có mùi tro bếp. Ta ngửi, và ta thấy chỗ nó hay nằm. | I lay beside her for three days. Her fur smelled of hearth ash. I breathed it in, and I saw where she used to lie.
M4_02 | {TU} | Chỗ này ấm đến tận sáng. | It stays warm here until morning.
M4_03 | {TU} | Một Bàn Tay nhỏ. Nó sợ mình. | A small Hand. It is afraid of me.
M4_04 | {TU} | Nhìn chằm chằm là doạ. Nhắm mắt thật chậm là: mình không cắn đâu. | Staring is a threat. Shutting your eyes slowly means: I won't bite.
M4_05 | {TU} | Nó đặt xuống, rồi nó lùi ra. | It puts something down, and steps back.
M4_06 | {TU} | Cơm cháy. Mình ăn, nó không động vào mình. | Burnt rice. I eat, and it doesn't touch me.
M4_07 | {TU} | Ăn xong, nó vẫn không động vào mình. | I have finished, and still it doesn't touch me.
M4_08 | {TU} | Mình nhìn lâu quá. Nó lùi lại rồi. | I looked too long. It has backed away.
M4_09 | {TI} | ● ●   ● ● ● | ● ●   ● ● ●
M4_10 | {TU} | Nó nói với mình. Mình không hiểu. Nhưng mình thích cái nhịp ấy. | It is talking to me. I don't understand. But I like the beat.
M4_11 | {TO} | ● ●   ● ● ● | ● ●   ● ● ●
M4_12 | {TU} | Tay này to hơn. Nhưng đúng nhịp ấy. | This Hand is bigger. But it's the same beat.
M5_01 | {HT} | Lúc ấy chưa có phép gì hết. Bọn ta đến xin. Xin một cái hố, và một cái tên. | There was no magic yet. We came to ask. For a grave, and for a name.
M5_02 | {HT} | Bốn tiếng ta nghe trên mái, giờ ở trong bốn nhà. Tìm đúng cổng thì ngồi xuống. Mèo xin thì ngồi. | The four sounds from the roof are in four houses now. Find the right gates and sit. A cat that asks, sits.
M5_03 | {HT} | Nó nghe thấy bọn ta. Nó không mở. | He hears us. He does not open.
M5_04 | {HT} | Nhà này thôi cười rồi. | They have stopped laughing in here.
M5_05 | {HT} | Nhà này tắt đèn. | This one puts out the lamp.
M5_06 | {HT} | Còn đứa ho. Nhà có cái bếp ấm. | Only the one who coughs is left. The house with the warm kitchen.
M5_07 | {HT} | Không phải nhà này. | Not this house.
M5_08 | {HT} | Không ai mở. Mấy hôm sau họ đập miếu. | Nobody opened. A few days later they broke the shrine.
M5_09 | {HT} | Khế ước có bốn điều. Điều thứ tư là phần của Bàn Tay: mười hai năm, cho một con mèo một cái tên. | The pact has four parts. The fourth is for the Hands: every twelve years, give one cat a name.
M5_10 | {HT} | Ba trăm năm. Họ đập một buổi trưa là xong. | Three hundred years. It took them one noon.
M5_11 | {HT} | Chỉ làng mình thôi. Ta đi nhiều nơi rồi, chỗ khác không thế. | Only our village. I have been to many others. They are not like this.
M6_01 | {HT} | Dưới hang có họng đá. Không con nào xuống. Chưa có ánh sáng nào xuống tới đây. | Below the cave is the throat of rock. None of us goes there. No light has ever come this far.
M6_02 | {HT} | Gõ móng xuống đá. Đá sáng lên một chốc, rồi có thứ gõ lại. | Tap a claw on the rock. It lights up for a moment, and then something taps back.
M6_03 | {HT} | Ba tiếng thì đi. Bốn tiếng thì đừng. | Three taps: go. Four taps: don't.
M6_04 | {HT} | Dưới ấy là bọn không ai gọi tên. Chúng kéo ta xuống, ta lại trèo lên. | Down there are the ones nobody called by name. They pulled me in, and I climbed out again.
M6_05 | {CA} | Được. | Yes.
M6_06 | {HT} | Ta chưa xin gì. | I haven't asked for anything.
M6_07 | {CA} | Ngươi muốn con ngươi sống lại. Ai xuống đây cũng xin một câu ấy. | You want your child alive again. Everyone who comes down here asks for that.
M6_08 | {CA} | Nó chết mà không có tên. Không tên thì cửa không nhận. Phải lấy tên cả làng mà chuộc: đủ một trăm. | She died without a name. The gate won't take the nameless. You must pay for her with the names of the whole village: a full hundred.
M6_09 | {CA} | Sáu món lễ. Hai đứa cưới nhau làm cầu. Và một trăm cái tên. | Six gifts. A bride and a groom for a bridge. And a hundred names.
M6_10 | {HT} | Khế ước. Không hại Bàn Tay. | The pact. Harm no Hand.
M6_11 | {CA} | Họ đập miếu rồi mà. Họ đứt trước. | But they have broken the shrine. They broke it first.
M6_12 | {HT} | Được. | Yes.
M6_13 | {HT} | (Im lặng) | (Say nothing)
M6_14 | {CA} | Mèo im lặng là ưng. | A cat that says nothing agrees.
M6_15 | {HT} | Không gió, không sấm. Chỉ lạnh đi, và tiếng xương. Bốn mươi con nhà ta đứng dậy trong những cái thân khác. | No wind, no thunder. It only grew cold, and there was the sound of bones. My forty stood up in other bodies.
M6_16 | {HT} | Gõ thì có thứ trả lời. Cũng có thứ bò tới. Gõ xong thì đi, đừng đứng lại. | When you tap, something answers. And something comes crawling. Tap, then move. Don't stay there.
M7_01 | {HT} | Mười một đêm. Chúng nó đi trước. Ta đi cuối, và ta đếm. | Eleven nights. They went ahead. I went last, and I counted.
M7_02 | {HT} | Ba mươi. Từ đây ta không muốn nhìn nữa. | Thirty. From here on I did not want to look.
M7_03 | {HT} | Nhắm lại thì thấy tên. Rồi tên cũng tắt. | With the eye shut I saw names. Then the names went out as well.
M7_04 | {HT} | Năm mươi hai. Lò rèn. Ta tưởng đến đây ta sẽ thấy nhẹ. | Fifty-two. The blacksmith's. I thought I would feel lighter here.
M7_05 | {TI} | ● ●   ● ● ● | ● ●   ● ● ●
M7_06 | {HT} | Cái nhịp ấy. Cái nhịp đã gọi con ta ra khỏi chỗ ấm. | That beat. The beat that called my child out of the warm place.
M7_07 | {HT} | Ta tưởng nó nhử. Ta có quyền bảo dừng. Ta không bảo. | I thought it was bait. I had the right to call them off. I didn't.
M7_08 | {HT} | Hai miếng cơm cháy. | Two pieces of burnt rice.
M7_09 | {HT} | Chín mươi chín. | Ninety-nine.
M7_10 | {CA} | Thiếu một. Nhà này bốn người, mà trên mâm có năm cái bát. | One short. Four people in this house, and five bowls on the tray.
M7_11 | {CA} | Cái thứ năm đi học xa. Ngươi ngửi thử xem. | The fifth is away at school. Go on, smell it.
M7_12 | {HT} | Ta biết mùi này. Bờ mương. Cạnh con hổ mang. | I know this smell. The ditch. Beside the cobra.
M7_13 | {CA} | Nó ốm, họ bán hai con cá chép trên bàn thờ lấy thuốc, rồi đổ cho ta ăn vụng. Ta mất một chân vì nó. | It fell ill. They sold the two carp from the altar for its medicine, and said I had stolen them. I lost a leg for it.
M7_14 | {CA} | Một con mắt. Một cái chân. Giờ thì cả nó. | An eye. A leg. Now all of him.
M7_15 | {HT} | Ta nghe xong, và ta im. Lần thứ ba. | I heard him out, and I kept still. For the third time.
M7_16 | {HT} | Kể tới đây lần nào ta cũng chạy. Lần nào cũng không kịp. | Each time I tell it, I run. Each time I am too late.
M7_17 | {HT} | Đêm ấy thì ta đứng yên. | That night I stood still.
M8_01 | {HT} | Hết rồi. Đứa thứ một trăm là con ta. Nó không có tên. | That is all. The hundredth is my child. She has no name.
M8_02 | {CO} | Khoan. Lúc kể tới thằng bé, ông gõ móng. Gõ lại tao nghe. | Wait. When you came to the boy, you tapped with your claw. Tap it again.
M8_03 | {HT} | Nhịp của nó đấy. Ta nghe hai lần. Ta không hiểu tiếng Bàn Tay. | That was its beat. I heard it twice. I don't understand Hand-talk.
M8_04 | {CO} | Tao thì hiểu. Tao ở với người bảy mùa lúa. | I do. I have lived with people for seven harvests.
M8_05 | {CO} | Hai tiếng, nghỉ, rồi ba tiếng. Câu nào vừa cái nhịp ấy? | Two beats, a rest, then three. Which words fit that?
M8_06 | {CO} | Tuyết ơi. Ăn cơm không? | Snowy. Come and eat.
M8_07 | {CO} | Con mèo kia. Ra đây. | You there, cat. Out here.
M8_08 | {CO} | Đừng sợ. Tao có cơm cháy này. | Don't fear. I have brought you some burnt rice.
M8_09 | {HT} | Không vừa. Nghe lại đi. | It doesn't fit. Listen again.
M8_10 | {CO} | Thằng Tí hay nói câu ấy ở xó bếp. Nằm dưới bàn thờ tao nghe suốt. | Tí used to say that in the corner of the kitchen. I heard it all the time from under the altar.
M8_11 | {HT} | Lão Ba Chân bảo: nó nhử. | The three-legged one told me it was bait.
M8_12 | {CO} | Không phải nhử. Bà gọi tao ăn cũng gọi thế. Tiếng đầu là tên. Tiếng sau là cơm. | It was no bait. Granny called me to eat the same way. First the name. Then the rice.
M8_13 | {HT} | ... Tên gì? | ... What name?
M8_14 | {CO} | Tuyết. | Snowy. Tuyết.
M8_15 | {HT} | Nó có tên. | She had a name.
M8_16 | {HT} | Thế thì nó qua cửa rồi. Ngay từ đầu. | Then she was through the gate already. From the start.
M8_17 | {HT} | Chín mươi chín cái đèn. | Ninety-nine lamps.
M8_18 | {CO} | Lão Ba Chân có biết không? | Did the three-legged one know?
M8_19 | {HT} | Lão ở nhà ấy bốn năm. Lão biết. | He lived in that house for four years. He knew.
M8_20 | {CO} | Thế thì thả thằng Dũng ra. | Then let Dũng go.
M8_21 | {HT} | Lễ mở rồi, ta không đóng được. Sáu món lễ lấy của ai thì đem trả người ấy. Thiếu lễ, cửa không nhận. | The rite is open and I cannot close it. Take the six gifts back to those they came from. Without them the gate takes nothing.
M8_22 | {HT} | Còn tên con ta, phải có Bàn Tay gọi thì cửa mới nghe. Nó nằm trong nhà nó, bốn tờ giấy giữ. | And my child's name must be called by a Hand, or the gate won't hear. He lies in his own house, held by four strips of paper.
M8_23 | {HT} | Ta không gỡ được giấy. Mày có răng. | I can't touch the paper. You have teeth.
M8_24 | {HT} | Đi đi. Trước gà gáy đêm mai. Ta nằm đây giữ lão. | Go. Before the cock crows tomorrow night. I will lie here and hold him.
M8_25 | {CO} | Ông kể có một cái bát, với hai miếng cơm cháy. Để cho ai? | You told of a bowl and two pieces of burnt rice. Who were they for?
M8_26 | {HT} | Bát, cơm cháy, lông của nó, ta để cả trong hang. Tìm cho đúng. Động vào đồ của đứa khác, ta vồ. | The bowl, the burnt rice, her fur: I keep them all in this cave. Find the right ones. Touch what is another's, and I pounce.
M8_27 | {CO} | Bát con con. Bát của trẻ con, không phải bát thờ. | Such a small bowl. A child's bowl, not one from a shrine.
M8_28 | {CO} | Hai miếng, bẻ đều nhau. Một miếng nó ăn. Một miếng nó để phần. | Two pieces, broken even. One for himself. One he was saving.
M8_29 | {CO} | Lông trắng, mùi tro bếp. Con này ngủ trong bếp nhà người. | White fur that smells of hearth ash. This cat slept in people's kitchen.
M8_30 | {CO} | Có đứa cho nó ăn. Đã cho ăn thì phải gọi. | Somebody fed her. And whoever feeds, calls.
MT_01 | {T} | Tìm con mắt lẻ trong hang | Find the odd eye in the cave
MT_02 | {T} | Nghe tiếng sột soạt, xoay lại, rồi vồ | Hear the rustle, turn to it, pounce
MT_03 | {T} | Đi trên mái, tới chỗ ngói hở có đèn | Cross the roof to the lit gap in the tiles
MT_04 | {T} | Xuống sát mép mái, nhìn cái chum | Go down to the edge of the roof and look at the jar
MT_05 | {T} | Nhắm mắt thật chậm cho nó lại gần | Shut your eyes slowly so that it comes nearer
MT_06 | {T} | Ra cửa | Go to the door
MT_07 | {T} | Tìm nhà ho, nhà búa, nhà cười, nhà điếu cày | Find the cough, the hammer, the laugh, the pipe
MT_08 | {T} | Gõ móng. Đi về phía có ba tiếng | Tap. Go where three taps answer
MT_09 | {T} | Đi cuối. Đi hết làng | Go last. Go through the whole village
MT_10 | {T} | Gõ lại đúng nhịp ấy | Tap the same beat
MT_11 | {T} | Chạy tới che đèn cho thằng bé | Run and shield the boy's lamp
MT_12 | {T} | Tìm ba thứ của nó: bát, cơm cháy, lông | Find three things of hers: bowl, burnt rice, fur
MT_13 | {T} | Lại gần cái mâm năm bát | Go up to the tray with five bowls
MT_14 | {T} | Ra khỏi hang | Leave the cave
ML_01 | {C} | HẾT CHƯƠNG BỐN | END OF CHAPTER FOUR
ML_02 | {C} | Chương Năm: Sáu Món Lễ | Chapter Five: The Six Gifts
MS_01 | {S} | [Ho khan, hai tiếng] | [A dry cough, twice]
MS_02 | {S} | [Búa gõ lên sắt] | [A hammer on iron]
MS_03 | {S} | [Tiếng cười] | [A laugh]
MS_04 | {S} | [Điếu cày rít sòng sọc] | [A water pipe gurgling]
MS_05 | {S} | [Mèo kêu, rất ngắn] | [A cat's cry, very short]
MS_06 | {S} | [Im hẳn] | [Everything stops]
MS_07 | {S} | [Ngáy] | [Snoring]
MS_08 | {S} | [Đài rè] | [A crackling radio]
MS_09 | {S} | [Nồi sôi] | [A pot boiling]
MS_10 | {S} | [Chổi quét sân] | [A broom in the yard]
MS_11 | {S} | [Cốc, cốc, cốc] | [Knock, knock, knock]
MS_12 | {S} | [Cốc, cốc, cốc, cốc] | [Knock, knock, knock, knock]
MS_13 | {S} | [Rắn hổ mang phun phì phì] | [A cobra hisses]
MS_14 | {S} | [Bát lăn trên bậc đá] | [A bowl rolling on the step]
MS_15 | {S} | [Búa tạ đập gạch] | [A sledgehammer on brick]
MS_16 | {S} | [Xương kêu răng rắc] | [Bones cracking]
MS_17 | {S} | [Có thứ gì lê trên đá] | [Something drags itself over the rock]
"""
N = [[x.strip() for x in l.split(" | ")] for l in U.strip().splitlines()]; assert all(len(n) == 4 for n in N), [n for n in N if len(n) != 4]; assert len({n[0] for n in N}) == len(N)
w = csv.writer(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "chapter4_script.csv"), "w", encoding="utf-8-sig", newline="")); w.writerow(["id", "speaker", "vi", "en", "voice_file"]); [w.writerow([i, s, v, e, "" if s.startswith("[") else i + ".mp3"]) for i, s, v, e in N]; print(len(N), "lines of Chapter 3")
