"""Names, verbs, hints and scene titles of Chapter 1 -> godot/data/ui_ch1.json (Vietnamese | English). "_k" = the same hint for whoever plays without a mouse."""
import json, os
U = """
s_c1_junction: 11. Ngã ba Mường Khoang | 11. Mường Khoang junction
s_c1_road: 12. Đường sạt, cánh đồng | 12. The landslide and the field
s_c1_tree: 13. Cây gạo | 13. The cotton tree
s_c1_bridge: 14. Cầu đá, cổng làng | 14. The bridge and the gate
s_c1_lane: 15. Con đường làng | 15. The village lane
s_c1_home: 16. Nhà họ Tạ | 16. The Tạ house
s_c1_altar: 17. Bàn thờ | 17. The altar
s_c1_chores: 18. Cài then | 18. Barring the doors
s_c1_rounds: 19. Bảy vòng | 19. Seven rounds
s_c1_voice: 20. Tiếng gọi | 20. The voice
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
c_home: Nhà họ Tạ\\n19 giờ | The Tạ house\\n7 pm
c_night: 22 giờ | 10 pm
ends1: Hết chương một | End of chapter one
unbar: Rút then | Take out the bar
bar: Cài then | Bar
light: Châm | Light
lift: Nhấc lên | Lift
oil: Tra dầu | Oil
cook: Nấu | Cook
eat: Ăn | Eat
lie: Nằm xuống | Lie down
peek: Ghé mắt nhìn | Put an eye to
press: Tì vào | Lean on
lower: Hạ thấp đèn, soi | Hold the lamp low over
touch: Sờ | Touch
call: Gọi | Call
wash: Rửa | Wash
count: Đếm | Count
clear: Hắng giọng | Clear your throat
drink: Uống | Drink
dial_: Gọi | Ring
enter: Vào | Go in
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
w_count: Nhìn vào từng con bù nhìn để đếm | Look at each scarecrow to count it
w_count_k: Phím mũi tên: nhìn vào từng con bù nhìn để đếm | Arrow keys: look at each scarecrow to count it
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
shut_: Nhắm | Shut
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
w_straw: Giữ chuột trái, kéo qua lại để nhét rơm | Hold the left button and push the straw to and fro
w_straw_k: Giữ E, mũi tên trái phải để nhét rơm | Hold E, left and right arrows to push the straw in
w_bar: Giữ chuột trái, đẩy then theo mũi tên | Hold the left button and slide the bar along the arrow
w_bar_k: Giữ E và nhấn phím theo mũi tên để đẩy then | Hold E and press the arrow key shown to slide the bar
w_oil: Đưa lông gà vào đúng bản lề rồi giữ chuột trái | Bring the feather to the hinge, then hold the left button
w_oil_k: Phím mũi tên: đưa lông gà vào bản lề, rồi giữ E | Arrow keys: bring the feather to the hinge, then hold E
w_swing: Giữ chuột trái, đẩy cửa qua lại cho hết kêu | Hold the left button and swing the door until it is quiet
w_swing_k: Giữ E, mũi tên trái phải để đẩy cửa | Hold E, left and right arrows to swing the door
w_low: Giữ chuột trái, kéo xuống để hạ đèn | Hold the left button and drag down to lower the lamp
w_low_k: Giữ E và mũi tên xuống để hạ đèn | Hold E and the down arrow to lower the lamp
w_lean: Giữ chuột trái, đẩy về phía cửa | Hold the left button and push towards the door
w_lean_k: Giữ E và mũi tên lên để đẩy | Hold E and the up arrow to push
w_shield: Giữ chuột trái, đưa tay sang che ngọn đèn | Hold the left button and move your hand to shield the flame
w_shield_k: Giữ E và mũi tên trái để che đèn | Hold E and the left arrow to shield the flame
w_blanket: Giữ chuột trái, kéo chăn lên | Hold the left button and pull the blanket up
w_blanket_k: Giữ E và mũi tên lên để kéo chăn | Hold E and the up arrow to pull the blanket up
w_rub: Giữ chuột trái, chà ngón tay trong nước | Hold the left button and rub your finger in the water
w_rub_k: Giữ E, mũi tên trái phải để rửa tay | Hold E, left and right arrows to rub
w_under: Giữ chuột trái, đẩy túi qua gầm tre | Hold the left button and push the bag under the bamboo
w_under_k: Giữ E và mũi tên lên để đẩy túi qua | Hold E and the up arrow to push the bag under
h_up: Đi để ngồi dậy, hoặc cứ nằm yên | Walk to get up, or stay where you are
h_door: Có thể ra cửa, hoặc cứ nằm yên | You can go to the door, or stay where you are
h_gap: Ánh đỏ lọt qua khe cửa sổ bên phải, có thể ghé mắt nhìn | Red light through the boards of the right window: you can look out
h_shut: [E] Nhắm mắt | [E] Shut your eyes
h_open: [E] Mở mắt | [E] Open your eyes
h_look: Quay lại nhìn | Turn round and look
h_yard: Gợi ý: nhìn quanh sân, rồi xem cổng | Hint: look round the yard, then at the gate
"""
o = {}
for l in U.strip().splitlines(): k, v = l.split(": ", 1); a, b = v.split(" | "); assert k not in o, k; o[k] = {"vi": a.replace("\\n", "\n"), "en": b.replace("\\n", "\n")}
json.dump(o, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "godot", "data", "ui_ch1.json"), "w", encoding="utf-8", newline="\n"), ensure_ascii=False, indent=0); print(len(o), "texts of Chapter 1")
