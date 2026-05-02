extends Area2D
class_name Fish

signal left_screen(fish: Fish)

@export var base_radius: float = 43.0
@export var design: Resource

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
var _default_body_texture: Texture2D
var _tail_pivot: Node2D = null
var _tail: Polygon2D = null
var _top_fin_pivot: Node2D = null
var _top_fin: Polygon2D = null
var _bottom_fin_pivot: Node2D = null
var _bottom_fin: Polygon2D = null
var _pattern_layer: Node2D = null

@onready var _visual: Node2D = $Visual
@onready var _body: Sprite2D = $Visual/Body

func _ready() -> void:
	_default_body_texture = _body.texture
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
	_update_swim_parts()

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
	var bob_amplitude := float(_get_design_value("bob_amplitude", 4.0))
	var bob_frequency := float(_get_design_value("bob_frequency", 6.0))
	return sin(_age * bob_frequency + _bob_seed) * bob_amplitude


func _get_visual_rotation() -> float:
	var body_amplitude := float(_get_design_value("body_amplitude", 0.035))
	var swim_frequency := float(_get_design_value("swim_frequency", 6.0))
	return sin(_age * swim_frequency + _bob_seed) * body_amplitude


func _get_visual_pulse() -> float:
	var pulse_amplitude := float(_get_design_value("pulse_amplitude", 0.0))
	var pulse_frequency := float(_get_design_value("pulse_frequency", 4.0))
	return 1.0 + sin(_age * pulse_frequency + _bob_seed) * pulse_amplitude


func _get_body_color() -> Color:
	if design != null:
		return _get_design_value("primary_color", _get_fallback_body_color()) as Color

	return _get_fallback_body_color()


func _get_fallback_body_color() -> Color:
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
	_ensure_design_parts()
	_apply_design()


func _ensure_design_parts() -> void:
	if _tail_pivot != null:
		return

	_body.z_index = 2

	_tail_pivot = Node2D.new()
	_tail_pivot.name = "TailPivot"
	_tail_pivot.z_index = 1
	_visual.add_child(_tail_pivot)

	_tail = Polygon2D.new()
	_tail.name = "Tail"
	_tail.polygon = PackedVector2Array([
		Vector2(4.0, -24.0),
		Vector2(-40.0, 0.0),
		Vector2(4.0, 24.0),
	])
	_tail_pivot.add_child(_tail)

	_top_fin_pivot = Node2D.new()
	_top_fin_pivot.name = "TopFinPivot"
	_top_fin_pivot.z_index = 1
	_visual.add_child(_top_fin_pivot)

	_top_fin = Polygon2D.new()
	_top_fin.name = "TopFin"
	_top_fin.polygon = PackedVector2Array([
		Vector2(-18.0, 0.0),
		Vector2(6.0, -24.0),
		Vector2(20.0, 2.0),
	])
	_top_fin_pivot.add_child(_top_fin)

	_bottom_fin_pivot = Node2D.new()
	_bottom_fin_pivot.name = "BottomFinPivot"
	_bottom_fin_pivot.z_index = 1
	_visual.add_child(_bottom_fin_pivot)

	_bottom_fin = Polygon2D.new()
	_bottom_fin.name = "BottomFin"
	_bottom_fin.polygon = PackedVector2Array([
		Vector2(-14.0, 0.0),
		Vector2(12.0, 20.0),
		Vector2(22.0, -2.0),
	])
	_bottom_fin_pivot.add_child(_bottom_fin)

	_pattern_layer = Node2D.new()
	_pattern_layer.name = "Pattern"
	_pattern_layer.z_index = 3
	_visual.add_child(_pattern_layer)


func _apply_design() -> void:
	var body_texture: Texture2D = _get_design_value("body_texture", null)
	_body.texture = body_texture if body_texture != null else _default_body_texture
	_body.modulate = _get_body_color()
	_body.scale = _get_design_value("body_scale", Vector2.ONE)
	_body.position = _get_design_value("body_offset", Vector2.ZERO)

	var accent_color := _get_design_value("accent_color", _body.modulate.darkened(0.12)) as Color
	var fin_color := _get_design_value("fin_color", _body.modulate.lightened(0.16)) as Color

	_tail_pivot.position = _get_design_value("tail_position", Vector2(-54.0, 0.0))
	_tail.scale = _get_design_value("tail_scale", Vector2.ONE)
	_tail.color = accent_color

	_top_fin_pivot.position = _get_design_value("top_fin_position", Vector2(-4.0, -25.0))
	_top_fin.scale = _get_design_value("top_fin_scale", Vector2.ONE)
	_top_fin.color = fin_color

	_bottom_fin_pivot.position = _get_design_value("bottom_fin_position", Vector2(8.0, 24.0))
	_bottom_fin.scale = _get_design_value("bottom_fin_scale", Vector2.ONE)
	_bottom_fin.color = fin_color

	_pattern_layer.position = _body.position
	_pattern_layer.scale = _body.scale
	_rebuild_pattern()


func _update_swim_parts() -> void:
	if _tail_pivot == null:
		return

	var phase := _age * float(_get_design_value("swim_frequency", 6.0)) + _bob_seed
	var tail_amplitude := float(_get_design_value("tail_amplitude", 0.16))
	var fin_amplitude := float(_get_design_value("fin_amplitude", 0.07))
	var fin_lag := float(_get_design_value("fin_lag", 0.65))

	_tail_pivot.rotation = sin(phase) * tail_amplitude
	_top_fin_pivot.rotation = sin(phase - fin_lag) * fin_amplitude
	_bottom_fin_pivot.rotation = -sin(phase - fin_lag) * fin_amplitude


func _rebuild_pattern() -> void:
	for child in _pattern_layer.get_children():
		_pattern_layer.remove_child(child)
		child.queue_free()

	var pattern := str(_get_design_value("pattern", "none"))
	var pattern_color := _get_design_value("pattern_color", Color(1.0, 1.0, 1.0, 0.56)) as Color
	var pattern_count := clampi(int(_get_design_value("pattern_count", 2)), 0, 5)

	match pattern:
		"stripes":
			_add_stripes(pattern_count, pattern_color, true)
		"bars":
			_add_stripes(pattern_count, pattern_color, false)
		"spots":
			_add_spots(pattern_count, pattern_color)
		"glow":
			_add_glow(pattern_color)
		"countershade":
			_add_countershade(pattern_color)


func _add_stripes(count: int, color: Color, diagonal: bool) -> void:
	var stripe_count := maxi(1, count)
	var spacing := 68.0 / maxf(1.0, float(stripe_count - 1))
	for index in range(stripe_count):
		var x := -34.0 + spacing * index
		var stripe := Line2D.new()
		stripe.name = "Stripe%d" % index
		stripe.width = 5.5
		stripe.default_color = color
		if diagonal:
			stripe.points = PackedVector2Array([Vector2(x - 8.0, -28.0), Vector2(x + 10.0, 28.0)])
		else:
			stripe.points = PackedVector2Array([Vector2(x, -30.0), Vector2(x, 30.0)])
		_pattern_layer.add_child(stripe)


func _add_spots(count: int, color: Color) -> void:
	var spots := [
		Vector2(-28.0, -12.0),
		Vector2(-6.0, 13.0),
		Vector2(18.0, -8.0),
		Vector2(38.0, 12.0),
		Vector2(-42.0, 13.0),
	]
	for index in range(mini(count, spots.size())):
		var spot := Polygon2D.new()
		spot.name = "Spot%d" % index
		spot.position = spots[index]
		spot.polygon = _circle_polygon(6.5, 14)
		spot.color = color
		_pattern_layer.add_child(spot)


func _add_glow(color: Color) -> void:
	var glow := Polygon2D.new()
	glow.name = "Glow"
	glow.scale = Vector2(1.16, 0.66)
	glow.polygon = _circle_polygon(52.0, 24)
	glow.color = color
	_pattern_layer.add_child(glow)


func _add_countershade(color: Color) -> void:
	var shade := Polygon2D.new()
	shade.name = "Countershade"
	shade.polygon = PackedVector2Array([
		Vector2(-58.0, -25.0),
		Vector2(58.0, -20.0),
		Vector2(48.0, -2.0),
		Vector2(-52.0, 2.0),
	])
	shade.color = color
	_pattern_layer.add_child(shade)


func _circle_polygon(radius: float, segments: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(segments):
		var angle := TAU * float(index) / float(segments)
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points


func _get_design_value(property: String, fallback: Variant) -> Variant:
	if design == null:
		return fallback

	var value: Variant = design.get(property)
	return fallback if value == null else value
