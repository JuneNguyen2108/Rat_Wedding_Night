"""Names, verbs, hints and scene titles of Chapter 1 -> godot/data/ui_ch1.json (Vietnamese | English). "_k" = the same hint for whoever plays without a mouse."""
import json, os
U = """
s_c1_junction: 11. Ngã ba Mường Khoang | 11. Mường Khoang junction
s_c1_road: 12. Đường sạt, cánh đồng | 12. The landslide and the field
s_c1_tree: 13. Cây gạo | 13. The cotton tree
s_c1_bridge: 14. Cầu đá, cổng làng | 14. The bridge and the gate
s_c1_lane: 15. Con đường làng | 15. The village lane
s_c1_home: 16. Năm cái bát | 16. Five bowls
s_c1_altar: 17. Hai tấm ảnh | 17. Two photographs
h_rule: Nó nhai: đi. Nó im: ĐỨNG YÊN, đừng quay đầu | It chews: walk. It is silent: STAND STILL, do not turn your head
h_rule2: Im tiếng: ĐỨNG YÊN. Có tiếng: đi | Silence: STAND STILL. Noise: walk
h_eyes: Phím Q: nhắm mắt | Q: shut your eyes
h_eyes_t: Chạm nút con mắt: nhắm mắt | Touch the eye button: shut your eyes
h_light: Tránh ánh đèn, đi SAU LƯNG chúng. Q: nhắm mắt xem chúng ở đâu | Keep out of the light, go BEHIND them. Q: shut your eyes to see where they are
h_light_t: Tránh ánh đèn, đi SAU LƯNG chúng. Nút mắt: xem chúng ở đâu | Keep out of the light, go BEHIND them. Eye button: where are they
h_follow: Nó đi SAU LƯNG bạn. Quay lại, nhắm mắt (Q) nhìn: nó đứng im | It walks BEHIND you. Turn, look with shut eyes (Q): it stands still
h_follow_t: Nó đi SAU LƯNG bạn. Quay lại, nhắm mắt nhìn: nó đứng im | It walks BEHIND you. Turn, look with shut eyes: it stands still
h_open: Phím Q: mở mắt ra | Q: open your eyes
h_open_t: Chạm nút con mắt: mở mắt ra | Touch the eye button: open your eyes
h_rail: Giữ phím tới để bò. Trống ngừng thì nằm im | Hold forward to crawl. Lie still when the drum stops
h_rail_t: Đẩy cần lên để bò. Trống ngừng thì nằm im | Push the stick up to crawl. Lie still when the drum stops
h_row: Giữ phím tới, đi trong hàng. Trống ngừng thì đứng | Hold forward, keep in the row. Stand when the drum stops
h_row_t: Đẩy cần lên, đi trong hàng. Trống ngừng thì đứng | Push the stick up, keep in the row. Stand when the drum stops
h_flee: CHẠY. Đừng dừng | RUN. Do not stop
h_flee_t: CHẠY: đẩy cần hết cỡ | RUN: push the stick to the rim
h_hide: Ngồi thấp cạnh bàn (Ctrl) thì nó không thấy | Crouch beside a table (Ctrl) and it cannot see you
h_hide_t: Chạm nút ngồi, nấp cạnh bàn thì nó không thấy | Touch the crouch button beside a table and it cannot see you
d_rats: Nó im thì đứng. Nhúc nhích là nó nghe | Stand when it is silent. It hears every move
d_seen: Nó nhìn thấy bạn. Đừng đi trước mặt đèn lồng, hãy đi sau lưng | It saw you. Never walk before a lantern, go behind it
d_cat: Nó nhìn thì đứng im. Nó quay đi thì đi | Stand while it looks. Go when it turns away
d_mum: Nó gọi bằng tiếng mẹ thì đừng thưa | When it calls in Mum's voice, do not answer
n_note: mảnh giấy | scrap of paper
n_key: sau ảnh ông | behind Grandfather's picture
n_mum: tiếng mẹ | Mum's voice
answer_: Thưa | Answer
s_c1_chores: 18. Dưới gầm giường | 18. Under the bed
s_c1_rounds: 19. Đám cưới chuột | 19. The rats' wedding
s_c1_voice: 20. Mèo nhận lễ | 20. The cat takes its gifts
scenes1: Chương Một: Thư Về | Chapter One: The Letter Home
s_c1_end: Hết chương một | End of chapter one
c_junction: Ngã ba Mường Khoang\\n15 giờ 50, thứ Ba, 5 tháng 9 năm 2006 | Mường Khoang junction\\n3:50 pm, Tuesday, 5 September 2006
c_road: Còn 2 km\\n17 giờ 10 | 2 km to go\\n5:10 pm
c_tree: Đầu làng Bồ Hóng\\n18 giờ | The edge of Bồ Hóng village\\n6 pm
c_bridge: Cầu đá\\n18 giờ 30 | The stone bridge\\n6:30 pm
c_lane: Đường làng\\n18 giờ 55 | The village lane\\n6:55 pm
n_gate_home: cổng thứ tư | fourth gate
n_x_cross: trụ cổng | gate post
n_x_g: cánh cổng | gate
h_fourth: Đi tiếp. Cổng thứ tư bên trái | Keep walking. Fourth gate on the left
h_loop: Cứ đi, đừng quay đầu. Nhìn kỹ nhà hai bên: có gì đó khác lúc nãy | Keep walking, do not look back. Look at the houses on both sides: something is different
h_swap_r: Đừng quay đầu. Hai dãy nhà đã đổi chỗ: cổng thứ tư bây giờ ở bên PHẢI | Do not look back. The two rows of houses have changed places: the fourth gate is now on the RIGHT
h_swap_l: Đừng quay đầu. Hai dãy nhà lại đổi chỗ: cổng thứ tư bây giờ ở bên TRÁI | Do not look back. The rows have changed places again: the fourth gate is now on the LEFT
h_lure_sleeve: Có người đang nắm vạt áo bạn. Quay lại xem | Someone is holding your shirt. Turn round and look
h_lure_drop: Bạn vừa đánh rơi tấm ảnh bố mẹ. Quay lại nhặt | You have dropped the photo of your parents. Turn round and pick it up
c_home: Nhà họ Tạ\\n19 giờ | The Tạ house\\n7 pm
c_night: 22 giờ | 10 pm
ends1: Hết chương một | End of chapter one
unbar: Rút then | Take out the bar
bar: Cài then | Bar
light: Châm | Light
lift: Nhấc lên | Lift
cook: Nấu | Cook
lie: Nằm xuống | Lie down
peek: Ghé mắt nhìn | Put an eye to
press: Tì vào | Lean on
touch: Sờ | Touch
call: Gọi | Call
wash: Rửa | Wash
count: Đếm | Count
ask: Hỏi | Ask
push: Đẩy | Push
n_j_driver: bác tài | the driver
n_j_bag: túi của mình | your bag
n_j_seat: cái ghế đỏ | the red stool
n_j_glass: chén nước chè | glass of tea
n_j_num: số nhà văn hóa | the hall's number
n_x_log: ô kính vỡ | broken pane
n_x_post: thùng thư | post box
n_x_flu: tờ phòng cúm gà | bird flu poster
n_x_sign: biển chỉ đường | signpost
h_bohong: Đi theo biển Bồ Hóng 6 km, con đường đất | Follow the sign to Bồ Hóng, the dirt road
n_x_board: tấm bảng | notice board
n_x_tyre: vệt bánh xe | tyre marks
n_slide: khe dưới gốc tre | gap under the bamboo
n_valley: thung lũng | valley
n_bag_down: thung lũng | valley
n_x_sickle: cái liềm | sickle
n_x_sheaf: lượm lúa cắt dở | half-cut sheaf
n_x_non: nón lá | palm-leaf hat
n_x_flask: bi đông nước | water flask
n_x_sandal: chiếc dép nhựa | plastic sandal
n_x_crow: bù nhìn | scarecrow
n_x_marks: vết khắc trên cọc | cuts in the post
n_ditch: nước mương | ditch water
n_throat: trước cây gạo | at the cotton tree
n_nghenh: tờ giấy đỏ | red paper
n_x_grass: vạt cỏ | patch of grass
n_x_shrine: nền miếu | base of the shrine
n_x_tuc: tờ thông báo | notice
n_x_slots: khe bài vị | slots for the tablets
n_x_saucer: cái đĩa | saucer
n_x_beam: cổng làng | village gate
h_road: Đi tiếp theo con đường | Keep to the road
h_gate: Đi tiếp về phía cổng làng | Go on towards the village gate
h_choose: Vào làng, hoặc quay lại | Go in, or turn back
w_nhan: Giữ chuột trái và kéo theo nét mờ | Hold the left button and follow the faint stroke
w_nhan_k: Giữ E và đi phím mũi tên theo nét mờ | Hold E and follow the faint stroke with the arrow keys
n_front: cửa trước | front door
n_side: cửa bên | side door
n_matches: hốc tường | niche in the wall
n_cover: lồng bàn | food cover
n_lamp_table: đèn dầu | oil lamp
n_lamp_altar: đèn bàn thờ | altar lamp
n_bed_parents: giường bố mẹ | Mum and Dad's bed
n_bed_tham: chồng tã | stack of nappies
n_bed_ti: vở của Tí | Tí's exercise book
n_bed_own: giường cạnh cửa sổ | bed by the window
n_bar_side: then cửa bên | bar of the side door
n_bar_front: then cửa trước | bar of the front door
n_bar_win0: then cửa sổ trái | bar of the left window
n_bar_win1: then cửa sổ phải | bar of the right window
n_stove: bếp rơm | straw stove
n_water_jar: chum nước | water jar
n_cook_pot: nồi | pot
n_altar: bát hương | incense bowl
n_tin: hộp hương | incense tin
n_photos: hai tấm ảnh | the two photographs
n_low: mặt bàn thờ | the altar top
n_gate: cổng nhà | yard gate
n_hinge_front: bản lề cửa trước | front door hinge
n_hinge_kitchen: bản lề cửa bếp | kitchen door hinge
n_knife: dao rựa | chopping knife
n_mat: chiếu | mat
n_gap: khe ván cửa sổ | gap in the window board
n_claw_eyes: mắt | your eyes
n_x_tin: hộp bánh quy | biscuit tin
n_x_photo: ảnh cưới bố mẹ | wedding photograph
n_x_calt: lịch của chị Thắm | Thắm's calendar
n_x_cal: lịch bloc | tear-off calendar
n_x_draw: bức vẽ | drawing
n_x_marble: viên bi xanh | blue marble
n_x_cert: giấy khen | certificates
n_x_trap: bẫy chuột | rat trap
n_x_ash: hõm tro | hollow in the ash
n_x_bin: cót thóc | rice basket
n_x_bowl: cái bát sứt | chipped bowl
n_x_slippers: đôi dép của mẹ | Mum's slippers
n_x_bag: túi của mình | your bag
w_strike: Giữ chuột trái và quẹt theo mũi tên | Hold the left button and strike along the arrow
w_strike_k: Giữ E và nhấn phím theo mũi tên để quẹt | Hold E and press the arrow key shown to strike
read_: Đọc | Read
blow_: Thổi tắt | Blow out
crawl_: Chui xuống | Crawl under
sit_: Ngồi xuống | Sit down
n_lamp: ngọn đèn | lamp
n_bin: cót thóc | rice basket
n_under: gầm giường | under the bed
n_dad: bố | Dad
n_stool: cái ghế thứ năm | the fifth stool
n_tray: mâm cơm | supper tray
n_x_cradle: cái nôi | cradle
w_lift: Giữ chuột trái và nhấc lên | Hold the left button and lift
w_lift_k: Giữ E và mũi tên lên để nhấc | Hold E and the up arrow to lift
h_knock: Đi theo tiếng gõ | Follow the knocking
h_eat: Lên nhà trên, tới mâm cơm | Go up to the supper tray
h_behind: Quay lại nhìn sau lưng | Turn round and look behind you
h_still: Đừng động đậy | Do not move
h_calldad: Gọi bố, hoặc nằm im | Call him, or lie still
h_out: Đi để chui ra | Walk to crawl out
h_togate: Cứ đi thẳng ra cổng. Đừng quay đầu | Straight on to the gate. Do not turn round
h_voice: Mở cửa, hoặc quay lại nhìn trong nhà | Open the door, or turn round and look into the room
"""
o = {}
for l in U.strip().splitlines(): k, v = l.split(": ", 1); a, b = v.split(" | "); assert k not in o, k; o[k] = {"vi": a.replace("\\n", "\n"), "en": b.replace("\\n", "\n")}
json.dump(o, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "data", "ui_ch1.json"), "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0); print(len(o), "texts of Chapter 1")
