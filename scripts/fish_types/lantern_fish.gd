extends Fish
class_name LanternFish


func _speed_multiplier() -> float:
	return 0.94


func _score_multiplier() -> float:
	return 1.25


func _get_motion_delta(delta: float) -> Vector2:
	var glow_drift := Vector2(0.0, sin(_age * 2.8 + _bob_seed) * 52.0)
	return (drift * speed + glow_drift) * delta
