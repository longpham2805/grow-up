extends Fish
class_name AngelFish


func _speed_multiplier() -> float:
	return 0.86


func _score_multiplier() -> float:
	return 1.18


func _get_motion_delta(delta: float) -> Vector2:
	var side := Vector2(-drift.y, drift.x)
	var glide := side * sin(_age * 2.5 + _bob_seed) * 42.0
	return (drift * speed + glide) * delta
