extends Node

# ---------- Signals ----------
signal gold_changed(value: int)
signal mana_stones_changed(value: int)
signal mana_resource_changed(current: int, max: int)
signal level_changed(value: int)
signal stats_changed(atk: int, max_hp: int, def: int, esp: int, sorte: int)
signal stat_points_changed(value: int)
signal hp_changed(current: int, max: int)
signal monster_changed(texture: Texture2D, name: String, current: int, max: int)
signal dungeon_changed(dungeon_name: String)
signal log_message(text: String)
signal died()
signal inventory_changed()
signal loot_dropped(items: Array)
signal combo_changed(value: int)
signal skill_ready_changed(ready: bool)
signal damage_dealt_to_monster(amount: int, is_crit: bool)
signal damage_dealt_to_hero(amount: int)

# ---------- State ----------
var hero_name: String = "Sable"
var hero_id: String = "sable"
var level: int = 1
var atk: int = 10
var max_hp: int = 100
var hp: int = 100
var def: int = 5
var esp: int = 8
var sorte: int = 5
var mana_max: int = 50
var mana_cur: int = 50
var gold: int = 0
var mana_stones: int = 0

var dungeon: Dictionary = {}
var mon_index: int = 0
var mon_hp: int = 0
var mon_max_hp: int = 0
var mon_gold: int = 0

var up_atk_cost: int = 10
var up_hp_cost: int = 10
var up_def_cost: int = 12
var up_esp_cost: int = 12
var up_lvl_cost: int = 50

# upgrade bonuses (added on top of level curve)
var atk_bonus: int = 0
var hp_bonus: int = 0
var def_bonus: int = 0
var esp_bonus: int = 0
var sorte_bonus: int = 0
var mana_bonus: int = 0

var stat_points: int = 0
var point_bonus := {"atk": 0, "hp": 0, "def": 0, "esp": 0, "sorte": 0, "mana": 0}

var combo: int = 0
var skill_ready: bool = true
var skill_cooldown_left: float = 0.0

var inventory: Array = []
var sfx_volume: float = 1.0
var reduce_shake: bool = false
var reduce_flash: bool = false
var reduce_motion: bool = false

# ---------- Dungeon data ----------
const DUNGEONS: Array = [
	{"name": "E", "mult": 1, "min_level": 1, "imgs": [
		"res://assets/monsters/E/01_rei-humildade.png",
		"res://assets/monsters/E/02_dragao-anciao.png",
		"res://assets/monsters/E/03_lich-supremo.png",
		"res://assets/monsters/E/04_colosso-de-pedra.png"]},
	{"name": "D", "mult": 3, "min_level": 3, "imgs": [
		"res://assets/monsters/D/13_hydra-infernal.png",
		"res://assets/monsters/D/14_anjo-caido.png",
		"res://assets/monsters/D/15_dragao-negro.png",
		"res://assets/monsters/D/16_rei-devorador.png"]},
	{"name": "C", "mult": 8, "min_level": 6, "imgs": [
		"res://assets/monsters/C/25_gigante-de-gelo.png",
		"res://assets/monsters/C/26_demonio-dos-chifres.png",
		"res://assets/monsters/C/27_cavaleiro-divino.png",
		"res://assets/monsters/C/28_vampiro-sombrio.png"]},
	{"name": "B", "mult": 20, "min_level": 10, "imgs": [
		"res://assets/monsters/B/39_yeti-de-gelo.png",
		"res://assets/monsters/B/40_lorde-vampiro.png",
		"res://assets/monsters/B/41_rainha-das-fadas.png",
		"res://assets/monsters/B/42_general-sombrio.png"]},
	{"name": "A", "mult": 50, "min_level": 15, "imgs": [
		"res://assets/monsters/A/53_ceifador-de-almas.png",
		"res://assets/monsters/A/54_necromante-sanguinario.png",
		"res://assets/monsters/A/55_guerreiro-das-sombras.png",
		"res://assets/monsters/A/56_monstro-56.png"]},
	{"name": "S", "mult": 120, "min_level": 20, "imgs": [
		"res://assets/monsters/S/69_senhor-das-matas.png",
		"res://assets/monsters/S/70_sacerdote-de-fogo.png",
		"res://assets/monsters/S/71_sombra-de-mineral.png",
		"res://assets/monsters/S/72_rei-lagarto.png"]},
	{"name": "Nacional", "mult": 300, "min_level": 30, "imgs": [
		"res://assets/monsters/Nacional/85_bruxa-das-trevas.png",
		"res://assets/monsters/Nacional/86_senhor-dos-lobos.png",
		"res://assets/monsters/Nacional/87_medivoro.png",
		"res://assets/monsters/Nacional/88_lantis-de-pedra.png"]},
	{"name": "Monarca", "mult": 800, "min_level": 40, "imgs": [
		"res://assets/monsters/Monarca/100_deus-monarca.png",
		"res://assets/monsters/Monarca/95_besta-divina.png",
		"res://assets/monsters/Monarca/96_dragao-da-apocalipse.png",
		"res://assets/monsters/Monarca/97_guardiao-do-trono.png"]},
]

# Shop catalog (infinite stock; gold is the brake). Legendary only via boss drop.
const SHOP_ITEMS: Array = [
	{"id": "sword_iron", "name": "Espada de Ferro", "rarity": "Comum", "cost": 50, "atk": 5},
	{"id": "armor_leather", "name": "Armadura de Couro", "rarity": "Comum", "cost": 40, "hp": 20, "def": 2},
	{"id": "ring_power", "name": "Anel de Poder", "rarity": "Incomum", "cost": 120, "atk": 12, "esp": 6},
	{"id": "amulet_life", "name": "Amuleto da Vida", "rarity": "Incomum", "cost": 100, "hp": 60, "def": 4},
	{"id": "blade_steel", "name": "Lamina de Aco", "rarity": "Raro", "cost": 300, "atk": 30, "esp": 15},
	{"id": "plate_steel", "name": "Armadura de Aco", "rarity": "Raro", "cost": 260, "hp": 150, "def": 20},
	{"id": "crown_war", "name": "Coroa de Guerra", "rarity": "Epico", "cost": 800, "atk": 80, "hp": 80, "esp": 40, "def": 30, "sorte": 10},
	{"id": "mana_gem", "name": "Gema de Mana", "rarity": "Incomum", "cost": 60, "mana": 20},
]

const RARITY_COLORS := {
	"Comum": Color(0.7, 0.7, 0.7),
	"Incomum": Color(0.3, 0.8, 0.3),
	"Raro": Color(0.3, 0.5, 1.0),
	"Epico": Color(0.7, 0.3, 1.0),
	"Lendario": Color(1.0, 0.7, 0.2),
}

const SAVE_VERSION := 1
const SAVE_PATH := "user://save.json"
const SAVE_BAK := "user://save.json.bak"
const SAVE_TMP := "user://save.json.tmp"
const AUTOSAVE_PATH := "user://autosave.json"
const AUTOSAVE_BAK := "user://autosave.json.bak"
const AUTOSAVE_TMP := "user://autosave.json.tmp"
const AUTOSAVE_INTERVAL := 60.0

const SETTINGS_VERSION := 2
const SETTINGS_PATH := "user://settings.json"
const SETTINGS_BAK := "user://settings.json.bak"
const SETTINGS_TMP := "user://settings.json.tmp"

# ---------- Hero stats ----------
func hero_stats() -> void:
	atk = int(round(10.0 * pow(1.14, level))) + atk_bonus + point_bonus["atk"]
	max_hp = int(round(100.0 * pow(1.12, level))) + hp_bonus + point_bonus["hp"] * 3
	def = int(round(5.0 * pow(1.10, level))) + def_bonus + point_bonus["def"]
	esp = int(round(8.0 * pow(1.13, level))) + esp_bonus + point_bonus["esp"]
	sorte = int(round(5.0 * pow(1.08, level))) + sorte_bonus + point_bonus["sorte"]
	mana_max = int(round(50.0 * pow(1.06, level))) + mana_bonus + point_bonus["mana"] * 3
	if mana_cur > mana_max:
		mana_cur = mana_max
	if hp > max_hp:
		hp = max_hp
	stats_changed.emit(atk, max_hp, def, esp, sorte)
	hp_changed.emit(hp, max_hp)
	mana_resource_changed.emit(mana_cur, mana_max)

# ---------- Monster spawn ----------
func spawn_monster() -> void:
	if dungeon.is_empty():
		return
	var i: int = mon_index % dungeon["imgs"].size()
	var base_hp: float = 94.0 * dungeon["mult"] * (1.0 + mon_index * 0.3)
	mon_hp = int(round(base_hp))
	mon_max_hp = mon_hp
	mon_gold = int(round(15.0 * dungeon["mult"] * (1.0 + mon_index * 0.3)))
	var tex: Texture2D = load(dungeon["imgs"][i])
	monster_changed.emit(tex, "Monstro %d" % (mon_index + 1), mon_hp, mon_max_hp)
	log_message.emit("Apareceu monstro em %s" % dungeon["name"])

# ---------- Tick ----------
func tick(delta: float = 1.0) -> void:
	if dungeon.is_empty():
		return
	# skill cooldown
	if not skill_ready:
		skill_cooldown_left -= delta
		if skill_cooldown_left <= 0.0:
			skill_ready = true
			skill_ready_changed.emit(true)

	# critical chance based on sorte
	var crit_chance: float = clamp(0.05 + sorte * 0.005, 0.0, 0.5)
	var is_crit := randf() < crit_chance
	var dmg: int = atk + esp / 2
	if is_crit:
		dmg = dmg * 2
	damage_dealt_to_monster.emit(dmg, is_crit)
	mon_hp -= dmg
	if mon_hp <= 0:
		gold += mon_gold
		mana_stones += 1
		gold_changed.emit(gold)
		mana_stones_changed.emit(mana_stones)
		combo += 1
		combo_changed.emit(combo)
		var bonus_gold: int = int(mon_gold * (0.1 * mini(combo, 10)))
		if bonus_gold > 0:
			gold += bonus_gold
			gold_changed.emit(gold)
		log_message.emit("Derrotou monstro (+%d ouro, +%d combo)" % [mon_gold + bonus_gold, combo])

		# loot drops
		var drops: Array = [{"type": "gold", "amount": mon_gold}, {"type": "mana", "amount": 1}]
		if (mon_index + 1) % 5 == 0:
			var gear_name := _random_gear_drop()
			var gear := {"name": gear_name, "rarity": _rarity_for_index(mon_index), "atk": 0, "hp": 0, "def": 0, "esp": 0}
			if gear["rarity"] == "Lendario":
				gear["atk"] = 100; gear["hp"] = 100; gear["def"] = 50; gear["esp"] = 50
			else:
				gear["atk"] = 10 + mon_index * 2
				gear["hp"] = 10 + mon_index * 2
				gear["def"] = 5 + mon_index
				gear["esp"] = 5 + mon_index
			inventory.append(gear)
			inventory_changed.emit()
			drops.append({"type": "gear", "name": gear_name, "rarity": gear["rarity"]})
			log_message.emit("Drop: %s (%s)" % [gear_name, gear["rarity"]])
		loot_dropped.emit(drops)

		mon_index += 1
		spawn_monster()
	else:
		monster_changed.emit(_current_monster_tex(), "Monstro %d" % (mon_index + 1), maxi(0, mon_hp), mon_max_hp)

	# enemy damage reduced by def
	var enemy_dmg: int = maxi(1, int(round(mon_max_hp * 0.001)) - def / 5)
	damage_dealt_to_hero.emit(enemy_dmg)
	hp -= enemy_dmg
	if hp <= 0:
		hp = max_hp
		gold = maxi(0, gold - 5)
		combo = 0
		combo_changed.emit(0)
		gold_changed.emit(gold)
		log_message.emit("Derrotado! Reviveu (perdeu 5 ouro)")
		died.emit()
	hp_changed.emit(hp, max_hp)

func _current_monster_tex() -> Texture2D:
	if dungeon.is_empty():
		return null
	var i: int = mon_index % dungeon["imgs"].size()
	return load(dungeon["imgs"][i])

func _random_gear_drop() -> String:
	var names := ["Lamina Sombria", "Escudo do Monarca", "Botas Velozes", "Capa das Sombras", "Orbe Arcano", "Machado Colossal"]
	return names[randi() % names.size()]

func _rarity_for_index(idx: int) -> String:
	if (idx + 1) % 10 == 0:
		return "Lendario"
	if (idx + 1) % 5 == 0:
		return "Epico"
	return "Raro"

# ---------- Dungeon enter/leave ----------
func enter_dungeon(d: Dictionary) -> bool:
	if level < d.get("min_level", 1):
		log_message.emit("Nível %d necessário" % d.get("min_level", 1))
		return false
	dungeon = d
	mon_index = 0
	combo = 0
	combo_changed.emit(0)
	spawn_monster()
	dungeon_changed.emit(d["name"])
	save()
	autosave()
	return true

func leave_dungeon() -> void:
	dungeon = {}
	dungeon_changed.emit("")

# ---------- Upgrades ----------
func upgrade_atk() -> bool:
	if gold < up_atk_cost:
		return false
	gold -= up_atk_cost
	atk_bonus += 3 + level
	up_atk_cost = int(round(up_atk_cost * 1.5))
	gold_changed.emit(gold)
	hero_stats()
	log_message.emit("ATK melhorado")
	save()
	return true

func upgrade_hp() -> bool:
	if gold < up_hp_cost:
		return false
	gold -= up_hp_cost
	hp_bonus += 15 + level * 2
	up_hp_cost = int(round(up_hp_cost * 1.5))
	gold_changed.emit(gold)
	hero_stats()
	log_message.emit("HP melhorado")
	save()
	return true

func upgrade_def() -> bool:
	if gold < up_def_cost:
		return false
	gold -= up_def_cost
	def_bonus += 2 + level
	up_def_cost = int(round(up_def_cost * 1.5))
	gold_changed.emit(gold)
	hero_stats()
	log_message.emit("DEF melhorado")
	save()
	return true

func upgrade_esp() -> bool:
	if gold < up_esp_cost:
		return false
	gold -= up_esp_cost
	esp_bonus += 3 + level
	up_esp_cost = int(round(up_esp_cost * 1.5))
	gold_changed.emit(gold)
	hero_stats()
	log_message.emit("ESP melhorado")
	save()
	return true

func upgrade_level() -> bool:
	if gold < up_lvl_cost:
		return false
	gold -= up_lvl_cost
	level += 1
	stat_points += 10
	# small sorte/mana bonus per level already in curve
	hero_stats()
	hp = max_hp
	mana_cur = mana_max
	up_lvl_cost = up_lvl_cost * 2
	gold_changed.emit(gold)
	level_changed.emit(level)
	stat_points_changed.emit(stat_points)
	log_message.emit("Nível %d (+10 pontos)" % level)
	save()
	autosave()
	return true

# ---------- Skill ----------
func use_skill() -> bool:
	if not skill_ready or dungeon.is_empty():
		return false
	if mana_cur < 20:
		log_message.emit("Mana insuficiente")
		return false
	skill_ready = false
	skill_ready_changed.emit(false)
	skill_cooldown_left = 5.0
	mana_cur -= 20
	mana_resource_changed.emit(mana_cur, mana_max)
	var dmg: int = (atk + esp) * 3
	damage_dealt_to_monster.emit(dmg, true)
	mon_hp -= dmg
	log_message.emit("Habilidade! -%d" % dmg)
	if mon_hp <= 0:
		gold += mon_gold
		mana_stones += 1
		gold_changed.emit(gold)
		mana_stones_changed.emit(mana_stones)
		log_message.emit("Derrotou monstro (+%d ouro)" % mon_gold)
		mon_index += 1
		spawn_monster()
	monster_changed.emit(_current_monster_tex(), "Monstro %d" % (mon_index + 1), maxi(0, mon_hp), mon_max_hp)
	return true

# ---------- Point allocation ----------
func spend_point(attr: String) -> bool:
	if stat_points <= 0:
		return false
	if not point_bonus.has(attr):
		return false
	stat_points -= 1
	point_bonus[attr] += 1
	hero_stats()
	stat_points_changed.emit(stat_points)
	save()
	return true

func reset_points() -> void:
	var total: int = 0
	for k in point_bonus:
		total += point_bonus[k]
		point_bonus[k] = 0
	stat_points += total
	hero_stats()
	stat_points_changed.emit(stat_points)
	save()

# ---------- Shop ----------
func buy_item(item: Dictionary) -> bool:
	if gold < item["cost"]:
		return false
	gold -= item["cost"]
	gold_changed.emit(gold)
	var gained := item.duplicate()
	gained.erase("cost")
	inventory.append(gained)
	inventory_changed.emit()
	log_message.emit("Comprou %s" % item["name"])
	if item.has("atk"):
		atk_bonus += item["atk"]
	if item.has("hp"):
		hp_bonus += item["hp"]
		hp = mini(hp + item["hp"], max_hp)
	if item.has("def"):
		def_bonus += item["def"]
	if item.has("esp"):
		esp_bonus += item["esp"]
	if item.has("sorte"):
		sorte_bonus += item["sorte"]
	if item.has("mana"):
		mana_bonus += item["mana"]
		mana_max += item["mana"]
		mana_cur = mini(mana_cur + item["mana"], mana_max)
		mana_resource_changed.emit(mana_cur, mana_max)
	hero_stats()
	save()
	return true

# ---------- Reset ----------
func reset() -> void:
	hero_name = "Sable"
	hero_id = "sable"
	level = 1
	atk_bonus = 0; hp_bonus = 0; def_bonus = 0; esp_bonus = 0; sorte_bonus = 0; mana_bonus = 0
	point_bonus = {"atk": 0, "hp": 0, "def": 0, "esp": 0, "sorte": 0, "mana": 0}
	stat_points = 0
	gold = 0; mana_stones = 0
	up_atk_cost = 10; up_hp_cost = 10; up_def_cost = 12; up_esp_cost = 12; up_lvl_cost = 50
	inventory.clear()
	combo = 0
	leave_dungeon()
	hero_stats()
	hp = max_hp
	mana_cur = mana_max
	save()

# ---------- Save / Load ----------
func save() -> void:
	_save_to(SAVE_PATH, SAVE_TMP, SAVE_BAK)

func autosave() -> void:
	_save_to(AUTOSAVE_PATH, AUTOSAVE_TMP, AUTOSAVE_BAK)

func save_settings() -> void:
	var data := {"version": SETTINGS_VERSION, "audio": {"sfx_volume": sfx_volume}, "accessibility": {"reduce_shake": reduce_shake, "reduce_flash": reduce_flash, "reduce_motion": reduce_motion}}
	var f := FileAccess.open(SETTINGS_TMP, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	if FileAccess.file_exists(SETTINGS_PATH):
		DirAccess.rename_absolute(SETTINGS_PATH, SETTINGS_BAK)
	DirAccess.rename_absolute(SETTINGS_TMP, SETTINGS_PATH)

func load_settings() -> void:
	var data: Dictionary = {}
	for p in [SETTINGS_PATH, SETTINGS_BAK]:
		if FileAccess.file_exists(p):
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(p))
			if parsed is Dictionary and parsed.has("version"):
				data = parsed
				break
	if data.is_empty():
		# migrate legacy ConfigFile settings.cfg
		var cfg := ConfigFile.new()
		if cfg.load("user://settings.cfg") == OK:
			sfx_volume = float(cfg.get_value("audio", "sfx_volume", 1.0))
			save_settings()
			return
		sfx_volume = 1.0
		return
	var v := int(data.get("version", 0))
	while v < SETTINGS_VERSION:
		v += 1
		data["version"] = v
	var audio: Dictionary = data.get("audio", {})
	sfx_volume = float(audio.get("sfx_volume", 1.0))
	var acc: Dictionary = data.get("accessibility", {})
	reduce_shake = bool(acc.get("reduce_shake", false))
	reduce_flash = bool(acc.get("reduce_flash", false))
	reduce_motion = bool(acc.get("reduce_motion", false))

func _on_autosave_timer() -> void:
	autosave()

func _save_to(save_path: String, tmp_path: String, bak_path: String) -> void:
	var data := {
		"version": SAVE_VERSION,
		"hero": {
			"level": level, "hp": hp, "gold": gold, "mana_stones": mana_stones,
			"mana_cur": mana_cur, "atk_bonus": atk_bonus, "hp_bonus": hp_bonus,
			"def_bonus": def_bonus, "esp_bonus": esp_bonus, "sorte_bonus": sorte_bonus,
			"mana_bonus": mana_bonus, "hero_name": hero_name, "hero_id": hero_id,
			"stat_points": stat_points, "point_bonus": point_bonus,
		},
		"upgrades": {
			"atk_cost": up_atk_cost, "hp_cost": up_hp_cost, "def_cost": up_def_cost,
			"esp_cost": up_esp_cost, "lvl_cost": up_lvl_cost,
		},
		"dungeon": ({} if dungeon.is_empty() else {"name": dungeon["name"], "mon_index": mon_index}),
		"inv": {"items": inventory},
	}
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	if FileAccess.file_exists(save_path):
		DirAccess.rename_absolute(save_path, bak_path)
	DirAccess.rename_absolute(tmp_path, save_path)

func load_game() -> void:
	var data: Dictionary = {}
	for p in [SAVE_PATH, SAVE_BAK, AUTOSAVE_PATH, AUTOSAVE_BAK]:
		if FileAccess.file_exists(p):
			var parsed = JSON.parse_string(FileAccess.get_file_as_string(p))
			if parsed is Dictionary and parsed.has("version"):
				data = parsed
				break
	if data.is_empty():
		hero_stats()
		hp = max_hp
		mana_cur = mana_max
		return
	var v := int(data.get("version", 0))
	while v < SAVE_VERSION:
		v += 1
		data["version"] = v
	var h: Dictionary = data.get("hero", {})
	level = int(h.get("level", 1))
	hp = int(h.get("hp", 100))
	gold = int(h.get("gold", 0))
	mana_stones = int(h.get("mana_stones", 0))
	mana_cur = int(h.get("mana_cur", 50))
	atk_bonus = int(h.get("atk_bonus", 0))
	hp_bonus = int(h.get("hp_bonus", 0))
	def_bonus = int(h.get("def_bonus", 0))
	esp_bonus = int(h.get("esp_bonus", 0))
	sorte_bonus = int(h.get("sorte_bonus", 0))
	mana_bonus = int(h.get("mana_bonus", 0))
	hero_name = str(h.get("hero_name", "Sable"))
	hero_id = str(h.get("hero_id", "sable"))
	stat_points = int(h.get("stat_points", 0))
	point_bonus = h.get("point_bonus", {"atk":0,"hp":0,"def":0,"esp":0,"sorte":0,"mana":0})
	var u: Dictionary = data.get("upgrades", {})
	up_atk_cost = int(u.get("atk_cost", 10))
	up_hp_cost = int(u.get("hp_cost", 10))
	up_def_cost = int(u.get("def_cost", 12))
	up_esp_cost = int(u.get("esp_cost", 12))
	up_lvl_cost = int(u.get("lvl_cost", 50))
	inventory = data.get("inv", {}).get("items", [])
	var dname: String = str(data.get("dungeon", {}).get("name", ""))
	if dname != "":
		for d in DUNGEONS:
			if d["name"] == dname:
				dungeon = d
				mon_index = int(data.get("dungeon", {}).get("mon_index", 0))
				spawn_monster()
				break
	hero_stats()
	if hp > max_hp:
		hp = max_hp
	if mana_cur > mana_max:
		mana_cur = mana_max

func _ready() -> void:
	load_game()
	var t := Timer.new()
	t.wait_time = AUTOSAVE_INTERVAL
	t.autostart = true
	t.timeout.connect(_on_autosave_timer)
	add_child(t)
	level_changed.emit(level)
	gold_changed.emit(gold)
	mana_stones_changed.emit(mana_stones)
	mana_resource_changed.emit(mana_cur, mana_max)
	stats_changed.emit(atk, max_hp, def, esp, sorte)
	stat_points_changed.emit(stat_points)
	hp_changed.emit(hp, max_hp)
	inventory_changed.emit()