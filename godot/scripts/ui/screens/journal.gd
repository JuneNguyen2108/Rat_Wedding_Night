extends Screen
## Notes found so far (UI-5). Each note id maps to NOTE_<ID>_TITLE / NOTE_<ID>_BODY strings.

func build() -> void:
	dim(0.6)
	var v := centered_panel(640)
	title(v, tr("NOTES"), 44)
	var notes: Array = SaveGame.data.get("notes", [])
	if notes.is_empty():
		text(v, tr("NOTES_EMPTY"), 20)
	for id in notes:
		var key := "NOTE_" + String(id).to_upper()
		button(v, tr(key + "_TITLE"), func(): game.push(load("res://scripts/ui/screens/note_reader.gd"),
			{"title_key": key + "_TITLE", "body_key": key + "_BODY"}))
	button(v, tr("BACK"), back)
