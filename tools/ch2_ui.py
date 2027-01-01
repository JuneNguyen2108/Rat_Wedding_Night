"""Names, verbs, hints and scene titles of Chapter 2 -> godot/data/ui_ch2.json (Vietnamese | English). "_k" = for whoever plays without a mouse, "_t" = on a telephone."""
import json, os
U = """
scenes2: Chương Hai: Rạp Cưới Không Người | Chapter Two: The Wedding Tent With No One In It
s_c2_field: 21. Mơ mở mắt | 21. A dream with open eyes
s_c2_tent: 22. Rạp không người | 22. The empty tent
s_c2_eyes: 23. Đếm đến mười | 23. Count to ten
s_c2_held: 24. Cửa bị giữ | 24. The door is held
s_c2_letters: 25. Mười bốn lá thư | 25. Fourteen letters
s_c2_marks: 26. Đèn soi chéo | 26. The lamp held high
s_c2_names: 27. Bốn cái tên | 27. Four names
h_eyes: E hoặc Q: nhắm mắt | E or Q: shut your eyes
h_eyes_t: Chạm nút con mắt để nhắm mắt | Touch the eye button to shut your eyes
h_blind: Nhắm mắt (E hoặc Q) và cứ đi thẳng | Shut your eyes (E or Q) and keep walking
h_blind_t: Chạm nút con mắt, rồi cứ đi thẳng | Touch the eye button, then keep walking
h_open: E hoặc Q: mở mắt | E or Q: open your eyes
h_open_t: Chạm nút con mắt để mở mắt | Touch the eye button to open your eyes
h_row: Nhắm mắt trước khi tới gần, đi xuyên qua hàng | Shut your eyes before you reach them, and walk through
h_intent: Vén vải bước vào rạp | Walk in through the cloth
h_far: Đi về cuối rạp | Go to the far end of the tent
h_long: Lại gần cái bàn dài | Go up to the long table
h_aside: Bước sang một bên để hết lóa | Step to one side, out of the glare
h_count: E: nhắm mắt. Hoặc quay lại nhìn | E: shut your eyes. Or turn round
h_count_t: Chạm nút con mắt. Hoặc quay lại nhìn | Touch the eye button. Or turn round
h_dont: Đừng mở mắt cho đến khi đếm xong | Keep them shut until the count is done
h_run2: CHẠY! Vòng qua bên phải bàn dài | RUN! Past the right end of the long table
h_door: Thử mở cửa trước | Try the front door
h_table: Lại gần cái bàn giữa nhà | Go to the table in the middle room
h_marks: Đi theo tiếng cào | Follow the sound of the claws
w_tug: Giữ chuột trái và kéo mạnh theo mũi tên | Hold the left button and pull hard along the arrow
w_tug_k: Giữ E và nhấn phím theo hướng mũi tên để kéo | Hold E and press the arrow key shown to pull
w_chop: Giữ chuột trái và chém theo mũi tên | Hold the left button and swing along the arrow
w_chop_k: Giữ E và nhấn phím theo hướng mũi tên để chém | Hold E and press the arrow key shown to swing
w_over: Giữ chuột trái và kéo lá thư chồng lên lá kia | Hold the left button and drag one letter over the other
w_over_k: Giữ E và mũi tên phải để chồng hai lá | Hold E and the right arrow to lay one over the other
w_high: Giữ chuột trái và nâng đèn lên cao | Hold the left button and lift the lamp
w_high_k: Giữ E và mũi tên lên để nâng đèn | Hold E and the up arrow to lift the lamp
n_myname: tờ giấy có tên mình | the paper with my name
n_door2: cửa trước | front door
n_x_seal: mảnh giấy điều | slip of red paper
n_knife2: con dao rựa | big knife
n_win: cửa sổ | window
n_hole: cái lỗ | the hole
n_lamp2: đèn dầu | oil lamp
n_biscuit: hộp bánh | biscuit tin
n_ladder: cái thang | ladder
n_ledger: quyển sổ của ông | Grandfather's book
n_letters: hai lá thư | the two letters
n_ask: bàn thờ | altar
n_back_l: ảnh ông nội | Grandfather's photograph
n_back_r: ảnh bà nội | Grandmother's photograph
chop: Chém | Hack
light_: Thắp | Light
askthem: Hỏi | Ask
turnover: Lật lên | Turn over
"""
o = {}
for l in U.strip().splitlines(): k, v = l.split(": ", 1); a, b = v.split(" | "); assert k not in o, k; o[k] = {"vi": a, "en": b}
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "data"); old = json.load(open(R + "/ui_ch1.json", encoding="utf-8")); assert not set(o) & set(old), set(o) & set(old)
json.dump(o, open(R + "/ui_ch2.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0); print(len(o), "texts of Chapter 2")
