"""The lines of Chapter 2 -> docs/chapter2_script.csv, the recording sheet. Then run tools/make_text.py."""
import csv, os
D, OK, TI, ME, BN, CA, CO = "Dũng", "Ông nội / Grandfather", "Tí", "Mẹ / Mother", "Bà nội / Grandmother", "Con mèo / The cat", "Chuột cụt đuôi / The rat with half a tail"
T, S, C, TH = "[việc / task]", "[tiếng / sound]", "[thẻ / card]", "Thư / Letter"
U = f"""
DB_01 | {D} | Có người. Cả làng đang ở đây. | People. The whole village is here.
DB_02 | {D} | Mẹ ơi! Con... | Mum! I'm...
DC_02 | {TI} | Đừng có quay đầu lại. | Don't turn round.
DC_03 | {D} | Ai đấy? | Who's there?
DC_04 | {TI} | Đừng nói. Nó nghe tiếng. | Don't talk. It can hear.
DC_11 | {TI} | CHẠY! | RUN!
DD_01 | {D} | ... Mình vừa hét à? | ... Was that me screaming?
DD_12 | {D} | Không ra được bằng sức. ... Mẹ viết thư cho mình. Mẹ viết ở đâu? | I can't force my way out. ... Mum wrote to me. Where did she write?
DE_02 | {D} | Mười bốn lá. Đều đề tên mình. Không lá nào gửi. | Fourteen letters. All to me. None of them sent.
DE_03 | {TH} | Làng mình có chuyện. Cái Thắm nó sắp sinh mà mẹ không dám cho nó ra khỏi cửa. | Something is wrong in the village. Thắm is due soon and I daren't let her out of the door.
DE_09 | {TH} | Mẹ lên gác xép lấy cái hòm của ông nội. Bố con đánh mẹ. Bố con chưa bao giờ đánh mẹ. | I went up to the loft for your grandfather's chest. Your father hit me. He has never hit me.
DE_10 | {TH} | Bố con vừa đánh vừa khóc: "Bà để nó yên, nó đi rồi." | He hit me and he wept: "Leave it be, woman. It's gone."
DE_13 | {OK} | Khảm bất hiếu. Khảm đã đổi chữ. Khảm xin đứng ra, nhưng Khảm chết trước mất rồi. | Khảm has failed his fathers. Khảm changed the word. Khảm would stand up for it, but Khảm will be dead by then.
DE_15 | {TH} | Cái Thắm sinh rồi. Con trai. Mẹ chưa dám đặt tên. | Thắm has had the baby. A boy. I daren't name him yet.
DE_16 | {TH} | Trẻ con chưa có tên thì chưa tính nhân khẩu. Mẹ để thế là có ý của mẹ. | A child with no name is not counted. I have my reasons for leaving it so.
DE_19 | {TH} | Ai qua cầu đá rồi cũng thấy mình lại đứng ở cổng. | Whoever crosses the stone bridge finds himself back at the gate.
DE_20 | {TH} | Nhà mình chỉ còn mẹ với | There is only me left in the house and
DE_22 | {ME} | Đừng đọc nữa con. Nó đọc cùng con đấy. | Stop reading, love. It is reading with you.
DF_01 | {D} | Lá thứ mười bốn. Giống hệt lá mình nhận ở Hà Nội. | Letter fourteen. It's the one I got in Hanoi.
DF_02 | {D} | Khớp từng nét. Có người đã đồ lại. | Every stroke fits. Somebody traced it.
DF_03 | {D} | Lá này ký "Mẹ". Lá của mình thêm một dòng, mực khác: "Mang theo cái gì của ông nội." | Mum signed this one. Mine has an extra line in different ink: "Bring something of Grandfather's."
DF_04 | {D} | Mẹ có gửi đâu. ... Vậy ai gọi mình về? | Mum never sent it. ... Then who called me home?
DF_06 | {D} | Vết cào. Bốn vệt một bộ. Phải giơ đèn chiếu chéo mới thấy. | Claw marks, in fours. You only see them with the lamp held high.
DF_08 | {D} | Về bàn thờ. | To the altar.
DG_01 | {D} | Ông ơi. Bà ơi. Con là Dũng. | Grandpa. Grandma. It's Dũng.
DG_03 | {OK} | Mướp ơi tao sai. Cá chép không phải mày ăn. Cá chép là tao bán, lấy thuốc cho con tao. | Mướp, I did you wrong. You never ate the carp. I sold them, for my boy's medicine.
DG_05 | {OK} | Bốn con kia tao chôn ở bốn góc. Đông là Vằn. Tây là Tro. Nam là Mực. Bắc là Nhung. | The other four I buried at the corners. East is Vằn. West is Tro. South is Mực. North is Nhung.
DG_06 | {OK} | Nó cần cái tên, không cần cái mạng. Tao không dám. | It needs the name, not a life. I never dared.
DG_08 | {D} | Bố. | Dad.
DG_09 | {D} | ... Mẹ. Hai tấm ảnh trong rạp cưới. | ... Mum. The two photographs in the tent.
DG_10 | {D} | Chữ này là CỐNG. Chữ viết trên mâm lễ đem nộp. | This character is CỐNG. Tribute. It's what they write on an offering.
DG_13 | {D} | Góc Đông là... | East is...
DG_14 | {D} | Góc Tây là... | West is...
DG_15 | {D} | Góc Nam là... | South is...
DG_16 | {D} | Góc Bắc là... | North is...
DG_V | {D} | Vằn. | Vằn.
DG_T | {D} | Tro. | Tro.
DG_M | {D} | Mực. | Mực.
DG_N | {D} | Nhung. | Nhung.
DG_20 | {OK} | Đông Vằn. Tây Tro. Nam Mực. Bắc Nhung. | East Vằn. West Tro. South Mực. North Nhung.
DG_21 | {D} | Tôi là cháu nội cụ Tạ Khảm. Người đổi chữ là ông tôi. | I am the grandson of Tạ Khảm. The man who changed the word was my grandfather.
DG_22 | {D} | Người đứng ra là tôi. | The one who stands up for it is me.
DT_01 | {T} | Đi về phía ánh đỏ | Walk towards the red light
DT_02 | {T} | Vào rạp | Go into the tent
DT_04 | {T} | Xem hai tấm ảnh trên bàn dài | Look at the two photographs on the long table
DT_07 | {T} | Tìm chỗ mẹ viết thư: buồng bố mẹ | Find where Mum wrote: the parents' room
DT_10 | {T} | Xem cái nôi ở buồng chị Thắm | Look at the cradle in Thắm's room
DT_11 | {T} | Ra bàn, chỗ mẹ ngồi viết | Go to the table where she wrote
DT_12 | {T} | So hai lá thư | Compare the two letters
DT_13 | {T} | Đi theo vết cào | Follow the claw marks
DS_02 | {S} | [Tiếng cả làng ăn cỗ] | [A whole village at a feast]
DS_05 | {S} | [Bước chân mềm và nặng, giữa hai hàng bàn] | [Soft, heavy steps between the tables]
DS_06 | {S} | [Tiếng hét] | [A scream]
DS_08 | {S} | [Tiếng cào chạy trong vách] | [Claws running inside the wall]
DS_09 | {S} | [Một con gì nhỏ chạy theo, kéo cái đuôi quá ngắn] | [Something small runs after you, dragging a tail too short]
DN_01 | {OK} | Ngày xưa, chuột muốn cưới thì phải qua cửa mèo. | Long ago, a rat who wanted to marry had to pass the cat's door.
DN_02 | {OK} | Sáu món lễ. Mèo nhận, rồi mèo cho đi. Mèo no thì lúa còn. | Six gifts. The cat took them and let the wedding pass. A fed cat, and the rice stood.
DN_03 | {OK} | Làng mình gọi thế là THỜ. Bốn con mèo, bốn góc làng. | Our village called that HONOURING. Four cats, four corners.
DN_04 | {D} | Mình đang mơ. Mình biết là mình đang mơ. | I'm dreaming. I know I'm dreaming.
DN_05 | {D} | Có con gì đi trong lúa. To bằng con bò. | Something is walking in the rice. As big as a cow.
DN_06 | {D} | Cả làng. Cả làng quay lại nhìn mình. | The whole village. The whole village is looking at me.
DN_07 | {D} | Bóng mèo. Cả trăm cái bóng. Mà chẳng có con mèo nào. | Cat shadows. Hundreds of them. And not one cat.
DY_01 | {D} | Có người đi... trên đầu mình. | People are walking... over my head.
DY_02 | {D} | Cái cột buộc vải đỏ. Mình đi qua nó rồi mà. | The pole with the red rag. I've already passed it.
DY_03 | {D} | Cột nào cũng buộc vải đỏ. | Every pole has a red rag now.
DM_01 | {TI} | Lối ra đây này. Viết lại đi. Y như trên bảng. | This is the way out. Write it again. Just like on the blackboard.
DM_02 | {D} | Chữ cô bắt viết ấy. Nét đầu: trên xuống, chếch sang trái. | The word Miss made me write. First stroke: down, leaning left.
DM_03 | {D} | Xong một chữ. Còn một chữ. | One character done. One to go.
DM_04 | {D} | Nghênh. Hôn. ... "Đón dâu". Mình vừa viết thiệp mời cho họ. | Welcome. Wedding. ... "Fetch the bride." I've just written their invitation for them.
DM_05 | {TI} | Sai nét rồi! Quay lại chỗ hết phấn. Tìm bàn tay trắng! | Wrong stroke! Back to where the chalk stops. Find the white hand!
DM_06 | {D} | Lại chỗ cũ. Mình đi sai nét. | The same place again. I took the wrong stroke.
DN_08 | {D} | Ảnh thờ. ... Bố. Mẹ. | Pictures for the dead. ... Dad. Mum.
DN_09 | {D} | Đặt giữa mâm lễ. Như một món. | Set out among the gifts. Like one of them.
DN_10 | {D} | Nó theo mình ra khỏi giấc mơ. | It followed me out of the dream.
DN_11 | {D} | Then cửa rút hết rồi. Ai rút? | Every bar has been pulled out. Who did that?
DN_12 | {D} | Còn cửa trước! | The front door!
DN_13 | {D} | Nó lên mái. | It's on the roof.
DN_14 | {ME} | Cái hòm của ông. Ông giấu cái gì mà mấy chục năm anh không dám mở? | Your father's chest. What did he hide, that you haven't dared open it all these years?
DN_15 | {ME} | Mẹ đừng đặt tên cho nó vội. Chưa có tên thì sổ chưa tính. | Don't name him yet. No name, and the book doesn't count him.
DN_16 | {D} | Con chuột cụt đuôi. Nó ngồi canh thằng bé. | The rat with half a tail. It's guarding the baby.
DN_17 | {D} | Mèo mướp. Ba chân. ... Nó viết bằng nét chữ của mẹ. | A tabby. Three legs. ... It writes in Mum's hand.
DN_18 | {ME} | "Dũng ơi, về với mẹ. Mang theo cái gì của ông nội." | "Dũng, come home to Mum. Bring something of Grandfather's."
DN_19 | {OK} | Năm ấy mất mùa. Họ bảo tao: mèo ăn mất lộc. | That year the harvest failed. They told me: the cats have eaten our luck.
DN_20 | {OK} | Tao chỉ thêm mấy nét. THỜ thành TRẤN. | I only added a few strokes. HONOUR became BURY.
DN_30 | {D} | Then cài thì nó không vào được. Nó đi vòng tìm chỗ khác. | With the bar in, it can't get through. It's going round to find another way.
DN_31 | {D} | Con này có vằn. | This one has stripes.
DN_32 | {D} | Con này đen như mực. | This one is black as ink.
DN_33 | {D} | Con này xám như tro bếp. | This one is grey as ash.
DN_34 | {D} | Lông con này mượt, óng như nhung. | This one's coat shines like velvet.
DN_35 | {D} | Không có ai. ... Không. Phải nhắm mắt mới biết. | Nobody there. ... No. I have to shut my eyes to know.
DN_36 | {CA} | Bốn đứa nó về được rồi. | The four of them can go home now.
DN_37 | {CA} | Còn tao. Chín mươi chín món rồi. Thiếu một. Ai đứng ra? | But not me. I have ninety-nine gifts. One is missing. Who stands up for it?
DN_38 | {CA} | Tên? | Name?
DN_39 | {D} | Tạ Văn Dũng. | Tạ Văn Dũng.
DN_40 | {CA} | Tự mày nói đấy nhé. | You said it yourself.
DN_41 | {CO} | Nó tưởng mẹ nó gọi nó về. | He thinks his mother called him home.
DN_42 | {CO} | Thư ấy là tao đưa. | I carried that letter.
DT_27 | {T} | Xong trước khi nó tới nơi | Be done before it reaches you
DN_22 | {D} | Ai viết phấn lên cột. "Tới năm. Lùi hai. Tới bốn. Đếm người." | Chalk on the pole. "Forward five. Back two. Forward four. Count the people."
DN_23 | {D} | Đường này làm gì có ai mà đếm. | There's nobody on this road to count.
DN_24 | {D} | ... Có. Họ đứng cạnh cột. | ... There is. They stand by the poles.
DN_25 | {D} | Lùi hai người. Đi giật lùi. Người ấy đang đi theo mình. | Back two. Walking backwards. That one is coming after me.
DN_26 | {D} | Tới bốn. ... Có đứa không phải người. | Forward four. ... One of them isn't a person.
DN_27 | {D} | Đếm sai rồi. | I counted wrong.
DN_28 | {D} | Mình quay lưng lại với họ. Không được quay lưng. | I turned my back on them. I mustn't.
DN_29 | {D} | Cổng. Lúc nãy chỗ này làm gì có cổng. | A gate. There was no gate here before.
DB_03 | {D} | ... Không có ai. Canh còn bốc khói. | ... There's nobody. The soup is still steaming.
DB_04 | {ME} | Dũng ơi. Nhà mình ngồi cuối rạp. | Dũng, love. We're sitting at the far end.
DB_07 | {D} | Họ ở đây. Đông kín. Mở mắt thì không thấy. | They're here. Every seat. With my eyes open I can't see them.
DB_08 | {D} | Họ nhìn mình. Đừng nhúc nhích. | They're looking at me. Don't move.
DB_10 | {D} | Bàn này năm cái bát. ... Có tên mình. | Five bowls at this table. ... And my name.
DB_13 | {ME} | Ngồi xuống đi con. Thiếu mỗi con thôi. | Sit down, love. You're the only one missing.
DB_15 | {TI} | Anh đừng ngồi. | Don't sit down.
DB_16 | {D} | Chín mươi chín người. Và một cái ghế. | Ninety-nine people. And one chair.
DB_17 | {D} | Nến cưới. Tắt đi thì không cưới xin gì nữa. | The wedding candles. Put them out, and there's no wedding.
DC_12 | {D} | Im hết rồi. Cái gì ở sau lưng mình? | It's all gone quiet. What is behind me?
DT_22 | {T} | Tới người thứ 5, chạm vào cột | Forward to the 5th person, touch the pole
DT_23 | {T} | Đi giật lùi 2 người, chạm vào cột | Walk backwards past 2 people, touch the pole
DT_24 | {T} | Tới người thứ 4. Chuột không tính | Forward to the 4th person. Rats do not count
DT_25 | {T} | Tìm bàn có tên mình | Find the table with your name
DT_26 | {T} | Thổi tắt hai cây nến trên bàn thờ | Blow out the two candles on the altar
DN_21 | {D} | Nó vào rồi. Gọi tên. Ông bảo nó cần cái tên. | It's inside. The names. Grandfather said it wants the names.
DT_20 | {T} | Cài then chỗ nó đang cào | Bar the place where it scratches
DT_21 | {T} | Gọi tên bốn con mèo ở bốn góc nhà | Name the four cats at the four corners of the room
DS_10 | {S} | [Tiếng gừ rất trầm, trong lúa] | [A very deep purr, in the rice]
DL_01 | {C} | CHƯƠNG BA | CHAPTER THREE
DL_02 | {C} | Con Chuột Đuôi Cụt | The Rat With Half a Tail
"""
N = [[x.strip() for x in l.split(" | ")] for l in U.strip().splitlines()]; assert all(len(n) == 4 for n in N), [n for n in N if len(n) != 4]; assert len({n[0] for n in N}) == len(N)
w = csv.writer(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "chapter2_script.csv"), "w", encoding="utf-8-sig", newline="")); w.writerow(["id", "speaker", "vi", "en", "voice_file"]); [w.writerow([i, s, v, e, "" if s.startswith("[") else i + ".mp3"]) for i, s, v, e in N]; print(len(N), "lines of Chapter 2")
