extends Node2D
class_name GameScreen

signal pause_requested
signal game_over(score: int)

@export var player_scene: PackedScene
@export var fish_scene: PackedScene

const SPAWN_MARGIN := 96.0
const FISH_TYPE_SCENES := {
	"minnow": preload("res://scenes/fish_types/MinnowFish.tscn"),
	"clownfish": preload("res://scenes/fish_types/ClownFish.tscn"),
	"tang": preload("res://scenes/fish_types/TangFish.tscn"),
	"angelfish": preload("res://scenes/fish_types/AngelFish.tscn"),
	"puffer": preload("res://scenes/fish_types/PufferFish.tscn"),
	"lantern": preload("res://scenes/fish_types/LanternFish.tscn"),
	"eel": preload("res://scenes/fish_types/EelFish.tscn"),
	"lionfish": preload("res://scenes/fish_types/LionFish.tscn"),
	"barracuda": preload("res://scenes/fish_types/BarracudaFish.tscn"),
	"shark": preload("res://scenes/fish_types/SharkFish.tscn"),
}

var _levels: Array[Dictionary] = [
	{
		"name": "Tide Pool",
		"hint": "Tide Pool: small fish, gentle current.",
		"target_score": 35,
		"water_color": Color(0.055, 0.55, 0.73, 1.0),
		"light_color": Color(0.33, 0.83, 0.91, 0.38),
		"deep_color": Color(0.018, 0.27, 0.45, 0.34),
		"food_size_min": 0.42,
		"food_size_cap": 0.95,
		"food_player_gap": 0.14,
		"food_interval_base": 1.15,
		"food_interval_floor": 0.56,
		"food_interval_time": 0.010,
		"food_interval_score": 0.004,
		"food_speed_min": 85.0,
		"food_speed_max": 135.0,
		"food_speed_time": 1.25,
		"food_color": Color(0.98, 0.82, 0.26, 1.0),
		"food_types": ["minnow", "clownfish", "tang"],
		"hazard_delay": 8.0,
		"hazard_interval_base": 5.4,
		"hazard_interval_floor": 3.1,
		"hazard_interval_time": 0.012,
		"hazard_size_min": 0.20,
		"hazard_size_max": 0.55,
		"hazard_size_cap": 2.45,
		"hazard_speed_min": 95.0,
		"hazard_speed_max": 145.0,
		"hazard_speed_time": 0.90,
		"hazard_color": Color(1.0, 0.29, 0.25, 1.0),
		"hazard_types": ["lionfish", "barracuda"],
	},
	{
		"name": "Coral Reef",
		"hint": "Coral Reef: faster fish weave through bright water.",
		"target_score": 90,
		"water_color": Color(0.02, 0.49, 0.62, 1.0),
		"light_color": Color(0.42, 0.92, 0.86, 0.36),
		"deep_color": Color(0.00, 0.24, 0.40, 0.42),
		"food_size_min": 0.48,
		"food_size_cap": 1.15,
		"food_player_gap": 0.12,
		"food_interval_base": 1.00,
		"food_interval_floor": 0.50,
		"food_interval_time": 0.012,
		"food_interval_score": 0.0045,
		"food_speed_min": 100.0,
		"food_speed_max": 160.0,
		"food_speed_time": 1.45,
		"food_color": Color(0.46, 0.93, 0.54, 1.0),
		"food_types": ["clownfish", "tang", "angelfish", "puffer"],
		"hazard_delay": 5.5,
		"hazard_interval_base": 4.8,
		"hazard_interval_floor": 2.55,
		"hazard_interval_time": 0.015,
		"hazard_size_min": 0.22,
		"hazard_size_max": 0.68,
		"hazard_size_cap": 2.55,
		"hazard_speed_min": 112.0,
		"hazard_speed_max": 170.0,
		"hazard_speed_time": 1.00,
		"hazard_color": Color(1.0, 0.42, 0.22, 1.0),
		"hazard_types": ["lionfish", "barracuda", "eel"],
	},
	{
		"name": "Kelp Forest",
		"hint": "Kelp Forest: larger meals, tighter dodges.",
		"target_score": 160,
		"water_color": Color(0.045, 0.35, 0.40, 1.0),
		"light_color": Color(0.48, 0.76, 0.46, 0.30),
		"deep_color": Color(0.015, 0.18, 0.19, 0.52),
		"food_size_min": 0.56,
		"food_size_cap": 1.42,
		"food_player_gap": 0.10,
		"food_interval_base": 0.90,
		"food_interval_floor": 0.44,
		"food_interval_time": 0.014,
		"food_interval_score": 0.005,
		"food_speed_min": 115.0,
		"food_speed_max": 180.0,
		"food_speed_time": 1.60,
		"food_color": Color(0.80, 0.94, 0.28, 1.0),
		"food_types": ["tang", "angelfish", "lantern", "puffer"],
		"hazard_delay": 4.2,
		"hazard_interval_base": 4.15,
		"hazard_interval_floor": 2.20,
		"hazard_interval_time": 0.018,
		"hazard_size_min": 0.24,
		"hazard_size_max": 0.78,
		"hazard_size_cap": 2.65,
		"hazard_speed_min": 130.0,
		"hazard_speed_max": 190.0,
		"hazard_speed_time": 1.08,
		"hazard_color": Color(0.82, 0.32, 0.95, 1.0),
		"hazard_types": ["eel", "barracuda", "shark"],
	},
	{
		"name": "Open Current",
		"hint": "Open Current: speed becomes the real enemy.",
		"target_score": 260,
		"water_color": Color(0.045, 0.22, 0.54, 1.0),
		"light_color": Color(0.33, 0.61, 0.96, 0.28),
		"deep_color": Color(0.01, 0.08, 0.26, 0.58),
		"food_size_min": 0.66,
		"food_size_cap": 1.70,
		"food_player_gap": 0.08,
		"food_interval_base": 0.80,
		"food_interval_floor": 0.38,
		"food_interval_time": 0.016,
		"food_interval_score": 0.0055,
		"food_speed_min": 135.0,
		"food_speed_max": 205.0,
		"food_speed_time": 1.75,
		"food_color": Color(0.98, 0.52, 0.91, 1.0),
		"food_types": ["lantern", "angelfish", "puffer", "clownfish"],
		"hazard_delay": 3.2,
		"hazard_interval_base": 3.55,
		"hazard_interval_floor": 1.90,
		"hazard_interval_time": 0.021,
		"hazard_size_min": 0.26,
		"hazard_size_max": 0.88,
		"hazard_size_cap": 2.80,
		"hazard_speed_min": 150.0,
		"hazard_speed_max": 220.0,
		"hazard_speed_time": 1.16,
		"hazard_color": Color(1.0, 0.62, 0.18, 1.0),
		"hazard_types": ["barracuda", "shark", "eel", "lionfish"],
	},
	{
		"name": "Abyss Run",
		"hint": "Abyss Run: final waters, huge hazards.",
		"target_score": 400,
		"water_color": Color(0.025, 0.08, 0.20, 1.0),
		"light_color": Color(0.28, 0.31, 0.72, 0.24),
		"deep_color": Color(0.0, 0.015, 0.06, 0.70),
		"food_size_min": 0.78,
		"food_size_cap": 1.95,
		"food_player_gap": 0.06,
		"food_interval_base": 0.72,
		"food_interval_floor": 0.34,
		"food_interval_time": 0.018,
		"food_interval_score": 0.006,
		"food_speed_min": 155.0,
		"food_speed_max": 235.0,
		"food_speed_time": 1.90,
		"food_color": Color(0.35, 0.88, 1.0, 1.0),
		"food_types": ["lantern", "puffer", "tang"],
		"hazard_delay": 2.4,
		"hazard_interval_base": 3.05,
		"hazard_interval_floor": 1.70,
		"hazard_interval_time": 0.024,
		"hazard_size_min": 0.30,
		"hazard_size_max": 1.00,
		"hazard_size_cap": 2.95,
		"hazard_speed_min": 170.0,
		"hazard_speed_max": 250.0,
		"hazard_speed_time": 1.25,
		"hazard_color": Color(1.0, 0.18, 0.48, 1.0),
		"hazard_types": ["shark", "eel", "barracuda"],
	},
]

var _rng := RandomNumberGenerator.new()
var _settings: Dictionary = {
	"show_hints": true,
	"drag_sensitivity": 1.0,
}
var _player: PlayerFish
var _player_base_swim_speed := 760.0
var _score: int = 0
var _growth_level: int = 1
var _level_index: int = 0
var _level_elapsed: float = 0.0
var _level_start_score: int = 0
var _elapsed: float = 0.0
var _food_timer: float = 0.0
var _hazard_timer: float = 5.0
var _game_over: bool = false
var _paused: bool = false
var _final_goal_reached: bool = false

@onready var _water: ColorRect = $Water
@onready var _light_band: ColorRect = $LightBandTop
@onready var _deep_band: ColorRect = $DeepBandBottom
@onready var _playfield: Node2D = $Playfield
@onready var _hud = $GameHud

func _ready() -> void:
	_rng.randomize()
	get_viewport().size_changed.connect(_resize_background)
	_hud.pause_requested.connect(_on_pause_requested)
	_resize_background()
	start_game()


func set_settings(settings: Dictionary) -> void:
	_settings = settings.duplicate()
	if is_node_ready():
		_apply_settings()


func restart_game() -> void:
	start_game()


func set_game_paused(paused: bool) -> void:
	_paused = paused
	if not is_node_ready():
		return

	_set_playfield_active(not _paused and not _game_over)
	if is_instance_valid(_player):
		_player.set_controls_enabled(not _paused and not _game_over)


func start_game() -> void:
	for child in _playfield.get_children():
		_playfield.remove_child(child)
		child.queue_free()

	var viewport_size := get_viewport_rect().size
	_player = player_scene.instantiate() as PlayerFish
	_playfield.add_child(_player)
	_player.reset_to(Vector2(viewport_size.x * 0.5, viewport_size.y * 0.58))
	_player_base_swim_speed = _player.swim_speed

	_score = 0
	_growth_level = 1
	_elapsed = 0.0
	_final_goal_reached = false
	_game_over = false
	_paused = false
	_set_playfield_active(true)
	_enter_level(0)
	_apply_settings()
	_update_hud()


func _process(delta: float) -> void:
	if _paused or _game_over or not is_instance_valid(_player):
		return

	_elapsed += delta
	_level_elapsed += delta
	_food_timer -= delta
	_hazard_timer -= delta

	if _food_timer <= 0.0:
		_spawn_food()
		_food_timer = _next_food_interval()

	if _hazard_timer <= 0.0:
		_spawn_hazard()
		_hazard_timer = _next_hazard_interval()

	_check_collisions()
	if _game_over:
		return

	_update_growth_level()
	_check_level_progress()
	_update_hud()


func _spawn_food() -> void:
	var level := _current_level()
	var min_food_size := float(level["food_size_min"])
	var max_food_size := minf(_player.size_value - float(level["food_player_gap"]), float(level["food_size_cap"]))
	max_food_size = maxf(min_food_size, max_food_size)
	var food_size := _rng.randf_range(min_food_size, max_food_size)
	var points := maxi(1, roundi(food_size * 10.0))
	var speed := _rng.randf_range(
		float(level["food_speed_min"]),
		float(level["food_speed_max"]) + _level_elapsed * float(level["food_speed_time"])
	)
	_spawn_fish(food_size, points, false, speed, level["food_color"], level.get("food_types", []))


func _spawn_hazard() -> void:
	var level := _current_level()
	var min_hazard_size := _player.size_value + float(level["hazard_size_min"])
	var max_hazard_size := minf(_player.size_value + float(level["hazard_size_max"]), float(level["hazard_size_cap"]))
	max_hazard_size = maxf(min_hazard_size, max_hazard_size)
	var hazard_size := _rng.randf_range(min_hazard_size, max_hazard_size)
	var speed := _rng.randf_range(
		float(level["hazard_speed_min"]),
		float(level["hazard_speed_max"]) + _level_elapsed * float(level["hazard_speed_time"])
	)
	_spawn_fish(hazard_size, maxi(4, roundi(hazard_size * 16.0)), true, speed, level["hazard_color"], level.get("hazard_types", []))


func _spawn_fish(fish_size: float, points: int, danger: bool, speed: float, body_color: Color, type_pool: Array = []) -> void:
	var viewport_size := get_viewport_rect().size
	var spawn_data := _pick_edge_spawn(viewport_size)
	var selected_scene := _pick_fish_scene(type_pool)
	var fish := selected_scene.instantiate() as Fish
	if fish == null:
		return

	fish.setup(spawn_data["position"], spawn_data["direction"], fish_size, points, danger, speed, body_color, _player)
	_playfield.add_child(fish)


func _pick_fish_scene(type_pool: Array) -> PackedScene:
	if type_pool.is_empty():
		return fish_scene

	var type_name := str(type_pool[_rng.randi_range(0, type_pool.size() - 1)])
	var selected_scene: PackedScene = FISH_TYPE_SCENES.get(type_name, fish_scene)
	return selected_scene


func _pick_edge_spawn(viewport_size: Vector2) -> Dictionary:
	var spawn_position := Vector2.ZERO
	var destination := Vector2.ZERO
	for attempt in range(10):
		var side := _rng.randi_range(0, 3)
		match side:
			0:
				spawn_position = Vector2(-SPAWN_MARGIN, _rng.randf_range(120.0, viewport_size.y - 120.0))
			1:
				spawn_position = Vector2(viewport_size.x + SPAWN_MARGIN, _rng.randf_range(120.0, viewport_size.y - 120.0))
			2:
				spawn_position = Vector2(_rng.randf_range(60.0, viewport_size.x - 60.0), -SPAWN_MARGIN)
			_:
				spawn_position = Vector2(_rng.randf_range(60.0, viewport_size.x - 60.0), viewport_size.y + SPAWN_MARGIN)

		destination = Vector2(
			_rng.randf_range(viewport_size.x * 0.16, viewport_size.x * 0.84),
			_rng.randf_range(viewport_size.y * 0.12, viewport_size.y * 0.88)
		)

		if not is_instance_valid(_player) or spawn_position.distance_to(_player.position) > 260.0 or attempt == 9:
			break

	return {
		"position": spawn_position,
		"direction": (destination - spawn_position).normalized()
	}


func _check_collisions() -> void:
	for child in _playfield.get_children():
		if child.is_queued_for_deletion():
			continue

		var fish := child as Fish
		if fish == null or not is_instance_valid(fish):
			continue

		var eat_distance := _player.get_radius() * 0.78 + fish.get_radius() * 0.68
		if _player.position.distance_to(fish.position) > eat_distance:
			continue

		if _player.size_value >= fish.fish_size * 0.95:
			_eat_fish(fish)
		else:
			_end_game()
			return


func _eat_fish(fish: Fish) -> void:
	_score += fish.score_value
	_player.grow(0.03 + fish.fish_size * 0.035)
	fish.queue_free()


func _end_game() -> void:
	_game_over = true
	_set_playfield_active(false)
	_player.die()
	_hud.set_hint_visible(false)
	game_over.emit(_score)


func _enter_level(index: int) -> void:
	_level_index = clampi(index, 0, _levels.size() - 1)
	_level_elapsed = 0.0
	_level_start_score = _score
	_food_timer = 0.25
	_hazard_timer = float(_current_level()["hazard_delay"])
	_clear_fish()
	_apply_level_environment()
	_hud.set_hint_text(str(_current_level()["hint"]))
	_update_hud()


func _check_level_progress() -> void:
	var target_score := int(_current_level()["target_score"])
	if _level_index < _levels.size() - 1 and _score >= target_score:
		_enter_level(_level_index + 1)
	elif _level_index == _levels.size() - 1 and _score >= target_score:
		_final_goal_reached = true


func _update_growth_level() -> void:
	_growth_level = 1 + floori((_player.size_value - 1.0) / 0.22)


func _current_level() -> Dictionary:
	return _levels[_level_index]


func _next_food_interval() -> float:
	var level := _current_level()
	var level_score := maxi(0, _score - _level_start_score)
	return maxf(
		float(level["food_interval_floor"]),
		float(level["food_interval_base"]) - _level_elapsed * float(level["food_interval_time"]) - float(level_score) * float(level["food_interval_score"])
	)


func _next_hazard_interval() -> float:
	var level := _current_level()
	return maxf(
		float(level["hazard_interval_floor"]),
		float(level["hazard_interval_base"]) - _level_elapsed * float(level["hazard_interval_time"])
	)


func _clear_fish() -> void:
	for child in _playfield.get_children():
		if child == _player:
			continue
		child.queue_free()


func _apply_level_environment() -> void:
	var level := _current_level()
	_water.color = level["water_color"]
	_light_band.color = level["light_color"]
	_deep_band.color = level["deep_color"]


func _update_hud() -> void:
	_hud.set_stats(_score, _growth_level)
	var level_number := _level_index + 1
	var target_score := int(_current_level()["target_score"])
	var goal_text := ""
	if _final_goal_reached:
		goal_text = "All levels cleared - keep growing"
	elif _level_index == _levels.size() - 1:
		goal_text = "Final goal: Score %d" % target_score
	else:
		goal_text = "Goal: Score %d for Level %d" % [target_score, level_number + 1]
	_hud.set_level(level_number, str(_current_level()["name"]), goal_text)


func _resize_background() -> void:
	var viewport_size := get_viewport_rect().size
	_water.size = viewport_size
	_light_band.size = Vector2(viewport_size.x, viewport_size.y * 0.18)
	_deep_band.position = Vector2(0.0, viewport_size.y * 0.74)
	_deep_band.size = Vector2(viewport_size.x, viewport_size.y * 0.26)


func _apply_settings() -> void:
	_hud.set_hint_visible(bool(_settings.get("show_hints", true)) and not _game_over)
	if is_instance_valid(_player):
		_player.swim_speed = _player_base_swim_speed * float(_settings.get("drag_sensitivity", 1.0))
		_player.set_controls_enabled(not _paused and not _game_over)


func _set_playfield_active(active: bool) -> void:
	_playfield.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED


func _on_pause_requested() -> void:
	if _game_over:
		return

	pause_requested.emit()
