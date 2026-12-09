extends SceneTree

var _failures := 0

func _press(btn: int) -> void:
	var ev := InputEventJoypadButton.new()
	ev.button_index = btn
	ev.pressed = true
	root.push_input(ev)
	var up := InputEventJoypadButton.new()
	up.button_index = btn
	up.pressed = false
	root.push_input(up)

func _focus_text() -> String:
	var f = root.gui_get_focus_owner()
	if f == null:
		return "<none>"
	return f.get_class() + ":" + (f.text if "text" in f else f.name)

func _check(cond: bool, msg: String) -> void:
	if cond:
		print("PASS: ", msg)
	else:
		print("FAIL: ", msg)
		_failures += 1

func _init():
	var packed = load("res://scenes/main.tscn")
	if packed == null:
		print("GAMEPAD FAIL: could not load main.tscn")
		quit(1); return
	var scene = packed.instantiate()
	root.add_child(scene)
	for i in 3: await process_frame

	var focus_start := _focus_text()
	print("focus_start: ", focus_start)
	_check(focus_start != "<none>", "start screen has focus")

	# A activates Start -> char create
	_press(JOY_BUTTON_A)
	for i in 3: await process_frame
	var cc = scene.get_node("CharCreate")
	_check(cc.visible, "A opens character creation")
	var focus_after_a := _focus_text()
	print("focus_after_A: ", focus_after_a)

	# D-pad down moves focus among char-create controls
	_press(JOY_BUTTON_DPAD_DOWN)
	for i in 2: await process_frame
	var focus_after_down := _focus_text()
	print("focus_after_down: ", focus_after_down)
	_check(focus_after_down != focus_after_a, "D-pad moves focus")

	# B cancels -> back to start
	_press(JOY_BUTTON_B)
	for i in 3: await process_frame
	_check(not cc.visible, "B closes character creation")

	# Gamepad mapping check
	var a := InputEventJoypadButton.new(); a.button_index = JOY_BUTTON_A; a.pressed = true
	var b := InputEventJoypadButton.new(); b.button_index = JOY_BUTTON_B; b.pressed = true
	var d := InputEventJoypadButton.new(); d.button_index = JOY_BUTTON_DPAD_DOWN; d.pressed = true
	_check(InputMap.event_is_action(a, "ui_accept"), "A mapped to ui_accept")
	_check(InputMap.event_is_action(b, "ui_cancel"), "B mapped to ui_cancel")
	_check(InputMap.event_is_action(d, "ui_down"), "D-pad mapped to ui_down")

	# open menu and close with B
	scene._toggle_menu()
	for i in 2: await process_frame
	var mp = scene.get_node("MenuPanel")
	_check(mp.visible, "menu opens")
	_press(JOY_BUTTON_B)
	for i in 3: await process_frame
	_check(not mp.visible, "B closes menu")

	# Android hardware back notification closes the menu
	scene._toggle_menu()
	for i in 2: await process_frame
	_check(mp.visible, "menu opens again")
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	for i in 2: await process_frame
	_check(not mp.visible, "GO_BACK closes menu")

	# Android hardware back notification returns from character creation
	scene._on_start()
	for i in 3: await process_frame
	_check(cc.visible, "character creation opens")
	scene.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	for i in 3: await process_frame
	_check(not cc.visible and scene.get_node("StartScreen").visible, "GO_BACK returns from character creation")

	print("GAMEPAD RESULT: ", "OK" if _failures == 0 else "FAIL (%d)" % _failures)
	quit(0 if _failures == 0 else 1)
