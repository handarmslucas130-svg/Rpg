extends SceneTree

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

func _init():
	var packed = load("res://scenes/main.tscn")
	if packed == null:
		print("GAMEPAD FAIL: load")
		quit(1); return
	var scene = packed.instantiate()
	root.add_child(scene)
	for i in 3: await process_frame
	print("focus_start: ", _focus_text())
	# A activates Start -> char create
	_press(JOY_BUTTON_A)
	for i in 3: await process_frame
	var cc = scene.get_node("CharCreate")
	print("char_create_after_A: ", cc.visible)
	print("focus_after_A: ", _focus_text())
	# D-pad down moves focus among char-create controls
	_press(JOY_BUTTON_DPAD_DOWN)
	for i in 2: await process_frame
	print("focus_after_down: ", _focus_text())
	# B cancels -> back to start
	_press(JOY_BUTTON_B)
	for i in 3: await process_frame
	print("char_create_after_B: ", cc.visible)
	# Gamepad mapping check
	var a := InputEventJoypadButton.new(); a.button_index = JOY_BUTTON_A; a.pressed = true
	var b := InputEventJoypadButton.new(); b.button_index = JOY_BUTTON_B; b.pressed = true
	var d := InputEventJoypadButton.new(); d.button_index = JOY_BUTTON_DPAD_DOWN; d.pressed = true
	print("mapped A/ui_accept: ", InputMap.event_is_action(a, "ui_accept"))
	print("mapped B/ui_cancel: ", InputMap.event_is_action(b, "ui_cancel"))
	print("mapped Dpad/ui_down: ", InputMap.event_is_action(d, "ui_down"))
	# open menu and close with B
	scene._toggle_menu()
	for i in 2: await process_frame
	var mp = scene.get_node("MenuPanel")
	print("menu_open: ", mp.visible)
	_press(JOY_BUTTON_B)
	for i in 3: await process_frame
	print("menu_after_B: ", mp.visible)
	quit(0)
