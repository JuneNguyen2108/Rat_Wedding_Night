"""The lines of Chapter 2 -> docs/chapter2_script.csv, the recording sheet. Then run tools/make_text.py."""
import csv, os
D, OK, TI, ME, BN = "Dũng", "Ông nội / Grandfather", "Tí", "Mẹ / Mother", "Bà nội / Grandmother"
T, S, C, TH = "[việc / task]", "[tiếng / sound]", "[thẻ / card]", "Thư / Letter"
U = f"""
DA_01 | {D} | Mình đang mơ. Mình biết là mình đang mơ. | I'm dreaming. I know that I'm dreaming.
DA_02 | {BN} | Mơ mở mắt là đứng ở cửa, một chân bên này, một chân bên kia. Cẩn thận câu mình nói. | A dream with open eyes is standing in a doorway, one foot on each side. Mind what you say there.
DA_03 | {D} | Con chào ông bà. | Good evening, Grandpa. Grandma.
DA_04 | {D} | ... Không có tiếng vang. Như nói vào trong chum. | ... No echo. Like talking into a jar.
DA_05 | {D} | Đi mãi mà nó không gần lại. | I keep walking and it never gets closer.
DA_06 | {BN} | Mắt mở thì nó chạy. Nhắm lại mà đi, con. | It runs from open eyes. Shut them and walk, child.
DA_07 | {D} | ... Gần hơn rồi. | ... It's closer.
DA_08 | {D} | Con bù nhìn này lúc nãy đứng ngoài ruộng. | That scarecrow was out in the paddy a moment ago.
DA_09 | {D} | Có tiếng chân đi cùng mình. Mở mắt thì hết. | Feet, walking with me. When I look, they stop.
DA_10 | {D} | Sáu con. Đứng chắn ngang đường. | Six of them. Right across the road.
DA_11 | {BN} | Con nhìn thì chúng nó đứng chắn. Con không nhìn thì chúng nó tránh. | Look, and they block your way. Do not look, and they step aside.
DA_12 | {TI} | Đừng mở mắt. | Don't open your eyes.
DB_01 | {D} | Có người. Cả làng đang ở đây. | People. The whole village is here.
DB_02 | {D} | Mẹ ơi! Con... | Mum! I'm...
DB_03 | {D} | ... Không có ai. Canh còn bốc khói. | ... There's nobody. The soup is still steaming.
DB_04 | {ME} | Dũng ơi. Vào đây con. | Dũng, love. Over here.
DB_05 | {D} | Mẹ? Mẹ ở đâu? | Mum? Where are you?
DB_06 | {ME} | Nhà mình ngồi cuối rạp. | We're sitting at the far end.
DB_07 | {D} | Họ ở đây. Đông kín. Chỉ là mở mắt thì mình không thấy. | They're here. Every seat. I just can't see them with my eyes open.
DB_08 | {D} | Sao im thế? | Why did it go quiet?
DB_09 | {D} | Một cái ghế trống. ... Người ấy đâu? | One chair was empty. ... Where did that one go?
DB_10 | {D} | Bàn này năm cái bát. ... Có tên mình. | Five bowls at this table. ... And my name.
DB_11 | {ME} | Mẹ gõ cửa mãi mà con không mở. | I knocked and knocked, and you wouldn't open.
DB_12 | {ME} | Con mở cửa cho mẹ rồi mà. Vào đây. | You did open the door for me. Come in.
DB_13 | {ME} | Ngồi xuống đi con. Thiếu mỗi con thôi. | Sit down, love. You're the only one missing.
DB_14 | {TI} | Lúc nãy anh quay đầu. Nó biết mặt anh rồi. | You turned round before. It knows your face now.
DB_15 | {TI} | Anh đừng ngồi. | Don't sit down.
DB_16 | {D} | Chín mươi chín người. Và một cái ghế. | Ninety-nine people. And one chair.
DC_01 | {D} | Hai tấm ảnh thờ. Kính lóa, không thấy mặt. | Two funeral photographs. The glass throws the light back. I can't see the faces.
DC_02 | {TI} | Đừng có quay đầu lại. | Don't turn round.
DC_03 | {D} | Ai đấy? | Who's there?
DC_04 | {TI} | Đừng nói. Nó nghe tiếng. | Don't talk. It can hear.
DC_05 | {TI} | Nhắm mắt. Đếm đến mười. Rồi dậy đi. | Shut your eyes. Count to ten. Then wake up.
DC_06 | {D} | Một. ... Hai. ... Ba. | One. ... Two. ... Three.
DC_07 | {D} | Bốn. ... Năm. ... Sáu. | Four. ... Five. ... Six.
DC_08 | {ME} | Mở mắt ra con. Mẹ đứng ngay đây này. | Open your eyes, love. I'm standing right here.
DC_09 | {D} | Bảy. ... Tám. ... Chín. | Seven. ... Eight. ... Nine.
DC_10 | {D} | Mười. | Ten.
DC_11 | {TI} | CHẠY! | RUN!
DC_12 | {D} | Lại vải! Đâu cũng là vải! | More cloth! It's all cloth!
DD_01 | {D} | ... Mình vừa hét à? | ... Was that me screaming?
DD_02 | {D} | Gần sáng rồi. Mình phải ra khỏi làng này. Ngay bây giờ. | It's almost morning. I have to get out of this village. Right now.
DD_03 | {D} | Then rút ra rồi. Dựng vào vách, ngay ngắn. Mình có rút đâu. | The bar is out. Leaning on the wall, nice and neat. I never took it out.
DD_04 | {D} | Không nhích. | It won't budge.
DD_05 | {D} | Không phải khóa. Mình kéo thì nó kéo lại. | That's not a lock. When I pull, it pulls back.
DD_06 | {BN} | Mở mắt không thấy thì nhắm lại. | What open eyes can't see, shut ones can.
DD_07 | {D} | ... Nó to bằng cả cái cửa. | ... It's as big as the door.
DD_08 | {D} | Cửa sổ. Lấy con dao rựa. | The window. I need the big knife.
DD_09 | {D} | Được một lỗ rồi. | That's a hole.
DD_10 | {D} | Sân vẫn là sân. Có gì chắn cửa đâu. | Just the yard. There's nothing against the door.
DD_11 | {D} | Giấy điều. Mực còn ướt. Cạy như cạy vào đá. | Red paper. The ink is wet. It's like scratching at stone.
DD_12 | {D} | Không ra được bằng sức. ... Mẹ viết thư cho mình. Mẹ viết ở đâu? | I can't force my way out. ... Mum wrote to me. Where did she write?
DE_01 | {D} | Hộp bánh dưới gầm giường. Mẹ cất giấy tờ ở đây. | The biscuit tin under the bed. She keeps her papers in it.
DE_02 | {D} | Mười bốn lá. Đều đề tên mình. Không lá nào gửi. | Fourteen letters. All to me. None of them sent.
DE_03 | {TH} | Làng mình có chuyện. Cái Thắm nó sắp sinh mà mẹ không dám cho nó ra khỏi cửa. | Something is wrong in the village. Thắm is due soon and I daren't let her out of the door.
DE_04 | {TH} | Đêm trước mèo ngồi kín bờ tường, không con nào kêu. | The night before, cats sat all along the wall. Not one made a sound.
DE_05 | {TH} | Mẹ hỏi thì bố con bảo: "Chúng nó đòi." | I asked your father, and he said: "They want what they're owed."
DE_06 | {D} | Bờ tường. ... Nhìn qua cái lỗ xem. | The wall. ... Let me look through the hole.
DE_07 | {D} | Mở mắt thì sân trống. | With my eyes open the yard is empty.
DE_08 | {D} | Kín bờ tường. Con nào cũng nhìn vào nhà mình. | All along the wall. Every one of them staring at our house.
DE_09 | {TH} | Mẹ lên gác xép lấy cái hòm của ông nội. Bố con đánh mẹ. Bố con chưa bao giờ đánh mẹ. | I went up to the loft for your grandfather's chest. Your father hit me. He has never hit me.
DE_10 | {TH} | Bố con vừa đánh vừa khóc: "Bà để nó yên, nó đi rồi." | He hit me and he wept: "Leave it be, woman. It's gone."
DE_11 | {D} | Trên gác xép. Ngay trên đầu mình. | In the loft. Right above my head.
DE_12 | {D} | Bố... Bố đang khóc. | Dad... He's crying.
DE_13 | {OK} | Khảm bất hiếu. Khảm đã đổi chữ. Khảm xin đứng ra, nhưng Khảm chết trước mất rồi. | Khảm has failed his fathers. Khảm changed the word. Khảm would stand up for it, but Khảm will be dead by then.
DE_14 | {OK} | Sổ thiếu một tên thì lễ hụt. Thừa một tên thì lễ hỏng. | One name too few and the rite falls short. One too many and it is spoiled.
DE_15 | {TH} | Cái Thắm sinh rồi. Con trai. Mẹ chưa dám đặt tên. | Thắm has had the baby. A boy. I daren't name him yet.
DE_16 | {TH} | Trẻ con chưa có tên thì chưa tính nhân khẩu. Mẹ để thế là có ý của mẹ. | A child with no name is not counted. I have my reasons for leaving it so.
DE_17 | {D} | Cái nôi ở buồng chị Thắm. | The cradle in Thắm's room.
DE_18 | {D} | Có con mèo đứng canh cái nôi. ... Đuôi nó cụt một nửa. | A cat, watching over the cradle. ... Half its tail is gone.
DE_19 | {TH} | Ai qua cầu đá rồi cũng thấy mình lại đứng ở cổng. | Whoever crosses the stone bridge finds himself back at the gate.
DE_20 | {TH} | Nhà mình chỉ còn mẹ với | There is only me left in the house and
DE_21 | {D} | Với ai? ... Mẹ ngồi viết ở bàn này. | And who? ... She sat at this table to write.
DE_22 | {ME} | Đừng đọc nữa con. Nó đọc cùng con đấy. | Stop reading, love. It is reading with you.
DF_01 | {D} | Lá thứ mười bốn. Giống hệt lá mình nhận ở Hà Nội. | Letter fourteen. It's the one I got in Hanoi.
DF_02 | {D} | Khớp từng nét. Có người đã đồ lại. | Every stroke fits. Somebody traced it.
DF_03 | {D} | Lá này ký "Mẹ". Lá của mình thêm một dòng, mực khác: "Mang theo cái gì của ông nội." | Mum signed this one. Mine has an extra line in different ink: "Bring something of Grandfather's."
DF_04 | {D} | Mẹ có gửi đâu. ... Vậy ai gọi mình về? | Mum never sent it. ... Then who called me home?
DF_05 | {D} | Trên vách... | On the wall...
DF_06 | {D} | Vết cào. Bốn vệt một bộ. Phải giơ đèn chiếu chéo mới thấy. | Claw marks, in fours. You only see them with the lamp held high.
DF_07 | {D} | Chỗ nào cũng có. Mà đều chạy về một phía. | They're everywhere. And they all run one way.
DF_08 | {D} | Về bàn thờ. | To the altar.
DG_01 | {D} | Ông ơi. Bà ơi. Con là Dũng. | Grandpa. Grandma. It's Dũng.
DG_02 | {D} | Con không biết gì cả. Ông bà bảo con phải làm gì? | I don't know anything. Tell me what to do.
DG_03 | {OK} | Mướp ơi tao sai. Cá chép không phải mày ăn. Cá chép là tao bán, lấy thuốc cho con tao. | Mướp, I did you wrong. You never ate the carp. I sold them, for my boy's medicine.
DG_04 | {OK} | Tao chặt chân mày để làng tin là có kẻ ăn. | I cut off your paw so the village would believe there was a thief.
DG_05 | {OK} | Bốn con kia tao chôn ở bốn góc. Đông là Vằn. Tây là Tro. Nam là Mực. Bắc là Nhung. | The other four I buried at the corners. East is Vằn. West is Tro. South is Mực. North is Nhung.
DG_06 | {OK} | Nó cần cái tên, không cần cái mạng. Tao không dám. | It needs the name, not a life. I never dared.
DG_07 | {D} | Sau ảnh bà không có chữ. Có gì kẹp vào đây. | Nothing written behind Grandma. But something is tucked in.
DG_08 | {D} | Bố. | Dad.
DG_09 | {D} | ... Mẹ. Hai tấm ảnh trong rạp cưới. | ... Mum. The two photographs in the tent.
DG_10 | {D} | Chữ này là CỐNG. Chữ viết trên mâm lễ đem nộp. | This character is CỐNG. Tribute. It's what they write on an offering.
DG_11 | {D} | Không ai gọi mình về để cứu mình cả. | Nobody called me home to save me.
DG_12 | {D} | Có cái bóng thứ hai trên vách. ... Đừng nhìn. Gọi tên. | There's a second shadow on the wall. ... Don't look. Say the names.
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
DT_03 | {T} | Tìm mẹ. Nhắm mắt để thấy họ | Find Mum. Shut your eyes to see them
DT_04 | {T} | Xem hai tấm ảnh trên bàn dài | Look at the two photographs on the long table
DT_05 | {T} | Mở cửa, ra khỏi nhà | Open the door and get out
DT_06 | {T} | Lấy dao rựa cạnh chạn, phá cửa sổ bên phải | Take the big knife by the cupboard, break the right window
DT_07 | {T} | Tìm chỗ mẹ viết thư: buồng bố mẹ | Find where Mum wrote: the parents' room
DT_08 | {T} | Nhìn ra bờ tường qua lỗ cửa sổ | Look at the yard wall through the hole
DT_09 | {T} | Trèo thang lên gác xép | Climb the ladder to the loft
DT_10 | {T} | Xem cái nôi ở buồng chị Thắm | Look at the cradle in Thắm's room
DT_11 | {T} | Ra bàn, chỗ mẹ ngồi viết | Go to the table where she wrote
DT_12 | {T} | So hai lá thư | Compare the two letters
DT_13 | {T} | Đi theo vết cào | Follow the claw marks
DT_14 | {T} | Hỏi ông bà | Ask your grandparents
DS_01 | {S} | [Nhạc cưới, xa, trong vùng đỏ] | [Wedding music, far off, in the red]
DS_02 | {S} | [Tiếng cả làng ăn cỗ] | [A whole village at a feast]
DS_03 | {S} | [Im bặt] | [Dead silence]
DS_04 | {S} | [Có tiếng kéo ghế, ngay sau lưng] | [A chair scrapes, right behind you]
DS_05 | {S} | [Bước chân mềm và nặng, giữa hai hàng bàn] | [Soft, heavy steps between the tables]
DS_06 | {S} | [Tiếng hét] | [A scream]
DS_07 | {S} | [Có cái gì rất to thở ngoài cửa] | [Something very large breathes behind the door]
DS_08 | {S} | [Tiếng cào chạy trong vách] | [Claws running inside the wall]
DS_09 | {S} | [Một con gì nhỏ chạy theo, kéo cái đuôi quá ngắn] | [Something small runs after you, dragging a tail too short]
DL_01 | {C} | CHƯƠNG BA | CHAPTER THREE
DL_02 | {C} | Con Chuột Đuôi Cụt | The Rat With Half a Tail
"""
N = [[x.strip() for x in l.split(" | ")] for l in U.strip().splitlines()]; assert all(len(n) == 4 for n in N), [n for n in N if len(n) != 4]; assert len({n[0] for n in N}) == len(N)
w = csv.writer(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "chapter2_script.csv"), "w", encoding="utf-8-sig", newline="")); w.writerow(["id", "speaker", "vi", "en", "voice_file"]); [w.writerow([i, s, v, e, "" if s.startswith("[") else i + ".mp3"]) for i, s, v, e in N]; print(len(N), "lines of Chapter 2")
