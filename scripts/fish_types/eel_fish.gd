extends Fish
class_name EelFish

var _slither_sign: float = 1.0


func _after_setup() -> void:
	_slither_sign = -1.0 if randf() < 0.5 else 1.0


func _speed_multiplier() -> float:
	return 1.08


func _score_multiplier() -> float:
	return 1.2


func _get_motion_delta(delta: float) -> Vector2:
	var side := Vector2(-drift.y, drift.x)
	var slither := side * sin(_age * 8.8 + _bob_seed) * 74.0 * _slither_sign
	return (drift * speed + slither) * delta


func _get_visual_rotation() -> float:
	return sin(_age * 8.8 + _bob_seed) * 0.10


func _get_body_color() -> Color:
	return Color(0.43, 0.42, 0.88, 1.0)
