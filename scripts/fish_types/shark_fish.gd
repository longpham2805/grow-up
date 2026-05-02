extends Fish
class_name SharkFish


func _speed_multiplier() -> float:
	return 0.96


func _score_multiplier() -> float:
	return 1.5


func _move(delta: float) -> void:
	if is_instance_valid(_target):
		var desired := (_target.global_position - global_position).normalized()
		if desired != Vector2.ZERO:
			drift = drift.lerp(desired, minf(1.0, delta * 0.72)).normalized()
	position += drift * speed * delta


func _get_visual_rotation() -> float:
	return sin(_age * 2.6 + _bob_seed) * 0.025


func _get_body_color() -> Color:
	return Color(0.38, 0.48, 0.56, 1.0)
