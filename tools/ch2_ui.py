"""Names, verbs, hints and scene titles of Chapter 2 -> godot/data/ui_ch2.json (Vietnamese | English). "_k" = for whoever plays without a mouse, "_t" = on a telephone."""
import json, os
U = """
scenes2: Chương Hai: Rạp Cưới Không Người | Chapter Two: The Wedding Tent With No One In It
s_c2_field: 21. Con gì đi trong lúa | 21. Something in the rice
s_c2_tent: 22. Rạp cưới | 22. The wedding tent
s_c2_eyes: 23. Tắt đèn | 23. Lights out
s_c2_maze: 23b. Viết lại | 23b. Write it again
s_c2_held: 24. Cài then | 24. Bar the doors
s_c2_letters: 25. Mười bốn lá thư | 25. Fourteen letters
s_c2_marks: 26. Đèn soi chéo | 26. The lamp held high
s_c2_names: 27. Bốn cái tên | 27. Four names
h_intent: Vén vải bước vào rạp | Walk in through the cloth
h_maze: Đi theo từng nét như trên bảng, đúng thứ tự. Hết nét thì chui qua rèm đen. Đừng dừng lại | Walk each stroke as on the blackboard, in order. At its end go through the black cloth. Do not stop
h_hand: Vệt phấn dưới đất là nét đã viết. Bàn tay trắng in trên đúng tấm rèm | The chalk on the ground is what you have written. A white hand marks the right curtain
d_swarm: Mắt sáng lên là đứng im. Bóng động lại thì đi | When the eyes light up, stand still. When the shadows move, go
d_maze: Viết lại từ nét đầu | Write it again, from the first stroke
h_far: Đi về cuối rạp | Go to the far end of the tent
h_long: Lại gần cái bàn dài | Go up to the long table
h_table: Lại gần cái bàn giữa nhà | Go to the table in the middle room
h_marks: Đi theo tiếng cào | Follow the sound of the claws
w_over: Giữ chuột trái và kéo lá thư chồng lên lá kia | Hold the left button and drag one letter over the other
w_over_k: Giữ E và mũi tên phải để chồng hai lá | Hold E and the right arrow to lay one over the other
w_high: Giữ chuột trái và nâng đèn lên cao | Hold the left button and lift the lamp
w_high_k: Giữ E và mũi tên lên để nâng đèn | Hold E and the up arrow to lift the lamp
h_brace: Nghe xem nó cào chỗ nào. Chạy tới cài then | Listen where it scratches. Run there and push the bar in
h_names: Ra chỗ sáng xanh ở mỗi góc, gọi đúng tên. Nó im thì đứng | Go to the pale light in each corner and say the right name. Silence: stand
n_brace: then cửa | bar
n_frames: hai tấm ảnh | the two pictures
n_corner: góc nhà | corner
n_corner_0: góc Đông | east corner
n_corner_1: góc Nam | south corner
n_corner_2: góc Tây | west corner
n_corner_3: góc Bắc | north corner
n_lamp2: đèn dầu | oil lamp
n_biscuit: hộp bánh | biscuit tin
n_ladder: cái thang | ladder
n_ledger: quyển sổ của ông | Grandfather's book
n_letters: hai lá thư | the two letters
n_ask: bàn thờ | altar
n_back_l: ảnh ông nội | Grandfather's photograph
n_back_r: ảnh bà nội | Grandmother's photograph
light_: Thắp | Light
askthem: Hỏi | Ask
turnover: Lật lên | Turn over
"""
o = {}
for l in U.strip().splitlines(): k, v = l.split(": ", 1); a, b = v.split(" | "); assert k not in o, k; o[k] = {"vi": a, "en": b}
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "data"); old = json.load(open(R + "/ui_ch1.json", encoding="utf-8")); assert not set(o) & set(old), set(o) & set(old)
json.dump(o, open(R + "/ui_ch2.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0); print(len(o), "texts of Chapter 2")
