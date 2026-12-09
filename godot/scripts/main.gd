extends Control

# Node refs (cached)
@onready var lvl_label: Label = $Header/Stats/Lvl
@onready var gold_label: Label = $Header/Stats/Gold
@onready var power_label: Label = $Header/Stats/Power
@onready var dungeon_select: Control = $DungeonSelect
@onready var dungeon_grid: GridContainer = $DungeonSelect/DungeonGrid
@onready var battle: HBoxContainer = $Battle
@onready var hero_img: TextureRect = $Battle/Hero/VBox/Img
@onready var hero_bar: ProgressBar = $Battle/Hero/VBox/Bar
@onready var hero_hp_text: Label = $Battle/Hero/VBox/HpText
@onready var mon_img: TextureRect = $Battle/Monster/VBox/Img
@onready var mon_bar: ProgressBar = $Battle/Monster/VBox/Bar
@onready var mon_hp_text: Label = $Battle/Monster/VBox/HpText
@onready var mon_name: Label = $Battle/Monster/VBox/Name
@onready var upgrades: HBoxContainer = $Upgrades
@onready var up_atk_btn: Button = $Upgrades/UpAtk
@onready var up_hp_btn: Button = $Upgrades/UpHp
@onready var up_lvl_btn: Button = $Upgrades/UpLvl
@onready var cost_atk: Label = $Upgrades/UpAtk/Cost
@onready var cost_hp: Label = $Upgrades/UpHp/Cost
@onready var cost_lvl: Label = $Upgrades/UpLvl/Cost
@onready var back_btn: Button = $Upgrades/Back
@onready var log_box: RichTextLabel = $Log
@onready var tick_timer: Timer = $TickTimer
@onready var dmg_layer: Control = $DmgLayer

# Floating text pool (performance)
var _float_pool: Array[Label] = []
const POOL_SIZE := 16

func _ready() -> void:
	hero_img.texture = load("res://assets/heroes/sable.png")
	_build_dungeon_grid()
	_connect_signals()
	tick_timer.timeout.connect(_on_tick)
	tick_timer.start()
	_refresh_all()
	_init_pool()

func _init_pool() -> void:
	for i in POOL_SIZE:
		var l := Label.new()
		l.visible = false
		l.add_theme_color_override("font_color", Color(1, 0.32, 0.32))
		dmg_layer.add_child(l)
		_float_pool.append(l)

func _build_dungeon_grid() -> void:
	for d in GameState.DUNGEONS:
		var card := _make_dungeon_card(d)
		dungeon_grid.add_child(card)

func _make_dungeon_card(d: Dictionary) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(80, 90)
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	var img := TextureRect.new()
	img.custom_minimum_size = Vector2(60, 60)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	img.texture = load(d["imgs"][0])
	var lbl := Label.new()
	lbl.text = d["name"]
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(img)
	vbox.add_child(lbl)
	btn.add_child(vbox)
	btn.pressed.connect(func(): GameState.enter_dungeon(d))
	return btn

func _connect_signals() -> void:
	GameState.gold_changed.connect(_on_gold)
	GameState.level_changed.connect(_on_level)
	GameState.stats_changed.connect(_on_stats)
	GameState.hp_changed.connect(_on_hp)
	GameState.monster_changed.connect(_on_monster)
	GameState.dungeon_changed.connect(_on_dungeon_changed)
	GameState.log_message.connect(_on_log)
	GameState.died.connect(_on_died)

	up_atk_btn.pressed.connect(func():
		if GameState.upgrade_atk(): _refresh_upgrades())
	up_hp_btn.pressed.connect(func():
		if GameState.upgrade_hp(): _refresh_upgrades())
	up_lvl_btn.pressed.connect(func():
		if GameState.upgrade_level(): _refresh_upgrades())
	back_btn.pressed.connect(_on_back)

func _on_tick() -> void:
	GameState.tick()

func _on_gold(v: int) -> void:
	gold_label.text = str(v)
	_refresh_upgrades()

func _on_level(v: int) -> void:
	lvl_label.text = str(v)

func _on_stats(atk: int, max_hp: int) -> void:
	power_label.text = str(atk + max_hp)

func _on_hp(cur: int, mx: int) -> void:
	hero_bar.max_value = mx
	hero_bar.value = cur
	hero_hp_text.text = "%d / %d" % [max(0, cur), mx]

func _on_monster(tex: Texture2D, name: String, cur: int, mx: int) -> void:
	if tex:
		mon_img.texture = tex
	mon_name.text = name
	mon_bar.max_value = mx
	mon_bar.value = cur
	mon_hp_text.text = "%d / %d" % [max(0, cur), mx]
	# hit animation
	mon_img.pivot_offset = mon_img.size * 0.5
	var tw := create_tween()
	tw.tween_property(mon_img, "scale", Vector2(1.1, 1.1), 0.08)
	tw.tween_property(mon_img, "scale", Vector2.ONE, 0.12)

func _on_dungeon_changed(dname: String) -> void:
	if dname == "":
		dungeon_select.visible = true
		battle.visible = false
		upgrades.visible = false
	else:
		dungeon_select.visible = false
		battle.visible = true
		upgrades.visible = true

func _on_log(text: String) -> void:
	log_box.append_text(text + "\n")

func _on_died() -> void:
	# small screen shake via camera not available; shake the battle container
	var tw := create_tween()
	tw.tween_property(battle, "position:x", battle.position.x + 8, 0.05)
	tw.tween_property(battle, "position:x", battle.position.x - 8, 0.05)
	tw.tween_property(battle, "position:x", battle.position.x, 0.05)

func _on_back() -> void:
	GameState.leave_dungeon()

func _refresh_all() -> void:
	lvl_label.text = str(GameState.level)
	gold_label.text = str(GameState.gold)
	power_label.text = str(GameState.atk + GameState.max_hp)
	hero_bar.max_value = GameState.max_hp
	hero_bar.value = GameState.hp
	hero_hp_text.text = "%d / %d" % [max(0, GameState.hp), GameState.max_hp]
	_refresh_upgrades()

func _refresh_upgrades() -> void:
	cost_atk.text = str(GameState.up_atk_cost)
	cost_hp.text = str(GameState.up_hp_cost)
	cost_lvl.text = str(GameState.up_lvl_cost)
	up_atk_btn.disabled = GameState.gold < GameState.up_atk_cost
	up_hp_btn.disabled = GameState.gold < GameState.up_hp_cost
	up_lvl_btn.disabled = GameState.gold < GameState.up_lvl_cost

# Floating damage text (pooled)
func show_damage(text: String, x: float, y: float) -> void:
	var lbl: Label = null
	for l in _float_pool:
		if not l.visible:
			lbl = l
			break
	if lbl == null:
		return
	lbl.text = text
	lbl.position = Vector2(x, y)
	lbl.visible = true
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", y - 40, 1.0)
	tw.tween_property(lbl, "modulate:a", 0.0, 1.0)
	tw.finished.connect(func(): lbl.visible = false; lbl.modulate.a = 1.0)