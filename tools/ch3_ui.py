"""Names, verbs, hints and scene titles of Chapter 3 -> godot/data/ui_ch3.json (Vietnamese | English). "_k" = without a mouse, "_t" = on a telephone."""
import json, os
U = """
scenes3: Chương Ba: Con Chuột Đuôi Cụt | Chapter Three: The Rat With Half a Tail
s_c3_bowl: Bát cơm nguội ngắt | Cold rice in a bowl
s_c3_village: Ba trăm đôi mắt | Three hundred, one hole
s_c3_paw: Hai nén hương tàn | Two sticks burn low
s_c3_letter: Lối cống nước tràn | The drains overflow
s_c3_roof: Đếm mãi thiếu một | One short, they say
s_c3_moon: Trăng soi đuôi chuột | The moon, bright as day
h_smell: Phím Q: nhắm mắt lại mà ngửi | Q: shut your eyes and smell
h_smell_t: Chạm nút con mắt: nhắm lại mà ngửi | Touch the eye button: shut them and smell
h_trail: Đi theo vệt mùi. Nhắm mắt mới thấy | Follow the trail. Only shut eyes can see it
h_memory: Mùi còn nhớ người. Nhắm mắt lại gần | Smells remember people. Go close with shut eyes
h_rail3: Giữ W để trèo | Hold W to climb
h_rail3_t: Đẩy cần lên để trèo | Push the stick up to climb
h_rail3_k: Giữ mũi tên lên để trèo | Hold the up arrow to climb
h_tail: Phím E: đập đuôi cùng cả làng | E: beat your tail with the village
h_tail_t: Chạm nút tay: đập đuôi cùng cả làng | Touch the hand button: beat your tail with the village
h_drop: Về hốc dưới bàn thờ! | Back to the hollow under the altar!
h_paw: Lỗ nào tối đi, tay nó vào lỗ ấy. Nép sang phía xa nhất | The hole that goes dark is where the paw comes in. Get as far from it as you can
h_paw2: Tối cả ba lỗ. Nhắm mắt mà ngửi mùi mèo | All three are dark. Shut your eyes and smell the cat
h_drain: CHẠY. Nhắm mắt: gió xanh thổi ra từ cống thông | RUN. Shut your eyes: green wind blows from the open pipe
h_drain2: Nhắm mắt: gió xanh thổi ra từ cống thông | Shut your eyes: green wind blows from the open pipe
h_gap: Lại chỗ ngói hở mà nghe | Go to the gap in the tiles and listen
h_catch: Đuổi theo! Cắn lấy dải vải đỏ | After it! Bite the red cloth
n_spring: Cái lò xo bẫy | The spring of a trap
n_button: Cái cúc áo của bà | Grandmother's button
n_bed: Ổ nằm | The nest
n_bowl3: Bát cơm của bà | Grandmother's bowl
n_incense3: Hai nén hương chưa thắp | Two unlit sticks
n_mot: Lão Mót | Old Mót
n_lua: Lụa | Lụa
n_grains: Bảy hạt gạo | Seven grains of rice
n_letter3: Lá thư | The letter
n_slot: Khe hộp thư | The slot of the box
n_gap3: Chỗ ngói hở | The gap in the tiles
n_cloth3: Dải vải đỏ | The red cloth
bite: Cắn | Bite
listen: Nghe | Listen
post: Nhét vào | Push it in
smell_it: Ngửi | Smell
d_paw: Nó lôi mày ra như lôi một cái rễ. | It pulls you out like a root.
d_flood: Nước cuốn. Thư ướt thì không ai đọc được. | The water has you. Nobody can read a wet letter.
d_late: Nó tha người đi mất rồi. | It has carried him off.
t_week: Bảy đêm trước | Seven nights earlier
t_ten: Mười đêm trước nữa | Ten nights before that
t_moon: Đêm mười bốn | The fourteenth night
"""
o = {}
for l in U.strip().splitlines(): k, v = l.split(": ", 1); a, b = v.split(" | "); assert k not in o, k; o[k] = {"vi": a, "en": b}
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "data"); old = {**json.load(open(R + "/ui_ch1.json", encoding="utf-8")), **json.load(open(R + "/ui_ch2.json", encoding="utf-8"))}; assert not set(o) & set(old), set(o) & set(old)
json.dump(o, open(R + "/ui_ch3.json", "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0); print(len(o), "texts of Chapter 3")
