extends SceneTree

var gs

func _init():
	var packed = load("res://scenes/main.tscn")
	if packed == null:
		print("SMOKE FAIL: could not load main.tscn")
		quit(1)
		return
	var scene = packed.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame
	gs = root.get_node_or_null("GameState")
	if gs == null:
		print("SMOKE FAIL: GameState autoload not found")
		quit(1)
		return

	# Enter first dungeon (level 1, min level 1)
	var entered = gs.enter_dungeon(gs.DUNGEONS[0])
	if not entered:
		print("SMOKE FAIL: enter_dungeon")
		quit(1)
		return

	# Exercise tick several times
	for i in range(10):
		gs.tick(1.0)
		await process_frame

	# Exercise save + autosave
	gs.save()
	gs.autosave()

	# Round-trip: remember state, reload, compare
	var lvl_before = gs.level
	var gold_before = gs.gold
	gs.load_game()
	if gs.level != lvl_before or gs.gold != gold_before:
		print("SMOKE FAIL: load mismatch (level/gold)")
		quit(1)
		return

	print("SMOKE OK")
	quit(0)