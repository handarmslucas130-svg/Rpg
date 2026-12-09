extends Node

# ---------- Signals ----------
signal gold_changed(value: int)
signal mana_stones_changed(value: int)
signal mana_resource_changed(current: int, max: int)
signal level_changed(value: int)
signal exp_changed(current: int, needed: int)
signal stats_changed(atk: int, max_hp: int, def: int, esp: int, sorte: int, inteligencia: int)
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
signal skill_cooldown_changed(skill_index: int, left: float)
signal damage_dealt_to_monster(amount: int, is_crit: bool)
signal damage_dealt_to_hero(amount: int)

# ---------- State ----------
var hero_name: String = "Sable"
var hero_id: String = "sable"
var team: Array = []
var total_kills: int = 0
var total_gold_earned: int = 0
var last_daily_claim: String = ""
var achievements: Array = []
var missions: Array = []
var leaderboard: Array = []
var level: int = 1
var exp: int = 0
var exp_to_next: int = 100
var hero_class: String = ""
var hero_race: String = ""
var atk: int = 10
var max_hp: int = 100
var hp: int = 100
var def: int = 5
var esp: int = 8
var sorte: int = 5
var inteligencia: int = 5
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
var inteligencia_bonus: int = 0
var mana_bonus: int = 0

var stat_points: int = 0
var point_bonus := {"atk": 0, "hp": 0, "def": 0, "esp": 0, "sorte": 0, "inteligencia": 0, "mana": 0}

var combo: int = 0
var skill_ready: bool = true
var skill_cooldown_left: float = 0.0
var skill_cooldowns: Array = [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
var _buff_atk_left: float = 0.0
var _buff_atk_amount: int = 0
var _buff_def_left: float = 0.0
var _buff_def_amount: int = 0
var _next_crit: bool = false

var inventory: Array = []
var equipped: Dictionary = {}
var sfx_volume: float = 1.0
var reduce_shake: bool = false
var reduce_flash: bool = false
var reduce_motion: bool = false
var reduce_particles: bool = false
var low_quality: bool = false
var disable_background: bool = false
var font_scale: float = 1.0
var compact_layout: bool = false

# ---------- Dungeon data ----------
const DUNGEONS: Array = [
	{"name": "E", "mult": 1, "min_level": 1, "bg_path": "res://assets/scenes/bg_E_caverna.jpg", "imgs": [
		"res://assets/monsters/E/01_rei-humildade.png",
		"res://assets/monsters/E/02_dragao-anciao.png",
		"res://assets/monsters/E/03_lich-supremo.png",
		"res://assets/monsters/E/04_colosso-de-pedra.png",
		"res://assets/monsters/E/05_deusa-da-guerra.png",
		"res://assets/monsters/E/06_sombra-de-crepusculo.png",
		"res://assets/monsters/E/07_troll-gigante.png",
		"res://assets/monsters/E/08_cavaleiro-espectral.png",
		"res://assets/monsters/E/09_rainha-aranha.png",
		"res://assets/monsters/E/10_mago-dos-trevos.png",
		"res://assets/monsters/E/11_sombra-de-gelo.png",
		"res://assets/monsters/E/12_serpente-colossal.png"
	], "bosses": [
		"res://assets/bosses/E/01_orc-berserker.png",
		"res://assets/bosses/E/02_minotauro.png"
	]},
	{"name": "D", "mult": 3, "min_level": 3, "bg_path": "res://assets/scenes/bg_D_catacumbas.jpg", "imgs": [
		"res://assets/monsters/D/13_hydra-infernal.png",
		"res://assets/monsters/D/14_anjo-caido.png",
		"res://assets/monsters/D/15_dragao-negro.png",
		"res://assets/monsters/D/16_rei-devorador.png",
		"res://assets/monsters/D/17_esqueleto-guerreiro.png",
		"res://assets/monsters/D/18_monstro.png",
		"res://assets/monsters/D/19_minotauro.png",
		"res://assets/monsters/D/20_arqueiro-mortifero.png",
		"res://assets/monsters/D/21_elemental-do-fogo.png",
		"res://assets/monsters/D/22_guardiao-de-pedra.png",
		"res://assets/monsters/D/23_senhor-das-kengas.png",
		"res://assets/monsters/D/24_simbolo-proibido.png"
	], "bosses": [
		"res://assets/bosses/D/03_gigante-de-gelo.png",
		"res://assets/bosses/D/04_rainha-aranha.png"
	]},
	{"name": "C", "mult": 8, "min_level": 6, "bg_path": "res://assets/scenes/bg_C_ruinas.jpg", "imgs": [
		"res://assets/monsters/C/25_gigante-de-gelo.png",
		"res://assets/monsters/C/26_demonio-dos-chifres.png",
		"res://assets/monsters/C/27_cavaleiro-divino.png",
		"res://assets/monsters/C/28_vampiro-sombrio.png",
		"res://assets/monsters/C/29_escorpiao-da-morte.png",
		"res://assets/monsters/C/30_monstro-do-pantano.png",
		"res://assets/monsters/C/31_sol-das-sombras.png",
		"res://assets/monsters/C/32_dragao-de-sangue.png",
		"res://assets/monsters/C/33_guerreiro-orc.png",
		"res://assets/monsters/C/34_behemoth.png",
		"res://assets/monsters/C/35_inquisidor-sombrio.png",
		"res://assets/monsters/C/36_mago-sombrio.png",
		"res://assets/monsters/C/37_cerbero-vermelho.png",
		"res://assets/monsters/C/38_fenix-esmeralda.png"
	], "bosses": [
		"res://assets/bosses/C/05_colosso-de-pedra.png",
		"res://assets/bosses/C/06_golem-de-lava.png",
		"res://assets/bosses/C/07_mago-das-trevas.png"
	]},
	{"name": "B", "mult": 20, "min_level": 10, "bg_path": "res://assets/scenes/bg_B_gruta.jpg", "imgs": [
		"res://assets/monsters/B/39_yeti-de-gelo.png",
		"res://assets/monsters/B/40_lorde-vampiro.png",
		"res://assets/monsters/B/41_rainha-das-fadas.png",
		"res://assets/monsters/B/42_general-sombrio.png",
		"res://assets/monsters/B/43_abominacao.png",
		"res://assets/monsters/B/44_rei-vermim.png",
		"res://assets/monsters/B/45_colosso-de-ferro.png",
		"res://assets/monsters/B/46_cavaleiro-da-morte.png",
		"res://assets/monsters/B/47_esfinge-alada.png",
		"res://assets/monsters/B/48_rei-orc.png",
		"res://assets/monsters/B/49_serpente-do-abismo.png",
		"res://assets/monsters/B/50_sentinela-mala.png",
		"res://assets/monsters/B/51_guardiao-da-cripta.png",
		"res://assets/monsters/B/52_golem-de-cristal.png"
	], "bosses": [
		"res://assets/bosses/B/08_cavaleiro-espectral.png",
		"res://assets/bosses/B/09_espectro-guerreiro.png",
		"res://assets/bosses/B/10_serpente-colossal.png"
	]},
	{"name": "A", "mult": 50, "min_level": 15, "bg_path": "res://assets/scenes/bg_A_abismo.jpg", "imgs": [
		"res://assets/monsters/A/53_ceifador-de-almas.png",
		"res://assets/monsters/A/54_necromante-sanguinario.png",
		"res://assets/monsters/A/55_guerreiro-das-sombras.png",
		"res://assets/monsters/A/56_monstro-56.png",
		"res://assets/monsters/A/57_carnical-ardorol.png",
		"res://assets/monsters/A/58_sucubo-real.png",
		"res://assets/monsters/A/59_elfo-macabro.png",
		"res://assets/monsters/A/60_deus-da-guerra-caido.png",
		"res://assets/monsters/A/61_dragao-esmeralda.png",
		"res://assets/monsters/A/62_aranha-fundo-do-solo.png",
		"res://assets/monsters/A/63_gigante-de-planta.png",
		"res://assets/monsters/A/64_espirito-vingativo.png",
		"res://assets/monsters/A/65_morte-dos-monstros.png",
		"res://assets/monsters/A/66_besta-de-lava.png",
		"res://assets/monsters/A/67_guaxinim-de-ouro.png",
		"res://assets/monsters/A/68_guiverne-do-abismo.png"
	], "bosses": [
		"res://assets/bosses/A/11_arqueiro-demoniaco.png",
		"res://assets/bosses/A/12_elemental-de-gelo.png",
		"res://assets/bosses/A/13_kraken.png",
		"res://assets/bosses/A/14_senhor-das-bestas.png"
	]},
	{"name": "S", "mult": 120, "min_level": 20, "bg_path": "res://assets/scenes/bg_S_vulcao.jpg", "imgs": [
		"res://assets/monsters/S/69_senhor-das-matas.png",
		"res://assets/monsters/S/70_sacerdote-de-fogo.png",
		"res://assets/monsters/S/71_sombra-de-mineral.png",
		"res://assets/monsters/S/72_rei-lagarto.png",
		"res://assets/monsters/S/73_basilisco-anciao.png",
		"res://assets/monsters/S/74_hydra-sombria.png",
		"res://assets/monsters/S/75_lorde-demonio.png",
		"res://assets/monsters/S/76_monstro-76.png",
		"res://assets/monsters/S/77_centauro-gigantesco.png",
		"res://assets/monsters/S/78_colosso-de-aco.png",
		"res://assets/monsters/S/79_dragao-celestial.png",
		"res://assets/monsters/S/80_guardiao-de-portao.png",
		"res://assets/monsters/S/81_demonio-de-sangue.png",
		"res://assets/monsters/S/82_horta-de-gelo.png",
		"res://assets/monsters/S/83_guerreiro-de-ferro.png",
		"res://assets/monsters/S/84_golem-de-marro.png"
	], "bosses": [
		"res://assets/bosses/S/15_tita-gigante.png",
		"res://assets/bosses/S/16_guardiao-do-templo.png",
		"res://assets/bosses/S/17_senhor-das-chamas.png",
		"res://assets/bosses/S/18_hidra-infernal.png"
	]},
	{"name": "Nacional", "mult": 300, "min_level": 30, "bg_path": "res://assets/scenes/bg_Nacional_cidade.jpg", "imgs": [
		"res://assets/monsters/Nacional/85_bruxa-das-trevas.png",
		"res://assets/monsters/Nacional/86_senhor-dos-lobos.png",
		"res://assets/monsters/Nacional/87_medivoro.png",
		"res://assets/monsters/Nacional/88_lantis-de-pedra.png",
		"res://assets/monsters/Nacional/89_duende-de-fogo.png",
		"res://assets/monsters/Nacional/90_espectro-monarca.png",
		"res://assets/monsters/Nacional/91_rei-de-gelo.png",
		"res://assets/monsters/Nacional/92_imperatriz-dos-ventos.png",
		"res://assets/monsters/Nacional/93_colosso-sombrio.png",
		"res://assets/monsters/Nacional/94_deus-de-pedra.png"
	], "bosses": [
		"res://assets/bosses/Nacional/19_rei-demonio.png",
		"res://assets/bosses/Nacional/20_vampiro-supremo.png",
		"res://assets/bosses/Nacional/21_vidente-proibido.png",
		"res://assets/bosses/Nacional/22_deusa-da-guerra.png"
	]},
	{"name": "Monarca", "mult": 800, "min_level": 40, "bg_path": "res://assets/scenes/bg_Monarca_vazio.jpg", "imgs": [
		"res://assets/monsters/Monarca/100_deus-monarca.png",
		"res://assets/monsters/Monarca/95_besta-divina.png",
		"res://assets/monsters/Monarca/96_dragao-da-apocalipse.png",
		"res://assets/monsters/Monarca/97_guardiao-do-trono.png",
		"res://assets/monsters/Monarca/98_senhor-supremo.png",
		"res://assets/monsters/Monarca/99_imperator-sombrio.png"
	], "bosses": [
		"res://assets/bosses/Monarca/23_senhor-do-caos.png",
		"res://assets/bosses/Monarca/24_anjo-caido.png",
		"res://assets/bosses/Monarca/25_guardiao-celestial.png",
		"res://assets/bosses/Monarca/26_dragao-negro.png",
		"res://assets/bosses/Monarca/27_dragao-anciao.png",
		"res://assets/bosses/Monarca/28_lich-supremo.png",
		"res://assets/bosses/Monarca/29_sustento-da-morte.png",
		"res://assets/bosses/Monarca/30_monarca-do-abismo.png"
	]}
]

const SHOP_ITEMS: Array = [
	{"id": "equ-01", "name": "Amuleto Rachado", "rarity": "Comum", "slot": "Amuleto", "slot_key": "amulet", "cost": 88, "min_level": 1, "icon": "res://assets/equipment/amuleto/01_amuleto-rachado.png", "hp": 24, "mana": 6},
	{"id": "equ-06", "name": "Anel de Cobre", "rarity": "Comum", "slot": "Anel", "slot_key": "ring", "cost": 88, "min_level": 1, "icon": "res://assets/equipment/anel/06_anel-de-cobre.png", "esp": 6, "sorte": 1},
	{"id": "equ-21", "name": "Botas Gastas", "rarity": "Comum", "slot": "Botas", "slot_key": "boots", "cost": 88, "min_level": 1, "icon": "res://assets/equipment/botas/21_botas-gastas.png", "def": 3, "sorte": 2},
	{"id": "equ-11", "name": "Capuz de Couro", "rarity": "Comum", "slot": "Elmo", "slot_key": "helmet", "cost": 88, "min_level": 1, "icon": "res://assets/equipment/elmo/11_capuz-de-couro.png", "hp": 24, "def": 3},
	{"id": "equ-26", "name": "Cinto Simples", "rarity": "Comum", "slot": "Cinto", "slot_key": "belt", "cost": 88, "min_level": 1, "icon": "res://assets/equipment/cinto/26_cinto-simples.png", "hp": 24, "def": 1},
	{"id": "equ-16", "name": "Peitoral de Couro", "rarity": "Comum", "slot": "Peitoral", "slot_key": "chest", "cost": 88, "min_level": 1, "icon": "res://assets/equipment/peitoral/16_peitoral-de-couro.png", "hp": 30, "def": 3},
	{"id": "arm-06", "name": "Adaga Simples", "rarity": "Comum", "slot": "Adaga", "slot_key": "weapon", "cost": 117, "min_level": 1, "icon": "res://assets/weapons/adaga/06_adaga-simples.png", "atk": 6, "esp": 1},
	{"id": "arm-11", "name": "Arco de Caça", "rarity": "Comum", "slot": "Arco", "slot_key": "weapon", "cost": 117, "min_level": 1, "icon": "res://assets/weapons/arco/11_arco-de-caca.png", "atk": 6, "esp": 1},
	{"id": "arm-16", "name": "Cajado de Madeira", "rarity": "Comum", "slot": "Cajado", "slot_key": "weapon", "cost": 117, "min_level": 1, "icon": "res://assets/weapons/cajado/16_cajado-de-madeira.png", "atk": 3, "esp": 6},
	{"id": "arm-01", "name": "Espada Enferrujada", "rarity": "Comum", "slot": "Espada", "slot_key": "weapon", "cost": 117, "min_level": 1, "icon": "res://assets/weapons/espada/01_espada-enferrujada.png", "atk": 6, "esp": 1},
	{"id": "arm-26", "name": "Manopla de Couro", "rarity": "Comum", "slot": "Manopla", "slot_key": "weapon", "cost": 117, "min_level": 1, "icon": "res://assets/weapons/manopla/26_manopla-de-couro.png", "atk": 6, "esp": 1},
	{"id": "arm-31", "name": "Martelo de Pedra", "rarity": "Comum", "slot": "Martelo", "slot_key": "weapon", "cost": 117, "min_level": 1, "icon": "res://assets/weapons/martelo/31_martelo-de-pedra.png", "atk": 6, "esp": 1},
	{"id": "arm-21", "name": "Orbe de Vidro", "rarity": "Comum", "slot": "Orbe", "slot_key": "weapon", "cost": 117, "min_level": 1, "icon": "res://assets/weapons/orbe/21_orbe-de-vidro.png", "atk": 3, "esp": 6},
	{"id": "arm-36", "name": "Pistola Velha", "rarity": "Comum", "slot": "Pistola", "slot_key": "weapon", "cost": 117, "min_level": 1, "icon": "res://assets/weapons/pistola/36_pistola-velha.png", "atk": 6, "esp": 1},
	{"id": "equ-02", "name": "Amuleto de Prata", "rarity": "Incomum", "slot": "Amuleto", "slot_key": "amulet", "cost": 1604, "min_level": 11, "icon": "res://assets/equipment/amuleto/02_amuleto-de-prata.png", "hp": 56, "mana": 14},
	{"id": "equ-07", "name": "Anel de Ferro", "rarity": "Incomum", "slot": "Anel", "slot_key": "ring", "cost": 1604, "min_level": 11, "icon": "res://assets/equipment/anel/07_anel-de-ferro.png", "esp": 14, "sorte": 3},
	{"id": "equ-22", "name": "Botas de Couro", "rarity": "Incomum", "slot": "Botas", "slot_key": "boots", "cost": 1604, "min_level": 11, "icon": "res://assets/equipment/botas/22_botas-de-couro.png", "def": 7, "sorte": 4},
	{"id": "equ-27", "name": "Cinto de Couro", "rarity": "Incomum", "slot": "Cinto", "slot_key": "belt", "cost": 1604, "min_level": 11, "icon": "res://assets/equipment/cinto/27_cinto-de-couro.png", "hp": 56, "def": 3},
	{"id": "equ-12", "name": "Elmo de Aço", "rarity": "Incomum", "slot": "Elmo", "slot_key": "helmet", "cost": 1604, "min_level": 11, "icon": "res://assets/equipment/elmo/12_elmo-de-aco.png", "hp": 56, "def": 7},
	{"id": "equ-17", "name": "Peitoral de Malha", "rarity": "Incomum", "slot": "Peitoral", "slot_key": "chest", "cost": 1604, "min_level": 11, "icon": "res://assets/equipment/peitoral/17_peitoral-de-malha.png", "hp": 70, "def": 7},
	{"id": "arm-07", "name": "Adaga Gêmea", "rarity": "Incomum", "slot": "Adaga", "slot_key": "weapon", "cost": 2139, "min_level": 11, "icon": "res://assets/weapons/adaga/07_adaga-gemea.png", "atk": 14, "esp": 3},
	{"id": "arm-12", "name": "Arco Reforçado", "rarity": "Incomum", "slot": "Arco", "slot_key": "weapon", "cost": 2139, "min_level": 11, "icon": "res://assets/weapons/arco/12_arco-reforcado.png", "atk": 14, "esp": 3},
	{"id": "arm-17", "name": "Cajado Rúnico", "rarity": "Incomum", "slot": "Cajado", "slot_key": "weapon", "cost": 2139, "min_level": 11, "icon": "res://assets/weapons/cajado/17_cajado-runico.png", "atk": 7, "esp": 14},
	{"id": "arm-02", "name": "Espada de Aço", "rarity": "Incomum", "slot": "Espada", "slot_key": "weapon", "cost": 2139, "min_level": 11, "icon": "res://assets/weapons/espada/02_espada-de-aco.png", "atk": 14, "esp": 3},
	{"id": "arm-22", "name": "Grimório Simples", "rarity": "Incomum", "slot": "Orbe", "slot_key": "weapon", "cost": 2139, "min_level": 11, "icon": "res://assets/weapons/orbe/22_grimorio-simples.png", "atk": 7, "esp": 14},
	{"id": "arm-27", "name": "Manopla de Ferro", "rarity": "Incomum", "slot": "Manopla", "slot_key": "weapon", "cost": 2139, "min_level": 11, "icon": "res://assets/weapons/manopla/27_manopla-de-ferro.png", "atk": 14, "esp": 3},
	{"id": "arm-32", "name": "Martelo de Guerra", "rarity": "Incomum", "slot": "Martelo", "slot_key": "weapon", "cost": 2139, "min_level": 11, "icon": "res://assets/weapons/martelo/32_martelo-de-guerra.png", "atk": 14, "esp": 3},
	{"id": "arm-37", "name": "Revólver de Ferro", "rarity": "Incomum", "slot": "Pistola", "slot_key": "weapon", "cost": 2139, "min_level": 11, "icon": "res://assets/weapons/pistola/37_revolver-de-ferro.png", "atk": 14, "esp": 3},
	{"id": "equ-03", "name": "Amuleto do Caçador", "rarity": "Raro", "slot": "Amuleto", "slot_key": "amulet", "cost": 31246, "min_level": 21, "icon": "res://assets/equipment/amuleto/03_amuleto-do-cacador.png", "hp": 136, "mana": 34},
	{"id": "equ-08", "name": "Anel Rúnico", "rarity": "Raro", "slot": "Anel", "slot_key": "ring", "cost": 31246, "min_level": 21, "icon": "res://assets/equipment/anel/08_anel-runico.png", "esp": 34, "sorte": 8},
	{"id": "equ-23", "name": "Botas Rúnicas", "rarity": "Raro", "slot": "Botas", "slot_key": "boots", "cost": 31246, "min_level": 21, "icon": "res://assets/equipment/botas/23_botas-runicas.png", "def": 17, "sorte": 11},
	{"id": "equ-28", "name": "Cinto Rúnico", "rarity": "Raro", "slot": "Cinto", "slot_key": "belt", "cost": 31246, "min_level": 21, "icon": "res://assets/equipment/cinto/28_cinto-runico.png", "hp": 136, "def": 8},
	{"id": "equ-13", "name": "Elmo Rúnico", "rarity": "Raro", "slot": "Elmo", "slot_key": "helmet", "cost": 31246, "min_level": 21, "icon": "res://assets/equipment/elmo/13_elmo-runico.png", "hp": 136, "def": 17},
	{"id": "equ-18", "name": "Peitoral Rúnico", "rarity": "Raro", "slot": "Peitoral", "slot_key": "chest", "cost": 31246, "min_level": 21, "icon": "res://assets/equipment/peitoral/18_peitoral-runico.png", "hp": 170, "def": 17},
	{"id": "arm-08", "name": "Adaga Sombria", "rarity": "Raro", "slot": "Adaga", "slot_key": "weapon", "cost": 42964, "min_level": 21, "icon": "res://assets/weapons/adaga/08_adaga-sombria.png", "atk": 34, "esp": 8},
	{"id": "arm-13", "name": "Arco Élfico", "rarity": "Raro", "slot": "Arco", "slot_key": "weapon", "cost": 42964, "min_level": 21, "icon": "res://assets/weapons/arco/13_arco-elfico.png", "atk": 34, "esp": 8},
	{"id": "arm-18", "name": "Cetro Arcano", "rarity": "Raro", "slot": "Cajado", "slot_key": "weapon", "cost": 42964, "min_level": 21, "icon": "res://assets/weapons/cajado/18_cetro-arcano.png", "atk": 17, "esp": 34},
	{"id": "arm-03", "name": "Lâmina Rúnica", "rarity": "Raro", "slot": "Espada", "slot_key": "weapon", "cost": 42964, "min_level": 21, "icon": "res://assets/weapons/espada/03_lamina-runica.png", "atk": 34, "esp": 8},
	{"id": "arm-28", "name": "Manopla Espectral", "rarity": "Raro", "slot": "Manopla", "slot_key": "weapon", "cost": 42964, "min_level": 21, "icon": "res://assets/weapons/manopla/28_manopla-espectral.png", "atk": 34, "esp": 8},
	{"id": "arm-33", "name": "Martelo Runado", "rarity": "Raro", "slot": "Martelo", "slot_key": "weapon", "cost": 42964, "min_level": 21, "icon": "res://assets/weapons/martelo/33_martelo-runado.png", "atk": 34, "esp": 8},
	{"id": "arm-23", "name": "Orbe Arcano", "rarity": "Raro", "slot": "Orbe", "slot_key": "weapon", "cost": 42964, "min_level": 21, "icon": "res://assets/weapons/orbe/23_orbe-arcano.png", "atk": 17, "esp": 34},
	{"id": "arm-38", "name": "Pistola Sombria", "rarity": "Raro", "slot": "Pistola", "slot_key": "weapon", "cost": 42964, "min_level": 21, "icon": "res://assets/weapons/pistola/38_pistola-sombria.png", "atk": 34, "esp": 8},
	{"id": "equ-04", "name": "Amuleto do Monarca", "rarity": "Épico", "slot": "Amuleto", "slot_key": "amulet", "cost": 1696398, "min_level": 36, "icon": "res://assets/equipment/amuleto/04_amuleto-do-monarca.png", "hp": 360, "mana": 90},
	{"id": "equ-09", "name": "Anel da Ruína", "rarity": "Épico", "slot": "Anel", "slot_key": "ring", "cost": 1696398, "min_level": 36, "icon": "res://assets/equipment/anel/09_anel-da-ruina.png", "esp": 90, "sorte": 22},
	{"id": "equ-24", "name": "Botas do Crepúsculo", "rarity": "Épico", "slot": "Botas", "slot_key": "boots", "cost": 1696398, "min_level": 36, "icon": "res://assets/equipment/botas/24_botas-do-crepusculo.png", "def": 45, "sorte": 30},
	{"id": "equ-29", "name": "Cinto do Caos", "rarity": "Épico", "slot": "Cinto", "slot_key": "belt", "cost": 1696398, "min_level": 36, "icon": "res://assets/equipment/cinto/29_cinto-do-caos.png", "hp": 360, "def": 22},
	{"id": "equ-14", "name": "Elmo do Abismo", "rarity": "Épico", "slot": "Elmo", "slot_key": "helmet", "cost": 1696398, "min_level": 36, "icon": "res://assets/equipment/elmo/14_elmo-do-abismo.png", "hp": 360, "def": 45},
	{"id": "equ-19", "name": "Peitoral do Carrasco", "rarity": "Épico", "slot": "Peitoral", "slot_key": "chest", "cost": 1696398, "min_level": 36, "icon": "res://assets/equipment/peitoral/19_peitoral-do-carrasco.png", "hp": 450, "def": 45},
	{"id": "arm-14", "name": "Arco do Caçador", "rarity": "Épico", "slot": "Arco", "slot_key": "weapon", "cost": 2313270, "min_level": 36, "icon": "res://assets/weapons/arco/14_arco-do-cacador.png", "atk": 90, "esp": 22},
	{"id": "arm-19", "name": "Cetro do Eclipse", "rarity": "Épico", "slot": "Cajado", "slot_key": "weapon", "cost": 2313270, "min_level": 36, "icon": "res://assets/weapons/cajado/19_cetro-do-eclipse.png", "atk": 45, "esp": 90},
	{"id": "arm-04", "name": "Espada do Carrasco", "rarity": "Épico", "slot": "Espada", "slot_key": "weapon", "cost": 2313270, "min_level": 36, "icon": "res://assets/weapons/espada/04_espada-do-carrasco.png", "atk": 90, "esp": 22},
	{"id": "arm-29", "name": "Garras do Caos", "rarity": "Épico", "slot": "Manopla", "slot_key": "weapon", "cost": 2313270, "min_level": 36, "icon": "res://assets/weapons/manopla/29_garras-do-caos.png", "atk": 90, "esp": 22},
	{"id": "arm-34", "name": "Martelo do Colosso", "rarity": "Épico", "slot": "Martelo", "slot_key": "weapon", "cost": 2313270, "min_level": 36, "icon": "res://assets/weapons/martelo/34_martelo-do-colosso.png", "atk": 90, "esp": 22},
	{"id": "arm-09", "name": "Presas do Crepúsculo", "rarity": "Épico", "slot": "Adaga", "slot_key": "weapon", "cost": 2313270, "min_level": 36, "icon": "res://assets/weapons/adaga/09_presas-do-crepusculo.png", "atk": 90, "esp": 22},
	{"id": "arm-39", "name": "Revólver do Caos", "rarity": "Épico", "slot": "Pistola", "slot_key": "weapon", "cost": 2313270, "min_level": 36, "icon": "res://assets/weapons/pistola/39_revolver-do-caos.png", "atk": 90, "esp": 22},
	{"id": "arm-24", "name": "Tomo Proibido", "rarity": "Épico", "slot": "Orbe", "slot_key": "weapon", "cost": 2313270, "min_level": 36, "icon": "res://assets/weapons/orbe/24_tomo-proibido.png", "atk": 45, "esp": 90},
	# Consumables (usable from Mochila)
	{"id": "con-01", "name": "Poção de Vida", "rarity": "Comum", "slot": "Consumível", "slot_key": "", "cost": 50, "min_level": 1, "icon": "res://assets/icons/ic_heal.png", "heal": 50, "consumable": true},
	{"id": "con-02", "name": "Poção de Mana", "rarity": "Comum", "slot": "Consumível", "slot_key": "", "cost": 50, "min_level": 1, "icon": "res://assets/icons/ic_gem.png", "mana": 30, "consumable": true},
	{"id": "con-03", "name": "Elixir de Força", "rarity": "Incomum", "slot": "Consumível", "slot_key": "", "cost": 300, "min_level": 5, "icon": "res://assets/icons/ic_sword.png", "atk": 20, "consumable": true, "buff_turns": 30},
	{"id": "con-04", "name": "Elixir de Defesa", "rarity": "Incomum", "slot": "Consumível", "slot_key": "", "cost": 300, "min_level": 5, "icon": "res://assets/icons/ic_shield.png", "def": 15, "consumable": true, "buff_turns": 30},
	# Legendary: boss drops only (drop_only). Not sold in the shop.
	{"id": "arm-05", "name": "Lâmina do Monarca", "rarity": "Lendário", "slot": "Espada", "slot_key": "weapon", "cost": 0, "min_level": 40, "icon": "res://assets/weapons/espada/05_lamina-do-monarca.png", "atk": 180, "esp": 45, "drop_only": true},
	{"id": "arm-10", "name": "Adagas do Vazio", "rarity": "Lendário", "slot": "Adaga", "slot_key": "weapon", "cost": 0, "min_level": 40, "icon": "res://assets/weapons/adaga/10_adagas-do-vazio.png", "atk": 180, "esp": 45, "drop_only": true},
	{"id": "arm-15", "name": "Arco Celestial", "rarity": "Lendário", "slot": "Arco", "slot_key": "weapon", "cost": 0, "min_level": 40, "icon": "res://assets/weapons/arco/15_arco-celestial.png", "atk": 180, "esp": 45, "drop_only": true},
	{"id": "arm-20", "name": "Cetro da Aurora", "rarity": "Lendário", "slot": "Cajado", "slot_key": "weapon", "cost": 0, "min_level": 40, "icon": "res://assets/weapons/cajado/20_cetro-da-aurora.png", "atk": 90, "esp": 180, "drop_only": true},
	{"id": "arm-25", "name": "Orbe do Abismo", "rarity": "Lendário", "slot": "Orbe", "slot_key": "weapon", "cost": 0, "min_level": 40, "icon": "res://assets/weapons/orbe/25_orbe-do-abismo.png", "atk": 90, "esp": 180, "drop_only": true},
	{"id": "arm-30", "name": "Punho do Titã", "rarity": "Lendário", "slot": "Manopla", "slot_key": "weapon", "cost": 0, "min_level": 40, "icon": "res://assets/weapons/manopla/30_punho-do-tita.png", "atk": 180, "esp": 45, "drop_only": true},
	{"id": "arm-35", "name": "Martelo do Juízo", "rarity": "Lendário", "slot": "Martelo", "slot_key": "weapon", "cost": 0, "min_level": 40, "icon": "res://assets/weapons/martelo/35_martelo-do-juizo.png", "atk": 180, "esp": 45, "drop_only": true},
	{"id": "arm-40", "name": "Pistola do Monarca", "rarity": "Lendário", "slot": "Pistola", "slot_key": "weapon", "cost": 0, "min_level": 40, "icon": "res://assets/weapons/pistola/40_pistola-do-monarca.png", "atk": 180, "esp": 45, "drop_only": true},
	{"id": "equ-05", "name": "Amuleto do Vazio", "rarity": "Lendário", "slot": "Amuleto", "slot_key": "amulet", "cost": 0, "min_level": 40, "icon": "res://assets/equipment/amuleto/05_amuleto-do-vazio.png", "hp": 720, "mana": 180, "drop_only": true},
	{"id": "equ-10", "name": "Anel Soberano", "rarity": "Lendário", "slot": "Anel", "slot_key": "ring", "cost": 0, "min_level": 40, "icon": "res://assets/equipment/anel/10_anel-soberano.png", "esp": 180, "sorte": 45, "drop_only": true},
	{"id": "equ-15", "name": "Coroa do Monarca", "rarity": "Lendário", "slot": "Elmo", "slot_key": "helmet", "cost": 0, "min_level": 40, "icon": "res://assets/equipment/elmo/15_coroa-do-monarca.png", "hp": 720, "def": 90, "drop_only": true},
	{"id": "equ-20", "name": "Peitoral do Vazio", "rarity": "Lendário", "slot": "Peitoral", "slot_key": "chest", "cost": 0, "min_level": 40, "icon": "res://assets/equipment/peitoral/20_peitoral-do-vazio.png", "hp": 900, "def": 90, "drop_only": true},
	{"id": "equ-25", "name": "Botas do Vento", "rarity": "Lendário", "slot": "Botas", "slot_key": "boots", "cost": 0, "min_level": 40, "icon": "res://assets/equipment/botas/25_botas-do-vento.png", "def": 90, "sorte": 60, "drop_only": true},
	{"id": "equ-30", "name": "Cinto do Monarca", "rarity": "Lendário", "slot": "Cinto", "slot_key": "belt", "cost": 0, "min_level": 40, "icon": "res://assets/equipment/cinto/30_cinto-do-monarca.png", "hp": 720, "def": 45, "drop_only": true},
]

const RARITY_COLORS := {
	"Comum": Color(0.7, 0.7, 0.7),
	"Incomum": Color(0.3, 0.8, 0.3),
	"Raro": Color(0.3, 0.5, 1.0),
	"Epico": Color(0.7, 0.3, 1.0),
	"Épico": Color(0.7, 0.3, 1.0),
	"Lendario": Color(1.0, 0.7, 0.2),
	"Lendário": Color(1.0, 0.7, 0.2),
}

const SAVE_VERSION := 1
const SAVE_PATH := "user://save.json"
const SAVE_TMP := "user://save.json.tmp"

const SETTINGS_VERSION := 3
const SETTINGS_PATH := "user://settings.json"
const SETTINGS_TMP := "user://settings.json.tmp"

# ---------- Hero stats ----------
func hero_stats() -> void:
	atk = int(round(10.0 * pow(1.14, level))) + atk_bonus + point_bonus["atk"] + team.size() * 3
	max_hp = int(round(100.0 * pow(1.12, level))) + hp_bonus + point_bonus["hp"] * 3 + team.size() * 15
	def = int(round(5.0 * pow(1.10, level))) + def_bonus + point_bonus["def"]
	esp = int(round(8.0 * pow(1.13, level))) + esp_bonus + point_bonus["esp"]
	sorte = int(round(5.0 * pow(1.08, level))) + sorte_bonus + point_bonus["sorte"]
	inteligencia = int(round(5.0 * pow(1.09, level))) + inteligencia_bonus + point_bonus["inteligencia"]
	mana_max = int(round(50.0 * pow(1.06, level))) + mana_bonus + point_bonus["mana"] * 3
	if mana_cur > mana_max:
		mana_cur = mana_max
	if hp > max_hp:
		hp = max_hp
	stats_changed.emit(atk, max_hp, def, esp, sorte, inteligencia)
	hp_changed.emit(hp, max_hp)
	mana_resource_changed.emit(mana_cur, mana_max)

# ---------- Monster spawn ----------
func spawn_monster() -> void:
	if dungeon.is_empty():
		return
	var is_boss: bool = (mon_index + 1) % 5 == 0 and dungeon.has("bosses") and not dungeon["bosses"].is_empty()
	var tex: Texture2D
	var name: String
	if is_boss:
		var bi: int = (mon_index / 5) % dungeon["bosses"].size()
		tex = load(dungeon["bosses"][bi])
		name = "BOSS %d" % (mon_index + 1)
		var base_hp: float = 94.0 * dungeon["mult"] * (1.0 + mon_index * 0.3) * 5.0
		mon_hp = int(round(base_hp))
		mon_max_hp = mon_hp
		mon_gold = int(round(15.0 * dungeon["mult"] * (1.0 + mon_index * 0.3) * 5.0))
		log_message.emit("Apareceu BOSS em %s" % dungeon["name"])
	else:
		var i: int = mon_index % dungeon["imgs"].size()
		var base_hp2: float = 94.0 * dungeon["mult"] * (1.0 + mon_index * 0.3)
		mon_hp = int(round(base_hp2))
		mon_max_hp = mon_hp
		mon_gold = int(round(15.0 * dungeon["mult"] * (1.0 + mon_index * 0.3)))
		tex = load(dungeon["imgs"][i])
		name = "Monstro %d" % (mon_index + 1)
		log_message.emit("Apareceu monstro em %s" % dungeon["name"])
	monster_changed.emit(tex, name, mon_hp, mon_max_hp)

# ---------- Tick ----------
func tick(delta: float = 1.0) -> void:
	if dungeon.is_empty():
		return
	# per-skill cooldowns
	for i in range(skill_cooldowns.size()):
		if skill_cooldowns[i] > 0.0:
			skill_cooldowns[i] = max(0.0, skill_cooldowns[i] - delta)
			if skill_cooldowns[i] <= 0.0:
				skill_cooldown_changed.emit(i, 0.0)
	# legacy single skill cooldown
	if not skill_ready:
		skill_cooldown_left -= delta
		if skill_cooldown_left <= 0.0:
			skill_ready = true
			skill_ready_changed.emit(true)
	# buff timers
	if _buff_atk_left > 0.0:
		_buff_atk_left -= delta
		if _buff_atk_left <= 0.0 and _buff_atk_amount != 0:
			atk -= _buff_atk_amount
			_buff_atk_amount = 0
	if _buff_def_left > 0.0:
		_buff_def_left -= delta
		if _buff_def_left <= 0.0 and _buff_def_amount != 0:
			def -= _buff_def_amount
			_buff_def_amount = 0

	# critical chance based on sorte
	var crit_chance: float = clamp(0.05 + sorte * 0.005, 0.0, 0.5)
	var is_crit := randf() < crit_chance
	if _next_crit:
		is_crit = true
		_next_crit = false
	var dmg: int = atk + esp / 2
	if is_crit:
		dmg = dmg * 2
	damage_dealt_to_monster.emit(dmg, is_crit)
	mon_hp -= dmg
	if mon_hp <= 0:
		total_kills += 1
		gold += mon_gold
		total_gold_earned += mon_gold
		mana_stones += 1
		var _is_boss_kill: bool = (mon_index + 1) % 5 == 0
		var _exp_gain: int = mon_gold if mon_gold > 0 else 10
		if _is_boss_kill:
			_exp_gain *= 3
		add_exp(_exp_gain)
		gold_changed.emit(gold)
		mana_stones_changed.emit(mana_stones)
		combo += 1
		combo_changed.emit(combo)
		var bonus_gold: int = int(mon_gold * (0.1 * mini(combo, 10)))
		if bonus_gold > 0:
			gold += bonus_gold
			gold_changed.emit(gold)
		log_message.emit("Derrotou monstro (+%d ouro, +%d combo)" % [mon_gold + bonus_gold, combo])

		# loot drops: coins, equipment and potions; stronger monsters drop better quality
		var drops: Array = [{"type": "gold", "amount": mon_gold}, {"type": "mana", "amount": 1}]
		var gear := _make_gear_drop(mon_index, dungeon)
		inventory.append(gear)
		drops.append({"type": "gear", "name": gear["name"], "rarity": gear["rarity"], "icon": str(gear.get("icon", ""))})
		log_message.emit("Drop: %s (%s)" % [gear["name"], gear["rarity"]])
		var potion := _make_potion_drop(mon_index, dungeon)
		if not potion.is_empty():
			inventory.append(potion)
			drops.append({"type": "gear", "name": potion["name"], "rarity": potion["rarity"], "icon": str(potion.get("icon", ""))})
			log_message.emit("Drop: %s (%s)" % [potion["name"], potion["rarity"]])
		inventory_changed.emit()
		loot_dropped.emit(drops)

		mon_index += 1
		# mission tracking
		for m in missions:
			if str(m.get("id", "")) == "m1" and not bool(m.get("completed", false)):
				m["progress"] = total_kills
				if total_kills >= int(m.get("target", 1)):
					m["completed"] = true
					log_message.emit("Missao completa: %s" % m.get("name", ""))
		check_achievements()
		_update_missions()
		spawn_monster()
	else:
		var _is_boss: bool = (mon_index + 1) % 5 == 0 and dungeon.has("bosses") and not dungeon["bosses"].is_empty()
		var _mname: String = ("BOSS %d" if _is_boss else "Monstro %d") % (mon_index + 1)
		monster_changed.emit(_current_monster_tex(), _mname, maxi(0, mon_hp), mon_max_hp)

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
	var is_boss: bool = (mon_index + 1) % 5 == 0 and dungeon.has("bosses") and not dungeon["bosses"].is_empty()
	if is_boss:
		var bi: int = (mon_index / 5) % dungeon["bosses"].size()
		return load(dungeon["bosses"][bi])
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
	return true

func check_achievements() -> void:
	for a in achievements:
		if bool(a.get("unlocked", false)):
			continue
		var unlock := false
		match str(a.get("id", "")):
			"first_kill":
				unlock = total_kills >= 1
			"level_5":
				unlock = level >= 5
			"level_10":
				unlock = level >= 10
			"boss_slayer":
				unlock = total_kills >= 5
			"rich":
				unlock = gold >= 1000 or total_gold_earned >= 1000
			"combo_10":
				unlock = combo >= 10
		if unlock:
			a["unlocked"] = true
			log_message.emit("Conquista: %s" % a.get("name", ""))

func _update_missions() -> void:
	for m in missions:
		if bool(m.get("completed", false)):
			continue
		var prog := int(m.get("progress", 0))
		match str(m.get("id", "")):
			"m1":
				prog = total_kills
			"m2":
				prog = level
			"m3":
				prog = 0
			"m4":
				prog = 0
		m["progress"] = prog
		if prog >= int(m.get("target", 1)):
			m["completed"] = true
			log_message.emit("Missao completa: %s" % m.get("name", ""))

func claim_daily_reward() -> Dictionary:
	var today := Time.get_date_string_from_system()
	if last_daily_claim == today:
		return {"ok": false, "msg": "Ja resgatado hoje"}
	last_daily_claim = today
	var reward_gold := level * 50 + 100
	gold += reward_gold
	gold_changed.emit(gold)
	total_gold_earned += reward_gold
	mana_stones += 2
	mana_stones_changed.emit(mana_stones)
	log_message.emit("Recompensa diaria: +%d ouro, +2 mana" % reward_gold)
	save()
	return {"ok": true, "msg": "Resgatado: +%d ouro, +2 mana" % reward_gold}

func craft_item(recipe: String) -> bool:
	var cost := 0
	var result: Dictionary = {}
	match recipe:
		"espada":
			cost = 300
			result = {"name": "Espada Forjada", "rarity": "Incomum", "slot": "Arma", "slot_key": "weapon", "icon": "res://assets/icons/ic_sword.png", "atk": 25}
		"escudo":
			cost = 300
			result = {"name": "Escudo Forjado", "rarity": "Incomum", "slot": "Escudo", "slot_key": "shield", "icon": "res://assets/icons/ic_shield.png", "def": 20}
		"amuleto":
			cost = 500
			result = {"name": "Amuleto Forjado", "rarity": "Raro", "slot": "Amuleto", "slot_key": "amulet", "icon": "res://assets/icons/ic_gem.png", "hp": 60, "mana": 20}
	if cost == 0 or result.is_empty():
		return false
	if gold < cost:
		log_message.emit("Ouro insuficiente")
		return false
	gold -= cost
	gold_changed.emit(gold)
	result["id"] = "craft_" + recipe
	inventory.append(result)
	inventory_changed.emit()
	log_message.emit("Craftou: " + str(result.get("name", "")))
	save()
	return true

func update_leaderboard() -> void:
	var entry := {"name": hero_name, "level": level, "gold": gold}
	leaderboard.append(entry)
	leaderboard.sort_custom(func(a, b): return int(a.get("level", 0)) > int(b.get("level", 0)))
	if leaderboard.size() > 5:
		leaderboard = leaderboard.slice(0, 5)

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
	up_lvl_cost = up_lvl_cost * 2
	gold_changed.emit(gold)
	_level_up()
	return true

func add_exp(amount: int) -> void:
	if amount <= 0:
		return
	exp += amount
	while exp >= exp_to_next:
		exp -= exp_to_next
		_level_up()
	exp_changed.emit(exp, exp_to_next)

func _level_up() -> void:
	level += 1
	stat_points += 5
	# small sorte/mana bonus per level already in curve
	hero_stats()
	# mission m2
	for m in missions:
		if str(m.get("id", "")) == "m2" and not bool(m.get("completed", false)):
			m["progress"] = level
			if level >= int(m.get("target", 1)):
				m["completed"] = true
			log_message.emit("Missao completa: %s" % m.get("name", ""))
	check_achievements()
	_update_missions()
	update_leaderboard()
	hp = max_hp
	mana_cur = mana_max
	exp_to_next = int(round(exp_to_next * 1.5))
	if exp_to_next < 100:
		exp_to_next = 100
	level_changed.emit(level)
	stat_points_changed.emit(stat_points)
	log_message.emit("Nível %d (+5 pontos)" % level)
	# level up sound handled by UI
	save()

func _defeat_monster() -> void:
	gold += mon_gold
	mana_stones += 1
	gold_changed.emit(gold)
	mana_stones_changed.emit(mana_stones)
	var _exp_gain2: int = mon_gold if mon_gold > 0 else 10
	if (mon_index + 1) % 5 == 0:
		_exp_gain2 *= 3
	add_exp(_exp_gain2)
	log_message.emit("Derrotou monstro (+%d ouro)" % mon_gold)
	mon_index += 1
	spawn_monster()
	monster_changed.emit(_current_monster_tex(), "Monstro %d" % (mon_index + 1), maxi(0, mon_hp), mon_max_hp)

func _apply_damage(dmg: int, crit: bool = true) -> void:
	damage_dealt_to_monster.emit(dmg, crit)
	mon_hp -= dmg
	if mon_hp <= 0:
		_defeat_monster()
	else:
		monster_changed.emit(_current_monster_tex(), "Monstro %d" % (mon_index + 1), maxi(0, mon_hp), mon_max_hp)

# ---------- Skill ----------
func use_skill(idx: int = 0) -> bool:
	if dungeon.is_empty():
		return false
	if idx < 0 or idx >= skill_cooldowns.size():
		return false
	if skill_cooldowns[idx] > 0.0:
		log_message.emit("Habilidade em recarga")
		return false
	var mana_cost := 20
	match idx:
		0: mana_cost = 20
		1: mana_cost = 25
		2: mana_cost = 30
		3: mana_cost = 20
		4: mana_cost = 15
		5: mana_cost = 25
		6: mana_cost = 30
		7: mana_cost = 20
		8: mana_cost = 40
		9: mana_cost = 50
	if mana_cur < mana_cost:
		log_message.emit("Mana insuficiente")
		return false
	mana_cur -= mana_cost
	mana_resource_changed.emit(mana_cur, mana_max)
	var cd := 5.0
	match idx:
		0:
			cd = 5.0
			var dmg := (atk + esp) * 3
			_apply_damage(dmg, true)
			log_message.emit("Golpe Sombrio! -%d" % dmg)
		1:
			cd = 6.0
			var dmg2 := esp * 4
			_apply_damage(dmg2, true)
			log_message.emit("Bola de Fogo! -%d" % dmg2)
		2:
			cd = 8.0
			var heal := int(max_hp * 0.3)
			hp = mini(max_hp, hp + heal)
			hp_changed.emit(hp, max_hp)
			log_message.emit("Cura Vital! +%d HP" % heal)
		3:
			cd = 10.0
			_buff_def_left = 10.0
			_buff_def_amount += 5
			def += 5
			log_message.emit("Escudo Arcano! +5 DEF")
		4:
			cd = 7.0
			_next_crit = true
			log_message.emit("Golpe Critico! proximo ataque critico")
		5:
			cd = 6.0
			var dmg3 := atk * 2
			_apply_damage(dmg3, false)
			hp = mini(max_hp, hp + dmg3)
			hp_changed.emit(hp, max_hp)
			log_message.emit("Roubo de Vida! -%d / +%d HP" % [dmg3, dmg3])
		6:
			cd = 8.0
			var dmg4 := esp * 3
			_apply_damage(dmg4, true)
			mana_cur = mini(mana_max, mana_cur + 30)
			mana_resource_changed.emit(mana_cur, mana_max)
			log_message.emit("Tempestade de Mana! -%d" % dmg4)
		7:
			cd = 5.0
			var dmg5 := atk * 2
			_apply_damage(dmg5, false)
			combo += 1
			combo_changed.emit(combo)
			log_message.emit("Investida! -%d" % dmg5)
		8:
			cd = 12.0
			_buff_atk_left = 10.0
			_buff_atk_amount += 3
			atk += 3
			_buff_def_left = 10.0
			_buff_def_amount += 3
			def += 3
			log_message.emit("Bencao do Monarca! +3 ATK/DEF")
		9:
			cd = 15.0
			var dmg6 := (atk + esp) * 8
			_apply_damage(dmg6, true)
			log_message.emit("Ultimato! -%d" % dmg6)
	skill_cooldowns[idx] = cd
	skill_cooldown_changed.emit(idx, cd)
	# legacy
	skill_ready = false
	skill_ready_changed.emit(false)
	skill_cooldown_left = 5.0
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

func unspend_point(attr: String) -> bool:
	if not point_bonus.has(attr):
		return false
	if point_bonus[attr] <= 0:
		return false
	point_bonus[attr] -= 1
	stat_points += 1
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

func use_mana_stone() -> bool:
	if mana_stones <= 0:
		return false
	mana_stones -= 1
	mana_bonus += 5
	hero_stats()
	mana_stones_changed.emit(mana_stones)
	log_message.emit("Pedra de Mana usada (+5 Mana)")
	save()
	return true
	save()

# ---------- Shop / equipment ----------
func _item_power(rarity: String) -> int:
	match rarity:
		"Comum": return 6
		"Incomum": return 14
		"Raro": return 34
		"Épico": return 90
		"Epico": return 90
		"Lendário": return 180
		"Lendario": return 180
	return 6

func _slot_stats(key: String, p: int) -> Dictionary:
	match key:
		"weapon": return {"atk": p, "esp": int(p / 4)}
		"helmet": return {"hp": p * 4, "def": int(p / 2)}
		"chest": return {"hp": p * 5, "def": int(p / 2)}
		"boots": return {"def": int(p / 2), "sorte": int(p / 3)}
		"belt": return {"hp": p * 4, "def": int(p / 4)}
		"ring": return {"esp": p, "sorte": int(p / 4)}
		"amulet": return {"hp": p * 4, "mana": p}
	return {}

func _slot_label(key: String) -> String:
	match key:
		"weapon": return "Arma"
		"helmet": return "Elmo"
		"chest": return "Peitoral"
		"boots": return "Botas"
		"belt": return "Cinto"
		"ring": return "Anel"
		"amulet": return "Amuleto"
	return key

func _slot_icon(key: String) -> String:
	match key:
		"weapon": return "res://assets/icons/ic_sword.png"
		"helmet", "chest": return "res://assets/icons/ic_shield.png"
		"boots": return "res://assets/icons/ic_key.png"
		"belt": return "res://assets/icons/ic_chest.png"
		"ring": return "res://assets/icons/ic_gem.png"
		"amulet": return "res://assets/icons/ic_heal.png"
	return "res://assets/icons/ic_gem.png"

func _make_gear_drop(idx: int, dung: Dictionary = {}) -> Dictionary:
	# quality scales with dungeon, monster index and hero level
	var dung_idx := 0
	for i in range(DUNGEONS.size()):
		if DUNGEONS[i].get("name", "") == dung.get("name", ""):
			dung_idx = i
			break
	var score := dung_idx * 3 + int(idx / 4) + int(level / 5)
	if (idx + 1) % 5 == 0:
		score += 3
	var rarity: String
	if score >= 18:
		rarity = "Lendario"
	elif score >= 13:
		rarity = "Epico"
	elif score >= 8:
		rarity = "Raro"
	elif score >= 4:
		rarity = "Incomum"
	else:
		rarity = "Comum"
	# legendary items remain boss-only drops
	if rarity == "Lendario" and (idx + 1) % 5 != 0:
		rarity = "Epico"
	# Legendary drops use the real 14-item catalog (boss drops only).
	if rarity == "Lendário" or rarity == "Lendario":
		var legendaries: Array = []
		for it in SHOP_ITEMS:
			var r: String = str(it.get("rarity", ""))
			if r == "Lendário" or r == "Lendario":
				legendaries.append(it)
		if not legendaries.is_empty():
			var chosen: Dictionary = legendaries[randi() % legendaries.size()].duplicate()
			chosen.erase("cost")
			chosen.erase("min_level")
			chosen.erase("drop_only")
			return chosen
	var key: String = ["weapon", "helmet", "chest", "boots", "belt", "ring", "amulet"][randi() % 7]
	var p: int = _item_power(rarity) + idx * 2
	var gear := {
		"name": _random_gear_drop(), "rarity": rarity,
		"slot_key": key, "slot": _slot_label(key), "icon": _slot_icon(key),
	}
	var s := _slot_stats(key, p)
	for k in s:
		gear[k] = s[k]
	return gear

func _make_potion_drop(idx: int, dung: Dictionary = {}) -> Dictionary:
	var consumables: Array = []
	for it in SHOP_ITEMS:
		if bool(it.get("consumable", false)):
			consumables.append(it)
	if consumables.is_empty():
		return {}
	var candidates: Array = []
	for it in consumables:
		if int(it.get("min_level", 1)) <= maxi(1, level):
			candidates.append(it)
	if candidates.is_empty():
		candidates = consumables
	var chosen: Dictionary = candidates[randi() % candidates.size()].duplicate()
	chosen.erase("cost")
	chosen.erase("min_level")
	chosen.erase("drop_only")
	return chosen

func _apply_item_stats(item: Dictionary, sign: int) -> void:
	for k in ["atk", "hp", "def", "esp", "sorte", "mana"]:
		if not item.has(k) or int(item[k]) == 0:
			continue
		var v: int = int(item[k]) * sign
		match k:
			"atk": atk_bonus += v
			"hp":
				hp_bonus += v
				hp = maxi(1, hp + v)
			"def": def_bonus += v
			"esp": esp_bonus += v
			"sorte": sorte_bonus += v
			"mana":
				mana_bonus += v
				mana_cur = maxi(0, mana_cur + v)
	hero_stats()
	hp = mini(hp, max_hp)
	mana_cur = mini(mana_cur, mana_max)
	hp_changed.emit(hp, max_hp)
	mana_resource_changed.emit(mana_cur, mana_max)

func buy_item(item: Dictionary) -> bool:
	if level < int(item.get("min_level", 1)):
		log_message.emit("Nível %d necessário" % int(item.get("min_level", 1)))
		return false
	if gold < item["cost"]:
		return false
	gold -= item["cost"]
	gold_changed.emit(gold)
	var gained := item.duplicate()
	gained.erase("cost")
	inventory.append(gained)
	inventory_changed.emit()
	log_message.emit("Comprou %s" % item["name"])
	for m in missions:
		if str(m.get("id", "")) == "m3" and not bool(m.get("completed", false)):
			m["progress"] = int(m.get("progress", 0)) + 1
			if int(m["progress"]) >= int(m.get("target", 1)):
				m["completed"] = true
				log_message.emit("Missao completa: %s" % m.get("name", ""))
	check_achievements()
	save()
	return true

func equip_item(index: int) -> bool:
	if index < 0 or index >= inventory.size():
		return false
	var item: Dictionary = inventory[index]
	var key := str(item.get("slot_key", ""))
	if key == "":
		log_message.emit("%s não pode ser equipado" % item.get("name", "Item"))
		return false
	inventory.remove_at(index)
	if equipped.has(key):
		var old: Dictionary = equipped[key]
		_apply_item_stats(old, -1)
		inventory.append(old)
	equipped[key] = item
	_apply_item_stats(item, 1)
	inventory_changed.emit()
	log_message.emit("Equipou %s" % item.get("name", "item"))
	save()
	return true

func sell_item(index: int) -> bool:
	if index < 0 or index >= inventory.size():
		return false
	var item: Dictionary = inventory[index]
	var price: int = int(item.get("cost", 0)) / 2
	if price < 1:
		price = 1
	inventory.remove_at(index)
	gold += price
	gold_changed.emit(gold)
	inventory_changed.emit()
	log_message.emit("Vendeu %s (+%d ouro)" % [item.get("name", "Item"), price])
	save()
	return true

func use_consumable(index: int) -> bool:
	if index < 0 or index >= inventory.size():
		return false
	var item: Dictionary = inventory[index]
	if not bool(item.get("consumable", false)):
		return false
	if item.has("heal"):
		hp = mini(max_hp, hp + int(item["heal"]))
		hp_changed.emit(hp, max_hp)
		log_message.emit("Usou %s (+%d HP)" % [item.get("name", "Item"), int(item["heal"])])
	if item.has("mana") and not item.has("heal"):
		mana_cur = mini(mana_max, mana_cur + int(item["mana"]))
		mana_resource_changed.emit(mana_cur, mana_max)
		log_message.emit("Usou %s (+%d Mana)" % [item.get("name", "Item"), int(item["mana"])])
	inventory.remove_at(index)
	inventory_changed.emit()
	save()
	return true

func unequip_slot(key: String) -> bool:
	if not equipped.has(key):
		return false
	var item: Dictionary = equipped[key]
	equipped.erase(key)
	_apply_item_stats(item, -1)
	inventory.append(item)
	inventory_changed.emit()
	log_message.emit("Desequipou %s" % item.get("name", "item"))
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
	equipped.clear()
	combo = 0
	leave_dungeon()
	hero_stats()
	hp = max_hp
	mana_cur = mana_max
	save()

# ---------- Save / Load ----------
func save() -> void:
	_save_to(SAVE_PATH, SAVE_TMP)

func save_settings() -> void:
	var data := {"version": SETTINGS_VERSION, "audio": {"sfx_volume": sfx_volume}, 	"accessibility": {"reduce_shake": reduce_shake, "reduce_flash": reduce_flash, "reduce_motion": reduce_motion, "reduce_particles": reduce_particles, "low_quality": low_quality, "disable_background": disable_background, "font_scale": font_scale, "compact_layout": compact_layout}}
	_write_json_atomic(SETTINGS_PATH, SETTINGS_TMP, data)

func load_settings() -> void:
	var data: Dictionary = {}
	for p in [SETTINGS_PATH]:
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
	reduce_particles = bool(acc.get("reduce_particles", false))
	low_quality = bool(acc.get("low_quality", false))
	disable_background = bool(acc.get("disable_background", false))
	font_scale = float(acc.get("font_scale", 1.0))
	compact_layout = bool(acc.get("compact_layout", false))

func _save_to(save_path: String, tmp_path: String) -> void:
	var data := {
		"version": SAVE_VERSION,
		"hero": {
			"level": level, "hp": hp, "gold": gold, "mana_stones": mana_stones,
			"mana_cur": mana_cur, "exp": exp, "exp_to_next": exp_to_next,
			"hero_class": hero_class, "hero_race": hero_race,
			"inteligencia_bonus": inteligencia_bonus,
			"atk_bonus": atk_bonus, "hp_bonus": hp_bonus,
			"def_bonus": def_bonus, "esp_bonus": esp_bonus, "sorte_bonus": sorte_bonus,
			"mana_bonus": mana_bonus, "hero_name": hero_name, "hero_id": hero_id,
			"stat_points": stat_points, "point_bonus": point_bonus, "team": team,
		},
		"upgrades": {
			"atk_cost": up_atk_cost, "hp_cost": up_hp_cost, "def_cost": up_def_cost,
			"esp_cost": up_esp_cost, "lvl_cost": up_lvl_cost,
		},
		"dungeon": ({} if dungeon.is_empty() else {"name": dungeon["name"], "mon_index": mon_index}),
		"inv": {"items": inventory},
		"equip": equipped,
		"features": {
			"total_kills": total_kills, "total_gold_earned": total_gold_earned,
			"last_daily_claim": last_daily_claim, "achievements": achievements,
			"missions": missions, "leaderboard": leaderboard,
		},
	}
	_write_json_atomic(save_path, tmp_path, data)

func _write_json_atomic(path: String, tmp_path: String, data: Dictionary) -> void:
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()
	var err := DirAccess.rename_absolute(tmp_path, path)
	if err != OK:
		# fallback for platforms where rename does not overwrite an existing file
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
		DirAccess.rename_absolute(tmp_path, path)

func load_game() -> void:
	var data: Dictionary = {}
	for p in [SAVE_PATH]:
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
	team = h.get("team", [])
	exp = int(h.get("exp", 0))
	exp_to_next = int(h.get("exp_to_next", 100))
	if exp_to_next < 100:
		exp_to_next = 100
	hero_class = str(h.get("hero_class", ""))
	hero_race = str(h.get("hero_race", ""))
	stat_points = int(h.get("stat_points", 0))
	point_bonus = h.get("point_bonus", {"atk":0,"hp":0,"def":0,"esp":0,"sorte":0,"inteligencia":0,"mana":0})
	# ensure key exists for old saves
	if not point_bonus.has("inteligencia"):
		point_bonus["inteligencia"] = 0
	inteligencia_bonus = int(h.get("inteligencia_bonus", 0))
	var u: Dictionary = data.get("upgrades", {})
	up_atk_cost = int(u.get("atk_cost", 10))
	up_hp_cost = int(u.get("hp_cost", 10))
	up_def_cost = int(u.get("def_cost", 12))
	up_esp_cost = int(u.get("esp_cost", 12))
	up_lvl_cost = int(u.get("lvl_cost", 50))
	inventory = data.get("inv", {}).get("items", [])
	equipped = data.get("equip", {})
	if typeof(equipped) != TYPE_DICTIONARY:
		equipped = {}
	var feat: Dictionary = data.get("features", {})
	total_kills = int(feat.get("total_kills", 0))
	total_gold_earned = int(feat.get("total_gold_earned", 0))
	last_daily_claim = str(feat.get("last_daily_claim", ""))
	var ach = feat.get("achievements", [])
	if ach is Array and not ach.is_empty():
		achievements = ach
	var miss = feat.get("missions", [])
	if miss is Array and not miss.is_empty():
		missions = miss
	var lb = feat.get("leaderboard", [])
	if lb is Array:
		leaderboard = lb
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

func _init_features() -> void:
	if achievements.is_empty():
		achievements = [
			{"id": "first_kill", "name": "Primeiro Sangue", "desc": "Derrote seu primeiro monstro", "unlocked": false},
			{"id": "level_5", "name": "Veterano", "desc": "Alcance o nivel 5", "unlocked": false},
			{"id": "level_10", "name": "Campeao", "desc": "Alcance o nivel 10", "unlocked": false},
			{"id": "boss_slayer", "name": "Mata-Bosses", "desc": "Derrote um boss", "unlocked": false},
			{"id": "rich", "name": "Rico", "desc": "Acumule 1000 de ouro", "unlocked": false},
			{"id": "combo_10", "name": "Combo Master", "desc": "Alcance combo 10", "unlocked": false},
		]
	if missions.is_empty():
		missions = [
			{"id": "m1", "name": "Cacador", "desc": "Derrote 10 monstros", "target": 10, "progress": 0, "reward": 100, "completed": false, "claimed": false},
			{"id": "m2", "name": "Aventureiro", "desc": "Alcance o nivel 3", "target": 3, "progress": 0, "reward": 200, "completed": false, "claimed": false},
			{"id": "m3", "name": "Colecionador", "desc": "Compre 3 itens na loja", "target": 3, "progress": 0, "reward": 300, "completed": false, "claimed": false},
			{"id": "m4", "name": "Sobrevivente", "desc": "Derrote 3 bosses", "target": 3, "progress": 0, "reward": 500, "completed": false, "claimed": false},
		]
	check_achievements()

func _ready() -> void:
	load_game()
	_init_features()
	level_changed.emit(level)
	exp_changed.emit(exp, exp_to_next)
	gold_changed.emit(gold)
	mana_stones_changed.emit(mana_stones)
	mana_resource_changed.emit(mana_cur, mana_max)
	stats_changed.emit(atk, max_hp, def, esp, sorte, inteligencia)
	stat_points_changed.emit(stat_points)
	hp_changed.emit(hp, max_hp)
	inventory_changed.emit()
