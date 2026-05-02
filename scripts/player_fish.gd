extends Area2D
class_name PlayerFish

const FishVisual = preload("res://scripts/fish_visual.gd")

@export var base_radius: float = 43.0
@export var swim_speed: float = 760.0
@export var starting_size: float = 1.0
@export var design: Resource

var size_value: float = 1.0
var target_position: Vector2 = Vector2.ZERO
var alive: bool = true
var controls_enabled: bool = true

var _dragging: bool = false
var _wiggle_time: float = 0.0
var _swim_seed: float = 0.0
var _visual_facing: float = 1.0
var _fish_visual = FishVisual.new()

@onready var _visual: Node2D = $Visual
@onready var _body: Sprite2D = $Visual/Body

func _ready() -> void:
	_swim_seed = randf() * TAU
	_fish_visual.bind(_visual, _body)
	reset_to(position)


func reset_to(spawn_position: Vector2) -> void:
	alive = true
	controls_enabled = true
	_dragging = false
	_wiggle_time = 0.0
	_visual_facing = 1.0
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
	var swim_frequency := float(FishVisual.get_design_value(design, "swim_frequency", 8.0))
	var body_amplitude := float(FishVisual.get_design_value(design, "body_amplitude", 0.035))
	var pulse_amplitude := float(FishVisual.get_design_value(design, "pulse_amplitude", 0.0))
	var pulse_frequency := float(FishVisual.get_design_value(design, "pulse_frequency", 4.0))
	var pulse := 1.0 + sin(_wiggle_time * pulse_frequency + _swim_seed) * pulse_amplitude

	_visual.rotation = sin(_wiggle_time * swim_frequency + _swim_seed) * body_amplitude
	_fish_visual.animate(design, _wiggle_time, _swim_seed)
	if absf(velocity.x) > 0.2:
		_visual_facing = signf(velocity.x)
	_visual.scale = Vector2(_visual_facing * pulse, pulse)


func die() -> void:
	alive = false
	_dragging = false


func _update_size() -> void:
	scale = Vector2.ONE * size_value
	_fish_visual.apply_design(design, _get_body_color())


func _get_body_color() -> Color:
	var heat := clampf((size_value - 1.0) / 1.4, 0.0, 1.0)
	if design != null:
		var base_color := FishVisual.get_design_value(design, "primary_color", Color(0.1, 0.84, 0.95, 1.0)) as Color
		return base_color.lerp(Color(1.0, 0.72, 0.96, 1.0), heat * 0.24)

	return Color(0.1, 0.84 - heat * 0.24, 0.95 - heat * 0.55, 1.0)
