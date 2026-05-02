extends Area2D
class_name Fish

signal left_screen(fish: Fish)

@export var base_radius: float = 43.0

var fish_size: float = 0.6
var score_value: int = 1
var is_danger: bool = false
var speed: float = 140.0
var drift: Vector2 = Vector2.LEFT
var body_color: Color = Color(0.0, 0.0, 0.0, 0.0)

var _age: float = 0.0
var _bob_seed: float = 0.0
var _target: Node2D = null
var _visual_facing: float = 1.0

@onready var _visual: Node2D = $Visual
@onready var _body: Sprite2D = $Visual/Body

func _ready() -> void:
	_bob_seed = randf() * TAU
	_after_setup()
	_update_visual()


func setup(spawn_position: Vector2, direction: Vector2, new_size: float, points: int, danger: bool, new_speed: float, new_body_color: Color = Color(0.0, 0.0, 0.0, 0.0), target_node: Node2D = null) -> void:
	position = spawn_position
	drift = direction.normalized()
	if drift == Vector2.ZERO:
		drift = Vector2.LEFT
	fish_size = new_size
	is_danger = danger
	score_value = maxi(1, roundi(points * _score_multiplier()))
	speed = new_speed * _speed_multiplier()
	body_color = new_body_color
	_target = target_node
	_age = 0.0
	_after_setup()
	if is_node_ready():
		_update_visual()


func get_radius() -> float:
	return base_radius * fish_size


func _process(delta: float) -> void:
	_age += delta
	var previous_position := position
	_move(delta)
	_animate(delta, position - previous_position)

	var viewport_size := get_viewport_rect().size
	var margin := 220.0
	if position.x < -margin or position.x > viewport_size.x + margin or position.y < -margin or position.y > viewport_size.y + margin:
		left_screen.emit(self)
		queue_free()


func _after_setup() -> void:
	pass


func _move(delta: float) -> void:
	position += _get_motion_delta(delta)


func _get_motion_delta(delta: float) -> Vector2:
	return drift * speed * delta


func _animate(_delta: float, velocity: Vector2) -> void:
	_visual.position.y = _get_bob_offset()
	_visual.rotation = _get_visual_rotation()

	var facing_source := velocity if velocity.length_squared() > 0.01 else drift
	if absf(facing_source.x) > 0.01:
		_visual_facing = -signf(facing_source.x)

	var pulse := _get_visual_pulse()
	_visual.scale = Vector2(_visual_facing * pulse, pulse)


func _speed_multiplier() -> float:
	return 1.0


func _score_multiplier() -> float:
	return 1.0


func _get_bob_offset() -> float:
	return sin(Time.get_ticks_msec() * 0.006 + _bob_seed) * 4.0


func _get_visual_rotation() -> float:
	return 0.0


func _get_visual_pulse() -> float:
	return 1.0


func _get_body_color() -> Color:
	if body_color.a > 0.0:
		return body_color
	if is_danger:
		return Color(1.0, 0.29, 0.25, 1.0)
	if fish_size < 0.7:
		return Color(0.98, 0.82, 0.26, 1.0)
	if fish_size < 1.05:
		return Color(0.46, 0.93, 0.54, 1.0)
	return Color(0.98, 0.52, 0.91, 1.0)


func _update_visual() -> void:
	scale = Vector2.ONE * fish_size
	_body.modulate = _get_body_color()
