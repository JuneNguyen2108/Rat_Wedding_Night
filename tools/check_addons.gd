# Checks that the Godot add-ons load (Terrain3D and LimboAI are GDExtensions; ProtonScatter is GDScript).
extends SceneTree

func _initialize() -> void:
	var ok := true
	for c in ["Terrain3D", "Terrain3DMaterial", "BTPlayer", "LimboHSM", "BehaviorTree"]:
		var has := ClassDB.class_exists(c)
		ok = ok and has
		print("  ", "PASS" if has else "FAIL", "  class ", c)
	var scatter := ResourceLoader.exists("res://addons/proton_scatter/src/scatter.gd")
	ok = ok and scatter
	print("  ", "PASS" if scatter else "FAIL", "  ProtonScatter script")
	print("RESULT: ", "add-ons OK" if ok else "add-ons MISSING")
	quit(0 if ok else 1)
