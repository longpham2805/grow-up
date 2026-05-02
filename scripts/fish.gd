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

var _bob_seed: float = 0.0

@onready var _visual: Node2D = $Visual
@onready var _body: Sprite2D = $Visual/Body

func _ready() -> void:
	_bob_seed = randf() * TAU
	_update_visual()


func setup(spawn_position: Vector2, direction: Vector2, new_size: float, points: int, danger: bool, new_speed: float, new_body_color: Color = Color(0.0, 0.0, 0.0, 0.0)) -> void:
	position = spawn_position
	drift = direction.normalized()
	if drift == Vector2.ZERO:
		drift = Vector2.LEFT
	fish_size = new_size
	score_value = points
	is_danger = danger
	speed = new_speed
	body_color = new_body_color
	if is_node_ready():
		_update_visual()


func get_radius() -> float:
	return base_radius * fish_size


func _process(delta: float) -> void:
	position += drift * speed * delta
	_visual.position.y = sin(Time.get_ticks_msec() * 0.006 + _bob_seed) * 4.0
	if drift.x != 0.0:
		_visual.scale.x = -signf(drift.x)

	var viewport_size := get_viewport_rect().size
	var margin := 220.0
	if position.x < -margin or position.x > viewport_size.x + margin or position.y < -margin or position.y > viewport_size.y + margin:
		left_screen.emit(self)
		queue_free()


func _update_visual() -> void:
	scale = Vector2.ONE * fish_size
	if body_color.a > 0.0:
		_body.modulate = body_color
	elif is_danger:
		_body.modulate = Color(1.0, 0.29, 0.25, 1.0)
	elif fish_size < 0.7:
		_body.modulate = Color(0.98, 0.82, 0.26, 1.0)
	elif fish_size < 1.05:
		_body.modulate = Color(0.46, 0.93, 0.54, 1.0)
	else:
		_body.modulate = Color(0.98, 0.52, 0.91, 1.0)
