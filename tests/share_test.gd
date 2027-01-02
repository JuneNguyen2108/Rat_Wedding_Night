extends "res://../tests/walkthrough.gd"
## How much of a scene is in the player's hands? The slow filming bot plays it; every step is counted as film, held or free.
## Aim: 65 % free or more (docs/LESSONS.md, rule 1). Run: tools/share.sh c4_ask c4_field
var n_all := 0
var n_free := 0
var n_film := 0


func step() -> void:
	await super()
	if main and st and p:
		n_all += 1
		if st.filming: n_film += 1
		elif not p.frozen or main.hud.choosing: n_free += 1


func _finalize() -> void:
	print("SHARE %-10s %3d s   free %2d %%   film %2d %%" % [opt.get("from", "?"), n_all / 60, 100 * n_free / maxi(1, n_all), 100 * n_film / maxi(1, n_all)])
