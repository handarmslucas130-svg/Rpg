extends Node

# ---------- Signals ----------
signal gold_changed(value: int)
signal mana_changed(value: int)
signal level_changed(value: int)
signal stats_changed(atk: int, max_hp: int)
signal hp_changed(current: int, max: int)
signal monster_changed(texture: Texture2D, name: String, current: int, max: int)
signal dungeon_changed(dungeon_name: String)
signal log_message(text: String)
signal died()
signal inventory_changed()
signal loot_dropped(items: Array)
signal combo_changed(value: int)
signal crit_hit(damage: int)
signal skill_ready_changed(ready: bool)
signal damage_dealt_to_monster(amount: int, is_crit: bool)
signal damage_dealt_to_hero(amount: int)

# ---------- State ----------
var level: int = 1
var atk: int = 10
var hp: int = 100
var max_hp: int = 100
var gold: int = 0
var mana_stones: int = 0

var dungeon: Dictionary = {}
var mon_index: int = 0
var mon_hp: int = 0
var mon_max_hp: int = 0
var mon_gold: int = 0

var up_atk_cost: int = 10
var up_hp_cost: int = 10
var up_lvl_cost: int = 50

var combo: int = 0
var skill_ready: bool = true
var skill_cooldown_left: float = 0.0

var inventory: Array = []

# ---------- Dungeon data ----------
const DUNGEONS: Array = [
	{"name": "E", "mult": 1, "imgs": [
		"res://assets/monsters/E/01_rei-humildade.png",
		"res://assets/monsters/E/02_dragao-anciao.png",
		"res://assets/monsters/E/03_lich-supremo.png",
		"res://assets/monsters/E/04_colosso-de-pedra.png"]},
	{"name": "D", "mult": 3, "imgs": [
		"res://assets/monsters/D/13_hydra-infernal.png",
		"res://assets/monsters/D/14_anjo-caido.png",
		"res://assets/monsters/D/15_dragao-negro.png",
		"res://assets/monsters/D/16_rei-devorador.png"]},
	{"name": "C", "mult": 8, "imgs": [
		"res://assets/monsters/C/25_gigante-de-gelo.png",
		"res://assets/monsters/C/26_demonio-dos-chifres.png",
		"res://assets/monsters/C/27_cavaleiro-divino.png",
		"res://assets/monsters/C/28_vampiro-sombrio.png"]},
	{"name": "B", "mult": 20, "imgs": [
		"res://assets/monsters/B/39_yeti-de-gelo.png",
		"res://assets/monsters/B/40_lorde-vampiro.png",
		"res://assets/monsters/B/41_rainha-das-fadas.png",
		"res://assets/monsters/B/42_general-sombrio.png"]},
	{"name": "A", "mult": 50, "imgs": [
		"res://assets/monsters/A/53_ceifador-de-almas.png",
		"res://assets/monsters/A/54_necromante-sanguinario.png",
		"res://assets/monsters/A/55_guerreiro-das-sombras.png",
		"res://assets/monsters/A/56_monstro-56.png"]},
	{"name": "S", "mult": 120, "imgs": [
		"res://assets/monsters/S/69_senhor-das-matas.png",
		"res://assets/monsters/S/70_sacerdote-de-fogo.png",
		"res://assets/monsters/S/71_sombra-de-mineral.png",
		"res://assets/monsters/S/72_rei-lagarto.png"]},
	{"name": "Nacional", "mult": 300, "imgs": [
		"res://assets/monsters/Nacional/85_bruxa-das-trevas.png",
		"res://assets/monsters/Nacional/86_senhor-dos-lobos.png",
		"res://assets/monsters/Nacional/87_medivoro.png",
		"res://assets/monsters/Nacional/88_lantis-de-pedra.png"]},
	{"name": "Monarca", "mult": 800, "imgs": [
		"res://assets/monsters/Monarca/100_deus-monarca.png",
		"res://assets/monsters/Monarca/95_besta-divina.png",
		"res://assets/monsters/Monarca/96_dragao-da-apocalipse.png",
		"res://assets/monsters/Monarca/97_guardiao-do-trono.png"]},
]

# Shop catalog (infinite stock; gold is the brake). Legendary only via boss drop.
const SHOP_ITEMS: Array = [
	{"id": "sword_iron", "name": "Espada de Ferro", "rarity": "Comum", "cost": 50, "atk": 5},
	{"id": "armor_leather", "name": "Armadura de Couro", "rarity": "Comum", "cost": 40, "hp": 20},
	{"id": "ring_power", "name": "Anel de Poder", "rarity": "Incomum", "cost": 120, "atk": 12},
	{"id": "amulet_life", "name": "Amuleto da Vida", "rarity": "Incomum", "cost": 100, "hp": 60},
	{"id": "blade_steel", "name": "Lamina de Aco", "rarity": "Raro", "cost": 300, "atk": 30},
	{"id": "plate_steel", "name": "Armadura de Aco", "rarity": "Raro", "cost": 260, "hp": 150},
	{"id": "crown_war", "name": "Coroa de Guerra", "rarity": "Epico", "cost": 800, "atk": 80, "hp": 80},
	{"id": "mana_gem", "name": "Gema de Mana", "rarity": "Incomum", "cost": 60, "mana": 5},
]

const RARITY_COLORS := {
	"Comum": Color(0.7, 0.7, 0.7),
	"Incomum": Color(0.3, 0.8, 0.3),
	"Raro": Color(0.3, 0.5, 1.0),
	"Epico": Color(0.7, 0.3, 1.0),
	"Lendario": Color(1.0, 0.7, 0.2),
}

const SAVE_PATH := "user://save.cfg"

# ---------- Hero stats ----------
func hero_stats() -> void:
	atk = int(round(10.0 * pow(1.14, level)))
	max_hp = int(round(100.0 * pow(1.12, level)))
	if hp > max_hp:
		hp = max_hp
	stats_changed.emit(atk, max_hp)
	hp_changed.emit(hp, max_hp)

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

	# critical hit
	var is_crit := randf() < 0.10
	var dmg: int = atk
	if is_crit:
		dmg = atk * 2
	damage_dealt_to_monster.emit(dmg, is_crit)
	mon_hp -= dmg
	if mon_hp <= 0:
		gold += mon_gold
		mana_stones += 1
		gold_changed.emit(gold)
		mana_changed.emit(mana_stones)
		combo += 1
		combo_changed.emit(combo)
		var bonus_gold: int = int(mon_gold * (0.1 * mini(combo, 10)))
		if bonus_gold > 0:
			gold += bonus_gold
			gold_changed.emit(gold)
		log_message.emit("Derrotou monstro (+%d ouro, +%d combo)" % [mon_gold + bonus_gold, combo])

		# loot drops
		var drops: Array = [{"type": "gold", "amount": mon_gold}, {"type": "mana", "amount": 1}]
		# every 5th monster drops gear
		if (mon_index + 1) % 5 == 0:
			var gear_name := _random_gear_drop()
			var gear := {"name": gear_name, "rarity": _rarity_for_index(mon_index), "atk": 0, "hp": 0}
			if gear["rarity"] == "Lendario":
				gear["atk"] = 100
				gear["hp"] = 100
			else:
				gear["atk"] = 10 + mon_index * 2
				gear["hp"] = 10 + mon_index * 2
			inventory.append(gear)
			inventory_changed.emit()
			drops.append({"type": "gear", "name": gear_name, "rarity": gear["rarity"]})
			log_message.emit("Drop: %s (%s)" % [gear_name, gear["rarity"]])
		loot_dropped.emit(drops)

		mon_index += 1
		spawn_monster()
	monster_changed.emit(_current_monster_tex(), "Monstro %d" % (mon_index + 1), maxi(0, mon_hp), mon_max_hp)

	var enemy_dmg: int = maxi(1, int(round(mon_max_hp * 0.001)))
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
	# bosses (every 10th) drop legendary
	if (idx + 1) % 10 == 0:
		return "Lendario"
	if (idx + 1) % 5 == 0:
		return "Epico"
	return "Raro"

# ---------- Dungeon enter/leave ----------
func enter_dungeon(d: Dictionary) -> void:
	dungeon = d
	mon_index = 0
	combo = 0
	combo_changed.emit(0)
	spawn_monster()
	dungeon_changed.emit(d["name"])
	save()

func leave_dungeon() -> void:
	dungeon = {}
	dungeon_changed.emit("")

# ---------- Upgrades ----------
func upgrade_atk() -> bool:
	if gold < up_atk_cost:
		return false
	gold -= up_atk_cost
	atk = int(round(atk * 1.2))
	up_atk_cost = int(round(up_atk_cost * 1.5))
	gold_changed.emit(gold)
	stats_changed.emit(atk, max_hp)
	log_message.emit("ATK melhorado")
	save()
	return true

func upgrade_hp() -> bool:
	if gold < up_hp_cost:
		return false
	gold -= up_hp_cost
	max_hp = int(round(max_hp * 1.2))
	hp = max_hp
	up_hp_cost = int(round(up_hp_cost * 1.5))
	gold_changed.emit(gold)
	stats_changed.emit(atk, max_hp)
	hp_changed.emit(hp, max_hp)
	log_message.emit("HP melhorado")
	save()
	return true

func upgrade_level() -> bool:
	if gold < up_lvl_cost:
		return false
	gold -= up_lvl_cost
	level += 1
	hero_stats()
	hp = max_hp
	up_lvl_cost = up_lvl_cost * 2
	gold_changed.emit(gold)
	level_changed.emit(level)
	log_message.emit("Nível %d" % level)
	save()
	return true

# ---------- Skill ----------
func use_skill() -> bool:
	if not skill_ready or dungeon.is_empty():
		return false
	skill_ready = false
	skill_ready_changed.emit(false)
	skill_cooldown_left = 5.0
	# deal 3x atk
	var dmg: int = atk * 3
	damage_dealt_to_monster.emit(dmg, true)
	mon_hp -= dmg
	log_message.emit("Habilidade! -%d" % dmg)
	if mon_hp <= 0:
		gold += mon_gold
		mana_stones += 1
		gold_changed.emit(gold)
		mana_changed.emit(mana_stones)
		log_message.emit("Derrotou monstro (+%d ouro)" % mon_gold)
		mon_index += 1
		spawn_monster()
	monster_changed.emit(_current_monster_tex(), "Monstro %d" % (mon_index + 1), maxi(0, mon_hp), mon_max_hp)
	return true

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
	# apply stat bonuses
	if item.has("atk"):
		atk += item["atk"]
		stats_changed.emit(atk, max_hp)
	if item.has("hp"):
		max_hp += item["hp"]
		hp = mini(hp + item["hp"], max_hp)
		stats_changed.emit(atk, max_hp)
		hp_changed.emit(hp, max_hp)
	if item.has("mana"):
		mana_stones += item["mana"]
		mana_changed.emit(mana_stones)
	save()
	return true

# ---------- Save / Load ----------
func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("hero", "level", level)
	cfg.set_value("hero", "atk", atk)
	cfg.set_value("hero", "hp", hp)
	cfg.set_value("hero", "max_hp", max_hp)
	cfg.set_value("hero", "gold", gold)
	cfg.set_value("hero", "mana", mana_stones)
	cfg.set_value("upgrades", "atk_cost", up_atk_cost)
	cfg.set_value("upgrades", "hp_cost", up_hp_cost)
	cfg.set_value("upgrades", "lvl_cost", up_lvl_cost)
	if not dungeon.is_empty():
		cfg.set_value("dungeon", "name", dungeon["name"])
		cfg.set_value("dungeon", "mon_index", mon_index)
	cfg.set_value("inv", "items", inventory)
	cfg.save(SAVE_PATH)

func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		hero_stats()
		hp = max_hp
		return
	level = cfg.get_value("hero", "level", 1)
	atk = cfg.get_value("hero", "atk", 10)
	hp = cfg.get_value("hero", "hp", 100)
	max_hp = cfg.get_value("hero", "max_hp", 100)
	gold = cfg.get_value("hero", "gold", 0)
	mana_stones = cfg.get_value("hero", "mana", 0)
	up_atk_cost = cfg.get_value("upgrades", "atk_cost", 10)
	up_hp_cost = cfg.get_value("upgrades", "hp_cost", 10)
	up_lvl_cost = cfg.get_value("upgrades", "lvl_cost", 50)
	inventory = cfg.get_value("inv", "items", [])
	var dname: String = cfg.get_value("dungeon", "name", "")
	if dname != "":
		for d in DUNGEONS:
			if d["name"] == dname:
				dungeon = d
				mon_index = cfg.get_value("dungeon", "mon_index", 0)
				spawn_monster()
				break
	if dungeon.is_empty():
		hero_stats()
		if hp > max_hp:
			hp = max_hp

func _ready() -> void:
	load_game()
	level_changed.emit(level)
	gold_changed.emit(gold)
	mana_changed.emit(mana_stones)
	stats_changed.emit(atk, max_hp)
	hp_changed.emit(hp, max_hp)
	inventory_changed.emit()