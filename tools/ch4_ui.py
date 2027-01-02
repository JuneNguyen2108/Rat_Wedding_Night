"""Names, verbs, hints and scene titles of Chapter 4 -> godot/data/ui_ch4.json (Vietnamese | English). "_k" = without a mouse, "_t" = on a telephone."""
import json, os
U = """
scenes4: Chương Bốn: Đứa Thứ Một Trăm | Chapter Four: The Hundredth
s_c4_ask: Đêm đi hỏi mèo | Ask in the night
s_c4_field: Đồng khuya vắng teo | No one in sight
s_c4_roof: Mái ướt năm bước | Five steps in the rain
s_c4_warm: Hơi ấm ngày trước | Warm once again
s_c4_gates: Trước cổng ngồi đòi | At the gates they call
s_c4_throat: Họng đá nuốt lời | The rock swallows all
s_c4_count: Đếm tới một trăm | Count to the last
s_c4_name: Một tên gọi thầm | A name from the past
n_eye: Con mắt | The eye
sit_here: Ngồi xuống | Sit down
n_gate4: Cổng nhà này | This gate
a_pounce: [E]  Vồ | [E]  Pounce
a_pounce_t: Vồ | Pounce
a_jump: [E]  Nhảy | [E]  Jump
a_jump_t: Nhảy | Jump
a_tap: [E]  Gõ móng | [E]  Tap
a_tap_t: Gõ móng | Tap
h_eye: Đi sang bên mà nhìn lại: cái nào vẫn chỉ có một mắt thì hỏi nó | Step aside and look again: ask the one that still has a single eye
h_eye2: Phím Q: nhắm mắt mà ngửi. Mùi sắt ướt dẫn tới con một mắt | Q: shut your eyes and smell. Wet iron leads to the one-eyed cat
h_eye2_t: Nút con mắt: nhắm lại mà ngửi. Mùi sắt ướt dẫn tới con một mắt | Eye button: shut them and smell. Wet iron leads to the one-eyed cat
h_ears: Phím Q: nhắm mắt, mỗi tiếng động hiện thành một vòng sáng | Q: shut your eyes, each sound becomes a ring of light
h_ears_t: Nút con mắt: nhắm lại, mỗi tiếng động hiện thành một vòng sáng | Eye button: shut them, each sound becomes a ring of light
h_field: Xoay về phía tiếng sột soạt, rồi E để vồ | Turn to the rustle, then E to pounce
h_field_t: Xoay về phía tiếng sột soạt, rồi chạm nút tay để vồ | Turn to the rustle, then touch the hand to pounce
h_snake: Nhìn vào con rắn. E để nhảy | Look at the snake. E to jump
h_snake_t: Nhìn vào con rắn. Chạm nút tay để nhảy | Look at the snake. Touch the hand to jump
h_blink: Phím Q: nhắm mắt, đợi một nhịp thở, rồi Q để mở | Q: shut your eyes, wait one breath, then Q to open them
h_blink_t: Nút con mắt: nhắm lại, đợi một nhịp thở, rồi chạm để mở | Eye button: shut them, wait one breath, then touch to open
h_gates: Đứng trước cổng mà nghe. Đúng tiếng thì ngồi xuống | Listen at a gate. If it is one of the four, sit down
h_gates2: Phím Q: nhắm mắt để nhớ lại bốn tiếng trên mái | Q: shut your eyes to remember the four sounds from the roof
h_gates2_t: Nút con mắt: nhắm lại để nhớ bốn tiếng trên mái | Eye button: shut them to remember the four sounds from the roof
h_tap: E: gõ móng. Nghe chỗ nào gõ lại ba tiếng | E: tap. Listen for three taps in answer
h_tap_t: Chạm nút tay: gõ móng. Nghe chỗ nào gõ lại ba tiếng | Touch the hand: tap. Listen for three taps in answer
h_last: Đi tiếp tới cuối làng | Go on to the end of the village
h_noeyes: Phím Q: nhắm mắt lại | Q: shut your eye
h_noeyes_t: Nút con mắt: nhắm lại | Eye button: shut it
h_beat: E năm lần: hai, nghỉ, ba | E five times: two, a rest, three
h_beat_t: Chạm nút tay năm lần: hai, nghỉ, ba | Touch the hand five times: two, a rest, three
h_throat: Đá dốc xuống. Nhìn bằng tai | The rock goes down. See with your ears
d_ask: Móng vuốt tới trước, rồi mọi con mắt đều tắt. | The claws came first. Then every eye went out.
d_field: Ba lần hụt. Lúa đổ một vạt. | Three misses. A strip of rice is down.
d_edge: Hết đá. Có thứ gì nắm lấy chân. | The rock ends. Something takes hold of the leg.
a_sit: [E]  Ngồi xuống | [E]  Sit down
a_sit_t: Ngồi xuống | Sit down
a_shield: [E]  Che đèn | [E]  Shield the lamp
a_shield_t: Che đèn | Shield the lamp
n_her_bowl: Cái bát | The bowl
n_her_rice: Cơm cháy | Burnt rice
n_her_fur: Túm lông | A tuft of fur
n_old_bowl: Cái bát | The bowl
n_old_rice: Cơm cháy | Burnt rice
n_old_fur: Túm lông | A tuft of fur
n_bowl5: Cái bát thứ năm | The fifth bowl
h_sneak: Thấy hai mắt: nó đang nhìn, nấp sau đá. Còn một mắt: đi | Two eyes: it is looking, hide behind rock. One eye: go
h_crack: CHẠY vào khe đá | RUN into the crack in the rock
h_stay: Ở yên trong khe, đợi nó bỏ đi | Stay in the crack until it gives up
h_crawl: Nó bò tới chỗ vừa gõ. Gõ xong thì rời chỗ ấy ngay | It crawls to where you tapped. Tap, then leave that place
h_last_boy: Đi theo cái đèn | Follow the lamp
h_back_to_him: Quay lại chỗ Miêu Chủ | Go back to the lord of the cats
h_tray: Lại gần cái mâm, ngửi cái bát thứ năm | Go to the tray and smell the fifth bowl
h_shield: CHẠY tới che đèn cho thằng bé | RUN and shield the boy's lamp
h_things: Bát trẻ con, hai miếng bẻ đều, lông mùi tro bếp. Phím Q: nhắm mắt mà ngửi mùi tro | A child's bowl, two even pieces, fur that smells of ash. Q: shut your eyes and smell the ash
h_things_t: Bát trẻ con, hai miếng bẻ đều, lông mùi tro bếp. Nút con mắt: nhắm lại mà ngửi mùi tro | A child's bowl, two even pieces, fur that smells of ash. Eye button: shut them and smell the ash
h_cave_out: Đi ra phía cửa hang | Walk to the mouth of the cave
d_crawl: Nó bò tới đúng chỗ vừa gõ. | It crawled to the very spot that was tapped.
d_name: Không phải của nó. Miêu Chủ vồ trước khi kịp quay đầu. | Not hers. The lord pounced before you could turn your head.
t_young: Mười lăm năm trước | Fifteen years ago
t_june: Tháng Sáu, đêm mưa | June, a night of rain
t_before: Trước đêm mưa ấy | Before that night of rain
t_ask: Ba đêm sau đêm mưa | Three nights after the rain
t_eleven: Mười một đêm | Eleven nights
t_now: Đêm mười bốn, trong hang | The fourteenth night, in the cave
"""
o = {}
for l in U.strip().splitlines(): k, v = l.split(": ", 1); a, b = v.split(" | "); assert k not in o, k; o[k] = {"vi": a, "en": b}
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "data"); old = {**json.load(open(R + "/ui_ch1.json", encoding="utf-8")), **json.load(open(R + "/ui_ch2.json", encoding="utf-8")), **json.load(open(R + "/ui_ch3.json", encoding="utf-8"))}; assert not set(o) & set(old), set(o) & set(old)
json.dump(o, open(R + "/ui_ch4.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0); print(len(o), "texts of Chapter 4")
