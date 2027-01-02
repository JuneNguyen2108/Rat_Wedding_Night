"""The lines of Chapter 3 -> docs/chapter3_script.csv, the recording sheet. Then run tools/make_text.py."""
import csv, os
CO, LU, TX, MO, BN, ME, CA, C2, D, SE = "Cộc", "Lụa", "Tổng Xám", "Lão Mót / Old Mót", "Bà nội / Grandmother", "Mẹ / Mother", "Mèo ba chân / The three-legged cat", "Mèo già / The old cat", "Dũng", "Bầy chuột / The rats"
T, S, C = "[việc / task]", "[tiếng / sound]", "[thẻ / card]"
U = f"""
R1_01 | {CO} | Thư ấy là tao đưa. Nên chuyện này phải kể từ tao. | I carried that letter. So this has to be told by me.
R1_02 | {CO} | Hốc gỗ mục dưới bàn thờ nhà họ Tạ. Tao ở đây bảy mùa lúa. | A rotten hollow under the altar of the Tạ. I have lived here seven harvests.
R1_03 | {CO} | Cái bẫy trong bếp. Nó lấy của tao nửa cái đuôi. | The trap in the kitchen. It took half my tail.
R1_04 | {CO} | Cúc áo của bà cụ. Bà đánh rơi. Tao giữ hộ. | The old woman's button. She dropped it. I'm keeping it for her.
R1_05 | {CO} | Mắt chuột kém lắm. Nhắm lại thì rõ hơn: mùi không biết nói dối. | A rat's eyes are poor. Shut them and it is clearer: smells can't lie.
R1_06 | {CO} | Mùi cơm. Cũ rồi. Nhưng vẫn là mùi cơm. | Rice. Old. But still rice.
R1_07 | {BN} | Ăn đi, Cộc. Bà để phần cho mày đấy. | Eat up, Cộc. I kept some for you.
R1_08 | {CO} | Đêm nào bà cũng nói một câu ấy. Tao không hiểu tiếng người. Nhưng tao biết câu ấy là nói với tao. | Every night she said the same thing. I don't know people's talk. But I knew it was said to me.
R1_09 | {ME} | Con ăn cá đi. Mẹ ăn đầu quen rồi. | You have the fish. I'm used to the head.
R1_10 | {CO} | Họ gắp cho nhau. Lụa thích nhất chỗ này. Dưới làng tao chẳng ai làm thế. | They put food in each other's bowls. Lụa liked that best. In my village nobody does it.
R1_11 | {CO} | Chỗ này là người mẹ. Khóc không ra tiếng. Một tay bịt miệng, một tay viết. | This one is the mother. Crying without a sound. One hand over her mouth, the other writing.
R1_12 | {CO} | Bát không. Bảy đêm nay không ai đặt cơm nữa. Nhà này không còn ai. | Empty. Nobody has set out rice for seven nights. There is no one left in this house.
R1_13 | {CO} | Tao nợ nhà này hai nghìn bát cơm. Chuột không có từ nào để nói thế, nên tao nói bằng tiếng người: nợ. | I owe this house two thousand bowls of rice. Rats have no word for that, so I use theirs: a debt.
R1_14 | {CO} | Đuôi đập đất. Lý trưởng gọi cả làng. | Tails on the ground. The headman is calling the village.
R2_01 | {SE} | Thằng cụt kìa. Đứng xa ra, xui lây. | There's the stump. Keep off, it's catching.
R2_02 | {SE} | Đi trước đi. Hầu thì đi trước. Lỡ có bẫy. | You go first. Servants go first. In case of traps.
R2_03 | {TX} | Đụn Rạ ba trăm bốn mươi hộ. Nghe ta nói. | Đụn Rạ, three hundred and forty homes. Hear me.
R2_04 | {TX} | Con Lụa nhà ta gả về Mễ Thượng. Cưới đêm rằm, trước cửa đình. Ai thuận thì đập đuôi. | My Lụa marries into Mễ Thượng. The wedding is on the night of the full moon, before the temple. Whoever agrees, beat your tail.
R2_05 | {CO} | Đuôi tao không chạm đất. | My tail doesn't reach the ground.
R2_06 | {TX} | Thiếu một tiếng. | One beat is missing.
R2_07 | {TX} | Thằng cụt ở lại. Còn đâu về hang. | The stump stays. The rest of you, home.
R2_08 | {TX} | Mèo đòi sáu món lễ. Cá chép. Gà trống. Lọng đỏ. Kèn trống. Hai nén hương chưa thắp của một nhà không còn người. | The cat wants six gifts. Carp. A rooster. A red parasol. Horns and drums. Two unlit sticks of incense from a house with no one left in it.
R2_09 | {TX} | Và mực pha máu. Để viết một cái tên. | And ink mixed with blood. To write one name.
R2_10 | {CO} | Cưới chuột thì cần gì mực? | What does a rat wedding want with ink?
R2_11 | {TX} | Nó đưa danh sách trước khi ta nghĩ đến chuyện gả con. Họ Mốc hỏi lại nó một câu. Bảy mươi hai mạng. Nó không ăn con nào. Nó chỉ xếp thành hàng. | It sent the list before I had thought of a wedding. The Mốc family asked it one question. Seventy-two of them. It ate none. It only laid them in a row.
R2_12 | {TX} | Mày biết nhà người. Mày đi. | You know the people's houses. You go.
R2_13 | {CO} | Lão Mót giữ sổ. Lão mù, nhưng lão nhớ hết. | Old Mót keeps the book. He's blind, but he remembers everything.
R2_14 | {MO} | Cộc đấy à? Nghe bước là biết. Ba chân đều, một chân vội. | Is that Cộc? I know the step. Three feet steady, one in a hurry.
R2_15 | {MO} | Chép để vượt cửa. Gà để gọi canh. Hương để dẫn đường. Vải đỏ để che mặt. Kèn trống để giữ nhịp. | Carp to leap the gate. A rooster to call the hour. Incense to show the way. Red cloth to cover the face. Horns and drums to keep the beat.
R2_16 | {MO} | Đấy không phải lễ cưới, con ạ. Đấy là lễ gọi hồn. | That is no wedding, child. That is how you call back the dead.
R2_17 | {CO} | Nó gọi ai? | Who is it calling?
R2_18 | {MO} | Gọi ai thì phải viết tên người ấy. Cô dâu chú rể chỉ là sợi dây. Tìm cái tên đi. | Whoever it is, the name must be written. Bride and groom are only the rope. Find the name.
R2_28 | {CO} | Kho thóc. Lão không ở ngách này. | The store of rice. He isn't down this tunnel.
R2_29 | {MO} | Về lối này, ngắn hơn. Ta lấp lại, kẻo nó thò tay vào. | Go back this way, it's shorter. I keep it shut, or its paw would come in.
R2_19 | {CO} | Mùi Lụa. Mùi vỏ trứng với lá khô. | Lụa. Eggshell and dry leaves.
R2_20 | {LU} | Bảy hạt. Mỗi đêm mày để lại một hạt, tao chẳng ăn hạt nào. | Seven grains. You left me one every night, and I haven't eaten a single one.
R2_21 | {CO} | Lễ gọi hồn đấy. Mày với nó là sợi dây. Dây thì đứt. | It's to call the dead. You and he are the rope. Ropes break.
R2_22 | {CO} | Đừng cưới. | Don't marry.
R2_23 | {CO} | Đi với tao. Lên nhà người mà ở. | Come with me. We'll live up in the house.
R2_24 | {CO} | (Không nói gì) | (Say nothing)
R2_25 | {LU} | Tao không cưới thì nó xếp cả làng thành hàng. Ba trăm bốn mươi hộ. | If I don't, it lays the whole village in a row. Three hundred and forty homes.
R2_26 | {LU} | Tao cưới. Còn mày tìm cho ra nó gọi ai về. Còn sáu đêm. | I'll marry. And you find out who it is calling home. Six nights left.
R2_27 | {LU} | Ở trên ấy họ gắp cho nhau, nhỉ. | Up there they feed each other, don't they.
R3_01 | {CO} | Hương của một nhà không còn người. Lý trưởng không biết nhà ai. Tao biết. | Incense from a house with no one left. The headman doesn't know whose. I do.
R3_02 | {CO} | Bà ơi, cháu xin hai nén. Cháu trả sau. | Granny, I'm taking two. I'll pay you back.
R3_03 | {CO} | Cái bát... | The bowl...
R3_04 | {CO} | Nó ở ngoài cửa. | It's at the door.
R3_05 | {CO} | Nó rút tay rồi. | It's pulled back.
R3_06 | {CA} | Nửa cái đuôi. Ta nhớ mùi mày. | Half a tail. I remember your smell.
R3_07 | {CA} | Mày là đứa đưa thư. Đưa tốt lắm. Nó đọc rồi. Nó đang về. | You are the one who carried the letter. Well carried. He has read it. He is coming.
R3_08 | {CO} | Thư... Thư nào? | Letter... What letter?
R4_01 | {TX} | Đêm đi, đừng để ướt. Ra phố huyện, có cái hộp vàng trên cột. Nhét vào khe. | Go by night and keep it dry. In the town there is a yellow box on a pole. Push it through the slot.
R4_02 | {CO} | Cái này là gì ạ? | What is it?
R4_03 | {TX} | Ta không biết. Nó đưa xuống. Nó bảo gửi thì làng được yên. | I don't know. It was handed down. Send it, they said, and the village will be left alone.
R4_04 | {CO} | Nước! | Water!
R4_05 | {CO} | Cống này cụt. | This one is blocked.
R4_10 | {CO} | Lại ra chỗ cũ. Hai miệng này là một. | The same place again. These two mouths are one.
R4_06 | {CO} | Hộp vàng. Cao thế. | The yellow box. So high.
R4_07 | {CO} | Mùi mực. Mùi máu. Mùi tro hương. | Ink. Blood. Incense ash.
R4_08 | {CO} | Và mùi gầm bàn thờ nhà họ Tạ. Mùi nhà tao. Sao tao không hỏi? | And the space under the Tạ altar. The smell of my own home. Why didn't I ask?
R4_09 | {CO} | Chưa con chuột nào trèo lên được đây. Đêm ấy tao tự hào lắm. | No rat had ever climbed this high. I was so proud that night.
R5_01 | {CO} | Trên nóc đình có hai con. Mèo nói gì tao không hiểu. Nhưng loài nào đếm cũng một nhịp. | There are two of them on the temple roof. I don't understand cat. But every creature counts to the same beat.
R5_02 | {C2} | Chín mươi sáu. Chín mươi bảy. Chín mươi tám. Chín mươi chín. | Ninety-six. Ninety-seven. Ninety-eight. Ninety-nine.
R5_03 | {CA} | Thiếu một. | One short.
R5_04 | {C2} | Món cuối không lấy được. Nó phải tự đưa. | The last one can't be taken. It has to be given.
R5_05 | {CA} | Nó sẽ tự đưa. Ta viết bằng chữ của mẹ nó. | He will give it. I wrote in his mother's hand.
R5_06 | {C2} | Nó tên gì? | What is he called?
R5_07 | {CA} | Dũng. | Dũng.
R5_08 | {CO} | Dũng. ... Cái tiếng bà mẹ gọi vọng ra sân mỗi bữa cơm. | Dũng. ... The sound his mother called across the yard at every meal.
R5_09 | {CO} | Nhà không còn người... Còn một đứa. Tao vừa gọi nó về. | A house with no one left... There is one left. And I have just called him home.
R5_10 | {C2} | Dưới ngói có chuột. | There is a rat under the tiles.
R6_01 | {CO} | Đêm mười bốn. Tập rước lần cuối. Kiệu hoa đi ngang cổng nhà họ Tạ. Và đèn trong nhà có sáng. | The fourteenth night. The last rehearsal. The bride passes the gate of the Tạ. And there is a light in the house.
R6_02 | {LU} | Mày tìm ra chưa? Nó gọi ai? | Did you find out? Who is it calling?
R6_03 | {CO} | Đứa cuối cùng của nhà cho tao ăn. | The last one of the house that fed me.
R6_04 | {CO} | Người đi đưa thư là tao. | The one who carried the letter was me.
R6_05 | {CO} | Mày đừng đi nữa. | Don't go any further.
R6_06 | {LU} | Thế thì đứng đây làm gì? Đi mà trả. | Then what are you standing here for? Go and pay.
R6_07 | {D} | Tạ Văn Dũng. | Tạ Văn Dũng.
R6_08 | {CO} | Đừng nói tên! Đừng... | Don't say your name! Don't...
R6_09 | {CO} | Thả nó ra! | Let him go!
R6_10 | {CO} | Rách rồi! | It's tearing!
R6_11 | {CA} | Lại nửa cái đuôi. | Half a tail again.
R6_12 | {CA} | Trăm con chôn ở đây. Chín mươi chín đứa có người nhớ tên. Còn một đứa chết khi chưa ai kịp đặt tên. Ta mượn cho nó cái tên này. | A hundred are buried here. Ninety-nine had somebody who remembered a name. One died before anyone had named it. I am borrowing this name for that one.
R6_13 | {D} | ... Cộc? | ... Cộc?
R6_14 | {D} | Bà hay để phần cơm cho mày. Bà gọi mày là Cộc. | Gran used to keep rice for you. She called you Cộc.
R6_15 | {CO} | Nó gọi tao. Người lớn gọi tên tao. | He called me. One of the big ones called me by name.
R6_16 | {CO} | Lấy tên tao đi. Tao cũng có một cái. | Take mine. I have one too.
R6_17 | {CO} | Tên nó có người đang gọi. Đừng lấy. | Somebody still calls him by that name. Don't take it.
R6_18 | {CO} | Nó không nợ gì. Tao nợ. | He owes nothing. I do.
R6_19 | {CA} | Tên người ta đặt cho lúc mời ăn. ... Ta không nỡ xoá. | A name given with food. ... I haven't the heart to wipe that out.
R6_20 | {CA} | Mày về đi. Nó thì không. Gà gáy canh năm đêm mai mới mở cửa. Từ giờ đến đó, muốn đòi nó thì tìm cho ra tên đứa thứ một trăm. | You may go. He may not. The gate opens at the fifth watch of tomorrow night. If you want him back before then, find the name of the hundredth.
R6_21 | {CO} | Tao còn nửa cái đuôi, một mảnh áo, và một cái tên. | I have half a tail, a piece of his shirt, and a name.
R6_22 | {CO} | Mà đứa thứ một trăm là mèo. Thì phải đi hỏi mèo. | And the hundredth is a cat. So it's the cats I'll have to ask.
RT_01 | {T} | Theo mùi cơm | Follow the smell of rice
RT_02 | {T} | Tìm ba chỗ mùi còn nhớ người | Find three places where the smell remembers people
RT_03 | {T} | Trèo lên bàn thờ xem bát cơm | Climb the altar and look at the bowl
RT_04 | {T} | Về làng, lại gần bệ đá | Go to the village, up to the stone seat
RT_05 | {T} | Hỏi lão Mót trong hầm cụt | Ask old Mót in the blind tunnel
RT_06 | {T} | Tìm Lụa | Find Lụa
RT_07 | {T} | Lấy hai nén hương trên bàn thờ | Take two sticks from the altar
RT_08 | {T} | Về hốc! | To the hollow!
RT_09 | {T} | Tránh bàn tay | Keep away from the paw
RT_10 | {T} | Mang thư qua cống ngầm ra phố huyện | Carry the letter through the drains to the town
RT_11 | {T} | Trèo lên hộp thư vàng | Climb to the yellow box
RT_12 | {T} | Nghe ở ba chỗ ngói hở | Listen at three gaps in the tiles
RT_13 | {T} | CHẠY! | RUN!
RT_14 | {T} | Đuổi theo, cắn đứt dải vải đỏ | Catch up and bite through the red cloth
RL_01 | {C} | HẾT CHƯƠNG BA | END OF CHAPTER THREE
RL_02 | {C} | Chương Bốn: Đứa Thứ Một Trăm | Chapter Four: The Hundredth
RS_01 | {S} | [Ba trăm cái đuôi cùng đập xuống đất] | [Three hundred tails strike the ground together]
RS_02 | {S} | [Nước dồn tới trong cống] | [Water coming down the drain]
"""
N = [[x.strip() for x in l.split(" | ")] for l in U.strip().splitlines()]; assert all(len(n) == 4 for n in N), [n for n in N if len(n) != 4]; assert len({n[0] for n in N}) == len(N)
w = csv.writer(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs", "chapter3_script.csv"), "w", encoding="utf-8-sig", newline="")); w.writerow(["id", "speaker", "vi", "en", "voice_file"]); [w.writerow([i, s, v, e, "" if s.startswith("[") else i + ".mp3"]) for i, s, v, e in N]; print(len(N), "lines of Chapter 3")
