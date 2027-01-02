extends Node
## Vietnamese or English. Texts are {"vi": ..., "en": ...}.
signal changed
var code := "vi"
var lines: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/lines.json"))
var UI := BASE.merged(JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_ch1.json"))).merged(JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_ch2.json"))).merged(JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_ch3.json"))).merged(JSON.parse_string(FileAccess.get_file_as_string("res://data/ui_ch4.json")))      ## tools/ch1_ui.py writes the texts of Chapter 1
const BASE := {
	"arrows": {"vi": "Phím mũi tên", "en": "Arrow keys"}, "arrows_on": {"vi": "Xoay góc nhìn", "en": "Look round"}, "arrows_off": {"vi": "Đi lại", "en": "Walk"},
	"help_move_k": {"vi": "WASD để đi, phím mũi tên để nhìn", "en": "WASD to walk, arrow keys to look"},
	"turn_k": {"vi": "Mũi tên: xoay   W S: gần/xa   E: tiếp", "en": "Arrows: turn   W S: closer   E: next"},
	"write_k": {"vi": "Giữ E và đi phím mũi tên theo nét mờ", "en": "Hold E and follow the faint stroke with the arrow keys"},
	"w_open": {"vi": "Giữ chuột trái, xoay NGƯỢC chiều kim đồng hồ để tháo ốc", "en": "Hold the left button and turn ANTICLOCKWISE to loosen the screw"}, "w_open_k": {"vi": "Giữ E và phím mũi tên trái để tháo ốc", "en": "Hold E and the left arrow to loosen the screw"},
	"w_shut": {"vi": "Giữ chuột trái, xoay THEO chiều kim đồng hồ để siết ốc", "en": "Hold the left button and turn CLOCKWISE to tighten the screw"}, "w_shut_k": {"vi": "Giữ E và phím mũi tên phải để siết ốc", "en": "Hold E and the right arrow to tighten the screw"},
	"w_bend": {"vi": "Giữ chuột trái và kéo theo mũi tên để nắn cánh quạt", "en": "Hold the left button and drag along the arrow to bend the blade"}, "w_bend_k": {"vi": "Giữ E và nhấn phím theo hướng mũi tên", "en": "Hold E and press the arrow key shown"},
	"w_plug": {"vi": "Đưa phích vào đúng lỗ rồi giữ chuột trái", "en": "Bring the plug over the holes, then hold the left button"}, "w_plug_k": {"vi": "Phím mũi tên: đưa phích vào lỗ, rồi giữ E", "en": "Arrow keys: bring the plug over the holes, then hold E"},
	"w_pull": {"vi": "Giữ chuột trái và kéo THẬT CHẬM. Mạnh quá là nó cựa.", "en": "Hold the left button and pull VERY SLOWLY. Too fast and he stirs."}, "w_pull_k": {"vi": "Giữ E, nhấp phím mũi tên từng chút một. Mạnh quá là nó cựa.", "en": "Hold E and tap the arrow key little by little. Too fast and he stirs."},
	"w_wash": {"vi": "Giữ chuột trái, kéo từ dưới lên để vốc nước", "en": "Hold the left button and scoop the water up"}, "w_wash_k": {"vi": "Giữ E và phím mũi tên lên để vốc nước", "en": "Hold E and the up arrow to scoop the water"},
	"w_sweep": {"vi": "Giữ chuột trái và quét qua quét lại", "en": "Hold the left button and sweep to and fro"}, "w_sweep_k": {"vi": "Giữ E, mũi tên trái phải để quét", "en": "Hold E, left and right arrows to sweep"},
	"w_fold": {"vi": "Giữ chuột trái và kéo theo mũi tên để gấp", "en": "Hold the left button and drag along the arrow to fold"}, "w_fold_k": {"vi": "Giữ E và nhấn phím theo hướng mũi tên", "en": "Hold E and press the arrow key shown"},
	"w_wipe": {"vi": "Giữ chuột trái và chà để xóa bảng", "en": "Hold the left button and rub the board clean"}, "w_wipe_k": {"vi": "Giữ E và mũi tên để xóa bảng", "en": "Hold E and use the arrow keys to rub the board clean"},
	"board": {"vi": "Mường Khoang. Cửa 4. 9 giờ 30. Dòng cuối bảng, chữ mờ gần hết.", "en": "Mường Khoang. Gate 4. 9:30. The last row on the board, almost faded away."}, "charger": {"vi": "Cái sạc vẫn cắm chung ổ với sục của Long. Về có một hôm, lấy làm gì.", "en": "The charger is still on Long's strip. It's only one day. Leave it."}, "need_screw": {"vi": "Phải có cái tua vít. Hình như ở trên bàn.", "en": "I need the screwdriver. It should be on the desk."}, "need_ticket": {"vi": "Chưa có vé.", "en": "I don't have a ticket yet."}, "packed": {"vi": "Đã cho vào túi", "en": "Packed"}, "free_marble": {"vi": "Viên bi của thằng Tí", "en": "Tí's marble"}, "free_photo": {"vi": "Ảnh gia đình", "en": "The family photo"}, "free_radio": {"vi": "Cái bút lông mới mua", "en": "My own new brush"}, "to_mirror": {"vi": "Nhìn gương chiếu hậu của tài xế", "en": "Look at the driver's mirror"}, "answer": {"vi": "[E]  Nghe máy", "en": "[E]  Answer"}, "dial": {"vi": "[E]  Gọi nhà văn hóa xã", "en": "[E]  Call the commune hall"}, "ends": {"vi": "Cảm ơn bạn đã chơi phần mở đầu.", "en": "Thank you for playing the prologue."}, "tail": {"vi": "Tàu xe, làng mạc và con người trong trò chơi đều là hư cấu.", "en": "The bus line, the village and the people in this game are fictional."},
	"help_book": {"vi": "Nhìn xuống sách, nhấn E để lật trang theo lời cô", "en": "Look down at the book and press E to turn the page with her"}, "help_search": {"vi": "Nhìn quanh", "en": "Look around"}, "n_textbook": {"vi": "giáo trình", "en": "textbook"}, "flip": {"vi": "Lật trang", "en": "Turn the page"},
	"hint": {"vi": "Gợi ý", "en": "Hint"}, "help_home": {"vi": "Gợi ý: quay về phòng 204, tầng hai", "en": "Hint: go back to room 204, second floor"}, "help_out": {"vi": "Gợi ý: xuống cầu thang, ra cổng ký túc xá", "en": "Hint: take the stairs down and leave by the gate"}, "help_thread": {"vi": "Đi theo sợi chỉ đỏ", "en": "Follow the red thread"}, "help_down": {"vi": "Xuống cầu thang", "en": "Go down the stairs"}, "help_go": {"vi": "Đi tiếp", "en": "Keep walking"}, "help_name": {"vi": "Giữ chuột trái và kéo theo nét mờ: viết tên mình", "en": "Hold the left button and follow the faint stroke: write your name"}, "help_name_k": {"vi": "Giữ E và đi phím mũi tên theo nét mờ: viết tên mình", "en": "Hold E and follow the faint stroke with the arrow keys: write your name"},
	"warn": {"vi": "Trò chơi có ánh sáng nhấp nháy, hình ảnh gây chóng mặt\nvà những tiếng động lớn bất ngờ.\n\nCó thể giảm chóng mặt trong phần Cài đặt.", "en": "This game has flickering light, dizzying pictures\nand sudden loud sounds.\n\nDizziness can be reduced in Settings."}, "warn_go": {"vi": "E: bắt đầu", "en": "E: begin"},
	"n_alarm": {"vi": "chuông báo thức", "en": "alarm"}, "n_long": {"vi": "Long", "en": "Long"}, "n_ext": {"vi": "ổ cắm nối dài", "en": "extension lead"}, "n_fuse": {"vi": "cầu dao", "en": "breaker"}, "n_driver": {"vi": "tua vít", "en": "screwdriver"}, "n_fan": {"vi": "quạt bàn", "en": "table fan"}, "n_fankey": {"vi": "phím bật quạt", "en": "the fan's switch"}, "press": {"vi": "Nhấn", "en": "Press"}, "n_wash": {"vi": "vòi nước", "en": "tap"}, "n_tuan": {"vi": "vở dưới lưng Tuấn", "en": "notebook under Tuấn"}, "n_book": {"vi": "giáo trình dưới nồi mì", "en": "textbook under the pot"}, "n_card": {"vi": "thẻ sinh viên", "en": "student card"}, "n_polo": {"vi": "áo đồng phục", "en": "uniform"}, "n_trunk": {"vi": "hòm tôn", "en": "tin trunk"}, "n_marble": {"vi": "viên bi", "en": "marble"},
	"n_thom": {"vi": "bà Thơm", "en": "Mrs Thơm"}, "n_hanh": {"vi": "Hạnh", "en": "Hạnh"}, "n_tea": {"vi": "chén trà nóng", "en": "hot tea"}, "n_candy": {"vi": "kẹo lạc", "en": "peanut brittle"}, "n_class": {"vi": "vào lớp", "en": "the classroom"}, "n_seat": {"vi": "chỗ của mình", "en": "my seat"}, "n_board": {"vi": "phấn", "en": "chalk"},
	"n_note": {"vi": "mảnh giấy", "en": "note"}, "n_letter": {"vi": "lá thư", "en": "letter"}, "n_calendar": {"vi": "lịch tường", "en": "calendar"}, "n_guard": {"vi": "bác bảo vệ", "en": "the guard"}, "n_bed": {"vi": "giường", "en": "bed"}, "n_broom": {"vi": "chổi", "en": "broom"}, "n_floor": {"vi": "gầm giường", "en": "under the bunk"}, "n_blanket": {"vi": "chăn", "en": "blanket"}, "n_bowl": {"vi": "bát của Long", "en": "Long's bowl"}, "n_bag": {"vi": "túi", "en": "bag"}, "n_clothes": {"vi": "áo đồng phục", "en": "uniform shirt"}, "n_notebook": {"vi": "vở", "en": "notebook"}, "n_phone": {"vi": "điện thoại", "en": "phone"}, "n_photo": {"vi": "ảnh gia đình", "en": "family photo"}, "n_mybrush": {"vi": "bút lông của mình", "en": "my own brush"}, "n_charger": {"vi": "cái sạc", "en": "charger"},
	"n_depart": {"vi": "bảng giờ xe", "en": "departure board"}, "n_window": {"vi": "cửa bán vé", "en": "ticket window"}, "n_watchman": {"vi": "ông đồng hồ", "en": "watch man"}, "n_bread": {"vi": "bánh mì", "en": "bread"}, "n_bus_right": {"vi": "xe Mường Khoang", "en": "Mường Khoang bus"}, "n_bus_wrong": {"vi": "xe", "en": "bus"}, "n_reread": {"vi": "thư của mẹ", "en": "Mum's letter"}, "n_mum": {"vi": "mẹ", "en": "Mum"}, "n_door204": {"vi": "cửa phòng mình", "en": "my own door"}, "n_book_guest": {"vi": "sổ khách", "en": "guest book"}, "call": {"vi": "Gọi", "en": "Call"}, "n_paper": {"vi": "tờ báo", "en": "newspaper"}, "n_hen": {"vi": "bà mang gà", "en": "woman with hens"},
	"todo": {"vi": "Việc cần làm", "en": "To do"}, "talk": {"vi": "Nói chuyện", "en": "Talk"}, "take": {"vi": "Lấy", "en": "Take"}, "read": {"vi": "Đọc", "en": "Read"}, "sit": {"vi": "Ngồi", "en": "Sit"}, "hold": {"vi": "Giữ E", "en": "Hold E"}, "go": {"vi": "Đi", "en": "Go"}, "wear": {"vi": "Mặc", "en": "Put on"}, "pack": {"vi": "Cho vào túi", "en": "Pack"}, "give": {"vi": "Đưa", "en": "Give"}, "listen": {"vi": "Nghe", "en": "Listen"}, "fold": {"vi": "Gấp", "en": "Fold"},
	"skip": {"vi": "Giữ Space để bỏ qua", "en": "Hold Space to skip"}, "turn": {"vi": "Chuột: xoay   Lăn: gần/xa   E: tiếp", "en": "Mouse: turn   Wheel: closer   E: next"}, "write": {"vi": "Giữ chuột trái và viết từng nét theo nét mờ, cho ngay ngắn", "en": "Hold the left button and write along the faint line, stroke by stroke, neatly"},
	"new": {"vi": "Chơi từ đầu", "en": "New game"}, "continue": {"vi": "Chơi tiếp", "en": "Continue"}, "scenes": {"vi": "Chọn chương", "en": "Chapters"}, "scenes0": {"vi": "Mở Đầu", "en": "Prologue"}, "scenes0_b": {"vi": "Hà Nội, 2006", "en": "Hanoi, 2006"}, "act": {"vi": "Hồi", "en": "Act"}, "settings": {"vi": "Cài đặt", "en": "Settings"}, "credits": {"vi": "Ghi công", "en": "Credits"}, "leave": {"vi": "Về màn hình chính", "en": "Main menu"}, "back": {"vi": "Quay lại", "en": "Back"},
	"master": {"vi": "Âm lượng chung", "en": "Master volume"}, "music": {"vi": "Nhạc", "en": "Music"}, "world": {"vi": "Tiếng động", "en": "Sounds"}, "voice": {"vi": "Giọng nói", "en": "Voices"}, "mouse": {"vi": "Tốc độ xoay nhìn", "en": "Look speed"}, "invert": {"vi": "Đảo chiều dọc", "en": "Invert up and down"}, "full": {"vi": "Toàn màn hình", "en": "Full screen"}, "shake": {"vi": "Rung hình", "en": "Camera shake"}, "gfx": {"vi": "Chất lượng hình", "en": "Picture quality"}, "gfx0": {"vi": "Tự động", "en": "Automatic"}, "gfx1": {"vi": "Nhẹ, mượt nhất", "en": "Light, smoothest"}, "gfx2": {"vi": "Vừa", "en": "Medium"}, "gfx3": {"vi": "Đẹp nhất", "en": "Best"}, "fps": {"vi": "Hiện số khung hình (FPS)", "en": "Show frame rate (FPS)"}, "more": {"vi": "Cài đặt khác", "en": "More settings"},
	"text": {"vi": "Cỡ chữ", "en": "Text size"}, "calm": {"vi": "Giảm hiệu ứng chóng mặt", "en": "Reduce dizziness"}, "on": {"vi": "Bật", "en": "On"}, "off": {"vi": "Tắt", "en": "Off"},
	"say": {"vi": "Chữ và lời", "en": "Words"}, "g_say": {"vi": "Ngôn ngữ", "en": "Language"}, "g_sound": {"vi": "Âm thanh", "en": "Sound"}, "g_hand": {"vi": "Điều khiển", "en": "Controls"}, "g_pic": {"vi": "Hình ảnh", "en": "Picture"},
	"h_lang": {"vi": "Chữ trên màn hình và trong menu.", "en": "All words on the screen and in the menu."},
	"h_gfx": {"vi": "Hình nhẹ hơn thì máy yếu chạy mượt hơn.", "en": "A lighter picture runs smoother on a weak device."},
	"h_master": {"vi": "Độ lớn của mọi âm thanh trong game.", "en": "How loud the whole game is."},
	"h_music": {"vi": "Nhạc nền, từ menu đến các cảnh phim.", "en": "The score, from this menu to the films."},
	"h_world": {"vi": "Bước chân, côn trùng, cửa gỗ, và những thứ khác.", "en": "Footsteps, insects, wooden doors, and other things."},
	"h_voice": {"vi": "Lời của các nhân vật.", "en": "What people say."},
	"h_mouse": {"vi": "Tầm nhìn xoay nhanh hay chậm.", "en": "How fast the view turns."},
	"h_invert": {"vi": "Đẩy lên thì nhìn xuống, kéo xuống thì nhìn lên.", "en": "Push up to look down, pull down to look up."},
	"h_arrows": {"vi": "Dùng bốn phím mũi tên để đi hoặc để nhìn, khi không có chuột.", "en": "Use the arrow keys to walk or to look, when there is no mouse."},
	"h_text": {"vi": "Cỡ của phụ đề và lời nhắc.", "en": "The size of captions and hints."},
	"h_shake": {"vi": "Màn hình rung khi có tiếng động mạnh hoặc khi chạy.", "en": "The picture shakes at loud noises and when running."},
	"h_calm": {"vi": "Bớt chao đảo và méo hình trong những đoạn ác mộng.", "en": "Less swaying and bending in the nightmares."},
	"h_full": {"vi": "Chiếm cả màn hình. Tắt đi thì cửa sổ trở về như trước.", "en": "Fill the screen. Off: the window goes back to what it was."},
	"h_fps": {"vi": "Số khung hình mỗi giây, ở góc màn hình.", "en": "Frames per second, in the corner."},
	"s_dream": {"vi": "Kèn cưới trong mơ", "en": "Horns in the dark"}, "s_wake": {"vi": "Tỉnh giấc ngẩn ngơ", "en": "Waking with a start"}, "s_school": {"vi": "Sân trường nắng đổ", "en": "Sun on the yard"}, "s_class": {"vi": "Nét phấn chữ cổ", "en": "The old words come hard"}, "s_letter": {"vi": "Thư nhà gửi tới", "en": "A letter from home"}, "s_night": {"vi": "Bóng đè đêm tối", "en": "Held down, alone"}, "s_pack": {"vi": "Gói đồ lên đường", "en": "Packed for the road"}, "s_station": {"vi": "Bến xe phố phường", "en": "The bus takes its load"}, "s_bus": {"vi": "Qua đèo, qua suối", "en": "Over pass and stream"}, "s_film": {"vi": "Bức tranh đám cưới", "en": "The wedding scene"},
	"c_wake": {"vi": "Thứ Hai, 4 tháng 9 năm 2006\nKý túc xá Hà Thành, Hà Nội", "en": "Monday, 4 September 2006\nHà Thành dormitory, Hanoi"}, "c_school": {"vi": "Trường Đại học Văn hóa Hà Thành\n7 giờ 15", "en": "Hà Thành University of Culture\n7:15 am"}, "c_class": {"vi": "Nghi lễ vòng đời, buổi học bù", "en": "Life-cycle rites, make-up class"}, "c_letter": {"vi": "Tối hôm đó", "en": "That evening"}, "c_night": {"vi": "Đêm hôm đó", "en": "Late that night"}, "c_pack": {"vi": "Thứ Ba, 5 tháng 9\n6 giờ 40", "en": "Tuesday, 5 September\n6:40 am"}, "c_station": {"vi": "Bến xe phía Tây\n8 giờ 50", "en": "Western bus station\n8:50 am"}, "c_bus": {"vi": "Hà Nội - Mường Khoang, 180 km", "en": "Hanoi to Mường Khoang, 180 km"},
	"help_move": {"vi": "WASD để đi, chuột để nhìn\n(không có chuột: Esc, Cài đặt, Phím mũi tên)", "en": "WASD to walk, mouse to look\n(no mouse: Esc, Settings, Arrow keys)"}, "help_run": {"vi": "Shift để chạy", "en": "Shift to run"}, "help_use": {"vi": "Nhìn vào đồ vật rồi nhấn E hoặc chuột trái", "en": "Look at a thing and press E or the left button"}, "help_use_k": {"vi": "Nhìn vào đồ vật rồi nhấn E", "en": "Look at a thing and press E"}, "help_notes": {"vi": "Tab: xem lại việc cần làm      P: điện thoại", "en": "Tab: see the list again      P: phone"}, "help_crouch": {"vi": "Ctrl để cúi xuống", "en": "Ctrl to crouch"}, "help_look": {"vi": "Nhìn quanh xe", "en": "Look around the bus"},
	"language_pick": {"vi": "Tiếng Việt", "en": "English"}, "about": {"vi": "Âm thanh, phần mềm và phông chữ", "en": "Sounds, software and fonts"},
	"look": {"vi": "Xem", "en": "Look"}, "use": {"vi": "Dùng", "en": "Use"}, "climb": {"vi": "Trèo lên", "en": "Climb up"}, "open": {"vi": "Mở", "en": "Open"}, "close": {"vi": "Đóng", "en": "Close"},
	"down": {"vi": "Đi để xuống giường", "en": "Walk to climb down"},
	"paused": {"vi": "Tạm dừng", "en": "Paused"}, "resume": {"vi": "Tiếp tục", "en": "Continue"},
	"language": {"vi": "Ngôn ngữ", "en": "Language"}, "quit": {"vi": "Thoát", "en": "Quit"},
	"morning": {"vi": "Buổi sáng", "en": "Morning"}, "evening": {"vi": "Chập tối", "en": "Evening"},
	"late": {"vi": "Khuya", "en": "Late night"}, "dream": {"vi": "Ác mộng", "en": "Nightmare"},
	"keys": {"vi": "WASD đi   Shift chạy   Ctrl ngồi   E xem   F đèn pin\n1 sáng   2 tối   3 khuya   4 ác mộng   Esc dừng",
		"en": "WASD walk   Shift run   Ctrl crouch   E look   F torch\n1 morning   2 evening   3 late   4 nightmare   Esc pause"}}

## A text about the mouse has a twin, "<name>_k", for whoever plays without one.
func ui(k: String) -> String:
	if Save.touch: return _touch(k)
	return UI[k + "_k" if Save.settings.arrows and UI.has(k + "_k") else k][code]
## On a telephone nothing may speak of keys or a mouse.
const TOUCH := {
	"help_move": {"vi": "Cần gạt bên trái để đi, vuốt bên phải để nhìn", "en": "Stick on the left to walk, swipe on the right to look"},
	"help_run": {"vi": "Đẩy cần gạt hết cỡ và giữ để chạy", "en": "Push the stick all the way and hold it to run"},
	"help_use": {"vi": "Nhìn vào đồ vật rồi chạm nút bàn tay", "en": "Look at a thing and touch the hand"},
	"help_notes": {"vi": "Giữ nút danh sách: xem lại việc cần làm", "en": "Hold the list button: see the list again"},
	"help_crouch": {"vi": "Nút hình người cúi để cúi, chạm lần nữa để đứng dậy", "en": "The crouching man to crouch, again to stand up"},
	"help_book": {"vi": "Nhìn xuống sách, chạm nút bàn tay để lật trang theo lời cô", "en": "Look down at the book and touch the hand to turn the page with her"},
	"hold": {"vi": "Giữ nút bàn tay", "en": "Hold the hand"}, "down": {"vi": "Đẩy cần gạt để xuống", "en": "Push the stick to climb down"},
	"skip": {"vi": "Giữ nút để bỏ qua", "en": "Hold the button to skip"}, "turn": {"vi": "Vuốt: xoay   + và -: gần, xa   Nút: tiếp", "en": "Swipe: turn   + and -: closer   Button: next"},
	"warn_go": {"vi": "Chạm để bắt đầu", "en": "Touch to begin"}}
const WORDS := [["Giữ chuột trái", "Giữ ngón tay"], ["giữ chuột trái", "giữ ngón tay"], ["Hold the left button", "Hold your finger down"], ["hold the left button", "keep your finger down"], ["[E]  ", ""], ["[E] ", ""]]
func _touch(k: String) -> String:
	if TOUCH.has(k): return TOUCH[k][code]
	if UI.has(k + "_t"): return UI[k + "_t"][code]
	var s: String = UI[k][code]
	for w in WORDS: s = s.replace(w[0], w[1])
	return s
func pick(d: Dictionary) -> String: return d[code]
func line(id: String) -> String: return lines[id][code]
func speaker(id: String) -> String: return lines[id].who[code]
func set_code(c: String) -> void:
	if c == code: return
	code = c
	changed.emit()
func swap() -> void:
	set_code("en" if code == "vi" else "vi")
	Save.settings.lang = code
	Save.write()
