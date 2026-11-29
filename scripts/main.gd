extends Node3D

const SAVE_PATH: String = "user://savegame.save"

const START_ARMY: int = 12
const MAX_VISIBLE: int = 60
const RUN_SPEED: float = 8.5
const MAX_ARMY: int = 9999

const COLS: int = 10
const SPACING_X: float = 0.7
const SPACING_Z: float = 0.68
const BRIDGE_HALF: float = 5.2
const PLAYER_BULLETS: int = 64
const ENEMY_BULLETS: int = 32
const MAX_SPARKS: int = 24
const MAX_DEBRIS: int = 48
const HORDE_POOL: int = 60
const CAM_HEIGHT: float = 14.5
const CAM_BACK: float = 11.5
const CAM_AHEAD: float = 5.5

var TIER_SCALES: Array[float] = [1.0, 1.15, 1.30, 1.50]
var ORB_REWARDS: Array[String] = ["atk", "soldiers", "tier", "weapon"]

# ---------------------------------------------------------------
# MAPAS (um por fase, repetem em ciclo)
# ---------------------------------------------------------------
var THEMES: Array[Dictionary] = [
	{
		"name": "VULCÃO", "bd": "volcano", "bd_col": Color(0.14, 0.08, 0.08), "bd_glow": Color(1.0, 0.30, 0.05),
		"sky_top": Color(0.20, 0.10, 0.24), "sky_hor": Color(0.85, 0.38, 0.18),
		"fog": Color(0.80, 0.38, 0.20), "fog_d": 0.0025,
		"sun": Color(1.0, 0.95, 0.88), "sun_e": 0.95, "amb_e": 0.85,
		"stone": Color(0.40, 0.41, 0.47), "seam": Color(0.26, 0.27, 0.32),
		"rail": Color(0.22, 0.24, 0.30), "rail_top": Color(0.55, 0.57, 0.64),
		"l_col": Color(0.60, 0.15, 0.02), "l_emi": Color(1.0, 0.25, 0.0), "l_en": 1.8,
		"r_col": Color(0.15, 0.45, 0.90), "r_emi": Color(0.05, 0.55, 1.0), "r_en": 0.9,
		"deco": Color(0.18, 0.12, 0.12),
		"ember_l": Color(1.0, 0.55, 0.1), "ember_r": Color(0.6, 0.9, 1.0), "ember_g": 0.5, "ember_y": -0.8,
		"enemy": Color(0.92, 0.12, 0.15), "enemy_l": Color(1.0, 0.45, 0.20),
		"boss_body": Color(0.55, 0.08, 0.06), "boss_skin": Color(0.95, 0.45, 0.18)
	},
	{
		"name": "GELO", "bd": "ice", "bd_col": Color(0.70, 0.85, 1.0), "bd_glow": Color(0.6, 0.9, 1.0),
		"sky_top": Color(0.30, 0.50, 0.85), "sky_hor": Color(0.80, 0.92, 1.0),
		"fog": Color(0.70, 0.85, 1.0), "fog_d": 0.0035,
		"sun": Color(0.90, 0.95, 1.0), "sun_e": 0.85, "amb_e": 0.9,
		"stone": Color(0.50, 0.62, 0.75), "seam": Color(0.36, 0.48, 0.62),
		"rail": Color(0.30, 0.45, 0.62), "rail_top": Color(0.85, 0.93, 1.0),
		"l_col": Color(0.10, 0.40, 0.80), "l_emi": Color(0.10, 0.45, 0.85), "l_en": 0.9,
		"r_col": Color(0.80, 0.88, 0.97), "r_emi": Color(0.55, 0.70, 0.90), "r_en": 0.5,
		"deco": Color(0.60, 0.80, 0.95),
		"ember_l": Color(1.0, 1.0, 1.0), "ember_r": Color(0.85, 0.95, 1.0), "ember_g": -1.2, "ember_y": 9.0,
		"enemy": Color(0.35, 0.18, 0.65), "enemy_l": Color(0.70, 0.55, 1.0),
		"boss_body": Color(0.25, 0.45, 0.80), "boss_skin": Color(0.70, 0.90, 1.0)
	},
	{
		"name": "DESERTO", "bd": "pyramid", "bd_col": Color(0.75, 0.55, 0.30), "bd_glow": Color(1.0, 0.80, 0.40),
		"sky_top": Color(0.25, 0.45, 0.80), "sky_hor": Color(1.0, 0.78, 0.48),
		"fog": Color(0.95, 0.75, 0.50), "fog_d": 0.003,
		"sun": Color(1.0, 0.90, 0.72), "sun_e": 1.0, "amb_e": 0.8,
		"stone": Color(0.60, 0.48, 0.33), "seam": Color(0.42, 0.32, 0.22),
		"rail": Color(0.45, 0.33, 0.22), "rail_top": Color(0.80, 0.66, 0.45),
		"l_col": Color(0.95, 0.72, 0.35), "l_emi": Color(0.60, 0.40, 0.15), "l_en": 0.3,
		"r_col": Color(0.10, 0.60, 0.65), "r_emi": Color(0.05, 0.50, 0.55), "r_en": 0.6,
		"deco": Color(0.70, 0.50, 0.25),
		"ember_l": Color(0.95, 0.80, 0.45), "ember_r": Color(0.95, 0.80, 0.45), "ember_g": 0.2, "ember_y": 0.5,
		"enemy": Color(0.45, 0.28, 0.12), "enemy_l": Color(0.90, 0.65, 0.25),
		"boss_body": Color(0.45, 0.30, 0.12), "boss_skin": Color(0.85, 0.65, 0.30)
	},
	{
		"name": "NEON", "bd": "neon", "bd_col": Color(0.08, 0.06, 0.20), "bd_glow": Color(0.90, 0.20, 1.0),
		"sky_top": Color(0.03, 0.02, 0.10), "sky_hor": Color(0.50, 0.10, 0.60),
		"fog": Color(0.25, 0.05, 0.35), "fog_d": 0.004,
		"sun": Color(0.75, 0.70, 1.0), "sun_e": 0.8, "amb_e": 1.0,
		"stone": Color(0.16, 0.16, 0.27), "seam": Color(0.30, 0.10, 0.45),
		"rail": Color(0.10, 0.10, 0.20), "rail_top": Color(0.20, 0.85, 0.95),
		"l_col": Color(0.60, 0.10, 0.70), "l_emi": Color(0.90, 0.10, 0.90), "l_en": 2.0,
		"r_col": Color(0.05, 0.50, 0.65), "r_emi": Color(0.0, 0.85, 0.95), "r_en": 1.8,
		"deco": Color(0.12, 0.08, 0.25),
		"ember_l": Color(1.0, 0.3, 0.9), "ember_r": Color(0.3, 1.0, 1.0), "ember_g": 0.6, "ember_y": -0.8,
		"enemy": Color(0.10, 0.55, 0.20), "enemy_l": Color(0.55, 1.0, 0.35),
		"boss_body": Color(0.10, 0.40, 0.18), "boss_skin": Color(0.60, 1.0, 0.30)
	},
	{
		"name": "FLORESTA", "bd": "pine", "bd_col": Color(0.08, 0.28, 0.12), "bd_glow": Color(0.3, 0.9, 0.3),
		"sky_top": Color(0.25, 0.55, 0.90), "sky_hor": Color(0.85, 0.95, 0.80),
		"fog": Color(0.60, 0.85, 0.70), "fog_d": 0.003,
		"sun": Color(1.0, 0.97, 0.85), "sun_e": 1.0, "amb_e": 0.85,
		"stone": Color(0.45, 0.40, 0.34), "seam": Color(0.30, 0.26, 0.20),
		"rail": Color(0.35, 0.25, 0.15), "rail_top": Color(0.60, 0.45, 0.25),
		"l_col": Color(0.30, 0.70, 0.15), "l_emi": Color(0.20, 0.90, 0.10), "l_en": 0.8,
		"r_col": Color(0.10, 0.50, 0.80), "r_emi": Color(0.10, 0.50, 0.90), "r_en": 0.7,
		"deco": Color(0.20, 0.35, 0.15),
		"ember_l": Color(0.7, 1.0, 0.4), "ember_r": Color(1.0, 1.0, 0.8), "ember_g": 0.3, "ember_y": 0.2,
		"enemy": Color(0.55, 0.35, 0.10), "enemy_l": Color(0.90, 0.70, 0.30),
		"boss_body": Color(0.35, 0.25, 0.10), "boss_skin": Color(0.50, 0.80, 0.20)
	},
	{
		"name": "CRISTAL", "bd": "crystal", "bd_col": Color(0.30, 0.20, 0.60), "bd_glow": Color(0.4, 0.9, 1.0),
		"sky_top": Color(0.10, 0.05, 0.25), "sky_hor": Color(0.40, 0.70, 0.90),
		"fog": Color(0.30, 0.40, 0.70), "fog_d": 0.0035,
		"sun": Color(0.80, 0.85, 1.0), "sun_e": 0.85, "amb_e": 1.0,
		"stone": Color(0.25, 0.28, 0.40), "seam": Color(0.15, 0.18, 0.30),
		"rail": Color(0.20, 0.25, 0.40), "rail_top": Color(0.50, 0.90, 1.0),
		"l_col": Color(0.50, 0.20, 0.80), "l_emi": Color(0.70, 0.30, 1.0), "l_en": 1.4,
		"r_col": Color(0.10, 0.60, 0.70), "r_emi": Color(0.10, 0.90, 0.90), "r_en": 1.4,
		"deco": Color(0.35, 0.25, 0.60),
		"ember_l": Color(1.0, 0.5, 0.9), "ember_r": Color(0.5, 1.0, 1.0), "ember_g": 0.4, "ember_y": 0.0,
		"enemy": Color(0.80, 0.30, 0.60), "enemy_l": Color(1.0, 0.60, 0.90),
		"boss_body": Color(0.50, 0.20, 0.70), "boss_skin": Color(0.70, 0.90, 1.0)
	},
	{
		"name": "ESPAÇO", "bd": "rocks", "bd_col": Color(0.25, 0.22, 0.30), "bd_glow": Color(1.0, 0.60, 0.20),
		"sky_top": Color(0.0, 0.0, 0.03), "sky_hor": Color(0.10, 0.12, 0.30),
		"fog": Color(0.05, 0.06, 0.15), "fog_d": 0.003,
		"sun": Color(0.85, 0.90, 1.0), "sun_e": 0.9, "amb_e": 0.9,
		"stone": Color(0.22, 0.23, 0.28), "seam": Color(0.12, 0.13, 0.18),
		"rail": Color(0.15, 0.16, 0.22), "rail_top": Color(1.0, 0.60, 0.20),
		"l_col": Color(0.50, 0.20, 0.0), "l_emi": Color(1.0, 0.45, 0.05), "l_en": 1.6,
		"r_col": Color(0.0, 0.30, 0.60), "r_emi": Color(0.10, 0.60, 1.0), "r_en": 1.5,
		"deco": Color(0.20, 0.20, 0.25),
		"ember_l": Color(1.0, 1.0, 1.0), "ember_r": Color(1.0, 1.0, 1.0), "ember_g": 0.0, "ember_y": 3.0,
		"enemy": Color(0.15, 0.60, 0.55), "enemy_l": Color(0.60, 1.0, 0.90),
		"boss_body": Color(0.15, 0.50, 0.50), "boss_skin": Color(0.90, 0.50, 1.0)
	},
	{
		"name": "OURO", "bd": "gold", "bd_col": Color(0.75, 0.55, 0.20), "bd_glow": Color(1.0, 0.85, 0.30),
		"sky_top": Color(0.15, 0.25, 0.60), "sky_hor": Color(1.0, 0.85, 0.50),
		"fog": Color(1.0, 0.80, 0.45), "fog_d": 0.003,
		"sun": Color(1.0, 0.92, 0.70), "sun_e": 1.05, "amb_e": 0.85,
		"stone": Color(0.70, 0.55, 0.25), "seam": Color(0.50, 0.38, 0.15),
		"rail": Color(0.50, 0.35, 0.12), "rail_top": Color(1.0, 0.85, 0.35),
		"l_col": Color(0.90, 0.60, 0.10), "l_emi": Color(1.0, 0.70, 0.10), "l_en": 1.2,
		"r_col": Color(0.10, 0.40, 0.80), "r_emi": Color(0.10, 0.50, 0.90), "r_en": 0.7,
		"deco": Color(0.60, 0.45, 0.15),
		"ember_l": Color(1.0, 0.9, 0.4), "ember_r": Color(1.0, 0.9, 0.4), "ember_g": 0.5, "ember_y": -0.5,
		"enemy": Color(0.20, 0.20, 0.25), "enemy_l": Color(0.80, 0.70, 0.20),
		"boss_body": Color(0.20, 0.20, 0.25), "boss_skin": Color(1.0, 0.80, 0.20)
	}
]

# ---------------------------------------------------------------
# ARMAS / TIPOS DE TIRO
# ---------------------------------------------------------------
var WEAPONS: Array[Dictionary] = [
	{"name": "PISTOLA", "color": Color(1.0, 0.75, 0.10), "rate": 14.0, "mult": 1.0, "speed": 48.0, "radius": 0.06, "height": 0.7, "energy": 2.5},
	{"name": "PLASMA", "color": Color(1.0, 0.15, 0.75), "rate": 24.0, "mult": 1.15, "speed": 56.0, "radius": 0.11, "height": 1.0, "energy": 3.0},
	{"name": "LASER", "color": Color(0.05, 0.85, 1.0), "rate": 20.0, "mult": 1.35, "speed": 70.0, "radius": 0.15, "height": 1.2, "energy": 3.5},
	{"name": "MÍSSIL", "color": Color(1.0, 0.50, 0.10), "rate": 6.0, "mult": 1.7, "speed": 36.0, "radius": 0.22, "height": 1.3, "energy": 3.0}
]

# ---------------------------------------------------------------
# ESTADO
# ---------------------------------------------------------------
var track_len: float = 150.0
var enemy_z: float = -164.0

var coins: int = 0
var level: int = 1
var up_troops: int = 0
var up_dmg: int = 0
var up_rate: int = 0

var army_count: int = START_ARMY
var enemy_count: int = 34
var weapon_idx: int = 0
var tier: int = 1
var atk_buff: float = 1.0
var coins_run: int = 0

var progress: float = 0.0
var player_x: float = 0.0
var target_x: float = 0.0

var game_state: String = "menu"

var run_clock: float = 0.0
var battle_timer: float = 0.0
var shoot_timer: float = 0.0
var enemy_shoot_timer: float = 0.0
var pop_timer: float = 0.0
var shake: float = 0.0

var enemy_acc: float = 0.0
var army_acc: float = 0.0
var enemy_lost_pop: int = 0
var army_lost_pop: int = 0

var touch_down: bool = false
var last_pointer_x: float = 0.0

var env: Environment
var sky_material: ProceduralSkyMaterial
var sun: DirectionalLight3D

var army_root: Node3D
var enemy_root: Node3D
var boss_root: Node3D
var track_root: Node3D
var level_root: Node3D
var horde_root: Node3D
var camera: Camera3D

var army_label: Label3D
var enemy_label: Label3D

var soldiers: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var horde: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var sparks: Array[Dictionary] = []
var debris: Array[Dictionary] = []
var embers: Array[CPUParticles3D] = []

var gates: Array[Dictionary] = []
var entities: Array[Dictionary] = []
var horde_events: Array[Dictionary] = []

var weapon_mats: Array[StandardMaterial3D] = []
var weapon_meshes: Array[CapsuleMesh] = []
var enemy_bullet_mat: StandardMaterial3D
var enemy_bullet_mesh: CapsuleMesh
var debris_mats: Array[StandardMaterial3D] = []

var left_mat: StandardMaterial3D
var right_mat: StandardMaterial3D
var l_energy_base: float = 1.8
var ember_y: float = -0.8

var mat_armor: StandardMaterial3D
var mat_armor_l: StandardMaterial3D
var mat_red: StandardMaterial3D
var mat_red_light: StandardMaterial3D
var mat_skin: StandardMaterial3D
var mat_pants: StandardMaterial3D
var mat_black: StandardMaterial3D
var mat_gun: StandardMaterial3D
var mat_metal: StandardMaterial3D
var mat_visor_c: StandardMaterial3D
var mat_visor_y: StandardMaterial3D
var mat_gold: StandardMaterial3D
var mat_muzzle: StandardMaterial3D
var blob_mat: StandardMaterial3D
var fill: DirectionalLight3D

var hud_level: Label
var hud_count: Label
var hud_enemy: Label
var hud_hint: Label
var hud_coins: Label
var progress_bar: ProgressBar
var weapon_button: Button
var popup_label: Label
var popup_tween: Tween

var menu_root: Control
var menu_level: Label
var start_button: Button
var up_buttons: Array[Button] = []

var result_panel: PanelContainer
var result_label: Label
var continue_button: Button
var retry_button: Button


func _ready() -> void:
	_load_game()
	_build_world()
	_build_armies()
	_build_bullets()
	_build_sparks()
	_build_debris()
	_build_embers()
	_build_labels()
	_build_hud()

	_setup_level()


# ---------------------------------------------------------------
# SAVE
# ---------------------------------------------------------------
func _load_game() -> void:
	var cfg := ConfigFile.new()

	if cfg.load(SAVE_PATH) != OK:
		return

	coins = int(cfg.get_value("save", "coins", 0))
	level = maxi(1, int(cfg.get_value("save", "level", 1)))
	up_troops = int(cfg.get_value("save", "up_troops", 0))
	up_dmg = int(cfg.get_value("save", "up_dmg", 0))
	up_rate = int(cfg.get_value("save", "up_rate", 0))


func _save_game() -> void:
	var cfg := ConfigFile.new()

	cfg.set_value("save", "coins", coins)
	cfg.set_value("save", "level", level)
	cfg.set_value("save", "up_troops", up_troops)
	cfg.set_value("save", "up_dmg", up_dmg)
	cfg.set_value("save", "up_rate", up_rate)

	cfg.save(SAVE_PATH)


func _upgrade_cost(lvl: int) -> int:
	return 50 + 40 * lvl


func _buy_upgrade(kind: String) -> void:
	if game_state != "menu":
		return

	var lvl: int = up_troops

	if kind == "dmg":
		lvl = up_dmg
	elif kind == "rate":
		lvl = up_rate

	var cost: int = _upgrade_cost(lvl)

	if coins < cost:
		hud_hint.text = "MOEDAS INSUFICIENTES"
		return

	coins -= cost

	if kind == "troops":
		up_troops += 1
		army_count = START_ARMY + up_troops * 2 + (level - 1) * 3
		_refresh_army()
	elif kind == "dmg":
		up_dmg += 1
	else:
		up_rate += 1

	_save_game()
	_update_hud()


# ---------------------------------------------------------------
# FASE
# ---------------------------------------------------------------
func _theme() -> Dictionary:
	return THEMES[(level - 1) % THEMES.size()]


func _boss_count() -> int:
	if level >= 12:
		return 3

	if level % 3 == 0:
		return 3
	if level % 2 == 0:
		return 2
	return 1


func _enemy_for_level() -> int:
	var base: int = 34 + (level - 1) * 14

	if _boss_count() == 3:
		base = int(float(base) * 1.25)

	return base


func _setup_level() -> void:
	track_len = minf(150.0 + 14.0 * float(level - 1), 340.0)
	enemy_z = -(track_len + 14.0)

	progress = 0.0
	player_x = 0.0
	target_x = 0.0

	atk_buff = 1.0
	tier = 1
	weapon_idx = 0
	coins_run = 0

	army_count = START_ARMY + up_troops * 2 + (level - 1) * 3
	enemy_count = _enemy_for_level()

	game_state = "menu"
	battle_timer = 0.0

	army_root.position = Vector3.ZERO
	enemy_root.position = Vector3(0.0, 0.0, enemy_z)
	enemy_root.visible = false

	for h in horde:
		h["alive"] = false
		var hn: Node3D = h["node"]
		hn.visible = false

	_clear_fx()
	_apply_theme()
	_build_level_content()
	_build_bosses()
	_apply_tier()
	_refresh_enemy()
	_place_camera()

	mat_muzzle.emission = WEAPONS[weapon_idx]["color"]

	result_panel.visible = false
	progress_bar.value = 0.0

	_show_menu(true)
	_update_hud()


func _show_menu(on: bool) -> void:
	menu_root.visible = on
	weapon_button.visible = not on
	progress_bar.visible = not on
	hud_enemy.visible = not on
	hud_hint.visible = not on

	if on:
		hud_hint.text = "ARRASTE PARA MOVER"


func _start_run() -> void:
	if game_state != "menu":
		return

	game_state = "running"
	_show_menu(false)
	hud_hint.text = "ARRASTE PARA ESCOLHER O CAMINHO"


func _apply_theme() -> void:
	var t: Dictionary = _theme()

	sky_material.sky_top_color = t["sky_top"]
	sky_material.sky_horizon_color = t["sky_hor"]
	sky_material.ground_bottom_color = t["sky_top"]
	sky_material.ground_horizon_color = t["sky_hor"]

	env.fog_light_color = t["fog"]
	env.fog_density = float(t["fog_d"])
	env.ambient_light_energy = float(t["amb_e"])

	sun.light_color = t["sun"]
	sun.light_energy = float(t["sun_e"])

	var fc: Color = t["fog"]
	fill.light_color = fc.lightened(0.4)

	mat_red.albedo_color = t["enemy"]
	mat_red_light.albedo_color = t["enemy_l"]

	ember_y = float(t["ember_y"])

	for i in range(embers.size()):
		var p: CPUParticles3D = embers[i]
		var m := p.material_override as StandardMaterial3D
		m.albedo_color = t["ember_l"] if i == 0 else t["ember_r"]
		p.gravity = Vector3(0.0, float(t["ember_g"]), 0.0)

	_build_track()


# ---------------------------------------------------------------
# LOOP PRINCIPAL
# ---------------------------------------------------------------
func _process(delta: float) -> void:
	run_clock += delta

	left_mat.emission_energy_multiplier = l_energy_base * (1.0 + sin(run_clock * 2.0) * 0.15)
	left_mat.uv1_offset = Vector3(0.0, run_clock * 0.04, 0.0)
	right_mat.uv1_offset = Vector3(run_clock * 0.02, -run_clock * 0.06, 0.0)

	boss_root.position.y = sin(run_clock * 3.0) * 0.12
	shake = move_toward(shake, 0.0, delta * 2.5)

	match game_state:
		"running":
			_update_running(delta)
		"battle":
			_update_battle(delta)

	if game_state == "running" or game_state == "battle":
		var w: Dictionary = WEAPONS[weapon_idx]
		var rate: float = float(w["rate"]) * (1.0 + 0.08 * float(up_rate))
		var interval: float = 1.0 / rate

		shoot_timer -= delta

		var guard: int = 0

		while shoot_timer <= 0.0 and guard < 8:
			shoot_timer += interval
			guard += 1
			_shoot()

		if shoot_timer < -0.5:
			shoot_timer = 0.0

	_update_bullets(delta)
	_update_sparks(delta)
	_update_debris(delta)
	_place_camera()

	for i in range(embers.size()):
		var side: float = -1.0 if i == 0 else 1.0
		embers[i].position = Vector3(
			side * (BRIDGE_HALF + 14.0),
			ember_y,
			army_root.position.z - 15.0
		)


func _place_camera() -> void:
	var off := Vector3.ZERO

	if shake > 0.0:
		off = Vector3(
			randf_range(-1.0, 1.0),
			randf_range(-1.0, 1.0),
			0.0
		) * shake * 0.5

	camera.position = Vector3(
		player_x * 0.28,
		CAM_HEIGHT,
		-progress + CAM_BACK
	) + off

	camera.look_at(
		Vector3(player_x * 0.18, 0.8, -progress - CAM_AHEAD),
		Vector3.UP
	)


func _speed_factor() -> float:
	var f: float = 1.0
	var az: float = -progress

	for e in entities:
		if not e["alive"]:
			continue

		var d: float = az - float(e["z"])

		if d > 0.5 and d < 18.0:
			var slow: float = 0.45 if e["kind"] == "tank" else 0.6
			f = minf(f, slow)

	return f


func _update_running(delta: float) -> void:
	progress = minf(progress + RUN_SPEED * _speed_factor() * delta, track_len)

	player_x = move_toward(player_x, target_x, 13.0 * delta)

	army_root.position = Vector3(player_x, 0.0, -progress)

	_animate_squad(soldiers, run_clock, 1.0)

	_check_gates()
	_spawn_hordes()
	_update_entities(delta)
	_update_horde(delta)

	progress_bar.value = progress / track_len * 100.0

	enemy_root.visible = progress > track_len - 75.0

	if game_state == "running" and progress >= track_len:
		_start_battle()


func _input(event: InputEvent) -> void:
	if game_state != "running":
		return

	if event is InputEventScreenTouch:
		touch_down = event.pressed
		last_pointer_x = event.position.x

	elif event is InputEventScreenDrag and touch_down:
		_move_player(event.position.x - last_pointer_x)
		last_pointer_x = event.position.x

	elif event is InputEventMouseButton:
		touch_down = event.pressed
		last_pointer_x = event.position.x

	elif event is InputEventMouseMotion and touch_down:
		_move_player(event.position.x - last_pointer_x)
		last_pointer_x = event.position.x


func _move_player(delta_x: float) -> void:
	target_x = clampf(
		target_x + delta_x / 720.0 * 13.0,
		-4.2,
		4.2
	)


# ---------------------------------------------------------------
# MUNDO
# ---------------------------------------------------------------
func _build_world() -> void:
	var world := WorldEnvironment.new()
	env = Environment.new()

	env.background_mode = Environment.BG_SKY

	var sky := Sky.new()
	sky_material = ProceduralSkyMaterial.new()
	sky.sky_material = sky_material
	env.sky = sky

	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.9

	env.fog_enabled = true

	env.glow_enabled = true
	env.glow_intensity = 0.8
	env.glow_bloom = 0.2
	env.glow_hdr_threshold = 0.9

	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 1.25

	get_viewport().msaa_3d = Viewport.MSAA_4X
	get_viewport().use_debanding = true

	world.environment = env
	add_child(world)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55.0, -30.0, 0.0)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 45.0
	add_child(sun)

	fill = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25.0, 155.0, 0.0)
	fill.light_energy = 0.45
	fill.shadow_enabled = false
	add_child(fill)

	camera = Camera3D.new()
	camera.fov = 62.0
	camera.current = true
	add_child(camera)

	_place_camera()


func _mat(
	color: Color,
	metallic: float = 0.0,
	roughness: float = 0.72
) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metallic
	material.roughness = roughness
	material.rim_enabled = true
	material.rim = 0.3
	material.rim_tint = 0.6
	return material


func _emissive(color: Color, energy: float) -> StandardMaterial3D:
	var material := _mat(color, 0.0, 0.4)
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = energy
	return material


func _mesh_box(
	parent: Node3D,
	size: Vector3,
	pos: Vector3,
	material: Material
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()

	mesh.size = size
	node.mesh = mesh
	node.position = pos
	node.material_override = material

	parent.add_child(node)
	return node


func _mesh_sphere(
	parent: Node3D,
	radius: float,
	pos: Vector3,
	material: Material
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()

	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 32
	mesh.rings = 16

	node.mesh = mesh
	node.position = pos
	node.material_override = material

	parent.add_child(node)
	return node


func _mesh_capsule(
	parent: Node3D,
	radius: float,
	height: float,
	pos: Vector3,
	material: Material
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()

	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 16

	node.mesh = mesh
	node.position = pos
	node.material_override = material

	parent.add_child(node)
	return node


func _mesh_cylinder(
	parent: Node3D,
	top_radius: float,
	bottom_radius: float,
	height: float,
	pos: Vector3,
	material: Material,
	segments: int = 24
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = top_radius
	mesh.bottom_radius = bottom_radius
	mesh.height = height
	mesh.radial_segments = segments
	node.mesh = mesh
	node.position = pos
	node.material_override = material
	parent.add_child(node)
	return node


func _mesh_cone(
	parent: Node3D,
	radius: float,
	height: float,
	pos: Vector3,
	material: Material,
	segments: int = 8
) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := CylinderMesh.new()

	mesh.top_radius = 0.0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = segments

	node.mesh = mesh
	node.position = pos
	node.material_override = material

	parent.add_child(node)
	return node


func _no_shadow(node: Node) -> void:
	for c in node.get_children():
		if c is MeshInstance3D:
			var mi: MeshInstance3D = c
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

		_no_shadow(c)


func _noise_tex(freq: float) -> NoiseTexture2D:
	var n := FastNoiseLite.new()
	n.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	n.frequency = freq

	var tex := NoiseTexture2D.new()
	tex.noise = n
	tex.width = 256
	tex.height = 256
	tex.seamless = true

	return tex


func _liquid_plane(pos: Vector3, size: Vector2, material: Material) -> void:
	var pm := PlaneMesh.new()
	pm.size = size

	var mi := MeshInstance3D.new()
	mi.mesh = pm
	mi.position = pos
	mi.material_override = material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	track_root.add_child(mi)


func _build_track() -> void:
	if track_root != null:
		track_root.queue_free()

	track_root = Node3D.new()
	add_child(track_root)

	var t: Dictionary = _theme()

	var stone := _mat(t["stone"], 0.2, 0.8)
	var seam := _mat(t["seam"], 0.0, 0.9)
	var rail := _mat(t["rail"], 0.3, 0.5)
	var rail_top := _mat(t["rail_top"], 0.2, 0.4)
	var deco := _mat(t["deco"], 0.1, 0.7)

	var lava_tex := _noise_tex(0.012)
	var water_tex := _noise_tex(0.02)

	left_mat = _mat(t["l_col"], 0.0, 0.6)
	left_mat.albedo_texture = lava_tex
	left_mat.uv1_scale = Vector3(5.0, 16.0, 1.0)
	left_mat.emission_enabled = true
	left_mat.emission = t["l_emi"]
	left_mat.emission_texture = lava_tex
	left_mat.emission_energy_multiplier = float(t["l_en"])
	l_energy_base = float(t["l_en"])

	right_mat = _mat(t["r_col"], 0.4, 0.1)
	right_mat.albedo_texture = water_tex
	right_mat.uv1_scale = Vector3(5.0, 16.0, 1.0)
	right_mat.emission_enabled = true
	right_mat.emission = t["r_emi"]
	right_mat.emission_texture = water_tex
	right_mat.emission_energy_multiplier = float(t["r_en"])

	var length: float = track_len + 80.0
	var center_z: float = -track_len * 0.48

	_mesh_box(
		track_root,
		Vector3(BRIDGE_HALF * 2.0, 0.6, length),
		Vector3(0.0, -0.3, center_z),
		stone
	)

	var top_alb := _noise_tex(0.03)
	var top_nrm := _noise_tex(0.06)
	top_nrm.as_normal_map = true
	top_nrm.bump_strength = 4.0

	var sc: Color = t["stone"]
	var stone_top := _mat(Color(minf(sc.r * 1.7, 1.0), minf(sc.g * 1.7, 1.0), minf(sc.b * 1.7, 1.0)), 0.2, 0.7)
	stone_top.albedo_texture = top_alb
	stone_top.normal_enabled = true
	stone_top.normal_texture = top_nrm
	stone_top.uv1_scale = Vector3(3.0, length / 6.0, 1.0)

	var top_mesh := PlaneMesh.new()
	top_mesh.size = Vector2(BRIDGE_HALF * 2.0, length)

	var top_plane := MeshInstance3D.new()
	top_plane.mesh = top_mesh
	top_plane.position = Vector3(0.0, 0.004, center_z)
	top_plane.material_override = stone_top
	track_root.add_child(top_plane)

	_liquid_plane(
		Vector3(-(BRIDGE_HALF + 30.0), -1.2, center_z),
		Vector2(60.0, length + 40.0),
		left_mat
	)

	_liquid_plane(
		Vector3(BRIDGE_HALF + 30.0, -1.2, center_z),
		Vector2(60.0, length + 40.0),
		right_mat
	)

	# Emendas das placas e linhas tracejadas nas bordas
	var seam_count: int = int(length / 5.5) + 2

	for i in range(seam_count):
		_mesh_box(
			track_root,
			Vector3(BRIDGE_HALF * 2.0, 0.02, 0.1),
			Vector3(0.0, 0.012, 10.0 - float(i) * 5.5),
			seam
		)

	var dash_mat := _emissive(Color(0.8, 0.95, 1.0), 1.2)

	for side in [-1.0, 1.0]:
		for i in range(int(length / 4.0)):
			_mesh_box(
				track_root,
				Vector3(0.12, 0.02, 1.6),
				Vector3(side * (BRIDGE_HALF - 0.5), 0.015, 10.0 - float(i) * 4.0),
				dash_mat
			)

	for side in [-1.0, 1.0]:
		var rail_x: float = side * (BRIDGE_HALF + 0.15)

		_mesh_box(
			track_root,
			Vector3(0.3, 0.5, length),
			Vector3(rail_x, 0.25, center_z),
			rail
		)

		_mesh_box(
			track_root,
			Vector3(0.42, 0.08, length),
			Vector3(rail_x, 0.54, center_z),
			rail_top
		)

		for i in range(int(length / 5.0)):
			_mesh_box(
				track_root,
				Vector3(0.36, 0.9, 0.36),
				Vector3(rail_x, 0.45, 8.0 - float(i) * 5.0),
				rail_top
			)

	# Pedras / pilares saindo do líquido
	for i in range(int(length / 6.2)):
		for side in [-1.0, 1.0]:
			var k: float = float(i) * 2.399 + (0.0 if side < 0.0 else 1.7)
			var dx: float = BRIDGE_HALF + 4.0 + absf(sin(k * 3.1)) * 14.0
			var sz: float = 1.2 + absf(cos(k * 1.7)) * 2.2
			var h: float = 2.0 + absf(sin(k * 2.3)) * 5.0

			var block := _mesh_box(
				track_root,
				Vector3(sz, h, sz),
				Vector3(side * dx, h * 0.5 - 1.2, 10.0 - float(i) * 6.2),
				deco
			)
			block.rotation.y = k

	_build_backdrop(t)
	_build_podium()


func _build_backdrop(t: Dictionary) -> void:
	var style: String = t["bd"]
	var col := _mat(t["bd_col"], 0.0, 0.9)
	var glow := _emissive(t["bd_glow"], 1.8)

	var span: float = track_len + 140.0
	var count: int = int(span / 14.0)

	for i in range(count):
		for side in [-1.0, 1.0]:
			var k: float = float(i) * 3.17 + (0.0 if side < 0.0 else 2.0)
			var z: float = 50.0 - float(i) * 14.0
			var a: float = absf(sin(k * 1.9))
			var b: float = absf(cos(k * 2.3))
			var c: float = absf(sin(k * 1.3))

			var h: float = 26.0 + b * 40.0
			var w: float = 12.0 + c * 14.0
			var x: float = side * (58.0 + a * 50.0)

			if style == "volcano" or style == "ice":
				_mesh_cone(track_root, w, h, Vector3(x, h * 0.5 - 2.0, z), col)

				if style == "volcano":
					_mesh_cone(track_root, w * 0.3, h * 0.2, Vector3(x, h * 0.9 - 2.0, z), glow)

			elif style == "pyramid" or style == "gold":
				var pyr := _mesh_cone(track_root, w * 1.2, h * 0.8, Vector3(x, h * 0.4 - 2.0, z), col, 4)
				pyr.rotation.y = PI * 0.25

				if style == "gold":
					var cap := _mesh_cone(track_root, w * 0.25, h * 0.16, Vector3(x, h * 0.72 - 2.0, z), glow, 4)
					cap.rotation.y = PI * 0.25

			elif style == "neon":
				_mesh_box(track_root, Vector3(w * 0.7, h, w * 0.7), Vector3(x, h * 0.5 - 2.0, z), col)

				for n in range(3):
					_mesh_box(track_root, Vector3(w * 0.74, 0.8, w * 0.74), Vector3(x, h * (0.25 + 0.25 * float(n)) - 2.0, z), glow)

			elif style == "pine":
				var px: float = side * (24.0 + a * 40.0)
				var ph: float = 12.0 + b * 14.0
				var pr: float = 3.5 + c * 3.0
				_mesh_cone(track_root, pr, ph * 0.6, Vector3(px, ph * 0.3 - 1.0, z), col)
				_mesh_cone(track_root, pr * 0.7, ph * 0.5, Vector3(px, ph * 0.72 - 1.0, z), col)

			elif style == "crystal":
				_mesh_cone(track_root, w, h * 0.6, Vector3(x, h * 0.3 - 2.0, z), col, 6)
				var cr := _mesh_cone(track_root, w * 0.35, h * 0.8, Vector3(x, h * 0.4 - 2.0, z), glow, 6)
				cr.rotation.z = (a - 0.5) * 0.5

			else:
				var rock := _mesh_sphere(track_root, 4.0 + c * 8.0, Vector3(x, 12.0 + b * 35.0, z), col)
				rock.scale = Vector3(1.0, 0.7, 1.0)

				if a > 0.7:
					_mesh_sphere(track_root, 1.2, Vector3(x * 0.8, 8.0 + b * 25.0, z + 6.0), glow)


func _build_podium() -> void:
	var z: float = enemy_z - 16.0

	var base_mat := _mat(Color(0.25, 0.26, 0.32), 0.4, 0.5)
	var gold := _emissive(Color(1.0, 0.8, 0.15), 1.0)
	var chest_dark := _mat(Color(0.45, 0.25, 0.08), 0.2, 0.6)

	_mesh_box(track_root, Vector3(10.0, 0.5, 6.0), Vector3(0.0, 0.25, z), base_mat)

	_mesh_box(track_root, Vector3(0.8, 6.0, 0.8), Vector3(-4.6, 3.0, z - 2.0), gold)
	_mesh_box(track_root, Vector3(0.8, 6.0, 0.8), Vector3(4.6, 3.0, z - 2.0), gold)
	_mesh_box(track_root, Vector3(10.0, 0.8, 0.8), Vector3(0.0, 6.2, z - 2.0), gold)

	for i in range(3):
		var cx: float = (float(i) - 1.0) * 2.6
		_mesh_box(track_root, Vector3(1.6, 0.9, 1.1), Vector3(cx, 0.95, z), chest_dark)
		_mesh_box(track_root, Vector3(1.7, 0.25, 1.2), Vector3(cx, 1.5, z), gold)

	var label := Label3D.new()
	label.text = "CHEGADA"
	label.font_size = 140
	label.pixel_size = 0.012
	label.position = Vector3(0.0, 7.4, z - 2.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(1.0, 0.9, 0.3)
	label.outline_size = 26
	label.outline_modulate = Color(0.1, 0.05, 0.0)
	track_root.add_child(label)


# ---------------------------------------------------------------
# CONTEÚDO DA FASE (portais, orbes, tanques, hordas)
# ---------------------------------------------------------------
func _g_add(v: int) -> Dictionary:
	return {"kind": "add", "value": v, "caption": "+%d" % v, "color": Color(0.05, 0.50, 1.0)}


func _g_mul(v: int) -> Dictionary:
	return {"kind": "mul", "value": v, "caption": "×%d" % v, "color": Color(0.0, 0.78, 0.75)}


func _g_weapon(i: int) -> Dictionary:
	return {
		"kind": "weapon",
		"value": i,
		"caption": str(WEAPONS[i]["name"]),
		"color": WEAPONS[i]["color"]
	}


func _build_level_content() -> void:
	if level_root != null:
		level_root.queue_free()

	level_root = Node3D.new()
	add_child(level_root)

	gates.clear()
	entities.clear()
	horde_events.clear()

	var seq: Array[String] = [
		"gate", "horde", "orb", "plus", "tank", "weapon",
		"horde", "orb", "tank", "gate", "orb", "horde"
	]

	if level >= 4:
		seq.append("horde")
		seq.append("tank")

	var gap: float = maxf(11.0, 16.0 - float(level) * 0.35)
	var z: float = -22.0
	var idx: int = level % seq.size()
	var orb_n: int = 0
	var tank_n: int = 0
	var horde_n: int = 0
	var weapon_n: int = 0
	var limit: float = -(track_len - 14.0)

	while z > limit:
		var kind: String = seq[idx % seq.size()]
		idx += 1

		if kind == "gate":
			_add_gate(z, true, _g_add(8 + 3 * level), _g_mul(2))
			z -= gap

		elif kind == "plus":
			var v: int = 1 + int(level / 3)

			for k in range(4):
				_add_gate(z - float(k) * 3.4, false, _g_add(v), {})

			z -= gap + 2.0

		elif kind == "weapon":
			var wa: int = (level + weapon_n) % WEAPONS.size()
			var wb: int = (wa + 2) % WEAPONS.size()
			_add_gate(z, true, _g_weapon(wa), _g_weapon(wb))
			weapon_n += 1
			z -= gap

		elif kind == "orb":
			var ox: float = sin(float(orb_n) * 2.7 + float(level)) * 2.6
			var reward: String = ORB_REWARDS[orb_n % ORB_REWARDS.size()]
			_make_orb(ox, z, 18 + level * 9 + orb_n * 10, reward)
			orb_n += 1
			z -= gap

		elif kind == "tank":
			var tx: float = -2.4 if tank_n % 2 == 0 else 2.4
			_make_tank(tx, z, 40 + level * 22 + tank_n * 35, tank_n % 2)
			tank_n += 1
			z -= gap + 2.0

		else:
			horde_events.append({
				"z": z,
				"count": mini(6 + level * 3 + horde_n * 2, 40),
				"cx": sin(float(horde_n) * 2.1 + 1.0) * 2.4,
				"done": false
			})
			horde_n += 1
			z -= gap


func _add_gate(z: float, pair: bool, left: Dictionary, right: Dictionary) -> void:
	var holder := Node3D.new()
	level_root.add_child(holder)

	if pair:
		_make_gate(holder, -2.6, z, 4.2, str(left["caption"]), left["color"])
		_make_gate(holder, 2.6, z, 4.2, str(right["caption"]), right["color"])
	else:
		_make_gate(holder, 0.0, z, 9.6, str(left["caption"]), left["color"])

	gates.append({
		"z": z,
		"pair": pair,
		"used": false,
		"l": left,
		"r": right,
		"node": holder
	})


func _make_gate(
	parent: Node3D,
	x: float,
	z: float,
	width: float,
	caption: String,
	tint: Color
) -> void:
	var gate := Node3D.new()
	gate.position = Vector3(x, 1.45, z)
	parent.add_child(gate)

	var glow := _mat(Color(tint.r, tint.g, tint.b, 0.45), 0.1, 0.25)
	glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glow.emission_enabled = true
	glow.emission = tint
	glow.emission_energy_multiplier = 0.7

	_mesh_box(gate, Vector3(width, 2.8, 0.2), Vector3.ZERO, glow)

	var frame_material := _emissive(tint, 1.2)
	frame_material.metallic = 0.3

	var half: float = width * 0.5

	_mesh_box(gate, Vector3(0.2, 3.0, 0.32), Vector3(-half, 0.0, 0.0), frame_material)
	_mesh_box(gate, Vector3(0.2, 3.0, 0.32), Vector3(half, 0.0, 0.0), frame_material)
	_mesh_box(gate, Vector3(width + 0.15, 0.2, 0.32), Vector3(0.0, 1.5, 0.0), frame_material)

	var label := Label3D.new()
	label.text = caption
	label.font_size = 130 if caption.length() <= 4 else 80
	label.pixel_size = 0.009
	label.position = Vector3(0.0, 0.0, -0.19)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color.WHITE
	label.outline_size = 20
	label.outline_modulate = Color(0.0, 0.1, 0.25)

	gate.add_child(label)


func _check_gates() -> void:
	for g in gates:
		if g["used"]:
			continue

		if progress < -float(g["z"]):
			continue

		g["used"] = true

		var side: String = "l"

		if g["pair"] and player_x >= 0.0:
			side = "r"

		var holder: Node3D = g["node"]
		holder.visible = false

		_apply_gate(g[side])


func _apply_gate(g: Dictionary) -> void:
	var kind: String = g["kind"]
	var value: int = g["value"]
	var pop_color: Color = g["color"]

	if kind == "add":
		_add_soldiers(value)
		hud_hint.text = "PORTAL +%d" % value
	elif kind == "mul":
		_add_soldiers(army_count * (value - 1))
		hud_hint.text = "PORTAL ×%d" % value
	else:
		_set_weapon(value)
		hud_hint.text = "NOVA ARMA: %s" % str(WEAPONS[value]["name"])

	_spawn_pop(
		Vector3(player_x, 3.6, -progress - 7.0),
		str(g["caption"]),
		pop_color.lightened(0.35)
	)

	_update_hud()


func _add_soldiers(n: int) -> void:
	army_count = mini(army_count + n, MAX_ARMY)
	_refresh_army()
	_update_hud()


func _lose_soldiers(n: int) -> void:
	army_count = maxi(0, army_count - n)
	_refresh_army()
	_update_hud()

	if army_count <= 0 and game_state == "running":
		_finish_run(false)


func _set_weapon(i: int) -> void:
	weapon_idx = i % WEAPONS.size()
	mat_muzzle.emission = WEAPONS[weapon_idx]["color"]
	_update_hud()


func _army_half() -> float:
	return float(_cols_for(mini(army_count, MAX_VISIBLE))) * SPACING_X * _spacing_factor() * 0.5


# ---- Orbes de buff com HP -------------------------------------
func _orb_color(reward: String) -> Color:
	if reward == "atk":
		return Color(1.0, 0.80, 0.10)
	if reward == "soldiers":
		return Color(0.10, 0.85, 1.0)
	if reward == "tier":
		return Color(0.70, 0.30, 1.0)
	return Color(1.0, 0.30, 0.80)


func _make_orb(x: float, z: float, hp: int, reward: String) -> void:
	var color: Color = _orb_color(reward)

	var node := Node3D.new()
	node.position = Vector3(x, 1.7, z)
	level_root.add_child(node)

	var sphere_mat := _mat(Color(color.r, color.g, color.b, 0.85), 0.1, 0.2)
	sphere_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sphere_mat.emission_enabled = true
	sphere_mat.emission = color
	sphere_mat.emission_energy_multiplier = 1.5

	_mesh_sphere(node, 1.0, Vector3.ZERO, sphere_mat)

	var ring := Node3D.new()
	node.add_child(ring)

	var torus := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 1.25
	tm.outer_radius = 1.5
	torus.mesh = tm
	torus.rotation_degrees = Vector3(65.0, 0.0, 0.0)
	torus.material_override = _emissive(Color(1.0, 0.85, 0.3), 1.6)
	ring.add_child(torus)

	var label := Label3D.new()
	label.text = str(hp)
	label.font_size = 110
	label.pixel_size = 0.012
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = Color.WHITE
	label.outline_size = 22
	label.outline_modulate = Color.BLACK
	node.add_child(label)

	entities.append({
		"kind": "orb",
		"node": node,
		"x": x,
		"z": z,
		"hp": hp,
		"acc": 0.0,
		"hw": 1.5,
		"label": label,
		"mats": [sphere_mat],
		"flash": 0.0,
		"pop": 0,
		"pop_cd": 0.0,
		"alive": true,
		"reward": reward,
		"ring": ring,
		"color": color
	})


# ---- Tanques / Mechs com HP -----------------------------------
func _make_tank(x: float, z: float, hp: int, variant: int) -> void:
	var node := Node3D.new()
	node.position = Vector3(x, 0.0, z)
	level_root.add_child(node)

	var hull := _mat(Color(0.105, 0.145, 0.19), 0.62, 0.32)
	var armor := _mat(Color(0.23, 0.31, 0.37), 0.72, 0.28)
	var accent := _mat(Color(0.82, 0.16, 0.12), 0.42, 0.3)
	var dark := _mat(Color(0.035, 0.045, 0.055), 0.25, 0.78)
	var steel := _mat(Color(0.48, 0.57, 0.64), 0.88, 0.22)
	var gold := _mat(Color(0.92, 0.62, 0.16), 0.72, 0.25)
	var light := _emissive(Color(1.0, 0.48, 0.12), 2.4)
	var glass := _emissive(Color(0.12, 0.82, 1.0), 2.2)

	if variant == 0:
		# Main battle tank: layered sloped hull, independent tracks, detailed road wheels.
		_mesh_box(node, Vector3(2.65, 0.72, 3.45), Vector3(0.0, 0.83, 0.0), hull)
		_mesh_box(node, Vector3(2.35, 0.30, 2.82), Vector3(0.0, 1.28, -0.10), armor)
		_mesh_box(node, Vector3(2.78, 0.16, 3.55), Vector3(0.0, 0.48, 0.0), dark)
		for side in [-1.0, 1.0]:
			var track := _mesh_box(node, Vector3(0.72, 0.94, 3.82), Vector3(side * 1.58, 0.55, 0.0), dark)
			_mesh_box(node, Vector3(0.12, 0.68, 3.45), Vector3(side * 1.96, 0.58, 0.0), armor)
			for wheel_i in range(5):
				var wz := -1.38 + float(wheel_i) * 0.69
				var wheel := _mesh_cylinder(node, 0.34, 0.34, 0.18, Vector3(side * 1.99, 0.56, wz), steel, 24)
				wheel.rotation_degrees.z = 90.0
				var hub := _mesh_cylinder(node, 0.13, 0.13, 0.195, Vector3(side * 2.10, 0.56, wz), gold, 16)
				hub.rotation_degrees.z = 90.0
		_mesh_cylinder(node, 1.12, 1.28, 0.48, Vector3(0.0, 1.68, -0.12), dark, 32)
		_mesh_box(node, Vector3(1.95, 0.62, 1.82), Vector3(0.0, 1.82, -0.18), accent)
		_mesh_box(node, Vector3(1.62, 0.18, 1.45), Vector3(0.0, 2.19, -0.18), armor)
		_mesh_sphere(node, 0.48, Vector3(0.0, 2.12, 0.36), hull)
		var barrel := _mesh_cylinder(node, 0.16, 0.22, 2.55, Vector3(0.0, 2.08, 1.78), steel, 24)
		barrel.rotation_degrees.x = 90.0
		var muzzle := _mesh_cylinder(node, 0.23, 0.23, 0.24, Vector3(0.0, 2.08, 3.04), dark, 24)
		muzzle.rotation_degrees.x = 90.0
		_mesh_box(node, Vector3(0.42, 0.12, 0.58), Vector3(-0.55, 2.42, -0.35), gold)
		_mesh_box(node, Vector3(0.42, 0.12, 0.58), Vector3(0.55, 2.42, -0.35), gold)
		for side in [-1.0, 1.0]:
			_mesh_sphere(node, 0.13, Vector3(side * 0.93, 1.14, 1.66), light)
			_mesh_box(node, Vector3(0.12, 0.18, 0.55), Vector3(side * 0.78, 1.20, -1.12), gold)
	else:
		# Heavy mech: articulated silhouette, layered chest, shoulder cannons and glowing reactor.
		for side in [-1.0, 1.0]:
			_mesh_box(node, Vector3(0.82, 1.30, 0.92), Vector3(side * 0.91, 0.83, 0.0), hull)
			_mesh_box(node, Vector3(0.96, 0.28, 1.10), Vector3(side * 0.91, 0.25, 0.08), dark)
			_mesh_sphere(node, 0.48, Vector3(side * 0.91, 1.22, 0.0), armor)
			_mesh_box(node, Vector3(0.24, 0.82, 0.30), Vector3(side * 1.34, 2.52, 0.05), accent)
			var cannon := _mesh_cylinder(node, 0.20, 0.28, 1.65, Vector3(side * 1.48, 2.55, 0.92), steel, 24)
			cannon.rotation_degrees.x = 90.0
			_mesh_sphere(node, 0.20, Vector3(side * 1.48, 2.55, 1.78), light)
		_mesh_box(node, Vector3(2.25, 1.35, 1.22), Vector3(0.0, 2.48, 0.0), accent)
		_mesh_box(node, Vector3(1.70, 0.52, 0.22), Vector3(0.0, 2.52, 0.66), armor)
		_mesh_box(node, Vector3(0.72, 0.18, 0.14), Vector3(0.0, 2.63, 0.80), glass)
		_mesh_sphere(node, 0.68, Vector3(0.0, 3.62, 0.0), hull)
		_mesh_box(node, Vector3(1.12, 0.22, 0.68), Vector3(0.0, 4.03, 0.12), armor)
		_mesh_box(node, Vector3(0.62, 0.13, 0.10), Vector3(0.0, 3.66, 0.62), light)
		_mesh_box(node, Vector3(2.65, 0.14, 0.26), Vector3(0.0, 1.65, 0.62), gold)

	var label := Label3D.new()
	label.text = str(hp)
	label.font_size = 96
	label.pixel_size = 0.014
	label.position = Vector3(0.0, 5.0 if variant != 0 else 3.15, 0.0)
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = Color(1.0, 0.96, 0.84)
	label.outline_size = 20
	label.outline_modulate = Color(0.025, 0.035, 0.05)
	node.add_child(label)

	entities.append({
		"kind": "tank", "node": node, "x": x, "z": z, "hp": hp,
		"acc": 0.0, "hw": 2.1 if variant == 0 else 2.0, "label": label,
		"mats": [hull, armor, accent, steel], "flash": 0.0, "pop": 0,
		"pop_cd": 0.0, "alive": true, "reward": "", "ring": null,
		"color": Color.WHITE
	})


func _set_flash(e: Dictionary, on: bool) -> void:
	for m in e["mats"]:
		var mm := m as StandardMaterial3D

		if mm == null:
			continue

		if e["kind"] == "orb":
			mm.emission = Color.WHITE if on else e["color"]
			mm.emission_energy_multiplier = 3.5 if on else 1.5
		else:
			mm.emission_enabled = on
			mm.emission = Color.WHITE
			mm.emission_energy_multiplier = 1.6


func _damage_entity(e: Dictionary, dmg: float, pos: Vector3) -> void:
	_spark(pos)

	e["flash"] = 0.06
	_set_flash(e, true)

	e["acc"] = float(e["acc"]) + dmg
	var n: int = int(e["acc"])

	if n <= 0:
		return

	e["acc"] = float(e["acc"]) - float(n)
	e["hp"] = maxi(0, int(e["hp"]) - n)
	e["pop"] = int(e["pop"]) + n

	var label: Label3D = e["label"]
	label.text = str(e["hp"])

	if int(e["hp"]) <= 0:
		_destroy_entity(e, true)


func _destroy_entity(e: Dictionary, reward: bool) -> void:
	if not e["alive"]:
		return

	e["alive"] = false

	var node: Node3D = e["node"]
	var pos: Vector3 = node.position + Vector3(0.0, 1.5, 0.0)

	if e["kind"] == "tank":
		_explode(pos, 0, 18)
		shake = maxf(shake, 0.7)

		if reward:
			coins_run += 8
	else:
		_explode(pos, 1 if e["reward"] == "soldiers" else 2, 14)
		shake = maxf(shake, 0.35)

		if reward:
			coins_run += 4
			_orb_reward(str(e["reward"]))

	if is_instance_valid(node):
		node.queue_free()


func _orb_reward(reward: String) -> void:
	if reward == "atk":
		atk_buff += 0.5
		_show_popup("ATK +50%", Color(1.0, 0.85, 0.15))
	elif reward == "soldiers":
		_add_soldiers(10 + level)
		_show_popup("+%d SOLDADOS" % (10 + level), Color(0.2, 0.9, 1.0))
	elif reward == "tier":
		if tier < 4:
			tier += 1
			_apply_tier()
			_show_popup("EVOLUÇÃO TIER %d!" % tier, Color(0.8, 0.5, 1.0))
		else:
			_add_soldiers(15)
			_show_popup("TIER MÁXIMO! +15", Color(0.8, 0.5, 1.0))
	else:
		_set_weapon(weapon_idx + 1)
		_show_popup("WEAPON UP!", Color(1.0, 0.4, 0.85))

	_update_hud()


func _update_entities(delta: float) -> void:
	var az: float = -progress
	var half: float = _army_half()

	for e in entities:
		if not e["alive"]:
			continue

		var node: Node3D = e["node"]
		var ez: float = e["z"]
		var is_tank: bool = e["kind"] == "tank"

		var fl: float = e["flash"]

		if fl > 0.0:
			fl -= delta
			e["flash"] = fl

			if fl <= 0.0:
				_set_flash(e, false)

		if not is_tank:
			var ring: Node3D = e["ring"]
			ring.rotation.y += delta * 2.5
			node.position.y = 1.7 + sin(run_clock * 3.0 + ez) * 0.15

		var cd: float = float(e["pop_cd"]) - delta
		e["pop_cd"] = cd

		if cd <= 0.0 and int(e["pop"]) > 0:
			_spawn_pop(
				Vector3(float(e["x"]), 5.6 if is_tank else 4.0, ez),
				"-%d" % int(e["pop"]),
				Color(1.0, 1.0, 1.0),
				80
			)
			e["pop"] = 0
			e["pop_cd"] = 0.3

		if ez > az + 8.0:
			e["alive"] = false

			if is_instance_valid(node):
				node.queue_free()

		elif is_tank and az <= ez + 1.8 and absf(float(e["x"]) - army_root.position.x) < float(e["hw"]) + half * 0.7:
			var lose: int = int(ceil(float(e["hp"]) / 6.0))
			hud_hint.text = "TANQUE ESMAGOU %d SOLDADOS!" % lose
			_destroy_entity(e, false)
			shake = 0.9
			_lose_soldiers(lose)

			if game_state != "running":
				return


# ---- Hordas de inimigos ---------------------------------------
func _spawn_hordes() -> void:
	for ev in horde_events:
		if ev["done"]:
			continue

		if progress < -float(ev["z"]) - 55.0:
			continue

		ev["done"] = true

		var n: int = ev["count"]
		var cols: int = mini(n, 5)
		var used: int = 0

		for h in horde:
			if used >= n:
				break

			if h["alive"]:
				continue

			var col: int = used % cols
			var row: int = used / cols
			var node: Node3D = h["node"]

			node.position = Vector3(
				float(ev["cx"]) + (float(col) - float(cols - 1) * 0.5) * 0.9,
				0.0,
				float(ev["z"]) - float(row) * 0.9
			)
			node.visible = true
			h["alive"] = true
			h["hp"] = 1 + int(level / 6)
			used += 1


func _update_horde(delta: float) -> void:
	var az: float = -progress
	var half: float = _army_half()

	for h in horde:
		if not h["alive"]:
			continue

		var node: Node3D = h["node"]
		node.position.z += (5.5 + minf(float(level) * 0.15, 2.5)) * delta

		_animate_unit(h, run_clock, 1.0)

		if node.position.z >= az - 0.2 and absf(node.position.x - army_root.position.x) <= half + 0.4:
			_kill_horde(h)
			_lose_soldiers(1)

			if game_state != "running":
				return

		elif node.position.z > az + 12.0:
			h["alive"] = false
			node.visible = false


func _kill_horde(h: Dictionary) -> void:
	var node: Node3D = h["node"]

	h["alive"] = false
	node.visible = false
	coins_run += 1

	_explode(node.position + Vector3(0.0, 1.0, 0.0), 3, 4)


# ---------------------------------------------------------------
# EXÉRCITOS E SOLDADOS
# ---------------------------------------------------------------
func _build_armies() -> void:
	mat_armor = _mat(Color(0.12, 0.39, 1.0), 0.35, 0.35)
	mat_armor_l = _mat(Color(0.45, 0.72, 1.0), 0.35, 0.3)
	mat_red = _mat(Color(0.92, 0.12, 0.15), 0.35, 0.35)
	mat_red_light = _mat(Color(1.0, 0.45, 0.20), 0.35, 0.3)
	mat_skin = _mat(Color(1.0, 0.80, 0.65), 0.0, 0.6)
	mat_pants = _mat(Color(0.063, 0.165, 0.36), 0.1, 0.6)
	mat_black = _mat(Color(0.05, 0.05, 0.07), 0.2, 0.7)
	mat_gun = _mat(Color(0.12, 0.13, 0.16), 0.4, 0.4)
	mat_metal = _mat(Color(0.54, 0.58, 0.65), 0.8, 0.3)
	mat_visor_c = _emissive(Color(0.1, 0.95, 1.0), 2.0)
	mat_visor_y = _emissive(Color(1.0, 0.85, 0.1), 2.0)
	mat_gold = _emissive(Color(1.0, 0.8, 0.15), 1.2)
	mat_muzzle = _emissive(Color(1.0, 0.75, 0.1), 3.0)

	for rm in [mat_armor, mat_armor_l, mat_red, mat_red_light]:
		rm.rim = 0.9
		rm.rim_tint = 0.4

	blob_mat = _make_blob_mat()

	army_root = Node3D.new()
	add_child(army_root)

	enemy_root = Node3D.new()
	enemy_root.position = Vector3(0.0, 0.0, enemy_z)
	add_child(enemy_root)

	boss_root = Node3D.new()
	boss_root.position = Vector3(0.0, 0.0, -6.5)
	enemy_root.add_child(boss_root)

	horde_root = Node3D.new()
	add_child(horde_root)

	for i in range(MAX_VISIBLE):
		soldiers.append(_create_soldier(army_root, false, i, true))
		enemies.append(_create_soldier(enemy_root, true, i, true))

	for i in range(HORDE_POOL):
		var h: Dictionary = _create_soldier(horde_root, true, i, false)
		h["alive"] = false
		horde.append(h)


func _create_soldier(
	parent: Node3D,
	enemy: bool,
	index: int,
	use_slot: bool
) -> Dictionary:
	var unit := Node3D.new()
	parent.add_child(unit)

	var armor: Material = mat_red if enemy else mat_armor
	var armor_l: Material = mat_red_light if enemy else mat_armor_l
	var visor: Material = mat_visor_y if enemy else mat_visor_c

	var body := Node3D.new()
	unit.add_child(body)

	# Pernas articuladas com botas
	var left_leg := _make_limb(unit, Vector3(-0.12, 0.44, 0.0), mat_pants, 0.09, 0.46)
	var right_leg := _make_limb(unit, Vector3(0.12, 0.44, 0.0), mat_pants, 0.09, 0.46)
	_mesh_box(left_leg, Vector3(0.17, 0.12, 0.27), Vector3(0.0, -0.40, -0.04), mat_black)
	_mesh_box(right_leg, Vector3(0.17, 0.12, 0.27), Vector3(0.0, -0.40, -0.04), mat_black)

	# Tronco: armadura, placa frontal e cinto
	_mesh_capsule(body, 0.25, 0.62, Vector3(0.0, 0.78, 0.0), armor)
	_mesh_box(body, Vector3(0.38, 0.26, 0.10), Vector3(0.0, 0.86, -0.23), armor_l)
	_mesh_box(body, Vector3(0.52, 0.07, 0.42), Vector3(0.0, 0.58, 0.0), mat_black)

	# Cabeça, capacete e viseira
	_mesh_sphere(body, 0.28, Vector3(0.0, 1.28, 0.0), mat_skin)

	var helmet := _mesh_sphere(body, 0.31, Vector3(0.0, 1.34, 0.0), armor)
	helmet.scale = Vector3(1.0, 0.78, 1.0)

	var visor_mesh := _mesh_sphere(body, 0.2, Vector3(0.0, 1.26, -0.2), visor)
	visor_mesh.scale = Vector3(1.0, 0.42, 0.5)

	if enemy:
		var horn_l := _mesh_cone(body, 0.07, 0.30, Vector3(-0.16, 1.62, 0.0), mat_black)
		horn_l.rotation.z = 0.4
		var horn_r := _mesh_cone(body, 0.07, 0.30, Vector3(0.16, 1.62, 0.0), mat_black)
		horn_r.rotation.z = -0.4

	# Braços
	var left_arm := _make_limb(body, Vector3(-0.34, 1.0, 0.0), armor, 0.075, 0.42)
	var right_arm := _make_limb(body, Vector3(0.34, 1.0, 0.0), armor, 0.075, 0.42)

	# Arma na mão direita
	var gun := Node3D.new()
	gun.position = Vector3(0.30, 0.88, -0.30)
	body.add_child(gun)
	_mesh_box(gun, Vector3(0.09, 0.12, 0.5), Vector3(0.0, 0.0, -0.1), mat_gun)
	_mesh_box(gun, Vector3(0.05, 0.05, 0.22), Vector3(0.0, 0.0, -0.42), mat_metal)
	_mesh_sphere(gun, 0.045, Vector3(0.0, 0.0, -0.56), mat_muzzle if not enemy else visor)

	var p_sh = null
	var p_g2 = null
	var p_pk = null
	var p_gd = null

	if not enemy:
		# Tier 2: ombreiras e segunda arma
		p_sh = Node3D.new()
		body.add_child(p_sh)
		_mesh_box(p_sh, Vector3(0.26, 0.12, 0.30), Vector3(-0.36, 1.1, 0.0), armor_l)
		_mesh_box(p_sh, Vector3(0.26, 0.12, 0.30), Vector3(0.36, 1.1, 0.0), armor_l)

		p_g2 = Node3D.new()
		p_g2.position = Vector3(-0.30, 0.88, -0.30)
		body.add_child(p_g2)
		_mesh_box(p_g2, Vector3(0.09, 0.12, 0.5), Vector3(0.0, 0.0, -0.1), mat_gun)
		_mesh_box(p_g2, Vector3(0.05, 0.05, 0.22), Vector3(0.0, 0.0, -0.42), mat_metal)
		_mesh_sphere(p_g2, 0.045, Vector3(0.0, 0.0, -0.56), mat_muzzle)

		# Tier 3: mochila de munição
		p_pk = Node3D.new()
		body.add_child(p_pk)
		_mesh_box(p_pk, Vector3(0.42, 0.48, 0.20), Vector3(0.0, 0.88, 0.30), mat_gun)
		_mesh_box(p_pk, Vector3(0.08, 0.30, 0.08), Vector3(-0.14, 0.88, 0.42), mat_visor_c)
		_mesh_box(p_pk, Vector3(0.08, 0.30, 0.08), Vector3(0.14, 0.88, 0.42), mat_visor_c)

		# Tier 4: detalhes dourados e minigun
		p_gd = Node3D.new()
		body.add_child(p_gd)
		_mesh_box(p_gd, Vector3(0.42, 0.30, 0.06), Vector3(0.0, 0.86, -0.29), mat_gold)
		_mesh_box(p_gd, Vector3(0.08, 0.16, 0.34), Vector3(0.0, 1.58, 0.0), mat_gold)
		_mesh_box(p_gd, Vector3(0.04, 0.04, 0.45), Vector3(0.26, 0.92, -0.62), mat_metal)
		_mesh_box(p_gd, Vector3(0.04, 0.04, 0.45), Vector3(0.34, 0.92, -0.62), mat_metal)
		_mesh_box(p_gd, Vector3(0.04, 0.04, 0.45), Vector3(0.30, 0.85, -0.62), mat_metal)

		p_sh.visible = false
		p_g2.visible = false
		p_pk.visible = false
		p_gd.visible = false

	var blob := MeshInstance3D.new()
	var blob_mesh := QuadMesh.new()
	blob_mesh.size = Vector2(1.1, 1.1)
	blob.mesh = blob_mesh
	blob.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	blob.position = Vector3(0.0, 0.025, 0.0)
	blob.material_override = blob_mat
	unit.add_child(blob)

	_no_shadow(unit)

	if enemy:
		unit.rotation.y = PI

	if use_slot:
		unit.position = _slot(index, enemy, MAX_VISIBLE)

	unit.visible = false

	return {
		"node": unit,
		"body": body,
		"la": left_arm,
		"ra": right_arm,
		"ll": left_leg,
		"rl": right_leg,
		"p_sh": p_sh,
		"p_g2": p_g2,
		"p_pk": p_pk,
		"p_gd": p_gd,
		"phase": float(index) * 0.55
	}


func _make_blob_mat() -> StandardMaterial3D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.0, 0.0, 0.0, 0.6), Color(0.0, 0.0, 0.0, 0.0)])
	grad.offsets = PackedFloat32Array([0.0, 1.0])

	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 0.5)
	tex.width = 64
	tex.height = 64

	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_texture = tex
	m.cull_mode = BaseMaterial3D.CULL_DISABLED

	return m


func _make_limb(
	parent: Node3D,
	pivot_position: Vector3,
	material: Material,
	radius: float,
	height: float
) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_position
	parent.add_child(pivot)

	var limb := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()

	mesh.radius = radius
	mesh.height = height
	mesh.radial_segments = 8

	limb.mesh = mesh
	limb.position.y = -height * 0.36
	limb.material_override = material

	pivot.add_child(limb)

	return pivot


func _spacing_factor() -> float:
	return 1.0 + (TIER_SCALES[tier - 1] - 1.0) * 0.8


func _cols_for(n: int) -> int:
	return mini(COLS, maxi(3, int(ceil(sqrt(float(maxi(n, 1))) * 1.3))))


func _slot(i: int, enemy: bool, n: int) -> Vector3:
	var cols: int = _cols_for(n)
	var row: int = i / cols
	var col: int = i % cols
	var in_row: int = mini(cols, maxi(n - row * cols, 1))

	var f: float = 1.0 if enemy else _spacing_factor()

	var jitter_x: float = sin(float(i) * 12.9898) * 0.06
	var jitter_z: float = cos(float(i) * 7.233) * 0.06

	var z: float = float(row) * SPACING_Z * f

	if enemy:
		z = -z

	return Vector3(
		(float(col) - float(in_row - 1) * 0.5) * SPACING_X * f + jitter_x,
		0.0,
		z + jitter_z
	)


func _apply_tier() -> void:
	var s: float = TIER_SCALES[tier - 1]

	for u in soldiers:
		var node: Node3D = u["node"]
		node.scale = Vector3(s, s, s)

		var p_sh: Node3D = u["p_sh"]
		var p_g2: Node3D = u["p_g2"]
		var p_pk: Node3D = u["p_pk"]
		var p_gd: Node3D = u["p_gd"]

		p_sh.visible = tier >= 2
		p_g2.visible = tier >= 2
		p_pk.visible = tier >= 3
		p_gd.visible = tier >= 4

	_refresh_army()


func _refresh_army() -> void:
	_set_squad_visibility(soldiers, army_count, false)


func _refresh_enemy() -> void:
	_set_squad_visibility(enemies, enemy_count, true)
	boss_root.visible = enemy_count > 0


func _set_squad_visibility(
	squad: Array[Dictionary],
	amount: int,
	enemy: bool
) -> void:
	var shown: int = mini(amount, MAX_VISIBLE)

	for i in range(squad.size()):
		var node: Node3D = squad[i]["node"]

		node.visible = i < shown
		node.position = _slot(i, enemy, shown)


func _animate_squad(
	squad: Array[Dictionary],
	clock: float,
	strength: float
) -> void:
	for unit in squad:
		_animate_unit(unit, clock, strength)


func _animate_unit(u: Dictionary, clock: float, strength: float) -> void:
	var phase: float = u["phase"]
	var t: float = clock * 16.0 + phase
	var swing: float = sin(t) * 0.65 * strength

	var left_arm: Node3D = u["la"]
	var right_arm: Node3D = u["ra"]
	var left_leg: Node3D = u["ll"]
	var right_leg: Node3D = u["rl"]
	var body: Node3D = u["body"]

	left_leg.rotation.x = swing
	right_leg.rotation.x = -swing
	left_arm.rotation.x = -swing * 0.6
	right_arm.rotation.x = 0.9 + swing * 0.1
	body.position.y = absf(cos(t)) * 0.08 * strength


# ---------------------------------------------------------------
# BOSSES (1, 2 ou 3 conforme a fase)
# ---------------------------------------------------------------
func _build_bosses() -> void:
	for ch in boss_root.get_children():
		ch.queue_free()

	var t: Dictionary = _theme()
	var count: int = _boss_count()

	var s: float = minf(1.0 + float(level - 1) * 0.06, 1.6)

	if count == 2:
		s = 0.85
	elif count == 3:
		s = 0.65

	for k in range(count):
		var x: float = 0.0
		var z: float = 0.0

		if count == 2:
			x = (float(k) - 0.5) * 4.8
		elif count == 3:
			x = (float(k) - 1.0) * 3.8
			z = -1.5 if k == 1 else 0.0

		var boss := Node3D.new()
		boss.position = Vector3(x, 0.0, z)
		boss.scale = Vector3(s, s, s)
		boss_root.add_child(boss)

		_make_boss(boss, t["boss_body"], t["boss_skin"])

	enemy_label.position = Vector3(0.0, 6.4 * s + 1.2, -6.5)


func _make_boss(boss: Node3D, body_color: Color, skin_color: Color) -> void:
	var armor := _mat(body_color, 0.48, 0.3)
	var armor_light := _mat(body_color.lightened(0.28), 0.55, 0.26)
	var skin := _mat(skin_color, 0.08, 0.48)
	var dark := _mat(Color(0.055, 0.065, 0.085), 0.58, 0.34)
	var metal := _mat(Color(0.52, 0.60, 0.68), 0.88, 0.2)
	var glow := _emissive(Color(1.0, 0.16, 0.10), 3.0)
	var eye := _emissive(Color(1.0, 0.72, 0.12), 3.5)

	# Heavy armored body with layered chest plates and a clear humanoid silhouette.
	_mesh_capsule(boss, 0.92, 2.55, Vector3(0.0, 2.55, 0.0), skin)
	_mesh_box(boss, Vector3(2.75, 1.55, 1.05), Vector3(0.0, 3.25, 0.0), armor)
	_mesh_box(boss, Vector3(2.18, 0.82, 0.24), Vector3(0.0, 3.38, 0.59), armor_light)
	_mesh_box(boss, Vector3(1.15, 0.48, 0.18), Vector3(0.0, 2.92, 0.72), dark)
	_mesh_sphere(boss, 0.42, Vector3(0.0, 3.35, 0.82), glow)
	_mesh_cylinder(boss, 0.17, 0.25, 0.34, Vector3(0.0, 2.35, 0.0), metal, 20)

	# Helmet, brow, eyes and side horns.
	_mesh_sphere(boss, 0.92, Vector3(0.0, 5.05, 0.0), skin)
	var helmet := _mesh_sphere(boss, 1.02, Vector3(0.0, 5.30, -0.05), armor)
	helmet.scale = Vector3(1.0, 0.78, 0.92)
	_mesh_box(boss, Vector3(1.62, 0.22, 0.32), Vector3(0.0, 5.03, 0.82), dark)
	_mesh_box(boss, Vector3(1.20, 0.13, 0.10), Vector3(0.0, 5.06, 0.99), eye)
	for side in [-1.0, 1.0]:
		var horn := _mesh_cone(boss, 0.24, 1.25, Vector3(side * 0.72, 6.08, -0.02), dark, 20)
		horn.rotation.z = -side * 0.34
		_mesh_sphere(boss, 0.72, Vector3(side * 1.55, 3.82, 0.0), armor)
		_mesh_box(boss, Vector3(0.82, 0.72, 0.92), Vector3(side * 1.73, 3.42, 0.04), armor_light)
		_mesh_capsule(boss, 0.34, 1.65, Vector3(side * 1.72, 2.55, 0.0), armor)
		_mesh_sphere(boss, 0.58, Vector3(side * 1.76, 1.70, 0.30), skin)
		_mesh_box(boss, Vector3(0.88, 0.20, 0.96), Vector3(side * 1.72, 1.24, 0.12), dark)
		_mesh_sphere(boss, 0.22, Vector3(side * 1.76, 1.72, 0.78), metal)

	# Waist, armored legs, knee guards and heavy boots.
	_mesh_box(boss, Vector3(1.72, 0.62, 0.94), Vector3(0.0, 1.75, 0.0), dark)
	for side in [-1.0, 1.0]:
		_mesh_capsule(boss, 0.42, 1.55, Vector3(side * 0.56, 0.82, 0.0), armor)
		_mesh_sphere(boss, 0.42, Vector3(side * 0.56, 0.76, 0.52), armor_light)
		_mesh_box(boss, Vector3(0.92, 0.38, 1.18), Vector3(side * 0.56, 0.20, 0.22), dark)
		_mesh_box(boss, Vector3(0.18, 0.10, 0.62), Vector3(side * 0.56, 0.20, 0.83), metal)


# ---------------------------------------------------------------
# TIROS / EFEITOS
# ---------------------------------------------------------------
func _build_bullets() -> void:
	for w in WEAPONS:
		var c: Color = w["color"]

		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = float(w["energy"])
		weapon_mats.append(m)

		var mesh := CapsuleMesh.new()
		mesh.radius = float(w["radius"])
		mesh.height = float(w["height"])
		mesh.radial_segments = 8
		mesh.rings = 2
		weapon_meshes.append(mesh)

	enemy_bullet_mat = StandardMaterial3D.new()
	enemy_bullet_mat.albedo_color = Color(1.0, 0.2, 0.1)
	enemy_bullet_mat.emission_enabled = true
	enemy_bullet_mat.emission = Color(1.0, 0.2, 0.1)
	enemy_bullet_mat.emission_energy_multiplier = 2.5

	enemy_bullet_mesh = CapsuleMesh.new()
	enemy_bullet_mesh.radius = 0.07
	enemy_bullet_mesh.height = 0.7
	enemy_bullet_mesh.radial_segments = 8
	enemy_bullet_mesh.rings = 2

	for i in range(PLAYER_BULLETS + ENEMY_BULLETS):
		var node := MeshInstance3D.new()
		node.mesh = weapon_meshes[0] if i < PLAYER_BULLETS else enemy_bullet_mesh
		node.material_override = weapon_mats[0] if i < PLAYER_BULLETS else enemy_bullet_mat
		node.rotation_degrees = Vector3(90.0, 0.0, 0.0)
		node.visible = false
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)

		bullets.append({
			"node": node,
			"life": 0.0,
			"dmg": 0.0,
			"spd": 40.0
		})


func _shoot() -> void:
	var shown: int = mini(army_count, MAX_VISIBLE)

	if shown <= 0:
		return

	var w: Dictionary = WEAPONS[weapon_idx]

	for i in range(PLAYER_BULLETS):
		var b: Dictionary = bullets[i]
		var life: float = b["life"]

		if life > 0.0:
			continue

		var src: Dictionary = soldiers[randi() % shown]
		var unit: Node3D = src["node"]
		var node: MeshInstance3D = b["node"]

		node.position = army_root.position + unit.position + Vector3(0.3 * unit.scale.x, 0.88 * unit.scale.y, -0.9)
		node.mesh = weapon_meshes[weapon_idx]
		node.material_override = weapon_mats[weapon_idx]
		node.visible = true

		b["life"] = 1.0
		b["spd"] = float(w["speed"])
		b["dmg"] = float(army_count) * 0.55 * float(w["mult"]) * atk_buff * (1.0 + 0.12 * float(up_dmg)) / float(w["rate"])
		return


func _enemy_shoot() -> void:
	var shown: int = mini(enemy_count, MAX_VISIBLE)

	if shown <= 0:
		return

	for i in range(PLAYER_BULLETS, bullets.size()):
		var b: Dictionary = bullets[i]
		var life: float = b["life"]

		if life > 0.0:
			continue

		var src: Dictionary = enemies[randi() % shown]
		var unit: Node3D = src["node"]
		var node: MeshInstance3D = b["node"]

		node.position = enemy_root.position + unit.position + Vector3(-0.3, 0.88, 0.9)
		node.visible = true

		b["life"] = 1.6
		b["spd"] = 40.0
		b["dmg"] = float(enemy_count) * 0.0179
		return


func _bullet_hit_targets(b: Dictionary, node: MeshInstance3D, delta: float) -> bool:
	var bx: float = node.position.x
	var bz: float = node.position.z
	var reach: float = 0.6 + float(b["spd"]) * delta
	var dmg: float = b["dmg"]

	for e in entities:
		if not e["alive"]:
			continue

		if absf(bx - float(e["x"])) <= float(e["hw"]) and absf(bz - float(e["z"])) <= reach + 1.0:
			_damage_entity(e, dmg, node.position)
			return true

	for h in horde:
		if not h["alive"]:
			continue

		var hn: Node3D = h["node"]

		if absf(bx - hn.position.x) <= 0.55 and absf(bz - hn.position.z) <= reach:
			h["hp"] = int(h["hp"]) - 1
			_spark(node.position)

			if int(h["hp"]) <= 0:
				_kill_horde(h)

			return true

	return false


func _update_bullets(delta: float) -> void:
	for i in range(bullets.size()):
		var b: Dictionary = bullets[i]
		var life: float = b["life"]

		if life <= 0.0:
			continue

		life -= delta

		var node: MeshInstance3D = b["node"]
		var spd: float = b["spd"]

		if i < PLAYER_BULLETS:
			node.position.z -= spd * delta

			if game_state == "running":
				if _bullet_hit_targets(b, node, delta):
					life = 0.0

			elif game_state == "battle" and enemy_count > 0 and node.position.z <= enemy_root.position.z + 0.3:
				_hit_enemy(float(b["dmg"]), node.position)
				life = 0.0
		else:
			node.position.z += spd * delta

			if game_state == "battle" and army_count > 0 and node.position.z >= army_root.position.z - 0.3:
				_hit_army(float(b["dmg"]), node.position)
				life = 0.0

		b["life"] = maxf(life, 0.0)

		if life <= 0.0:
			node.visible = false


func _hit_enemy(dmg: float, pos: Vector3) -> void:
	_spark(pos)

	enemy_acc += dmg
	var n: int = int(enemy_acc)

	if n > 0:
		enemy_acc -= float(n)
		enemy_count = maxi(0, enemy_count - n)
		enemy_lost_pop += n
		_refresh_enemy()
		_update_hud()


func _hit_army(dmg: float, pos: Vector3) -> void:
	_spark(pos)

	army_acc += dmg
	var n: int = int(army_acc)

	if n > 0:
		army_acc -= float(n)
		army_count = maxi(0, army_count - n)
		army_lost_pop += n
		_refresh_army()
		_update_hud()


func _build_sparks() -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(1.0, 0.8, 0.3)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

	var mesh := SphereMesh.new()
	mesh.radius = 0.25
	mesh.height = 0.5
	mesh.radial_segments = 8
	mesh.rings = 4

	for i in range(MAX_SPARKS):
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.material_override = m
		node.visible = false
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)

		sparks.append({"node": node, "life": 0.0})


func _spark(pos: Vector3) -> void:
	for sp in sparks:
		var life: float = sp["life"]

		if life > 0.0:
			continue

		var node: MeshInstance3D = sp["node"]
		node.position = pos
		node.scale = Vector3(0.5, 0.5, 0.5)
		node.visible = true
		sp["life"] = 0.18
		return


func _update_sparks(delta: float) -> void:
	for sp in sparks:
		var life: float = sp["life"]

		if life <= 0.0:
			continue

		life -= delta
		sp["life"] = maxf(life, 0.0)

		var node: MeshInstance3D = sp["node"]
		var k: float = 1.0 - clampf(life / 0.18, 0.0, 1.0)
		var sc: float = 0.5 + k * 1.5
		node.scale = Vector3(sc, sc, sc)

		if life <= 0.0:
			node.visible = false


func _build_debris() -> void:
	var colors: Array[Color] = [
		Color(1.0, 0.45, 0.10),
		Color(0.2, 0.9, 1.0),
		Color(1.0, 0.85, 0.2),
		Color(1.0, 0.2, 0.2)
	]

	for c in colors:
		debris_mats.append(_emissive(c, 1.8))

	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.3, 0.3, 0.3)

	for i in range(MAX_DEBRIS):
		var node := MeshInstance3D.new()
		node.mesh = mesh
		node.material_override = debris_mats[0]
		node.visible = false
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)

		debris.append({
			"node": node,
			"vel": Vector3.ZERO,
			"life": 0.0
		})


func _explode(pos: Vector3, kind: int, count: int) -> void:
	var made: int = 0

	for d in debris:
		if made >= count:
			break

		var life: float = d["life"]

		if life > 0.0:
			continue

		var node: MeshInstance3D = d["node"]
		var s: float = randf_range(0.5, 1.4)

		node.position = pos
		node.scale = Vector3(s, s, s)
		node.material_override = debris_mats[kind]
		node.visible = true

		d["vel"] = Vector3(
			randf_range(-6.0, 6.0),
			randf_range(4.0, 11.0),
			randf_range(-6.0, 6.0)
		)
		d["life"] = 0.9
		made += 1


func _update_debris(delta: float) -> void:
	for d in debris:
		var life: float = d["life"]

		if life <= 0.0:
			continue

		life -= delta
		d["life"] = maxf(life, 0.0)

		var node: MeshInstance3D = d["node"]
		var v: Vector3 = d["vel"]
		v.y -= 22.0 * delta
		d["vel"] = v

		node.position += v * delta
		node.rotation += Vector3(5.0, 3.0, 4.0) * delta

		if life <= 0.0:
			node.visible = false


func _clear_fx() -> void:
	for b in bullets:
		b["life"] = 0.0
		var node: MeshInstance3D = b["node"]
		node.visible = false

	for sp in sparks:
		sp["life"] = 0.0
		var node2: MeshInstance3D = sp["node"]
		node2.visible = false

	for d in debris:
		d["life"] = 0.0
		var node3: MeshInstance3D = d["node"]
		node3.visible = false

	enemy_acc = 0.0
	army_acc = 0.0
	enemy_lost_pop = 0
	army_lost_pop = 0


func _build_embers() -> void:
	var ember_mesh := SphereMesh.new()
	ember_mesh.radius = 0.07
	ember_mesh.height = 0.14
	ember_mesh.radial_segments = 6
	ember_mesh.rings = 3

	for i in range(2):
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_color = Color(1.0, 0.55, 0.1)

		var p := CPUParticles3D.new()
		p.amount = 120
		p.lifetime = 3.5
		p.mesh = ember_mesh
		p.material_override = m
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = Vector3(12.0, 0.1, 45.0)
		p.direction = Vector3(0.0, 1.0, 0.0)
		p.spread = 20.0
		p.gravity = Vector3(0.0, 0.5, 0.0)
		p.initial_velocity_min = 0.6
		p.initial_velocity_max = 2.0
		p.scale_amount_min = 0.6
		p.scale_amount_max = 1.6
		add_child(p)
		embers.append(p)


func _build_labels() -> void:
	army_label = Label3D.new()
	army_label.font_size = 110
	army_label.pixel_size = 0.008
	army_label.position = Vector3(0.0, 3.1, 0.5)
	army_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	army_label.no_depth_test = true
	army_label.modulate = Color(0.55, 0.88, 1.0)
	army_label.outline_size = 30
	army_label.outline_modulate = Color(0.02, 0.08, 0.2)
	army_root.add_child(army_label)

	enemy_label = Label3D.new()
	enemy_label.font_size = 140
	enemy_label.pixel_size = 0.010
	enemy_label.position = Vector3(0.0, 7.2, -6.5)
	enemy_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	enemy_label.no_depth_test = true
	enemy_label.modulate = Color(1.0, 0.62, 0.12)
	enemy_label.outline_size = 32
	enemy_label.outline_modulate = Color(0.2, 0.03, 0.0)
	enemy_root.add_child(enemy_label)


func _spawn_pop(
	pos: Vector3,
	text: String,
	color: Color,
	size: int = 100
) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.modulate = color
	label.outline_size = 28
	label.outline_modulate = Color(0.05, 0.05, 0.10)
	label.position = pos
	add_child(label)

	var tween := label.create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position:y", pos.y + 3.0, 0.9)
	tween.tween_property(label, "modulate:a", 0.0, 0.6).set_delay(0.3)
	tween.chain().tween_callback(label.queue_free)


func _show_popup(text: String, color: Color) -> void:
	if popup_tween != null and popup_tween.is_valid():
		popup_tween.kill()

	popup_label.text = text
	popup_label.modulate = Color(color.r, color.g, color.b, 1.0)
	popup_label.scale = Vector2(0.2, 0.2)
	popup_label.visible = true

	popup_tween = popup_label.create_tween()
	popup_tween.tween_property(popup_label, "scale", Vector2(1.25, 1.25), 0.18)
	popup_tween.tween_property(popup_label, "scale", Vector2(1.0, 1.0), 0.12)
	popup_tween.tween_interval(0.8)
	popup_tween.tween_property(popup_label, "modulate:a", 0.0, 0.3)


# ---------------------------------------------------------------
# HUD, MENU E UPGRADES
# ---------------------------------------------------------------
func _make_label(
	parent: Control,
	text: String,
	font_size: int,
	pos: Vector2,
	width: float,
	color: Color,
	align: int
) -> Label:
	var label := Label.new()
	label.text = text
	label.position = pos
	label.size = Vector2(width, float(font_size) * 1.55)
	label.horizontal_alignment = align as HorizontalAlignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	label.add_theme_constant_override("outline_size", 3)
	parent.add_child(label)
	return label


func _panel_style(bg: Color, border: Color, radius: int = 20) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.content_margin_left = 18.0
	style.content_margin_right = 18.0
	style.content_margin_top = 14.0
	style.content_margin_bottom = 14.0
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
	style.shadow_size = 12
	style.shadow_offset = Vector2(0.0, 5.0)
	return style


func _style_button(button: Button, color: Color, border: Color) -> void:
	var normal := _panel_style(color, border, 18)
	var hover := _panel_style(color.lightened(0.14), border.lightened(0.18), 18)
	var pressed := _panel_style(color.darkened(0.18), border, 18)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	button.add_theme_color_override("font_color", Color.WHITE)
	button.add_theme_color_override("font_hover_color", Color.WHITE)
	button.add_theme_color_override("font_pressed_color", Color(0.9, 0.95, 1.0))
	button.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.55))
	button.add_theme_constant_override("outline_size", 2)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(root)

	# HUD superior durante a partida
	var top_panel := PanelContainer.new()
	top_panel.position = Vector2(18.0, 18.0)
	top_panel.size = Vector2(684.0, 178.0)
	top_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.055, 0.105, 0.92), Color(0.18, 0.48, 0.78, 0.9), 22))
	top_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(top_panel)

	hud_level = _make_label(root, "", 22, Vector2(38.0, 30.0), 450.0, Color(0.78, 0.88, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	hud_count = _make_label(root, "", 38, Vector2(38.0, 68.0), 390.0, Color(0.25, 0.72, 1.0), HORIZONTAL_ALIGNMENT_LEFT)
	hud_enemy = _make_label(root, "", 19, Vector2(38.0, 119.0), 420.0, Color(1.0, 0.40, 0.40), HORIZONTAL_ALIGNMENT_LEFT)
	hud_coins = _make_label(root, "", 23, Vector2(440.0, 32.0), 235.0, Color(1.0, 0.82, 0.22), HORIZONTAL_ALIGNMENT_RIGHT)

	progress_bar = ProgressBar.new()
	progress_bar.position = Vector2(38.0, 164.0)
	progress_bar.size = Vector2(644.0, 13.0)
	progress_bar.max_value = 100.0
	progress_bar.show_percentage = false
	var progress_bg := StyleBoxFlat.new()
	progress_bg.bg_color = Color(0.07, 0.12, 0.20)
	progress_bg.set_corner_radius_all(8)
	progress_bar.add_theme_stylebox_override("background", progress_bg)
	var progress_fill := StyleBoxFlat.new()
	progress_fill.bg_color = Color(0.10, 0.72, 1.0)
	progress_fill.set_corner_radius_all(8)
	progress_bar.add_theme_stylebox_override("fill", progress_fill)
	root.add_child(progress_bar)

	hud_hint = _make_label(root, "", 17, Vector2(30.0, 205.0), 660.0, Color(0.92, 0.96, 1.0), HORIZONTAL_ALIGNMENT_CENTER)

	# Botão de arma no rodapé
	weapon_button = Button.new()
	weapon_button.position = Vector2(165.0, 1152.0)
	weapon_button.size = Vector2(390.0, 78.0)
	weapon_button.add_theme_font_size_override("font_size", 23)
	_style_button(weapon_button, Color(0.055, 0.20, 0.38), Color(0.12, 0.72, 1.0))
	weapon_button.pressed.connect(_cycle_weapon)
	root.add_child(weapon_button)

	# Mensagem de bônus / coleta
	popup_label = Label.new()
	popup_label.position = Vector2(10.0, 430.0)
	popup_label.size = Vector2(700.0, 100.0)
	popup_label.pivot_offset = Vector2(350.0, 50.0)
	popup_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	popup_label.add_theme_font_size_override("font_size", 54)
	popup_label.add_theme_color_override("font_outline_color", Color.BLACK)
	popup_label.add_theme_constant_override("outline_size", 7)
	popup_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup_label.visible = false
	root.add_child(popup_label)

	# Menu inicial com cartão central
	menu_root = Control.new()
	menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	menu_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(menu_root)

	var shade := ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.008, 0.018, 0.045, 0.64)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(shade)

	var menu_card := PanelContainer.new()
	menu_card.position = Vector2(34.0, 190.0)
	menu_card.size = Vector2(652.0, 860.0)
	menu_card.add_theme_stylebox_override("panel", _panel_style(Color(0.025, 0.055, 0.105, 0.96), Color(0.20, 0.58, 0.92), 30))
	menu_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu_root.add_child(menu_card)

	_make_label(menu_root, "CLN", 28, Vector2(0.0, 225.0), 720.0, Color(0.35, 0.78, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_make_label(menu_root, "ARMY EVOLUTION", 43, Vector2(0.0, 265.0), 720.0, Color(1.0, 0.84, 0.28), HORIZONTAL_ALIGNMENT_CENTER)
	menu_level = _make_label(menu_root, "", 23, Vector2(0.0, 335.0), 720.0, Color(0.88, 0.94, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	_make_label(menu_root, "MONTE SEU EXÉRCITO. DOMINE O CAMPO.", 16, Vector2(25.0, 390.0), 670.0, Color(0.58, 0.72, 0.88), HORIZONTAL_ALIGNMENT_CENTER)

	start_button = Button.new()
	start_button.text = "▶   JOGAR AGORA"
	start_button.position = Vector2(85.0, 690.0)
	start_button.size = Vector2(550.0, 100.0)
	start_button.add_theme_font_size_override("font_size", 31)
	_style_button(start_button, Color(0.04, 0.52, 0.25), Color(0.40, 1.0, 0.56))
	start_button.pressed.connect(_start_run)
	menu_root.add_child(start_button)

	_make_label(menu_root, "MELHORIAS DO EXÉRCITO", 22, Vector2(0.0, 825.0), 720.0, Color(0.95, 0.97, 1.0), HORIZONTAL_ALIGNMENT_CENTER)
	var kinds: Array[String] = ["troops", "dmg", "rate"]
	var names: Array[String] = ["REFORÇOS", "PODER", "CADÊNCIA"]
	var icons: Array[String] = ["✚", "✦", "⚡"]
	var accents: Array[Color] = [Color(0.10, 0.48, 0.90), Color(0.68, 0.24, 0.85), Color(0.05, 0.62, 0.58)]

	for i in range(3):
		var b := Button.new()
		b.position = Vector2(30.0 + float(i) * 222.0, 875.0)
		b.size = Vector2(208.0, 145.0)
		b.add_theme_font_size_override("font_size", 19)
		_style_button(b, Color(0.045, 0.105, 0.19), accents[i])
		b.text = "%s\n%s\nNV. 0\n50 MOEDAS" % [icons[i], names[i]]
		b.pressed.connect(_buy_upgrade.bind(kinds[i]))
		menu_root.add_child(b)
		up_buttons.append(b)

	# Resultado de fase
	result_panel = PanelContainer.new()
	result_panel.set_anchors_preset(Control.PRESET_CENTER)
	result_panel.position = Vector2(-270.0, -190.0)
	result_panel.size = Vector2(540.0, 380.0)
	result_panel.visible = false
	result_panel.add_theme_stylebox_override("panel", _panel_style(Color(0.018, 0.045, 0.09, 0.98), Color(0.25, 0.70, 1.0), 28))
	root.add_child(result_panel)

	var panel_box := VBoxContainer.new()
	panel_box.alignment = BoxContainer.ALIGNMENT_CENTER
	panel_box.add_theme_constant_override("separation", 20)
	result_panel.add_child(panel_box)

	result_label = Label.new()
	result_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	result_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	result_label.add_theme_font_size_override("font_size", 30)
	result_label.add_theme_color_override("font_color", Color.WHITE)
	panel_box.add_child(result_label)

	continue_button = Button.new()
	continue_button.text = "PRÓXIMA FASE  ➜"
	continue_button.custom_minimum_size = Vector2(400.0, 68.0)
	continue_button.add_theme_font_size_override("font_size", 23)
	_style_button(continue_button, Color(0.04, 0.50, 0.25), Color(0.35, 1.0, 0.55))
	continue_button.pressed.connect(_setup_level)
	panel_box.add_child(continue_button)

	retry_button = Button.new()
	retry_button.text = "TENTAR NOVAMENTE"
	retry_button.custom_minimum_size = Vector2(400.0, 68.0)
	retry_button.add_theme_font_size_override("font_size", 23)
	_style_button(retry_button, Color(0.48, 0.09, 0.12), Color(1.0, 0.35, 0.35))
	retry_button.pressed.connect(_setup_level)
	panel_box.add_child(retry_button)


func _cycle_weapon() -> void:
	_set_weapon(weapon_idx + 1)


func _update_hud() -> void:
	var t: Dictionary = _theme()

	hud_level.text = "FASE %02d   •   %s" % [level, str(t["name"])]
	hud_count.text = "⚔  %d SOLDADOS" % army_count
	hud_enemy.text = "ALVO: %d INIMIGOS" % enemy_count
	hud_coins.text = "●  %d" % (coins + coins_run)
	weapon_button.text = "ARMA EQUIPADA   %s   ▾" % str(WEAPONS[weapon_idx]["name"])
	menu_level.text = "FASE %d   •   %s     |     ● %d MOEDAS" % [level, str(t["name"]), coins]

	var names: Array[String] = ["REFORÇOS", "PODER", "CADÊNCIA"]
	var icons: Array[String] = ["✚", "✦", "⚡"]
	var lvls: Array[int] = [up_troops, up_dmg, up_rate]

	for i in range(up_buttons.size()):
		up_buttons[i].text = "%s\n%s\nNÍVEL %d\n%d MOEDAS" % [icons[i], names[i], lvls[i], _upgrade_cost(lvls[i])]

	army_label.text = str(army_count)
	enemy_label.text = str(enemy_count)


func _start_battle() -> void:
	game_state = "battle"

	battle_timer = 0.0
	enemy_shoot_timer = 0.0
	pop_timer = 0.0

	enemy_root.visible = true

	_clear_fx()

	hud_hint.text = "BATALHA FINAL! DESTRUA OS BOSSES"

	army_root.position.z = -progress
	enemy_root.position = Vector3(0.0, 0.0, enemy_z)

	_refresh_army()
	_refresh_enemy()


func _update_battle(delta: float) -> void:
	battle_timer += delta

	_animate_squad(soldiers, run_clock, 0.35)
	_animate_squad(enemies, run_clock + 0.7, 0.35)

	army_root.position.x = move_toward(army_root.position.x, 0.0, 6.0 * delta)

	var gap: float = army_root.position.z - enemy_root.position.z

	if gap > 8.0:
		army_root.position.z -= minf(9.0 * delta, gap - 8.0)

	enemy_shoot_timer -= delta

	if enemy_shoot_timer <= 0.0:
		enemy_shoot_timer = 0.07
		_enemy_shoot()
		_enemy_shoot()

	pop_timer += delta

	if pop_timer >= 0.6:
		pop_timer = 0.0

		if enemy_lost_pop > 0:
			_spawn_pop(
				enemy_root.position + Vector3(0.0, enemy_label.position.y + 1.0, -6.5),
				"-%d" % enemy_lost_pop,
				Color(1.0, 0.9, 0.3),
				90
			)
			enemy_lost_pop = 0

		if army_lost_pop > 0:
			_spawn_pop(
				army_root.position + Vector3(0.0, 4.0, 0.0),
				"-%d" % army_lost_pop,
				Color(1.0, 0.35, 0.35),
				80
			)
			army_lost_pop = 0

	if army_count <= 0 or enemy_count <= 0 or battle_timer >= 30.0:
		if enemy_count <= 0:
			_explode(enemy_root.position + Vector3(0.0, 3.0, -6.5), 0, 40)
			shake = 1.0

		var win: bool = army_count > 0 and (enemy_count <= 0 or army_count > enemy_count)
		_finish_run(win)


func _finish_run(win: bool) -> void:
	if game_state == "result":
		return

	game_state = "result"

	var bonus: int = 0

	if win:
		bonus = 30 + level * 15

	var gained: int = coins_run + bonus

	coins += gained
	coins_run = 0

	if win:
		level += 1

	_save_game()

	result_panel.visible = true

	if win:
		result_label.text = "VITÓRIA!\nMoedas ganhas: %d" % gained
	else:
		result_label.text = "DERROTA!\nMoedas ganhas: %d" % gained

	continue_button.visible = win
	retry_button.visible = not win

	hud_hint.text = "FIM DA FASE"
	_update_hud()
