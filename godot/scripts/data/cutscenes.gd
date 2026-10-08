class_name Cutscenes
## Cut-scenes as data (ART-4): each panel = a Đông Hồ still (DongHo painter) + a line of text (strings.csv key
## CS_<ID>_<n>) + a voice slot for later. "night" darkens the paper with an indigo wash; "title" is the inscription box.

static func panels(id: String) -> Array:
	match id:
		"ch1_intro":
			return [
				{"night": 0.6, "title": "Mùng Một", "draw": func(c):
					DongHo.moon(c, 1320, 170, 70); DongHo.house(c, 380, 640, 0.8); DongHo.house(c, 1220, 650, 0.6); DongHo.banyan(c, 800, 760, 1.1)
					DongHo.ground(c, 760, Color("4a4a3a"))
					for i in 5: DongHo.lantern(c, 640 + i * 70, 560 + (i % 2) * 20, 0.45)},
				{"night": 0.0, "title": "Tý · cô Út", "draw": func(c):
					DongHo.ground(c, 720, Color("a08a5a")); DongHo.rat(c, 470, 720, 1.5, 1, {"robe": DongHo.BROWN})
					DongHo.rat(c, 1100, 720, 1.5, -1, {"robe": DongHo.RED, "hat": "bride", "fur": Color("a09080")})},
				{"night": 0.0, "title": "Lễ hứa hôn", "draw": func(c):
					DongHo.ground(c, 730, Color("a08a5a")); DongHo.rat(c, 380, 730, 1.3, 1, {"robe": DongHo.INDIGO, "hat": "khan", "hold": "fan"})
					DongHo.rat(c, 640, 730, 1.3, 1, {"robe": DongHo.RED, "hat": "bride", "fur": Color("a09080"), "bow": 0.15})
					DongHo.rat(c, 1000, 730, 1.4, -1, {"robe": DongHo.YELLOW, "hat": "groom"}); DongHo.rat(c, 1260, 730, 1.2, -1, {"robe": DongHo.GREEN, "hat": "khan"})},
				{"night": 0.0, "title": "Lễ vật", "draw": func(c):
					DongHo.ground(c, 730, Color("a08a5a")); DongHo.rat(c, 520, 730, 1.6, 1, {"robe": DongHo.INDIGO, "hat": "khan", "hold": "list"})
					DongHo.rat(c, 900, 760, 1.1, -1, {"robe": DongHo.BROWN, "kneel": true, "bow": 0.35}); DongHo.tribute_list(c, 1150, 260)},
				{"night": 0.5, "title": "Đình làng", "draw": func(c):
					DongHo.moon(c, 1340, 160, 60); DongHo.ground(c, 740, Color("5a5640")); DongHo.dinh(c, 1050, 740, 1.0)
					DongHo.rat(c, 380, 760, 0.8, 1, {"robe": DongHo.BROWN, "hold": "lantern"})},
			]
		"ch1_outro":
			return [
				{"night": 0.45, "title": "Thầy Cúng", "draw": func(c):
					DongHo.ground(c, 740, Color("5a5640")); DongHo.dinh(c, 800, 740, 1.2); DongHo.incense_burner(c, 800, 790, 1.0)
					DongHo.rat(c, 560, 790, 1.2, 1, {"robe": Color("3a2a1a"), "hat": "khan", "hold": "incense"})},
				{"night": 0.0, "title": "Bốn lễ vật", "right": true, "draw": func(c):
					DongHo.tribute_list(c, 260, 230); DongHo.chicken(c, 820, 470, 1.2); DongHo.fish(c, 1200, 380, 1.2)},
				{"night": 0.35, "title": "Nhà họ Lý", "draw": func(c):
					DongHo.ground(c, 760, Color("5a5640")); DongHo.house(c, 800, 760, 1.3, false); DongHo.chicken(c, 800, 600, 0.8)},
				{"night": 0.7, "title": "…", "right": true, "draw": func(c):
					DongHo.moon(c, 300, 180, 50); DongHo.ground(c, 760, Color("3a3a30")); DongHo.cat(c, 1150, 760, 1.1, -1, {})},
			]
		"ch2_intro":
			return [
				{"night": 0.6, "title": "Mùng Ba", "draw": func(c):
					DongHo.moon(c, 1300, 170, 64); DongHo.ground(c, 740, Color("4a4636")); DongHo.house(c, 800, 740, 1.4, false)},
				{"night": 0.3, "title": "Bàn thờ", "draw": func(c):
					DongHo.altar(c, 800, 800, 1.6)},
				{"night": 0.75, "title": "?", "right": true, "draw": func(c):
					DongHo.altar(c, 800, 800, 1.6)},
				{"night": 0.5, "title": "Sân nhà", "draw": func(c):
					DongHo.ground(c, 760, Color("5a5640")); DongHo.cat(c, 520, 760, 0.9, 1, {})
					DongHo.cat(c, 1180, 760, 0.9, -1, {"fur": Color("4a4038")}); DongHo.rat(c, 850, 780, 0.6, 1, {"robe": DongHo.BROWN})},
			]
		"ch2_outro":
			return [
				{"night": 0.0, "title": "Rạng sáng", "draw": func(c):
					DongHo.banyan(c, 1150, 770, 0.9); DongHo.ground(c, 770, Color("8a7a52")); DongHo.chicken(c, 620, 760, 0.9)
					DongHo.rat(c, 470, 770, 1.0, 1, {"robe": DongHo.BROWN, "bow": 0.4})},
				{"night": 0.0, "title": "Cô Út", "draw": func(c):
					DongHo.ground(c, 720, Color("a08a5a")); DongHo.rat(c, 800, 740, 1.8, -1, {"robe": DongHo.RED, "hat": "bride", "fur": Color("a09080")})},
				{"night": 0.25, "title": "Chỉ đỏ", "draw": func(c):
					DongHo.chicken(c, 900, 620, 2.2, true); DongHo.rat(c, 520, 760, 1.3, 1, {"robe": Color("3a2a1a"), "hat": "khan", "hold": "incense"})},
				{"night": 0.55, "title": "Mùng Năm", "draw": func(c):
					DongHo.fish(c, 800, 450, 2.2)},
			]
	return []
