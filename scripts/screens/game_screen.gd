extends Node2D
class_name GameScreen

signal pause_requested
signal game_over(score: int)

@export var player_scene: PackedScene
@export var fish_scene: PackedScene

const SPAWN_MARGIN := 96.0

var _rng := RandomNumberGenerator.new()
var _settings: Dictionary = {
	"show_hints": true,
	"drag_sensitivity": 1.0,
}
var _player: PlayerFish
var _player_base_swim_speed := 760.0
var _score: int = 0
var _level: int = 1
var _elapsed: float = 0.0
var _food_timer: float = 0.0
var _hazard_timer: float = 5.0
var _game_over: bool = false
var _paused: bool = false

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
	_level = 1
	_elapsed = 0.0
	_food_timer = 0.25
	_hazard_timer = 5.0
	_game_over = false
	_paused = false
	_set_playfield_active(true)
	_apply_settings()
	_hud.set_stats(_score, _level)


func _process(delta: float) -> void:
	if _paused or _game_over or not is_instance_valid(_player):
		return

	_elapsed += delta
	_food_timer -= delta
	_hazard_timer -= delta

	if _food_timer <= 0.0:
		_spawn_food()
		_food_timer = maxf(0.48, 1.15 - _elapsed * 0.012 - float(_score) * 0.006)

	if _elapsed > 7.0 and _hazard_timer <= 0.0:
		_spawn_hazard()
		_hazard_timer = maxf(1.75, 4.8 - _elapsed * 0.018)

	_check_collisions()
	_update_level()
	_hud.set_stats(_score, _level)


func _spawn_food() -> void:
	var max_food_size := maxf(0.46, _player.size_value - 0.14)
	var food_size := _rng.randf_range(0.42, minf(max_food_size, 1.45))
	var points := maxi(1, roundi(food_size * 10.0))
	var speed := _rng.randf_range(90.0, 145.0 + _elapsed * 1.6)
	_spawn_fish(food_size, points, false, speed)


func _spawn_hazard() -> void:
	var hazard_size := _rng.randf_range(_player.size_value + 0.18, minf(_player.size_value + 0.75, 2.65))
	var speed := _rng.randf_range(105.0, 175.0 + _elapsed * 1.15)
	_spawn_fish(hazard_size, maxi(4, roundi(hazard_size * 16.0)), true, speed)


func _spawn_fish(fish_size: float, points: int, danger: bool, speed: float) -> void:
	var viewport_size := get_viewport_rect().size
	var spawn_data := _pick_edge_spawn(viewport_size)
	var fish := fish_scene.instantiate() as Fish
	_playfield.add_child(fish)
	fish.setup(spawn_data["position"], spawn_data["direction"], fish_size, points, danger, speed)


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


func _update_level() -> void:
	_level = 1 + floori((_player.size_value - 1.0) / 0.22)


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
