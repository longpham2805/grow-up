extends Fish
class_name LionFish


func _speed_multiplier() -> float:
	return 0.82


func _score_multiplier() -> float:
	return 1.3


func _get_motion_delta(delta: float) -> Vector2:
	var side := Vector2(-drift.y, drift.x)
	var fan := side * sin(_age * 4.6 + _bob_seed) * 92.0
	return (drift * speed + fan) * delta


func _get_visual_rotation() -> float:
	return sin(_age * 4.6 + _bob_seed) * 0.07


func _get_body_color() -> Color:
	return Color(1.0, 0.34, 0.42, 1.0)
