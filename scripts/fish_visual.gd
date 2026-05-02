extends RefCounted

var _visual: Node2D = null
var _body: Sprite2D = null
var _default_body_texture: Texture2D = null
var _tail_pivot: Node2D = null
var _tail: Polygon2D = null
var _top_fin_pivot: Node2D = null
var _top_fin: Polygon2D = null
var _bottom_fin_pivot: Node2D = null
var _bottom_fin: Polygon2D = null
var _pattern_layer: Node2D = null
var _animated_sprite: AnimatedSprite2D = null


static func get_design_value(design: Resource, property: String, fallback: Variant) -> Variant:
	if design == null:
		return fallback

	var value: Variant = design.get(property)
	return fallback if value == null else value


func bind(visual: Node2D, body: Sprite2D) -> void:
	_visual = visual
	_body = body
	_default_body_texture = _body.texture
	_ensure_parts()


func apply_design(design: Resource, primary_color: Color) -> void:
	if _visual == null or _body == null:
		return

	_ensure_parts()

	var sprite_frames := get_design_value(design, "sprite_frames", null) as SpriteFrames
	if sprite_frames != null:
		_apply_animated_sprite(design, sprite_frames)
		return

	_set_procedural_visible(true)
	_animated_sprite.hide()
	_animated_sprite.stop()

	var body_texture: Texture2D = get_design_value(design, "body_texture", null)
	_body.texture = body_texture if body_texture != null else _default_body_texture
	_body.modulate = primary_color
	_body.scale = get_design_value(design, "body_scale", Vector2.ONE)
	_body.position = get_design_value(design, "body_offset", Vector2.ZERO)

	var accent_color := get_design_value(design, "accent_color", primary_color.darkened(0.12)) as Color
	var fin_color := get_design_value(design, "fin_color", primary_color.lightened(0.16)) as Color

	_tail_pivot.position = get_design_value(design, "tail_position", Vector2(-54.0, 0.0))
	_tail.scale = get_design_value(design, "tail_scale", Vector2.ONE)
	_tail.color = accent_color

	_top_fin_pivot.position = get_design_value(design, "top_fin_position", Vector2(-4.0, -25.0))
	_top_fin.scale = get_design_value(design, "top_fin_scale", Vector2.ONE)
	_top_fin.color = fin_color

	_bottom_fin_pivot.position = get_design_value(design, "bottom_fin_position", Vector2(8.0, 24.0))
	_bottom_fin.scale = get_design_value(design, "bottom_fin_scale", Vector2.ONE)
	_bottom_fin.color = fin_color

	_pattern_layer.position = _body.position
	_pattern_layer.scale = _body.scale
	_rebuild_pattern(design)


func animate(design: Resource, age: float, seed: float) -> void:
	if get_design_value(design, "sprite_frames", null) != null:
		return

	if _tail_pivot == null:
		return

	var phase := age * float(get_design_value(design, "swim_frequency", 6.0)) + seed
	var tail_amplitude := float(get_design_value(design, "tail_amplitude", 0.16))
	var fin_amplitude := float(get_design_value(design, "fin_amplitude", 0.07))
	var fin_lag := float(get_design_value(design, "fin_lag", 0.65))

	_tail_pivot.rotation = sin(phase) * tail_amplitude
	_top_fin_pivot.rotation = sin(phase - fin_lag) * fin_amplitude
	_bottom_fin_pivot.rotation = -sin(phase - fin_lag) * fin_amplitude


func _ensure_parts() -> void:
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

	_animated_sprite = AnimatedSprite2D.new()
	_animated_sprite.name = "AnimatedBody"
	_animated_sprite.z_index = 4
	_animated_sprite.hide()
	_visual.add_child(_animated_sprite)


func _apply_animated_sprite(design: Resource, sprite_frames: SpriteFrames) -> void:
	_set_procedural_visible(false)

	_animated_sprite.sprite_frames = sprite_frames
	var animation := str(get_design_value(design, "sprite_animation", "swim"))
	if sprite_frames.has_animation(animation):
		_animated_sprite.animation = animation
	_animated_sprite.position = get_design_value(design, "sprite_offset", Vector2.ZERO)
	_animated_sprite.scale = get_design_value(design, "sprite_scale", Vector2.ONE)
	_animated_sprite.speed_scale = float(get_design_value(design, "sprite_speed_scale", 1.0))
	_animated_sprite.modulate = Color.WHITE
	_animated_sprite.show()
	if not _animated_sprite.is_playing():
		_animated_sprite.play()


func _set_procedural_visible(is_visible: bool) -> void:
	_body.visible = is_visible
	_tail_pivot.visible = is_visible
	_top_fin_pivot.visible = is_visible
	_bottom_fin_pivot.visible = is_visible
	_pattern_layer.visible = is_visible


func _rebuild_pattern(design: Resource) -> void:
	for child in _pattern_layer.get_children():
		_pattern_layer.remove_child(child)
		child.queue_free()

	var pattern := str(get_design_value(design, "pattern", "none"))
	var pattern_color := get_design_value(design, "pattern_color", Color(1.0, 1.0, 1.0, 0.56)) as Color
	var pattern_count := clampi(int(get_design_value(design, "pattern_count", 2)), 0, 5)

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
