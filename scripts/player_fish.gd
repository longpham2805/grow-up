extends Area2D
class_name PlayerFish

@export var base_radius: float = 43.0
@export var swim_speed: float = 760.0
@export var starting_size: float = 1.0

var size_value: float = 1.0
var target_position: Vector2 = Vector2.ZERO
var alive: bool = true
var controls_enabled: bool = true

var _dragging: bool = false
var _wiggle_time: float = 0.0

@onready var _visual: Node2D = $Visual
@onready var _body: Sprite2D = $Visual/Body

func _ready() -> void:
	reset_to(position)


func reset_to(spawn_position: Vector2) -> void:
	alive = true
	controls_enabled = true
	_dragging = false
	size_value = starting_size
	position = spawn_position
	target_position = spawn_position
	show()
	_update_size()


func set_controls_enabled(enabled: bool) -> void:
	controls_enabled = enabled
	if not controls_enabled:
		_dragging = false
		target_position = position


func grow(amount: float) -> void:
	size_value = min(size_value + amount, 2.4)
	_update_size()


func get_radius() -> float:
	return base_radius * size_value


func _input(event: InputEvent) -> void:
	if not alive or not controls_enabled:
		return

	if event is InputEventScreenTouch:
		_dragging = event.pressed
		if event.pressed:
			target_position = event.position
	elif event is InputEventScreenDrag:
		target_position = event.position
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
		if event.pressed:
			target_position = event.position
	elif event is InputEventMouseMotion and _dragging and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		target_position = event.position


func _physics_process(delta: float) -> void:
	if not alive or not controls_enabled:
		return

	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_dragging = true
		target_position = get_global_mouse_position()

	var margin := get_radius() * 0.55
	var viewport_size := get_viewport_rect().size
	target_position.x = clampf(target_position.x, margin, viewport_size.x - margin)
	target_position.y = clampf(target_position.y, margin, viewport_size.y - margin)

	var previous_position := position
	position = position.move_toward(target_position, swim_speed * delta)
	var velocity := position - previous_position

	_wiggle_time += delta
	_visual.rotation = sin(_wiggle_time * 8.0) * 0.035
	if absf(velocity.x) > 0.2:
		_visual.scale.x = signf(velocity.x)


func die() -> void:
	alive = false
	_dragging = false


func _update_size() -> void:
	scale = Vector2.ONE * size_value
	var heat := clampf((size_value - 1.0) / 1.4, 0.0, 1.0)
	_body.modulate = Color(0.1, 0.84 - heat * 0.24, 0.95 - heat * 0.55, 1.0)
