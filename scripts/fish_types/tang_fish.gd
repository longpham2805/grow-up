extends Fish
class_name TangFish


func _speed_multiplier() -> float:
	return 1.04


func _get_motion_delta(delta: float) -> Vector2:
	var side := Vector2(-drift.y, drift.x)
	var current := side * cos(_age * 3.8 + _bob_seed) * 58.0
	return (drift * speed + current) * delta


func _get_visual_rotation() -> float:
	return sin(_age * 4.2 + _bob_seed) * 0.04


func _get_body_color() -> Color:
	return Color(0.28, 0.72, 1.0, 1.0)
