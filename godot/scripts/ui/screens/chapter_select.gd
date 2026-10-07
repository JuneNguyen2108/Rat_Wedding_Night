extends Screen
## Replay any unlocked chapter of the last save slot (UI-2, SAV-1).

func build() -> void:
	dim(0.6)
	var v := centered_panel(820)
	title(v, tr("MENU_CHAPTERS"), 44)
	var slot = SaveGame.load_slot_data(Difficulty.KEYS.find(SaveGame.meta.last_slot)) if SaveGame.meta.last_slot != "" else null
	var unlocked: Array = slot.unlocked if slot else [1]
	for c in Chapters.LIST:
		var open: bool = c.id in unlocked and c.scene != ""
		var label := "%s · %s — %s" % [tr("CHAPTER_N") % c.id, c.night, tr(c.title)]
		if c.scene == "":
			label += "   (" + tr("CH_COMING") + ")"
		elif not c.id in unlocked:
			label += "   (" + tr("CH_LOCKED") + ")"
		button(v, label, func(): game.replay_chapter(c.id), open)
	button(v, tr("BACK"), back)
