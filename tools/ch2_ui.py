"""Names, verbs, hints and scene titles of Chapter 2 -> godot/data/ui_ch2.json (Vietnamese | English). "_k" = for whoever plays without a mouse, "_t" = on a telephone."""
import json, os
U = """
scenes2: Chương Hai: Rạp Cưới Không Người | Chapter Two: The Wedding Tent With No One In It
s_c2_field: Đồng trắng đếm người | Count who is there
s_c2_tent: Rạp vắng tiếng cười | A feast, empty chairs
s_c2_eyes: Đèn tắt bốn bề | The lamps go black
s_c2_maze: Chữ dẫn lối về | The words lead you back
s_c2_held: Then cài cửa giữ | Bar every door
s_c2_letters: Mười bốn lá thư | Fourteen, no more
s_c2_marks: Vách hằn vết cào | Claws on the wall
s_c2_names: Đứng ra, người nào? | Who answers the call?
h_far2: Lại gần cây đa | Go up to the banyan
h_tree: Quên lời khắc thì quay lại cây đa mà đọc | If you forget the words, walk back to the banyan and read them
t_count: TỚI NĂM / LÙI HAI / TỚI BỐN / ĐẾM NGƯỜI / ĐỪNG ĐẾM CHUỘT | FORWARD FIVE / BACK TWO / FORWARD FOUR / COUNT THE PEOPLE / NOT THE RATS
n_carving: Lời khắc | The carving
h_count: Nhắm mắt (Q) để thấy họ. Chạm vào cột (E) | Shut your eyes (Q) to see them. Touch the pole (E)
h_count_t: Nhắm mắt để thấy họ. Chạm vào cột | Shut your eyes to see them. Touch the pole
h_count2: Mỗi bóng người đứng cạnh cột là một. Cột trống không tính. Chuột không tính | Each figure at a pole is one. An empty pole does not count. A rat does not count
h_backward: Giữ S: đi giật lùi. Đừng quay lưng lại | Hold S: walk backwards. Do not turn round
h_backward_k: Giữ mũi tên xuống: đi giật lùi. Đừng quay lưng lại | Hold the down arrow: walk backwards. Do not turn round
h_backward_t: Kéo cần xuống: đi giật lùi. Đừng quay lưng lại | Pull the stick down: walk backwards. Do not turn round
n_seat_card: tấm thẻ đỏ ghi tên | the red card with a name
n_pole: cột điện | pole
touch_: Chạm vào | Touch
n_candles: nến cưới | wedding candles
h_feast: Nhắm mắt mà đi. Mắt họ sáng lên: ĐỨNG YÊN, đừng quay đầu | Walk with your eyes shut. When their eyes light up: STAND STILL, do not turn your head
h_card: Thẻ tên chỉ đọc được khi mở mắt. Bàn nhà mình ở cuối rạp | Name cards can only be read with open eyes. Your family sits at the far end
h_turn: Quay đầu lại nhìn | Turn round and look
d_feast: Nhắm mắt mới biết lúc nào họ nhìn. Họ nhìn thì đứng yên | Only shut eyes tell you when they look. When they look, stand still
t_card_0: Nhà ông Dậu | Mr Dậu
t_card_1: Nhà bà Lượt | Mrs Lượt
t_card_2: Nhà cô Thơm | Miss Thơm
t_card_3: Nhà ông Khoái | Mr Khoái
t_card_4: Nhà bà Cả Mít | Old Mrs Mít
t_card_5: Nhà chú Tưởng | Uncle Tưởng
t_card_6: Nhà bác Nghị | Uncle Nghị
t_card_7: Nhà anh Quyết | Mr Quyết
t_card_8: Nhà bà Tép | Mrs Tép
t_card_9: Nhà ông Sửu | Mr Sửu
t_card_10: Nhà chị Mận | Miss Mận
t_card_11: Nhà cụ Đồ | The old teacher
h_intent: Vén vải bước vào rạp | Walk in through the cloth
h_maze: CHẠY theo nét chữ trên bảng, qua rèm có ánh đèn | RUN along the strokes, through the lit curtains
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
h_brace: Nó cào ở đâu? Nghe, hoặc nhắm mắt nhìn. Chạy tới cài then (E) | Where does it scratch? Listen, or shut your eyes. Run there, push the bar (E)
h_brace_t: Nó cào ở đâu? Nghe, hoặc nhắm mắt nhìn. Chạy tới cài then | Where does it scratch? Listen, or shut your eyes. Run there, push the bar
h_names: Nhắm mắt xem con nào ngồi ở góc nào, tới gần, gọi đúng tên (E) | Shut your eyes to see which cat sits in which corner, go close, say its name (E)
h_names_t: Nhắm mắt xem con nào ngồi ở góc nào, tới gần, gọi đúng tên | Shut your eyes to see which cat sits in which corner, go close, say its name
h_names2: Vằn: có sọc. Mực: đen. Tro: xám. Nhung: lông óng | Vằn: stripes. Mực: black. Tro: grey. Nhung: shining coat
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
