# Headless smoke test for Sombra do Monarca.
#
# Run with:
#   SMOKE=1 godot --headless --path godot res://scenes/main.tscn
#
# main.gd detects the SMOKE env var in _ready and runs _run_smoke(),
# which exercises dungeon enter, tick, save, autosave, and load round-trip.
extends SceneTree

func _init():
	print("Use: SMOKE=1 godot --headless --path godot res://scenes/main.tscn")
	quit(0)
