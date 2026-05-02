extends Fish
class_name ClownFish

var _zigzag_sign: float = 1.0


func _after_setup() -> void:
	_zigzag_sign = -1.0 if randf() < 0.5 else 1.0


func _score_multiplier() -> float:
	return 1.05


func _get_motion_delta(delta: float) -> Vector2:
	var side := Vector2(-drift.y, drift.x)
	var weave := side * sin(_age * 7.4 + _bob_seed) * 86.0 * _zigzag_sign
	return (drift * speed + weave) * delta


func _get_visual_rotation() -> float:
	return sin(_age * 7.4 + _bob_seed) * 0.08


func _get_body_color() -> Color:
	return Color(1.0, 0.48, 0.18, 1.0)
