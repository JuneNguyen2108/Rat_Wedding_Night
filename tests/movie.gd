extends SceneTree
## Plays one scene by itself for --write-movie.   -- lang=vi|en
func _initialize() -> void: _run.call_deferred()
func _run() -> void:
	var lang := "vi"
	for a in OS.get_cmdline_user_args(): if a.begins_with("lang="): lang = a.substr(5)
	var main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	for i in 5: await process_frame
	root.get_node("Lang").set_code(lang)
	load("res://scripts/film.gd").follow = false
	main.story.entered.connect(func(s): if s == "end":
		for i in 10: await process_frame
		quit())
	main.play("film")
