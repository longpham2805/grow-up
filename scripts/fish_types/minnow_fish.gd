extends Fish
class_name MinnowFish


func _speed_multiplier() -> float:
	return 1.16


func _score_multiplier() -> float:
	return 0.8


func _get_bob_offset() -> float:
	return sin(_age * 9.0 + _bob_seed) * 2.0


func _get_body_color() -> Color:
	return Color(0.98, 0.82, 0.24, 1.0)
