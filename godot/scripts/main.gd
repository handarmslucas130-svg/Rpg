extends Control

var _gs: Node

# Node refs (cached)
@onready var lvl_label: Label = $VBox/Header/Stats/Lvl
@onready var gold_label: Label = $VBox/Header/Stats/Gold
@onready var mana_label: Label = $VBox/Header/Stats/Mana
@onready var power_label: Label = $VBox/Header/Stats/Power
@onready var combo_label: Label = $VBox/Header/Stats/Combo
@onready var dungeon_select: Control = $DungeonSelect
@onready var dungeon_grid: GridContainer = $DungeonSelect/DungeonGrid
@onready var battle: HBoxContainer = $VBox/Battle
@onready var hero_img: TextureRect = $VBox/Battle/Hero/VBox/Img
@onready var hero_bar: ProgressBar = $VBox/Battle/Hero/VBox/Bar
@onready var hero_hp_text: Label = $VBox/Battle/Hero/VBox/HpText
@onready var mon_img: TextureRect = $VBox/Battle/Monster/VBox/Img
@onready var mon_bar: ProgressBar = $VBox/Battle/Monster/VBox/Bar
@onready var mon_hp_text: Label = $VBox/Battle/Monster/VBox/HpText
@onready var mon_name: Label = $VBox/Battle/Monster/VBox/Name
@onready var back_btn: Button = null
@onready var log_box: RichTextLabel = $VBox/Log
@onready var tick_timer: Timer = $TickTimer
@onready var dmg_layer: Control = $DmgLayer
@onready var start_screen: Control = $StartScreen
@onready var start_btn: Button = $StartScreen/VBox/StartBtn
@onready var char_create: Control = $CharCreate
@onready var name_input: LineEdit = $CharCreate/VBox/NameInput
@onready var hero_grid: GridContainer = $CharCreate/VBox/Scroll/HeroGrid
@onready var preview_img: TextureRect = $CharCreate/VBox/Preview
@onready var back_btn_cc: Button = $CharCreate/VBox/BackBtn
@onready var start_game_btn: Button = $CharCreate/VBox/StartGameBtn
@onready var game_root: Control = $VBox
@onready var battle_bg: TextureRect = $BattleBg
@onready var menu_btn: Button = $MenuBtn
@onready var menu_panel: PanelContainer = $MenuPanel
@onready var tab_container: TabContainer = $MenuPanel/VBox/Tabs
@onready var shop_list: VBoxContainer = $MenuPanel/VBox/Tabs/Loja/Scroll/List
@onready var inv_list: VBoxContainer = $MenuPanel/VBox/Tabs/Mochila/Scroll/List
@onready var team_list: VBoxContainer = $MenuPanel/VBox/Tabs/Equipe/Scroll/List
@onready var ach_list: VBoxContainer = $MenuPanel/VBox/Tabs/Conquistas/Scroll/List
@onready var miss_list: VBoxContainer = $MenuPanel/VBox/Tabs/Missoes/Scroll/List
@onready var craft_list: VBoxContainer = $MenuPanel/VBox/Tabs/Craft/Scroll/List
@onready var rank_list: VBoxContainer = $MenuPanel/VBox/Tabs/Ranking/Scroll/List
@onready var attr_list: VBoxContainer = $MenuPanel/VBox/Tabs/Personagem/Scroll/List
@onready var close_menu_btn: Button = $MenuPanel/VBox/TitleBar/CloseBtn
@onready var save_btn: Button = $MenuPanel/VBox/Tabs/Ajustes/VBox/SaveBtn
@onready var reset_btn: Button = $MenuPanel/VBox/Tabs/Ajustes/VBox/ResetBtn
@onready var vol_slider: HSlider = $MenuPanel/VBox/Tabs/Ajustes/VBox/VolSlider
@onready var loot_layer: Control = $LootLayer

# Audio players
var _hit_player: AudioStreamPlayer
var selected_hero: String = "sable"
# char selection stats panel refs
var _char_stats_panel: PanelContainer
var _skill_buttons: Array = []
var _hero_mp_bar: ProgressBar = null
var _hero_sp_bar: ProgressBar = null
var _long_press_timer: Timer = null
var _long_press_item_idx: int = -1
var _long_press_triggered: bool = false
var _item_popup: PopupMenu = null
var _popup_item_idx: int = -1
var _inv_page: int = 0
var _shop_entries: Array = []
var _char_stats_name: Label
var _char_stats_sub: Label
var _char_stats_rank: Label
var _char_stats_bars: Array = []
var _char_stats_desc: Label
var _char_stats_radar: Control
var _char_stats_radar_vals: Array = []
var _team_select_screen: Control
var _class_race_screen: Control
var _attrs_screen: Control
var _attrs_list: VBoxContainer
var _attrs_points_lbl: Label
var _attrs_points_lbl2: Label
var _attrs_gold_lbl: Label
var _attrs_char_img: TextureRect
var _attrs_level_lbl: Label
var _attrs_exp_bar: ProgressBar
var _attrs_summary: Label
var _attrs_subtitle_lbl: Label
var _selected_class: String = "Guerreiro"
var _selected_race: String = "Humano"
var _crit_player: AudioStreamPlayer
var _loot_player: AudioStreamPlayer
var _levelup_player: AudioStreamPlayer
var _prev_level: int = 1
var _trauma: float = 0.0
var _shake_t: float = 0.0
var _hit_stop_id: int = 0
var _dying: bool = false
var _shop_gold_lbl: Label
var _vitals_lbl: Label
var _mon_squash_tween: Tween
var _equip_dialog: ConfirmationDialog
var _unequip_dialog: ConfirmationDialog
var _buy_dialog: ConfirmationDialog
var _pending_equip_idx: int = -1
var _pending_unequip_key: String = ""
var _pending_buy_item: Dictionary = {}
var _mon_flash_tween: Tween
var _battle_zoom_tween: Tween
var _footer_xp_bar: ProgressBar
var _footer_xp_pct: Label

func _ready() -> void:
	_gs = get_node_or_null("/root/GameState")
	if _gs == null:
		push_error("FATAL: GameState autoload missing at /root/GameState")
		get_tree().quit(1)
		return
	_apply_safe_area()
	get_viewport().size_changed.connect(_apply_safe_area)
	# keep the root background behind every screen (prevents the start/char-create screens from being covered)
	var _root_bg := get_node_or_null("Bg")
	if _root_bg != null:
		move_child(_root_bg, 0)
	# show start screen first
	start_screen.visible = true
	# load screen backgrounds early so the first frame already has the start image
	_add_screen_bg(start_screen, "res://assets/ui/screens/tela-inicial.jpg")
	_add_screen_bg(char_create, "res://assets/ui/screens/selecao1.png")
	# borders on all screens
	_add_screen_border(start_screen)
	_add_screen_border(char_create)
	_add_screen_border(dungeon_select)
	_add_screen_border(game_root)
	_add_screen_border(menu_panel)
	_build_xp_footer()
	# align char selection screen layout to the mockup
	# remove name input from the selection screen
	var _nl := char_create.get_node_or_null("VBox/NameLabel")
	if _nl: _nl.visible = false
	var _hl := char_create.get_node_or_null("VBox/HeroLabel")
	if _hl: _hl.visible = false
	var _ni := char_create.get_node_or_null("VBox/NameInput")
	if _ni: _ni.visible = false
	# title font 2x
	var _cc_title2 := char_create.get_node_or_null("VBox/Title")
	if _cc_title2: _cc_title2.add_theme_font_size_override("font_size", 48)
	# selected hero preview enlarged to fit invocation circle
	preview_img.custom_minimum_size = Vector2(480, 480)
	# selectable heroes: 2 columns on the left, moved down ~20px
	hero_grid.columns = 4
	var _cc_vbox2 := char_create.get_node_or_null("VBox")
	if _cc_vbox2:
		_cc_vbox2.offset_top = 40
	start_game_btn.text = "INICIAR JORNADA"
	start_game_btn.custom_minimum_size = Vector2(160, 44)
	start_game_btn.add_theme_font_size_override("font_size", 20)
	var _js := StyleBoxFlat.new()
	_js.bg_color = Color(0.95, 0.55, 0.15, 1.0)
	_js.border_color = Color(0.55, 0.35, 0.85, 0.9)
	_js.set_border_width_all(2)
	start_game_btn.add_theme_stylebox_override("normal", _js)
	var _jh := _js.duplicate(); _jh.bg_color = Color(1.0, 0.65, 0.25, 1.0)
	start_game_btn.add_theme_stylebox_override("hover", _jh)
	var _jp := _js.duplicate(); _jp.bg_color = Color(0.75, 0.40, 0.10, 1.0)
	start_game_btn.add_theme_stylebox_override("pressed", _jp)
	start_game_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	# push INICIAR JORNADA button further down
	var _btn_parent := start_game_btn.get_parent()
	if _btn_parent != null:
		var _spacer := Control.new()
		_spacer.custom_minimum_size = Vector2(0, 20)
		_btn_parent.add_child(_spacer)
		_btn_parent.move_child(_spacer, start_game_btn.get_index())
	# frame the selectable heroes on the left side
	var _scroll := char_create.get_node_or_null("VBox/Scroll")
	var _vbox3 := char_create.get_node_or_null("VBox")
	if _scroll != null and _vbox3 != null and _scroll.get_parent() == _vbox3:
		var frame := PanelContainer.new()
		frame.name = "HeroFrame"
		frame.anchor_left = 0.02
		frame.anchor_top = 0.32
		frame.anchor_right = 0.30
		frame.anchor_bottom = 0.68
		char_create.add_child(frame)
		_vbox3.remove_child(_scroll)
		frame.add_child(_scroll)
		_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		var _st := StyleBoxFlat.new()
		_st.bg_color = Color(0, 0, 0, 0.25)
		_st.border_color = Color(0.55, 0.35, 0.85, 0.9)
		_st.set_border_width_all(2)
		frame.add_theme_stylebox_override("panel", _st)
	back_btn_cc.visible = false
	# left character stats panel (matches mockup)
	_char_stats_panel = PanelContainer.new()
	_char_stats_panel.name = "CharStatsPanel"
	_char_stats_panel.anchor_left = 0.70
	_char_stats_panel.anchor_top = 0.12
	_char_stats_panel.anchor_right = 0.98
	_char_stats_panel.anchor_bottom = 0.88
	char_create.add_child(_char_stats_panel)
	var sp_vb := VBoxContainer.new()
	sp_vb.add_theme_constant_override("separation", 6)
	_char_stats_panel.add_child(sp_vb)
	_char_stats_name = Label.new(); _char_stats_name.text = "SABLE"
	_char_stats_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_char_stats_name.add_theme_font_size_override("font_size", 28)
	sp_vb.add_child(_char_stats_name)
	_char_stats_sub = Label.new(); _char_stats_sub.text = ""
	_char_stats_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_char_stats_sub.add_theme_font_size_override("font_size", 20)
	sp_vb.add_child(_char_stats_sub)
	_char_stats_rank = Label.new(); _char_stats_rank.text = "RANK: ★★★★ S"
	_char_stats_rank.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_char_stats_rank.add_theme_font_size_override("font_size", 20)
	sp_vb.add_child(_char_stats_rank)
	var stat_names := ["HP", "MANA", "ATAQUE", "DEFESA", "VELOCIDADE"]
	var stat_colors := [Color(0.9, 0.2, 0.2), Color(0.2, 0.4, 0.9), Color(0.95, 0.8, 0.2), Color(0.3, 0.6, 0.9), Color(0.2, 0.8, 0.3)]
	_char_stats_bars.clear()
	for i in 5:
		var row := HBoxContainer.new()
		var nm := Label.new(); nm.text = stat_names[i]; nm.custom_minimum_size = Vector2(90, 0); nm.add_theme_font_size_override("font_size", 20)
		row.add_child(nm)
		var bar := ProgressBar.new(); bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL; bar.max_value = 100; bar.value = 0
		bar.modulate = stat_colors[i]
		row.add_child(bar)
		sp_vb.add_child(row)
		_char_stats_bars.append(bar)
	_char_stats_radar = Control.new(); _char_stats_radar.custom_minimum_size = Vector2(180, 180)
	_char_stats_radar.draw.connect(func():
		var center := _char_stats_radar.size * 0.5
		var radius: float = min(_char_stats_radar.size.x, _char_stats_radar.size.y) * 0.5 - 14.0
		var n: int = 5
		var names := ["HP", "MANA", "ATK", "DEF", "VEL"]
		# axes
		for i in n:
			var ang := i * TAU / float(n) - PI * 0.5
			var p := center + Vector2(cos(ang), sin(ang)) * radius
			_char_stats_radar.draw_line(center, p, Color(0.5, 0.5, 0.7, 0.6), 1.0)
			# label
			var lp := center + Vector2(cos(ang), sin(ang)) * (radius + 12.0)
			var f := ThemeDB.fallback_font
			_char_stats_radar.draw_string(f, lp + Vector2(-12, 4), names[i], HORIZONTAL_ALIGNMENT_CENTER, 24, 10, Color(0.85, 0.8, 1.0))
		# outline polygon
		var pts := PackedVector2Array()
		for i in n:
			var ang := i * TAU / float(n) - PI * 0.5
			pts.append(center + Vector2(cos(ang), sin(ang)) * radius)
		_char_stats_radar.draw_polyline(pts + PackedVector2Array([pts[0]]), Color(0.7, 0.4, 0.95, 0.7), 1.5)
		# data polygon
		if _char_stats_radar_vals.size() == n:
			var maxv := 1.0
			for v in _char_stats_radar_vals:
				maxv = max(maxv, float(v))
			var dpts := PackedVector2Array()
			for i in n:
				var ang := i * TAU / float(n) - PI * 0.5
				var r: float = (float(_char_stats_radar_vals[i]) / maxv) * radius
				dpts.append(center + Vector2(cos(ang), sin(ang)) * r)
			# fill
			var cols := PackedColorArray()
			for i in dpts.size():
				cols.append(Color(0.7, 0.4, 0.95, 0.35))
			_char_stats_radar.draw_colored_polygon(dpts, Color(0.7, 0.4, 0.95, 0.35))
			_char_stats_radar.draw_polyline(dpts + PackedVector2Array([dpts[0]]), Color(0.9, 0.7, 1.0), 2.0)
		# points
		for i in n:
			var ang := i * TAU / float(n) - PI * 0.5
			var p := center + Vector2(cos(ang), sin(ang)) * radius
			_char_stats_radar.draw_circle(p, 2.0, Color(0.7, 0.4, 0.95))
	)
	sp_vb.add_child(_char_stats_radar)
	_char_stats_radar.queue_redraw()
	_char_stats_desc = Label.new()
	_char_stats_desc.text = ""
	_char_stats_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_char_stats_desc.add_theme_font_size_override("font_size", 20)
	sp_vb.add_child(_char_stats_desc)
	# align char selection screen labels to the mockup
	var _cc_title := char_create.get_node_or_null("VBox/Title")
	if _cc_title:
		_cc_title.text = "SELEÇÃO DE PERSONAGEM"
	var _cc_vbox := char_create.get_node_or_null("VBox")
	if _cc_vbox:
		# add a top action row (class / attrs / return) if not already present
		if _cc_vbox.get_node_or_null("TopActionRow") == null:
			var tar := HBoxContainer.new()
			tar.name = "TopActionRow"
			tar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var atr_btn := Button.new(); atr_btn.text = "ATRIBUTOS"
			var ret_btn := Button.new(); ret_btn.text = "RETORNAR"
			ret_btn.pressed.connect(func(): char_create.visible = false; start_screen.visible = true; start_btn.grab_focus())
			atr_btn.pressed.connect(func():
				_open_attrs_screen())
			# increase size 1.5x
			for _b in [atr_btn, ret_btn]:
				_b.custom_minimum_size = Vector2(180, 54)
				_b.add_theme_font_size_override("font_size", 36)
			tar.add_child(atr_btn)
			tar.add_child(ret_btn)
			_cc_vbox.add_child(tar)
			_cc_vbox.move_child(tar, 0)
	game_root.visible = false
	menu_btn.visible = false
	dungeon_select.visible = false
	menu_panel.visible = false
	battle_bg.visible = false
	# audio bus
	if AudioServer.get_bus_index("SFX") == -1:
		AudioServer.add_bus(1)
		AudioServer.set_bus_name(1, "SFX")
	_hit_player = _make_player("res://assets/audio/hit.wav")
	_crit_player = _make_player("res://assets/audio/crit.wav")
	_loot_player = _make_player("res://assets/audio/loot.wav")
	_levelup_player = _make_player("res://assets/audio/levelup.wav")
	_prev_level = _gs.level
	_gs.load_settings()
	vol_slider.value = _gs.sfx_volume
	if ResourceLoader.exists("res://assets/heroes/%s.png" % _gs.hero_id):
		hero_img.texture = load("res://assets/heroes/%s.png" % _gs.hero_id)
	else:
		hero_img.texture = load("res://assets/heroes/sable.png")
	_build_dungeon_grid()
	_build_shop()
	_build_team()
	_build_achievements()
	_build_onboarding_screens()
	_build_attrs_screen()
	_build_missions()
	_build_craft()
	_build_leaderboard()
	_connect_signals()
	# daily reward button in Ajustes
	var ajustes_vbox2 := menu_panel.get_node("VBox/Tabs/Ajustes/VBox")
	var daily_btn := Button.new()
	daily_btn.text = "Recompensa diaria"
	daily_btn.pressed.connect(func():
		var res: Dictionary = _gs.claim_daily_reward()
		_on_log(str(res.get("msg", "")))
		_refresh_all()
		_build_achievements())
	ajustes_vbox2.add_child(daily_btn)
	tick_timer.timeout.connect(_on_tick)
	tick_timer.start()
	_refresh_all()
	_build_hero_portrait()
	_long_press_timer = Timer.new()
	_long_press_timer.one_shot = true
	_long_press_timer.wait_time = 0.6
	_long_press_timer.timeout.connect(_on_long_press_timeout)
	add_child(_long_press_timer)
	_item_popup = PopupMenu.new()
	_item_popup.id_pressed.connect(_on_item_popup_id_pressed)
	add_child(_item_popup)
	menu_panel.visible = false
	_refresh_inventory()
	# settings tab new layout
	var ajustes_vbox := menu_panel.get_node("VBox/Tabs/Ajustes/VBox")
	for c in ajustes_vbox.get_children():
		c.queue_free()
	var settings_window := PanelContainer.new()
	var settings_vb := VBoxContainer.new()
	settings_vb.add_theme_constant_override("separation", 6)
	settings_window.add_child(settings_vb)
	var _swst := StyleBoxFlat.new()
	_swst.bg_color = Color(0, 0, 0, 0.25)
	_swst.border_color = Color(0.55, 0.35, 0.85, 0.9)
	_swst.set_border_width_all(2)
	settings_window.add_theme_stylebox_override("panel", _swst)
	ajustes_vbox.add_child(settings_window)
	var title := Label.new(); title.text = "Ajustes"
	title.add_theme_font_size_override("font_size", 28)
	settings_vb.add_child(title)
	# Audio section
	var audio_title := Label.new(); audio_title.text = "Audio"
	audio_title.add_theme_font_size_override("font_size", 22)
	settings_vb.add_child(audio_title)
	var vol_lbl := Label.new(); vol_lbl.text = "Volume SFX"
	settings_vb.add_child(vol_lbl)
	var vol_slider2 := HSlider.new()
	vol_slider2.min_value = 0.0; vol_slider2.max_value = 1.0; vol_slider2.step = 0.05
	vol_slider2.value = _gs.sfx_volume
	vol_slider2.value_changed.connect(func(v: float): _gs.sfx_volume = v; _gs.save_settings(); _on_volume_changed(v))
	settings_vb.add_child(vol_slider2)
	vol_slider = vol_slider2
	# Accessibility section
	var acc_title := Label.new(); acc_title.text = "Acessibilidade"
	acc_title.add_theme_font_size_override("font_size", 22)
	settings_vb.add_child(acc_title)
	var cb_shake := CheckBox.new(); cb_shake.text = "Reduzir tremor de tela"
	cb_shake.button_pressed = _gs.reduce_shake
	cb_shake.toggled.connect(func(v: bool): _gs.reduce_shake = v; _gs.save_settings())
	cb_shake.add_theme_font_size_override("font_size", 14)
	settings_vb.add_child(cb_shake)
	var cb_flash := CheckBox.new(); cb_flash.text = "Reduzir flashes"
	cb_flash.button_pressed = _gs.reduce_flash
	cb_flash.toggled.connect(func(v: bool): _gs.reduce_flash = v; _gs.save_settings())
	cb_flash.add_theme_font_size_override("font_size", 14)
	settings_vb.add_child(cb_flash)
	var cb_motion := CheckBox.new(); cb_motion.text = "Reduzir movimento de camera"
	cb_motion.button_pressed = _gs.reduce_motion
	cb_motion.toggled.connect(func(v: bool):
		_gs.reduce_motion = v
		_gs.save_settings()
		if v:
			battle.rotation = 0.0
			battle.scale = Vector2.ONE)
	cb_motion.add_theme_font_size_override("font_size", 14)
	settings_vb.add_child(cb_motion)
	# Optimization section
	var opt_title := Label.new(); opt_title.text = "Otimizacao"
	opt_title.add_theme_font_size_override("font_size", 22)
	settings_vb.add_child(opt_title)
	var cb_particles := CheckBox.new(); cb_particles.text = "Reduzir particulas"
	cb_particles.button_pressed = _gs.reduce_particles
	cb_particles.toggled.connect(func(v: bool): _gs.reduce_particles = v; _gs.save_settings())
	cb_particles.add_theme_font_size_override("font_size", 14)
	settings_vb.add_child(cb_particles)
	var cb_bg := CheckBox.new(); cb_bg.text = "Desativar fundo animado"
	cb_bg.button_pressed = _gs.disable_background
	cb_bg.toggled.connect(func(v: bool):
		_gs.disable_background = v
		_gs.save_settings()
		battle_bg.visible = not v)
	cb_bg.add_theme_font_size_override("font_size", 14)
	settings_vb.add_child(cb_bg)
	var cb_lq := CheckBox.new(); cb_lq.text = "Qualidade baixa"
	cb_lq.button_pressed = _gs.low_quality
	cb_lq.toggled.connect(func(v: bool): _gs.low_quality = v; _gs.save_settings())
	cb_lq.add_theme_font_size_override("font_size", 14)
	settings_vb.add_child(cb_lq)
	var cb_compact := CheckBox.new(); cb_compact.text = "Layout compacto"
	cb_compact.button_pressed = _gs.compact_layout
	cb_compact.toggled.connect(func(v: bool):
		_gs.compact_layout = v
		_gs.save_settings()
		_apply_layout())
	cb_compact.add_theme_font_size_override("font_size", 14)
	settings_vb.add_child(cb_compact)
	# Font size section
	var font_title := Label.new(); font_title.text = "Tamanho da fonte global"
	font_title.add_theme_font_size_override("font_size", 22)
	settings_vb.add_child(font_title)
	var font_slider := HSlider.new()
	font_slider.min_value = 0.8; font_slider.max_value = 1.5; font_slider.step = 0.1
	font_slider.value = _gs.font_scale
	font_slider.value_changed.connect(func(v: float):
		_gs.font_scale = v
		_gs.save_settings()
		ThemeDB.fallback_font_size = int(24 * v))
	settings_vb.add_child(font_slider)
	# Buttons
	var save_btn2 := Button.new(); save_btn2.text = "Salvar jogo"
	save_btn2.pressed.connect(_gs.save)
	settings_vb.add_child(save_btn2)
	save_btn = save_btn2
	var reset_btn2 := Button.new(); reset_btn2.text = "Resetar progresso"
	reset_btn2.pressed.connect(func():
		_gs.reset()
		_refresh_all()
		_refresh_inventory()
		_on_log("Progresso resetado"))
	settings_vb.add_child(reset_btn2)
	reset_btn = reset_btn2
	# apply font scale
	ThemeDB.fallback_font_size = int(24 * _gs.font_scale)
	# apply layout and background
	battle_bg.visible = not _gs.disable_background
	_apply_layout()
	# start screen: only the INICIAR button remains visible
	var _ss_title := start_screen.get_node_or_null("VBox/Title")
	if _ss_title:
		_ss_title.visible = false
	var _ss_sub := start_screen.get_node_or_null("VBox/Subtitle")
	if _ss_sub:
		_ss_sub.visible = false
	# move the start button to the bottom center to match the start screen layout
	var _ss_vbox := start_screen.get_node_or_null("VBox")
	if _ss_vbox:
		_ss_vbox.anchor_left = 0.5
		_ss_vbox.anchor_top = 1.0
		_ss_vbox.anchor_right = 0.5
		_ss_vbox.anchor_bottom = 1.0
		_ss_vbox.offset_left = -200
		_ss_vbox.offset_top = -180
		_ss_vbox.offset_right = 200
		_ss_vbox.offset_bottom = -24
	# bigger button, bigger text, centered
	start_btn.text = "INICIAR"
	start_btn.custom_minimum_size = Vector2(320, 72)
	start_btn.add_theme_font_size_override("font_size", 40)
	start_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_btn.pivot_offset = Vector2(160, 36)
	start_btn.resized.connect(func(): start_btn.pivot_offset = start_btn.size * 0.5)
	# idle pulse animation on the INICIAR button
	var _pulse := create_tween().set_loops()
	_pulse.tween_property(start_btn, "scale", Vector2(1.06, 1.06), 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_pulse.tween_property(start_btn, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	# apply click/select feedback to every button in the tree
	_apply_button_effects()
	start_btn.grab_focus()
	if OS.get_environment("SMOKE") == "1" or OS.get_cmdline_args().has("--smoke"):
		call_deferred("_run_smoke")

func _make_player(path: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = load(path)
	p.bus = "SFX"
	add_child(p)
	return p

func _make_loot_node() -> Control:
	var c := Control.new()
	var img := TextureRect.new()
	img.name = "Img"
	img.custom_minimum_size = Vector2(32, 32)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	c.add_child(img)
	var lbl := Label.new()
	lbl.name = "Lbl"
	lbl.position = Vector2(36, 8)
	c.add_child(lbl)
	return c

func _build_dungeon_grid() -> void:
	_rebuild_dungeon_grid()

func _rebuild_dungeon_grid() -> void:
	for c in dungeon_grid.get_children():
		dungeon_grid.remove_child(c)
		c.queue_free()
	for d in _gs.DUNGEONS:
		var card := _make_dungeon_card(d)
		dungeon_grid.add_child(card)
	_apply_button_effects()

func _make_dungeon_card(d: Dictionary) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(80, 90)
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	var img := TextureRect.new()
	img.custom_minimum_size = Vector2(60, 60)
	img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if ResourceLoader.exists(d.get("bg_path", "")):
		img.texture = load(d["bg_path"])
	else:
		img.texture = load(d["imgs"][0])
	var lbl := Label.new()
	lbl.text = d["name"]
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var req := int(d.get("min_level", 1))
	var lock_lbl := Label.new()
	lock_lbl.text = "Nv %d" % req
	lock_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(img)
	vbox.add_child(lbl)
	vbox.add_child(lock_lbl)
	btn.add_child(vbox)
	if _gs.level < req:
		btn.disabled = true
		img.modulate = Color(0.4, 0.4, 0.4)
	else:
		lock_lbl.visible = false
	btn.pressed.connect(func(): _gs.enter_dungeon(d))
	return btn

func _build_shop() -> void:
	_shop_gold_lbl = Label.new()
	shop_list.add_child(_shop_gold_lbl)
	_shop_entries.clear()
	var cat_map := {
		"Miscelanea": ["Consumivel"],
		"Armas": ["Adaga", "Arco", "Cajado", "Espada", "Martelo", "Orbe", "Pistola"],
		"Luvas": ["Manopla"],
		"Armaduras": ["Peitoral"],
		"Botas": ["Botas"],
		"Cintos": ["Cinto"],
		"Aneis": ["Anel"],
		"Colares": ["Amuleto"],
		"Capacetes": ["Elmo"],
	}
	var order := ["Miscelanea", "Armas", "Armaduras", "Botas", "Cintos", "Aneis", "Colares", "Luvas", "Capacetes"]
	for cname in order:
		var slots: Array = cat_map.get(cname, [])
		var items: Array = []
		for it in _gs.SHOP_ITEMS:
			if bool(it.get("drop_only", false)):
				continue
			if slots.has(str(it.get("slot", ""))):
				items.append(it)
		if items.is_empty():
			continue
		var title := Label.new()
		title.text = cname
		title.add_theme_font_size_override("font_size", 28)
		shop_list.add_child(title)
		var grid := GridContainer.new()
		grid.columns = 4
		shop_list.add_child(grid)
		for item in items:
			var card := PanelContainer.new()
			var vb := VBoxContainer.new()
			vb.add_theme_constant_override("separation", 4)
			card.add_child(vb)
			vb.add_child(_icon_for(str(item.get("icon", "")), 48))
			var name_lbl := Label.new()
			name_lbl.text = "%s (%s)" % [item["name"], item["rarity"]]
			name_lbl.modulate = _gs.RARITY_COLORS.get(item["rarity"], Color.WHITE)
			name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_lbl.add_theme_font_size_override("font_size", 16)
			vb.add_child(name_lbl)
			var lvl_lbl := Label.new()
			lvl_lbl.text = "Nv %d" % int(item.get("min_level", 1))
			lvl_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lvl_lbl.add_theme_font_size_override("font_size", 14)
			vb.add_child(lvl_lbl)
			var cost_lbl := Label.new()
			cost_lbl.text = "%d ouro" % int(item["cost"])
			cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cost_lbl.add_theme_font_size_override("font_size", 14)
			vb.add_child(cost_lbl)
			var buy_btn := Button.new()
			buy_btn.text = "Comprar"
			buy_btn.add_theme_font_size_override("font_size", 16)
			buy_btn.pressed.connect(func():
				_pending_buy_item = item
				var stats := _item_stats_text(item).strip_edges()
				var msg := "Comprar %s por %d ouro?" % [item.get("name", "Item"), int(item["cost"])]
				if stats != "":
					msg += "\n" + stats
				_buy_dialog.dialog_text = msg
				_buy_dialog.popup_centered())
			vb.add_child(buy_btn)
			grid.add_child(card)
			_shop_entries.append({"item": item, "btn": buy_btn})
	_refresh_shop_buttons()
	_apply_button_effects()

func _icon_for(path: String, px: int) -> TextureRect:
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(px, px)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if path != "" and ResourceLoader.exists(path):
		tr.texture = load(path)
	return tr

func _item_stats_text(item: Dictionary) -> String:
	var parts: Array[String] = []
	for k in ["atk", "hp", "def", "esp", "sorte", "mana"]:
		if item.has(k) and int(item[k]) != 0:
			parts.append("%s+%d" % [k.to_upper(), int(item[k])])
	return ("  " + " ".join(parts)) if not parts.is_empty() else ""

func _on_buy_confirmed() -> void:
	if not _pending_buy_item.is_empty():
		_gs.buy_item(_pending_buy_item)
		_refresh_shop_buttons()
		_refresh_inventory()
	_pending_buy_item = {}

func _refresh_shop_buttons() -> void:
	if _shop_gold_lbl:
		_shop_gold_lbl.text = "Loja — Ouro: %d" % _gs.gold
	for e in _shop_entries:
		var item: Dictionary = e["item"]
		var btn: Button = e["btn"]
		btn.disabled = _gs.gold < int(item["cost"]) or _gs.level < int(item.get("min_level", 1))

func _build_team() -> void:
	for c in team_list.get_children():
		c.queue_free()
	var heroes := ["sable", "seraphine", "bjorn", "elyra", "kael", "aurelia", "vesper", "noctis"]
	for h in heroes:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 40)
		var hbox := HBoxContainer.new()
		var img := TextureRect.new()
		img.custom_minimum_size = Vector2(32, 32)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists("res://assets/heroes/%s.png" % h):
			img.texture = load("res://assets/heroes/%s.png" % h)
		var lbl := Label.new()
		lbl.text = h.capitalize()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(img)
		hbox.add_child(lbl)
		btn.add_child(hbox)
		btn.pressed.connect(func(): _toggle_team_member(h))
		team_list.add_child(btn)
	_refresh_team()
	_apply_button_effects()

func _toggle_team_member(h: String) -> void:
	if _gs.team.has(h):
		_gs.team.erase(h)
	else:
		if _gs.team.size() >= 3:
			_on_log("Equipe cheia (max 3)")
			return
		if h == _gs.hero_id:
			_on_log("Heroi principal ja na equipe")
			return
		_gs.team.append(h)
	_gs.hero_stats()
	_gs.save()
	_refresh_team()
	_refresh_all()

func _refresh_team() -> void:
	var i := 0
	var heroes := ["sable", "seraphine", "bjorn", "elyra", "kael", "aurelia", "vesper", "noctis"]
	for btn in team_list.get_children():
		if i >= heroes.size():
			break
		var h: String = heroes[i]
		btn.modulate = Color(1, 0.85, 0.2) if _gs.team.has(h) else Color(1, 1, 1)
		i += 1

func _build_achievements() -> void:
	for c in ach_list.get_children():
		c.queue_free()
	for a in _gs.achievements:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s - %s" % [a.get("name", "?"), a.get("desc", "")]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if bool(a.get("unlocked", false)):
			lbl.modulate = Color(1, 0.85, 0.2)
		else:
			lbl.modulate = Color(0.5, 0.5, 0.5)
		row.add_child(lbl)
		var st := Label.new()
		st.text = "OK" if bool(a.get("unlocked", false)) else "Bloq"
		row.add_child(st)
		ach_list.add_child(row)
	_apply_button_effects()

func _build_missions() -> void:
	for c in miss_list.get_children():
		c.queue_free()
	for m in _gs.missions:
		var row := VBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s - %s (%d/%d)" % [m.get("name", "?"), m.get("desc", ""), int(m.get("progress", 0)), int(m.get("target", 1))]
		row.add_child(lbl)
		if bool(m.get("completed", false)) and not bool(m.get("claimed", false)):
			var btn := Button.new()
			btn.text = "Resgatar (%d ouro)" % int(m.get("reward", 0))
			var mid: String = str(m.get("id", ""))
			btn.pressed.connect(func():
				for mm in _gs.missions:
					if str(mm.get("id", "")) == mid and bool(mm.get("completed", false)) and not bool(mm.get("claimed", false)):
						mm["claimed"] = true
						_gs.gold += int(mm.get("reward", 0))
						_gs.gold_changed.emit(_gs.gold)
						_on_log("Missao resgatada: +%d ouro" % int(mm.get("reward", 0)))
						_gs.save()
				_build_missions()
				_refresh_all())
			row.add_child(btn)
		elif bool(m.get("claimed", false)):
			var done := Label.new()
			done.text = "Concluida"
			done.modulate = Color(0.4, 0.8, 0.4)
			row.add_child(done)
		miss_list.add_child(row)
	_apply_button_effects()

func _build_craft() -> void:
	for c in craft_list.get_children():
		c.queue_free()
	var recipes := [{"id": "espada", "name": "Espada Forjada", "cost": 300}, {"id": "escudo", "name": "Escudo Forjado", "cost": 300}, {"id": "amuleto", "name": "Amuleto Forjado", "cost": 500}]
	for r in recipes:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s - %d ouro" % [r["name"], r["cost"]]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(lbl)
		var btn := Button.new()
		btn.text = "Craftar"
		var rid: String = r["id"]
		btn.pressed.connect(func():
			if _gs.craft_item(rid):
				_build_craft()
				_refresh_inventory()
				_refresh_all())
		row.add_child(btn)
		craft_list.add_child(row)
	_apply_button_effects()

func _build_leaderboard() -> void:
	for c in rank_list.get_children():
		c.queue_free()
	var title := Label.new()
	title.text = "Top 5 jogadores"
	title.add_theme_font_size_override("font_size", 28)
	rank_list.add_child(title)
	if _gs.leaderboard.is_empty():
		var none := Label.new()
		none.text = "Sem dados"
		rank_list.add_child(none)
		return
	var i := 1
	for e in _gs.leaderboard:
		var lbl := Label.new()
		lbl.text = "%d. %s - Nv %d - %d ouro" % [i, e.get("name", "?"), int(e.get("level", 0)), int(e.get("gold", 0))]
		rank_list.add_child(lbl)
		i += 1
	_apply_button_effects()

func _connect_signals() -> void:
	_gs.gold_changed.connect(_on_gold)
	_gs.mana_stones_changed.connect(_on_mana_stones)
	_gs.mana_resource_changed.connect(_on_mana_resource)
	_gs.level_changed.connect(_on_level)
	_gs.exp_changed.connect(func(_c, _n): _refresh_attrs(); _refresh_footer_xp())
	_gs.level_changed.connect(func(_v): _rebuild_dungeon_grid())
	_gs.stats_changed.connect(_on_stats)
	_gs.stat_points_changed.connect(_on_stat_points)
	_gs.hp_changed.connect(_on_hp)
	_gs.monster_changed.connect(_on_monster)
	_gs.dungeon_changed.connect(_on_dungeon_changed)
	_gs.log_message.connect(_on_log)
	_gs.died.connect(_on_died)
	_gs.inventory_changed.connect(_refresh_inventory)
	_gs.combo_changed.connect(_on_combo)
	_gs.skill_cooldown_changed.connect(_on_skill_cooldown_changed)
	_gs.damage_dealt_to_monster.connect(_on_damage_monster)
	_gs.damage_dealt_to_hero.connect(_on_damage_hero)
	_gs.loot_dropped.connect(_on_loot_dropped)

	menu_btn.pressed.connect(_toggle_menu)
	start_btn.pressed.connect(_on_start)
	start_game_btn.pressed.connect(_on_start_game)
	back_btn_cc.pressed.connect(func(): char_create.visible = false; start_screen.visible = true)
	close_menu_btn.pressed.connect(_toggle_menu)
	save_btn.pressed.connect(func(): _gs.save(); _on_log("Jogo salvo"))
	var reset_dialog := ConfirmationDialog.new()
	reset_dialog.title = "Confirmar"
	reset_dialog.dialog_text = "Resetar todo o progresso?"
	reset_dialog.confirmed.connect(_on_reset)
	add_child(reset_dialog)
	reset_btn.pressed.connect(func(): reset_dialog.popup_centered())
	_equip_dialog = ConfirmationDialog.new()
	_equip_dialog.title = "Equipar item"
	_equip_dialog.confirmed.connect(_on_equip_confirmed)
	add_child(_equip_dialog)
	_unequip_dialog = ConfirmationDialog.new()
	_unequip_dialog.title = "Tirar item"
	_unequip_dialog.confirmed.connect(_on_unequip_confirmed)
	add_child(_unequip_dialog)
	_buy_dialog = ConfirmationDialog.new()
	_buy_dialog.title = "Comprar item"
	_buy_dialog.confirmed.connect(_on_buy_confirmed)
	add_child(_buy_dialog)
	vol_slider.value_changed.connect(_on_volume_changed)
	_build_combat_skills()
	# open menu window with 10% transparency and double button font size
	menu_panel.modulate = Color(1, 1, 1, 0.9)
	for b in _collect_buttons(menu_panel):
		b.add_theme_font_size_override("font_size", 48)

func _build_combat_skills() -> void:
	_skill_buttons.clear()
	var vbox := get_node_or_null("VBox")
	if vbox == null:
		return
	var skills := [
		{"name": "Golpe Sombrio", "desc": "Dano físico alto em um alvo. Mana 20 | Recarga 5s"},
		{"name": "Bola de Fogo", "desc": "Dano mágico em área. Mana 25 | Recarga 6s"},
		{"name": "Cura Vital", "desc": "Recupera HP do herói. Mana 30 | Recarga 8s"},
		{"name": "Escudo Arcano", "desc": "Aumenta defesa por alguns segundos. Mana 20 | Recarga 10s"},
		{"name": "Golpe Crítico", "desc": "Próximo ataque sempre crítico. Mana 15 | Recarga 7s"},
		{"name": "Roubo de Vida", "desc": "Cura baseada no dano causado. Mana 25 | Recarga 6s"},
		{"name": "Tempestade de Mana", "desc": "Dano mágico e recupera mana. Mana 30 | Recarga 8s"},
		{"name": "Investida", "desc": "Dano físico e aumenta velocidade. Mana 20 | Recarga 5s"},
		{"name": "Bencao do Monarca", "desc": "Buff de ataque e defesa. Mana 40 | Recarga 12s"},
		{"name": "Ultimato", "desc": "Dano massivo com recarga longa. Mana 50 | Recarga 15s"},
	]
	var grid := GridContainer.new()
	grid.columns = 5
	for i in skills.size():
		var s: Dictionary = skills[i]
		var btn := Button.new()
		btn.text = s["name"]
		btn.tooltip_text = s["desc"]
		btn.custom_minimum_size = Vector2(100, 40)
		btn.modulate = Color(1, 1, 1, 0.9)
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.08, 0.06, 0.16, 0.9)
		st.border_color = Color(0.55, 0.35, 0.85, 0.9)
		st.set_border_width_all(2)
		btn.add_theme_stylebox_override("normal", st)
		var sh := st.duplicate(); sh.bg_color = Color(0.16, 0.12, 0.26, 0.9)
		btn.add_theme_stylebox_override("hover", sh)
		var sp := st.duplicate(); sp.bg_color = Color(0.04, 0.03, 0.10, 0.9)
		btn.add_theme_stylebox_override("pressed", sp)
		btn.add_theme_font_size_override("font_size", 16)
		var idx := i
		btn.pressed.connect(func(): _on_use_skill(idx))
		grid.add_child(btn)
		_skill_buttons.append(btn)
	vbox.add_child(grid)
	# Back button
	back_btn = Button.new()
	back_btn.text = "Voltar"
	back_btn.custom_minimum_size = Vector2(120, 40)
	back_btn.pressed.connect(_on_back)
	vbox.add_child(back_btn)
	var _logn := get_node_or_null("VBox/Log")
	if _logn != null:
		vbox.move_child(grid, _logn.get_index())
		vbox.move_child(back_btn, _logn.get_index() + 1)
	_apply_button_effects()

func _on_use_skill(idx: int) -> void:
	var names := ["Golpe Sombrio", "Bola de Fogo", "Cura Vital", "Escudo Arcano", "Golpe Critico", "Roubo de Vida", "Tempestade de Mana", "Investida", "Bencao do Monarca", "Ultimato"]
	if idx < 0 or idx >= names.size():
		return
	_gs.use_skill(idx)

func _style_bar(bar: ProgressBar, color: Color) -> void:
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.15, 0.15, 0.15, 0.8)
	bar.add_theme_stylebox_override("background", st)
	var fill := StyleBoxFlat.new()
	fill.bg_color = color
	bar.add_theme_stylebox_override("fill", fill)

func _build_hero_portrait() -> void:
	var hero_vbox := get_node_or_null("VBox/Battle/Hero/VBox")
	if hero_vbox == null:
		return
	# circle portrait
	var panel := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0, 0, 0, 0)
	st.border_color = Color(0.9, 0.9, 0.9, 0.9)
	st.set_border_width_all(2)
	st.corner_radius_top_left = 40
	st.corner_radius_top_right = 40
	st.corner_radius_bottom_left = 40
	st.corner_radius_bottom_right = 40
	panel.add_theme_stylebox_override("panel", st)
	panel.custom_minimum_size = Vector2(80, 80)
	if hero_img.get_parent() != null:
		hero_img.get_parent().remove_child(hero_img)
	hero_img.custom_minimum_size = Vector2(76, 76)
	hero_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hero_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	panel.add_child(hero_img)
	hero_vbox.add_child(panel)
	hero_vbox.move_child(panel, 0)
	# style HP bar red
	_style_bar(hero_bar, Color(1, 0.2, 0.2))
	# MP bar blue
	_hero_mp_bar = ProgressBar.new()
	_hero_mp_bar.custom_minimum_size = Vector2(120, 12)
	_hero_mp_bar.max_value = _gs.mana_max
	_hero_mp_bar.value = _gs.mana_cur
	_style_bar(_hero_mp_bar, Color(0.2, 0.4, 1.0))
	hero_vbox.add_child(_hero_mp_bar)
	# SP bar green
	_hero_sp_bar = ProgressBar.new()
	_hero_sp_bar.custom_minimum_size = Vector2(120, 12)
	_hero_sp_bar.max_value = 100
	_hero_sp_bar.value = 0
	_style_bar(_hero_sp_bar, Color(0.2, 0.9, 0.3))
	hero_vbox.add_child(_hero_sp_bar)

func _on_long_press_timeout() -> void:
	_long_press_triggered = true
	if _long_press_item_idx >= 0 and _long_press_item_idx < _gs.inventory.size():
		_show_item_popup(_long_press_item_idx)

func _show_item_popup(idx: int) -> void:
	_popup_item_idx = idx
	_item_popup.clear()
	var item: Dictionary = _gs.inventory[idx]
	var is_cons: bool = bool(item.get("consumable", false))
	if not is_cons:
		_item_popup.add_item("Equipar", 0)
	if is_cons:
		_item_popup.add_item("Usar", 1)
	_item_popup.add_item("Vender", 2)
	_item_popup.add_item("Descartar", 3)
	_item_popup.popup_centered()

func _on_item_popup_id_pressed(id: int) -> void:
	var idx := _popup_item_idx
	if idx < 0 or idx >= _gs.inventory.size():
		return
	match id:
		0:
			_pending_equip_idx = idx
			var it: Dictionary = _gs.inventory[idx]
			var key := str(it.get("slot_key", ""))
			var slot_name := str(it.get("slot", _gs._slot_label(key)))
			var stats := _item_stats_text(it).strip_edges()
			var msg := "Equipar %s no slot %s?" % [it.get("name", "Item"), slot_name]
			if stats != "":
				msg += "\n" + stats
			if _gs.equipped.has(key):
				var old: Dictionary = _gs.equipped[key]
				msg += "\nSubstitui: %s" % old.get("name", "?")
			_equip_dialog.dialog_text = msg
			_equip_dialog.popup_centered()
		1:
			_gs.use_consumable(idx)
			_refresh_inventory()
		2:
			_gs.sell_item(idx)
			_refresh_inventory()
		3:
			_gs.discard_item(idx)
			_refresh_inventory()

func _apply_layout() -> void:
	var vb := menu_panel.get_node_or_null("VBox")
	if vb:
		vb.add_theme_constant_override("separation", 4 if _gs.compact_layout else 8)

func _on_tick() -> void:
	_gs.tick()

func _on_gold(v: int) -> void:
	gold_label.text = "Ouro %d" % v
	_refresh_shop_buttons()
	_refresh_vitals()

func _on_mana_stones(v: int) -> void:
	mana_label.text = "Mana %d" % v
	_refresh_attrs()

func _on_mana_resource(cur: int, mx: int) -> void:
	if has_node("VBox/Header/Stats/MP"):
		get_node("VBox/Header/Stats/MP").text = "MP %d/%d" % [cur, mx]
	if _hero_mp_bar:
		_hero_mp_bar.max_value = mx
		_hero_mp_bar.value = cur
	_refresh_vitals()

func _on_level(v: int) -> void:
	lvl_label.text = "Nível %d" % v
	if v > _prev_level:
		_levelup_player.play()
	_prev_level = v

func _on_stats(atk: int, max_hp: int, def: int, esp: int, sorte: int, inteligencia: int) -> void:
	power_label.text = "Poder %d" % (atk + max_hp + def + esp + sorte + inteligencia)
	_refresh_attrs()

func _on_stat_points(v: int) -> void:
	_refresh_attrs()

func _on_hp(cur: int, mx: int) -> void:
	hero_bar.max_value = mx
	hero_bar.value = cur
	hero_hp_text.text = "%d / %d" % [maxi(0, cur), mx]
	if _hero_sp_bar:
		_hero_sp_bar.value = _gs.combo
	_refresh_vitals()

func _vitals_text() -> String:
	return "Vida %d/%d | Mana %d/%d | Ouro %d" % [_gs.hp, _gs.max_hp, _gs.mana_cur, _gs.mana_max, _gs.gold]

func _refresh_vitals() -> void:
	if _vitals_lbl and is_instance_valid(_vitals_lbl):
		_vitals_lbl.text = _vitals_text()

func _on_monster(tex: Texture2D, name: String, cur: int, mx: int) -> void:
	if _mon_squash_tween and _mon_squash_tween.is_valid():
		_mon_squash_tween.kill()
	if _mon_flash_tween and _mon_flash_tween.is_valid():
		_mon_flash_tween.kill()
	mon_img.modulate = Color(1, 1, 1, 0)
	mon_img.scale = Vector2(0.4, 0.4)
	if tex:
		mon_img.texture = tex
	mon_name.text = name
	mon_bar.max_value = mx
	mon_bar.value = cur
	mon_hp_text.text = "%d / %d" % [maxi(0, cur), mx]
	mon_img.pivot_offset = mon_img.size * 0.5
	# entrance pop-in
	var tw := create_tween()
	tw.tween_property(mon_img, "scale", Vector2(1.15, 1.15), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(mon_img, "modulate:a", 1.0, 0.18)
	tw.tween_property(mon_img, "scale", Vector2.ONE, 0.12)
	_mon_squash_tween = create_tween()
	_mon_squash_tween.tween_property(mon_img, "scale", Vector2(1.1, 1.1), 0.08)
	_mon_squash_tween.tween_property(mon_img, "scale", Vector2.ONE, 0.12)

func _on_dungeon_changed(dname: String) -> void:
	if dname == "":
		battle_bg.visible = false
		dungeon_select.visible = true
		battle.visible = false
		# focus first dungeon card for gamepad
		if dungeon_grid.get_child_count() > 0:
			dungeon_grid.get_child(0).grab_focus()
	else:
		for d in _gs.DUNGEONS:
			if d["name"] == dname and ResourceLoader.exists(d.get("bg_path", "")):
				battle_bg.texture = load(d["bg_path"])
				battle_bg.visible = true
				break
		dungeon_select.visible = false
		battle.visible = true
		if _skill_buttons.size() > 0:
			_skill_buttons[0].grab_focus()

func _on_log(text: String) -> void:
	log_box.append_text(text + "\n")

func _on_died() -> void:
	_dying = true
	_trauma = 0.0
	battle.position = Vector2.ZERO
	_hit_stop(0.12, 0.05)
	var tw := create_tween()
	tw.tween_property(battle, "position:x", 10.0, 0.05)
	tw.tween_property(battle, "position:x", -10.0, 0.05)
	tw.tween_property(battle, "position:x", 0.0, 0.05)
	tw.finished.connect(func(): _dying = false)

func _on_back() -> void:
	_gs.leave_dungeon()

func _on_combo(v: int) -> void:
	combo_label.text = "Combo %d" % v
	if _hero_sp_bar:
		_hero_sp_bar.value = v

func _on_damage_monster(amount: int, is_crit: bool) -> void:
	# hero attack pulse
	if not _gs.reduce_motion:
		var ht := create_tween()
		hero_img.scale = Vector2(1.08, 0.95)
		ht.tween_property(hero_img, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var pos := mon_img.global_position - dmg_layer.global_position
	# flash (white, or static tint if reduce-flash)
	if _mon_flash_tween and _mon_flash_tween.is_valid():
		_mon_flash_tween.kill()
	var flash_color := Color(1.6, 1.6, 1.6) if not _gs.reduce_flash else Color(1.15, 0.95, 0.95)
	mon_img.modulate = flash_color
	_mon_flash_tween = create_tween()
	_mon_flash_tween.tween_property(mon_img, "modulate", Color.WHITE, 0.12)
	# squash & stretch
	if _mon_squash_tween and _mon_squash_tween.is_valid():
		_mon_squash_tween.kill()
	mon_img.scale = Vector2(1.25, 0.75)
	_mon_squash_tween = create_tween()
	_mon_squash_tween.tween_property(mon_img, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_crit:
		show_damage("CRÍTICO -%d" % amount, pos.x + 40, pos.y, Color(1, 0.85, 0.2))
		_crit_player.play()
		_trauma = clampf(_trauma + 0.8, 0.0, 1.0)
		_hit_stop(0.10, 0.05)
		if OS.has_feature("mobile"):
			Input.vibrate_handheld(40)
		if not _gs.reduce_motion:
			_zoom_punch()
	else:
		show_damage("-%d" % amount, pos.x + 40, pos.y, Color(1, 0.32, 0.32))
		_hit_player.play()
		_trauma = clampf(_trauma + 0.25, 0.0, 1.0)

func _on_damage_hero(amount: int) -> void:
	var pos := hero_img.global_position - dmg_layer.global_position
	show_damage("-%d" % amount, pos.x + 40, pos.y, Color(1, 0.32, 0.32))

func _on_skill_cooldown_changed(idx: int, left: float) -> void:
	if idx < 0 or idx >= _skill_buttons.size():
		return
	var btn: Button = _skill_buttons[idx]
	btn.disabled = left > 0.0

func _on_loot_dropped(items: Array) -> void:
	_loot_player.play()
	for it in items:
		_spawn_loot(it)

func _spawn_loot(it: Dictionary) -> void:
	var node := _make_loot_node()
	loot_layer.add_child(node)
	var img: TextureRect = node.get_node("Img")
	var lbl: Label = node.get_node("Lbl")
	var text := ""
	match it["type"]:
		"gold":
			text = "+%d ouro" % it["amount"]
			img.modulate = Color(1, 0.85, 0.2)
			if ResourceLoader.exists("res://assets/icons/ic_chest.png"):
				img.texture = load("res://assets/icons/ic_chest.png")
		"mana":
			text = "+%d mana" % it["amount"]
			if ResourceLoader.exists("res://assets/icons/ic_gem.png"):
				img.texture = load("res://assets/icons/ic_gem.png")
		"gear":
			text = it["name"]
			img.modulate = _gs.RARITY_COLORS.get(it.get("rarity", "Comum"), Color.WHITE)
			if ResourceLoader.exists(str(it.get("icon", ""))):
				img.texture = load(str(it.get("icon", "")))
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 28)
	node.position = Vector2(mon_img.global_position.x - loot_layer.global_position.x, mon_img.global_position.y - loot_layer.global_position.y)
	node.scale = Vector2(0.3, 0.3)
	node.modulate.a = 0.0
	var tw := create_tween()
	# pop-in
	tw.tween_property(node, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(node, "modulate:a", 1.0, 0.2)
	tw.tween_property(node, "scale", Vector2.ONE, 0.1)
	# float up and fade
	tw.tween_property(node, "position", node.position + Vector2(0, -80), 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(node, "modulate:a", 0.0, 0.9)
	tw.finished.connect(func(): node.queue_free())

func _on_reset() -> void:
	_gs.reset()
	_refresh_all()
	_refresh_inventory()
	_on_log("Progresso resetado")

func _on_volume_changed(v: float) -> void:
	var idx := AudioServer.get_bus_index("SFX")
	AudioServer.set_bus_volume_db(idx, linear_to_db(v))
	AudioServer.set_bus_mute(idx, v <= 0.0)
	_gs.sfx_volume = v
	_gs.save_settings()

func _add_screen_bg(parent: Control, path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	var tex = load(path)
	if tex == null:
		return
	var old_bg = parent.get_node_or_null("Bg")
	# keep the old (dark) background visible as a fallback so a failed texture load never leaves a black screen
	var bg := TextureRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg.texture = tex
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(bg)
	if old_bg:
		parent.move_child(bg, old_bg.get_index() + 1)
	else:
		parent.move_child(bg, 0)

func _add_screen_border(parent: Control) -> void:
	if parent == null or not is_instance_valid(parent):
		return
	if parent.get_node_or_null("ScreenBorder") != null:
		return
	var border := PanelContainer.new()
	border.name = "ScreenBorder"
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_color = Color(0.55, 0.35, 0.85, 0.9)
	style.set_border_width_all(3)
	style.set_corner_radius_all(6)
	border.add_theme_stylebox_override("panel", style)
	parent.add_child(border)

func _build_xp_footer() -> void:
	var footer := HBoxContainer.new()
	footer.name = "XpFooter"
	footer.add_theme_constant_override("separation", 8)
	var lbl := Label.new()
	lbl.text = "EXP"
	footer.add_child(lbl)
	_footer_xp_bar = ProgressBar.new()
	_footer_xp_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_footer_xp_bar.custom_minimum_size = Vector2(0, 20)
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.12, 0.25, 0.78, 1)
	bg_style.border_color = Color(0.05, 0.12, 0.5, 1)
	bg_style.set_border_width_all(2)
	bg_style.set_corner_radius_all(4)
	_footer_xp_bar.add_theme_stylebox_override("background", bg_style)
	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = Color(0.85, 0.15, 0.15, 1)
	fill_style.set_corner_radius_all(4)
	_footer_xp_bar.add_theme_stylebox_override("fill", fill_style)
	footer.add_child(_footer_xp_bar)
	_footer_xp_pct = Label.new()
	_footer_xp_pct.text = "0%"
	_footer_xp_pct.custom_minimum_size = Vector2(52, 0)
	footer.add_child(_footer_xp_pct)
	game_root.add_child(footer)
	_refresh_footer_xp()

func _refresh_footer_xp() -> void:
	if _footer_xp_bar == null or not is_instance_valid(_footer_xp_bar):
		return
	var need: int = maxi(1, _gs.exp_to_next)
	_footer_xp_bar.max_value = need
	_footer_xp_bar.value = clampi(_gs.exp, 0, need)
	var pct: int = int(round(100.0 * float(_gs.exp) / float(need)))
	if _footer_xp_pct != null and is_instance_valid(_footer_xp_pct):
		_footer_xp_pct.text = "%d%%" % pct

func _build_onboarding_screens() -> void:
	pass

func _build_attrs_screen() -> void:
	_attrs_screen = Control.new()
	_attrs_screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	_attrs_screen.visible = false
	add_child(_attrs_screen)
	_add_screen_bg(_attrs_screen, "res://assets/ui/screens/atributos1.png")
	_add_screen_border(_attrs_screen)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 12; vb.offset_top = 12; vb.offset_right = -12; vb.offset_bottom = -12
	_attrs_screen.add_child(vb)
	var top := HBoxContainer.new()
	vb.add_child(top)
	var back := Button.new(); back.text = "VOLTAR"
	back.pressed.connect(_close_attrs_screen)
	top.add_child(back)
	var title := Label.new(); title.text = "ATRIBUTOS DO PERSONAGEM"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	top.add_child(title)
	_attrs_points_lbl = Label.new(); _attrs_points_lbl.text = "PONTOS: 0"
	top.add_child(_attrs_points_lbl)
	_attrs_gold_lbl = Label.new(); _attrs_gold_lbl.text = "GOLD: 0"
	top.add_child(_attrs_gold_lbl)
	_attrs_subtitle_lbl = Label.new()
	_attrs_subtitle_lbl.text = ""
	_attrs_subtitle_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_attrs_subtitle_lbl.add_theme_font_size_override("font_size", 36)
	vb.add_child(_attrs_subtitle_lbl)
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(body)
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(left)
	_attrs_char_img = TextureRect.new()
	_attrs_char_img.custom_minimum_size = Vector2(540, 540)
	_attrs_char_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_attrs_char_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	left.add_child(_attrs_char_img)
	_attrs_level_lbl = Label.new(); _attrs_level_lbl.text = "NÍVEL 1"
	_attrs_level_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	left.add_child(_attrs_level_lbl)
	_attrs_exp_bar = ProgressBar.new(); _attrs_exp_bar.max_value = 100; _attrs_exp_bar.value = 0
	left.add_child(_attrs_exp_bar)
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(right)
	var points_box := PanelContainer.new()
	var points_vb := VBoxContainer.new()
	points_box.add_child(points_vb)
	var panel_title := Label.new(); panel_title.text = "DISTRIBUIR PONTOS"
	panel_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	panel_title.add_theme_font_size_override("font_size", 36)
	points_vb.add_child(panel_title)
	_attrs_points_lbl2 = Label.new(); _attrs_points_lbl2.text = "PONTOS DISPONÍVEIS: 0"
	_attrs_points_lbl2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_attrs_points_lbl2.add_theme_font_size_override("font_size", 36)
	points_vb.add_child(_attrs_points_lbl2)
	var _pst := StyleBoxFlat.new()
	_pst.bg_color = Color(0, 0, 0, 0.1)
	_pst.border_color = Color(0.55, 0.35, 0.85, 0.9)
	_pst.set_border_width_all(2)
	points_box.add_theme_stylebox_override("panel", _pst)
	right.add_child(points_box)
	_attrs_list = VBoxContainer.new()
	right.add_child(_attrs_list)
	_attrs_summary = Label.new(); _attrs_summary.text = ""
	right.add_child(_attrs_summary)
	var btns := HBoxContainer.new()
	right.add_child(btns)
	var resetb := Button.new(); resetb.text = "REDEFINIR"
	resetb.custom_minimum_size = Vector2(150, 60)
	resetb.add_theme_font_size_override("font_size", 42)
	resetb.pressed.connect(func(): _gs.reset_points(); _refresh_attrs_screen())
	btns.add_child(resetb)
	var confirmb := Button.new(); confirmb.text = "CONFIRMAR"
	confirmb.custom_minimum_size = Vector2(150, 60)
	confirmb.add_theme_font_size_override("font_size", 42)
	confirmb.pressed.connect(_finish_onboarding)
	btns.add_child(confirmb)

func _open_attrs_screen() -> void:
	_refresh_attrs_screen()
	_attrs_screen.visible = true

func _close_attrs_screen() -> void:
	_attrs_screen.visible = false

func _refresh_attrs_screen() -> void:
	if _attrs_screen == null or not is_instance_valid(_attrs_screen):
		return
	if ResourceLoader.exists("res://assets/heroes/%s.png" % _gs.hero_id):
		_attrs_char_img.texture = load("res://assets/heroes/%s.png" % _gs.hero_id)
	_attrs_level_lbl.text = "NÍVEL %d" % _gs.level
	_attrs_exp_bar.max_value = max(1, _gs.exp_to_next)
	_attrs_exp_bar.value = _gs.exp
	_attrs_points_lbl.text = "PONTOS: %d" % _gs.stat_points
	_attrs_points_lbl2.text = "PONTOS DISPONÍVEIS: %d" % _gs.stat_points
	_attrs_gold_lbl.text = "GOLD: %d" % _gs.gold
	if _attrs_subtitle_lbl != null:
		_attrs_subtitle_lbl.text = "%s — %s (RANK S)" % [_gs.hero_name, _gs.hero_class]
	for c in _attrs_list.get_children():
		c.queue_free()
	var attrs := [
		["FORÇA", "atk", _gs.atk, "res://assets/icons/ic_sword.png"],
		["AGILIDADE", "esp", _gs.esp, "res://assets/icons/ic_key.png"],
		["VITALIDADE", "hp", _gs.max_hp, "res://assets/icons/ic_heal.png"],
		["INTELIGÊNCIA", "inteligencia", _gs.inteligencia, "res://assets/icons/ic_magic.png"],
		["DESTREZA", "def", _gs.def, "res://assets/icons/ic_shield.png"],
		["SORTE", "sorte", _gs.sorte, "res://assets/icons/ic_gem.png"],
	]
	for a in attrs:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		row.add_child(_icon_for(str(a[3]), 24))
		var lbl := Label.new()
		lbl.text = str(a[0])
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 36)
		row.add_child(lbl)
		var val := Label.new()
		val.text = str(a[2])
		val.custom_minimum_size = Vector2(48, 0)
		val.add_theme_font_size_override("font_size", 36)
		row.add_child(val)
		var minus := Button.new(); minus.text = "-"
		minus.custom_minimum_size = Vector2(44, 44)
		minus.add_theme_font_size_override("font_size", 42)
		var attr_name: String = a[1]
		minus.pressed.connect(func():
			if _gs.unspend_point(attr_name):
				_refresh_attrs_screen())
		minus.disabled = int(_gs.point_bonus.get(attr_name, 0)) <= 0
		row.add_child(minus)
		var plus := Button.new(); plus.text = "+"
		plus.custom_minimum_size = Vector2(44, 44)
		plus.add_theme_font_size_override("font_size", 42)
		plus.pressed.connect(func():
			if _gs.spend_point(attr_name):
				_refresh_attrs_screen())
		plus.disabled = _gs.stat_points <= 0
		row.add_child(plus)
		var one := Label.new(); one.text = "+1"
		one.add_theme_font_size_override("font_size", 20)
		row.add_child(one)
		_attrs_list.add_child(row)
		_attrs_summary.text = "Dano Físico: %d  Defesa: %d  Dano Mágico: %d  Velocidade: %d  Crítico: %.1f%%" % [_gs.atk * 10, _gs.def, _gs.esp * 10, _gs.sorte, _gs.sorte * 0.5]
	_apply_button_effects()



func _finish_onboarding() -> void:
	_gs.hero_class = _selected_class
	_gs.hero_race = _selected_race
	_attrs_screen.visible = false
	char_create.visible = false
	game_root.visible = true
	menu_btn.visible = true
	if _gs.dungeon.is_empty():
		dungeon_select.visible = true
		battle_bg.visible = false
	else:
		dungeon_select.visible = false
		battle.visible = true
		_on_dungeon_changed(_gs.dungeon["name"])
	_gs.save()

func _on_start() -> void:
	start_screen.visible = false
	char_create.visible = true
	print("CHARSELECT")
	_build_hero_grid()
	if hero_grid.get_child_count() > 0 and hero_grid.get_child(0) is Control:
		hero_grid.get_child(0).grab_focus()
	else:
		start_game_btn.grab_focus()

func _build_hero_grid() -> void:
	var _sc := hero_grid.get_parent() as ScrollContainer
	if _sc:
		_sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		_sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	for c in hero_grid.get_children():
		hero_grid.remove_child(c)
		c.queue_free()
	hero_grid.columns = 4
	hero_grid.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var heroes := ["sable", "seraphine", "bjorn", "elyra", "kael", "aurelia", "vesper", "noctis"]
	for h in heroes:
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(160, 180)
		var vbox := VBoxContainer.new()
		var img := TextureRect.new()
		img.custom_minimum_size = Vector2(120, 120)
		img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		if ResourceLoader.exists("res://assets/heroes/%s.png" % h):
			img.texture = load("res://assets/heroes/%s.png" % h)
		var lbl := Label.new()
		lbl.text = h.capitalize()
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 24)
		vbox.add_child(img)
		vbox.add_child(lbl)
		btn.add_child(vbox)
		btn.text = h.capitalize()
		btn.add_theme_color_override("font_color", Color(0, 0, 0, 0))
		btn.pressed.connect(func(): selected_hero = h; _highlight_hero())
		hero_grid.add_child(btn)
	# explicit focus neighbors for gamepad D-pad navigation
	var _btns := hero_grid.get_children()
	for _idx in _btns.size():
		var _b: Button = _btns[_idx]
		_b.focus_mode = Control.FOCUS_ALL
		if _idx + 4 < _btns.size():
			_b.focus_neighbor_bottom = _b.get_path_to(_btns[_idx + 4])
		if _idx - 4 >= 0:
			_b.focus_neighbor_top = _b.get_path_to(_btns[_idx - 4])
		if _idx % 4 != 0 and _idx - 1 >= 0:
			_b.focus_neighbor_left = _b.get_path_to(_btns[_idx - 1])
		if _idx % 4 != 3 and _idx + 1 < _btns.size():
			_b.focus_neighbor_right = _b.get_path_to(_btns[_idx + 1])
	_highlight_hero()
	_apply_button_effects()

func _highlight_hero() -> void:
	var i := 0
	var heroes := ["sable", "seraphine", "bjorn", "elyra", "kael", "aurelia", "vesper", "noctis"]
	for btn in hero_grid.get_children():
		if i >= heroes.size():
			break
		btn.modulate = Color(1, 1, 1) if heroes[i] != selected_hero else Color(1, 0.85, 0.2)
		i += 1
	if ResourceLoader.exists("res://assets/heroes/%s.png" % selected_hero):
		preview_img.texture = load("res://assets/heroes/%s.png" % selected_hero)
	_refresh_char_stats_panel()

func _hero_info(h: String) -> Dictionary:
	match h:
		"sable":
			return {"name": "SABLE", "sub": "LORD DAS SOMBRAS (NECROMANTE)", "rank": "RANK: ★★★★ S", "desc": "Mestre das sombras capaz de invocar e\ncomandar exércitos de mortos-vivos.\nSuas lâminas cortam a escuridão.", "hp": 100, "mana": 50, "atk": 14, "def": 4, "speed": 8}
		"seraphine":
			return {"name": "SERAPHINE", "sub": "ARCANISTA DO CREPÚSCULO", "rank": "RANK: ★★★★ A", "desc": "Maga das estrelas que tece feitiços\nde luz e sombra. Seu poder arcano\nquebra as defesas inimigas.", "hp": 80, "mana": 80, "atk": 10, "def": 3, "speed": 6}
		"bjorn":
			return {"name": "BJORN", "sub": "GUARDIÃO DA FORJA", "rank": "RANK: ★★★ B", "desc": "Guerreiro robusto forjado no gelo.\nSua armadura resiste aos golpes\nmais pesados do campo de batalha.", "hp": 140, "mana": 40, "atk": 8, "def": 10, "speed": 4}
		"elyra":
			return {"name": "ELYRA", "sub": "CAÇADORA DO VENTO", "rank": "RANK: ★★★★ A", "desc": "Arqueira ágil que nunca erra\no alvo. Suas flechas perfuram\naté as armaduras mais densas.", "hp": 90, "mana": 50, "atk": 13, "def": 4, "speed": 9}
		"kael":
			return {"name": "KAEL", "sub": "LÂMINA DAS SOMBRAS", "rank": "RANK: ★★★★ A", "desc": "Assassino silencioso que ataca\ndas trevas. Críticos devastadores\nsão sua marca registrada.", "hp": 90, "mana": 50, "atk": 12, "def": 5, "speed": 10}
		"aurelia":
			return {"name": "AURELIA", "sub": "PALADINA DA LUZ", "rank": "RANK: ★★★★ S", "desc": "Paladina sagrada que cura\ne protege seus aliados.\nEscudo inquebrável da equipe.", "hp": 120, "mana": 60, "atk": 9, "def": 12, "speed": 5}
		"vesper":
			return {"name": "VESPER", "sub": "NECROMANTE DO ABISMO", "rank": "RANK: ★★★★ A", "desc": "Invocador de mortos que\nmanipula almas. Sua magia\ndrena a vida dos inimigos.", "hp": 85, "mana": 90, "atk": 11, "def": 4, "speed": 6}
		"noctis":
			return {"name": "NOCTIS", "sub": "CAVALEIRO DA ESCURIDÃO", "rank": "RANK: ★★★★ S", "desc": "Cavaleiro sombrio que\nempunha a lâmina do caos.\nPoder e defesa equilibrados.", "hp": 110, "mana": 45, "atk": 13, "def": 9, "speed": 5}
	return {"name": h.to_upper(), "sub": "", "rank": "RANK: ★★★ S", "desc": "", "hp": 100, "mana": 50, "atk": 10, "def": 5, "speed": 5}

func _refresh_char_stats_panel() -> void:
	if _char_stats_name == null or not is_instance_valid(_char_stats_name):
		return
	var info := _hero_info(selected_hero)
	_char_stats_name.text = str(info.get("name", selected_hero.to_upper()))
	_char_stats_sub.text = str(info.get("sub", ""))
	_char_stats_rank.text = str(info.get("rank", "RANK: ★★★ S"))
	var vals := [int(info.get("hp", 100)), int(info.get("mana", 50)), int(info.get("atk", 10)) * 10, int(info.get("def", 5)), int(info.get("speed", 5))]
	_char_stats_radar_vals = vals.duplicate()
	for i in _char_stats_bars.size():
		var bar: ProgressBar = _char_stats_bars[i]
		var v: float = float(vals[i])
		bar.max_value = max(1.0, v * 1.5)
		bar.value = v
	_char_stats_desc.text = str(info.get("desc", ""))
	if _char_stats_radar != null and is_instance_valid(_char_stats_radar):
		_char_stats_radar.queue_redraw()

func _on_start_game() -> void:
	var pname: String = name_input.text.strip_edges()
	if pname == "":
		pname = selected_hero.capitalize()
	_gs.hero_id = selected_hero
	_gs.hero_name = pname
	if ResourceLoader.exists("res://assets/heroes/%s.png" % selected_hero):
		hero_img.texture = load("res://assets/heroes/%s.png" % selected_hero)
	char_create.visible = false
	_gs.hero_class = "Aventureiro"
	_gs.hero_race = "Humano"
	_selected_class = _gs.hero_class
	_selected_race = _gs.hero_race
	_open_attrs_screen()

func _apply_safe_area() -> void:
	var safe := DisplayServer.get_display_safe_area()
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0 or vp.y <= 0:
		return
	if safe.size.x <= 0 or safe.size.y <= 0:
		# platform does not report a safe area; use the full viewport
		offset_left = 0
		offset_top = 0
		offset_right = 0
		offset_bottom = 0
		print("SAFEAREA unavailable; using full viewport")
		return
	# clamp insets so a bad report cannot collapse the layout to zero/negative size
	var left_inset: int = clampi(safe.position.x, 0, int(vp.x) - 1)
	var top_inset: int = clampi(safe.position.y, 0, int(vp.y) - 1)
	var right_inset: int = clampi(int(vp.x) - safe.end.x, 0, int(vp.x) - 1)
	var bottom_inset: int = clampi(int(vp.y) - safe.end.y, 0, int(vp.y) - 1)
	# reject reports that would shrink the UI too much or collapse it
	if left_inset + right_inset >= vp.x or top_inset + bottom_inset >= vp.y or left_inset + right_inset > int(vp.x) / 3 or top_inset + bottom_inset > int(vp.y) / 3:
		left_inset = 0; top_inset = 0; right_inset = 0; bottom_inset = 0
	offset_left = left_inset
	offset_top = top_inset
	offset_right = -right_inset
	offset_bottom = -bottom_inset
	print("SAFEAREA pos=", safe.position, " size=", safe.size, " insets=", Vector4(left_inset, top_inset, right_inset, bottom_inset))

func _apply_button_effects() -> void:
	for btn in _collect_buttons(self):
		if not btn.has_meta("_btn_eff"):
			btn.set_meta("_btn_eff", true)
			btn.pressed.connect(func(): _button_click_effect(btn))
		if not btn.has_meta("_btn_style"):
			btn.set_meta("_btn_style", true)
			_style_button(btn)

func _style_button(btn: Button) -> void:
	btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	for state in ["normal", "hover", "pressed", "disabled", "focus"]:
		var st = btn.get_theme_stylebox(state)
		if st is StyleBoxFlat:
			var s: StyleBoxFlat = st.duplicate()
			s.border_color = Color(0.55, 0.35, 0.85, 0.9)
			s.set_border_width_all(2)
			btn.add_theme_stylebox_override(state, s)

func _collect_buttons(node: Node) -> Array:
	var out: Array = []
	if node is Button:
		out.append(node)
	for c in node.get_children():
		out.append_array(_collect_buttons(c))
	return out

func _button_click_effect(btn: Button) -> void:
	if not is_instance_valid(btn):
		return
	btn.pivot_offset = btn.size * 0.5
	var tw := create_tween()
	tw.tween_property(btn, "scale", Vector2(0.9, 0.9), 0.06)
	tw.tween_property(btn, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	btn.modulate = Color(1.25, 1.25, 1.25)
	var tw2 := create_tween()
	tw2.tween_property(btn, "modulate", Color.WHITE, 0.18)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_handle_back()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		print("BACK_HANDLED")
		_handle_back()
	elif what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_WM_WINDOW_FOCUS_OUT or what == MainLoop.NOTIFICATION_APPLICATION_PAUSED:
		if _gs:
			_gs.save()

func _handle_back() -> void:
	if menu_panel.visible:
		_toggle_menu()
	elif not game_root.visible and char_create.visible:
		char_create.visible = false
		start_screen.visible = true
		start_btn.grab_focus()
	elif game_root.visible and not _gs.dungeon.is_empty():
		_on_back()

func _run_smoke() -> void:
	await get_tree().process_frame
	var entered = _gs.enter_dungeon(_gs.DUNGEONS[0])
	if not entered:
		print("SMOKE FAIL: enter_dungeon")
		get_tree().quit(1)
		return
	for i in range(10):
		_gs.tick(1.0)
		await get_tree().process_frame
	var lvl_before = _gs.level
	# first save, change state, then save again to exercise the atomic overwrite path
	_gs.save()
	var gold_after = _gs.gold + 123
	_gs.gold = gold_after
	_gs.save()
	_gs.load_game()
	if _gs.level != lvl_before or _gs.gold != gold_after:
		print("SMOKE FAIL: overwrite save mismatch (level/gold)")
		get_tree().quit(1)
		return
	# equipment round trip: buy, equip, save/load, unequip
	_gs.gold = 999999
	var item: Dictionary = _gs.SHOP_ITEMS[0]
	var base_power: int = _gs.atk + _gs.max_hp + _gs.def + _gs.esp + _gs.sorte
	if not _gs.buy_item(item):
		print("SMOKE FAIL: buy_item")
		get_tree().quit(1)
		return
	var idx: int = _gs.inventory.size() - 1
	if not _gs.equip_item(idx):
		print("SMOKE FAIL: equip_item")
		get_tree().quit(1)
		return
	var key: String = item["slot_key"]
	var power_equipped: int = _gs.atk + _gs.max_hp + _gs.def + _gs.esp + _gs.sorte
	if power_equipped <= base_power or not _gs.equipped.has(key):
		print("SMOKE FAIL: equip did not change stats")
		get_tree().quit(1)
		return
	_gs.save()
	_gs.load_game()
	if not _gs.equipped.has(key):
		print("SMOKE FAIL: equipped item lost after load")
		get_tree().quit(1)
		return
	_gs.unequip_slot(key)
	if _gs.equipped.has(key) or _gs.atk + _gs.max_hp + _gs.def + _gs.esp + _gs.sorte != base_power:
		print("SMOKE FAIL: unequip did not restore stats")
		get_tree().quit(1)
		return
	print("SMOKE OK")
	get_tree().quit(0)

func _zoom_punch() -> void:
	if _battle_zoom_tween and _battle_zoom_tween.is_valid():
		_battle_zoom_tween.kill()
	battle.pivot_offset = battle.size * 0.5
	battle.scale = Vector2(1.03, 1.03)
	_battle_zoom_tween = create_tween()
	_battle_zoom_tween.tween_property(battle, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _process(delta: float) -> void:
	if _dying:
		return
	if _trauma <= 0.0:
		return
	var real_dt := delta / maxf(Engine.time_scale, 0.0001)
	_trauma = maxf(_trauma - 1.2 * real_dt, 0.0)
	_shake_t += real_dt * 30.0
	var shake_strength := 0.3 if _gs.reduce_shake else 1.0
	var shake := _trauma * _trauma * shake_strength
	battle.position = Vector2(12 * shake * sin(_shake_t * 1.7), 8 * shake * sin(_shake_t * 2.3))
	if not _gs.reduce_motion:
		battle.rotation = 0.03 * shake * sin(_shake_t * 1.1)
	else:
		battle.rotation = 0.0
	if _trauma == 0.0:
		battle.position = Vector2.ZERO
		battle.rotation = 0.0

func _hit_stop(duration: float = 0.08, slow: float = 0.05) -> void:
	_hit_stop_id += 1
	var my_id := _hit_stop_id
	Engine.time_scale = slow
	await get_tree().create_timer(duration, true, false, true).timeout
	if my_id == _hit_stop_id:
		Engine.time_scale = 1.0

func _toggle_menu() -> void:
	var opening := not menu_panel.visible
	menu_panel.visible = true
	menu_panel.pivot_offset = menu_panel.size * 0.5
	if opening:
		menu_panel.scale = Vector2(0.85, 0.85)
		menu_panel.modulate.a = 0.0
		var tw := create_tween()
		tw.tween_property(menu_panel, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(menu_panel, "modulate:a", 1.0, 0.18)
	else:
		menu_panel.visible = false
	print("MENU_OPEN" if opening else "MENU_CLOSED")
	if opening:
		close_menu_btn.grab_focus()
	else:
		menu_btn.grab_focus()

func _refresh_all() -> void:
	lvl_label.text = "Nível %d" % _gs.level
	gold_label.text = "Ouro %d" % _gs.gold
	mana_label.text = "Mana %d" % _gs.mana_stones
	power_label.text = "Poder %d" % (_gs.atk + _gs.max_hp + _gs.def + _gs.esp + _gs.sorte + _gs.inteligencia)
	combo_label.text = "Combo %d" % _gs.combo
	hero_bar.max_value = _gs.max_hp
	hero_bar.value = _gs.hp
	hero_hp_text.text = "%d / %d" % [maxi(0, _gs.hp), _gs.max_hp]
	_refresh_shop_buttons()
	_refresh_attrs()
	_refresh_footer_xp()

func _refresh_attrs() -> void:
	for c in attr_list.get_children():
		c.queue_free()
	var box := PanelContainer.new()
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	box.add_child(vb)
	var _st := StyleBoxFlat.new()
	_st.bg_color = Color(0, 0, 0, 0.25)
	_st.border_color = Color(0.55, 0.35, 0.85, 0.9)
	_st.set_border_width_all(2)
	box.add_theme_stylebox_override("panel", _st)
	attr_list.add_child(box)
	var status := Label.new()
	status.text = "Nível %d | Poder %d" % [_gs.level, _gs.atk + _gs.max_hp + _gs.def + _gs.esp + _gs.sorte + _gs.inteligencia]
	status.add_theme_font_size_override("font_size", 42)
	vb.add_child(status)
	var exp_lbl := Label.new()
	exp_lbl.text = "EXP %d / %d" % [_gs.exp, _gs.exp_to_next]
	exp_lbl.add_theme_font_size_override("font_size", 36)
	vb.add_child(exp_lbl)
	var vitals := Label.new()
	vitals.text = _vitals_text()
	vitals.add_theme_font_size_override("font_size", 36)
	vb.add_child(vitals)
	_vitals_lbl = vitals
	var title := Label.new()
	title.text = "Pontos disponíveis: %d" % _gs.stat_points
	title.add_theme_font_size_override("font_size", 36)
	vb.add_child(title)
	var attrs := [
		["ATK", "atk", _gs.atk],
		["HP", "hp", _gs.max_hp],
		["DEF", "def", _gs.def],
		["MAG", "esp", _gs.esp],
		["Sorte", "sorte", _gs.sorte],
		["Inteligencia", "inteligencia", _gs.inteligencia],
		["Mana", "mana", _gs.mana_max],
	]
	for a in attrs:
		var row := HBoxContainer.new()
		var lbl := Label.new()
		lbl.text = "%s: %d" % [a[0], a[2]]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 36)
		var btn := Button.new()
		btn.text = "+"
		btn.add_theme_font_size_override("font_size", 36)
		var attr_name: String = a[1]
		btn.pressed.connect(func(): _gs.spend_point(attr_name))
		btn.disabled = _gs.stat_points <= 0
		row.add_child(lbl)
		row.add_child(btn)
		vb.add_child(row)
	var reset_btn2 := Button.new()
	reset_btn2.text = "Resetar pontos"
	reset_btn2.pressed.connect(_gs.reset_points)
	vb.add_child(reset_btn2)
	reset_btn2.add_theme_font_size_override("font_size", 36)
	var stone_btn := Button.new()
	stone_btn.text = "Pedra de Mana: +5 Mana (%d)" % _gs.mana_stones
	stone_btn.disabled = _gs.mana_stones <= 0
	stone_btn.pressed.connect(func(): _gs.use_mana_stone())
	vb.add_child(stone_btn)
	stone_btn.add_theme_font_size_override("font_size", 36)
	var open_attrs_btn := Button.new()
	open_attrs_btn.text = "Abrir tela de atributos"
	open_attrs_btn.pressed.connect(_open_attrs_screen)
	vb.add_child(open_attrs_btn)
	open_attrs_btn.add_theme_font_size_override("font_size", 36)

func _refresh_inventory() -> void:
	for c in inv_list.get_children():
		c.queue_free()

	var eq_title := Label.new()
	eq_title.text = "Equipados"
	eq_title.add_theme_font_size_override("font_size", 28)
	inv_list.add_child(eq_title)
	if _gs.equipped.is_empty():
		var none := Label.new()
		none.text = "Nada equipado"
		none.modulate = Color(0.7, 0.7, 0.7)
		inv_list.add_child(none)
	else:
		var eq_grid := GridContainer.new()
		eq_grid.columns = 4
		inv_list.add_child(eq_grid)
		for key in _gs.equipped:
			var item: Dictionary = _gs.equipped[key]
			var card := PanelContainer.new()
			var vb := VBoxContainer.new()
			vb.add_theme_constant_override("separation", 4)
			card.add_child(vb)
			vb.add_child(_icon_for(str(item.get("icon", "")), 40))
			var lbl := Label.new()
			lbl.text = "%s: %s" % [_gs._slot_label(key), item.get("name", "?")]
			lbl.modulate = _gs.RARITY_COLORS.get(item.get("rarity", "Comum"), Color.WHITE)
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.add_theme_font_size_override("font_size", 14)
			vb.add_child(lbl)
			var stats_lbl := Label.new()
			stats_lbl.text = _item_stats_text(item).strip_edges()
			stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			stats_lbl.add_theme_font_size_override("font_size", 12)
			vb.add_child(stats_lbl)
			var off := Button.new()
			off.text = "Tirar"
			off.add_theme_font_size_override("font_size", 14)
			var slot_key: String = key
			off.pressed.connect(func():
				_pending_unequip_key = slot_key
				var it: Dictionary = item
				var slot_name: String = _gs._slot_label(slot_key)
				var stats := _item_stats_text(it).strip_edges()
				var msg := "Tirar %s do slot %s?" % [it.get("name", "Item"), slot_name]
				if stats != "":
					msg += "\nPerde: " + stats
				_unequip_dialog.dialog_text = msg
				_unequip_dialog.popup_centered())
			vb.add_child(off)
			eq_grid.add_child(card)

	var bag_title := Label.new()
	bag_title.text = "Inventário"
	bag_title.add_theme_font_size_override("font_size", 28)
	inv_list.add_child(bag_title)

	var total: int = _gs.inventory.size()
	var per_page: int = 100
	var pages: int = maxi(1, int((total + per_page - 1) / per_page))
	if pages > 10:
		pages = 10
	if _inv_page >= pages:
		_inv_page = pages - 1
	if _inv_page < 0:
		_inv_page = 0

	# bordered 10x10 grid
	var border_panel := PanelContainer.new()
	var bst := StyleBoxFlat.new()
	bst.bg_color = Color(0, 0, 0, 0.25)
	bst.border_color = Color(0.55, 0.35, 0.85, 0.9)
	bst.set_border_width_all(2)
	bst.set_corner_radius_all(4)
	border_panel.add_theme_stylebox_override("panel", bst)
	inv_list.add_child(border_panel)

	var bag_grid := GridContainer.new()
	bag_grid.columns = 10
	border_panel.add_child(bag_grid)

	var start_idx: int = _inv_page * per_page
	for local in range(per_page):
		var global_idx: int = start_idx + local
		if global_idx < total and global_idx < _gs.inventory.size():
			var item: Dictionary = _gs.inventory[global_idx]
			var card := PanelContainer.new()
			var vb := VBoxContainer.new()
			vb.add_theme_constant_override("separation", 2)
			card.add_child(vb)
			vb.add_child(_icon_for(str(item.get("icon", "")), 36))
			var lbl := Label.new()
			lbl.text = str(item.get("name", "?"))
			lbl.modulate = _gs.RARITY_COLORS.get(item.get("rarity", "Comum"), Color.WHITE)
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.add_theme_font_size_override("font_size", 10)
			vb.add_child(lbl)
			var is_cons: bool = bool(item.get("consumable", false))
			var eq := Button.new()
			if is_cons:
				eq.text = "Usar"
			else:
				eq.text = "Equipar"
				eq.disabled = str(item.get("slot_key", "")) == ""
			eq.add_theme_font_size_override("font_size", 10)
			var idx := global_idx
			# long-press support
			eq.button_down.connect(func():
				_long_press_item_idx = idx
				_long_press_triggered = false
				_long_press_timer.start())
			eq.button_up.connect(func(): _long_press_timer.stop())
			if is_cons:
				eq.pressed.connect(func():
					if _long_press_triggered:
						_long_press_triggered = false
						return
					_gs.use_consumable(idx)
					_refresh_inventory())
			else:
				eq.pressed.connect(func():
					if _long_press_triggered:
						_long_press_triggered = false
						return
					_pending_equip_idx = idx
					var it: Dictionary = item
					if idx >= 0 and idx < _gs.inventory.size():
						it = _gs.inventory[idx]
					var key := str(it.get("slot_key", ""))
					var slot_name := str(it.get("slot", _gs._slot_label(key)))
					var stats := _item_stats_text(it).strip_edges()
					var msg := "Equipar %s no slot %s?" % [it.get("name", "Item"), slot_name]
					if stats != "":
						msg += "\n" + stats
					if _gs.equipped.has(key):
						var old: Dictionary = _gs.equipped[key]
						msg += "\nSubstitui: %s" % old.get("name", "?")
					_equip_dialog.dialog_text = msg
					_equip_dialog.popup_centered())
			vb.add_child(eq)
			bag_grid.add_child(card)
		else:
			var empty_slot := PanelContainer.new()
			var est := StyleBoxFlat.new()
			est.bg_color = Color(0, 0, 0, 0.1)
			est.border_color = Color(0.3, 0.3, 0.4, 0.5)
			est.set_border_width_all(1)
			empty_slot.add_theme_stylebox_override("panel", est)
			empty_slot.custom_minimum_size = Vector2(48, 48)
			bag_grid.add_child(empty_slot)

	# pagination at bottom: pages 1..10
	var page_box := HBoxContainer.new()
	page_box.alignment = BoxContainer.ALIGNMENT_CENTER
	inv_list.add_child(page_box)
	for p in range(pages):
		var btn := Button.new()
		btn.text = str(p + 1)
		btn.custom_minimum_size = Vector2(36, 36)
		btn.add_theme_font_size_override("font_size", 14)
		if p == _inv_page:
			btn.modulate = Color(1, 0.85, 0.2)
		var pi := p
		btn.pressed.connect(func():
			_inv_page = pi
			_refresh_inventory())
		page_box.add_child(btn)

	_apply_button_effects()

func _on_equip_confirmed() -> void:
	if _pending_equip_idx >= 0:
		_gs.equip_item(_pending_equip_idx)
	_pending_equip_idx = -1

func _on_unequip_confirmed() -> void:
	if _pending_unequip_key != "":
		_gs.unequip_slot(_pending_unequip_key)
		_refresh_inventory()
	_pending_unequip_key = ""

# Floating damage text
func show_damage(text: String, x: float, y: float, color: Color = Color(1, 0.32, 0.32)) -> void:
	var lbl := Label.new()
	lbl.add_theme_font_size_override("font_size", 28)
	lbl.text = text
	lbl.position = Vector2(x, y)
	lbl.modulate = color
	dmg_layer.add_child(lbl)
	var tw := create_tween()
	tw.tween_property(lbl, "position:y", y - 40, 1.0)
	tw.parallel().tween_property(lbl, "modulate:a", 0.0, 1.0)
	tw.finished.connect(func(): lbl.queue_free())

