extends Fish
class_name PufferFish


func _speed_multiplier() -> float:
	return 0.72


func _score_multiplier() -> float:
	return 1.35


func _move(delta: float) -> void:
	var push := 0.48 + absf(sin(_age * 2.0 + _bob_seed)) * 0.72
	position += drift * speed * push * delta


func _get_visual_pulse() -> float:
	return 1.0 + sin(_age * 4.0 + _bob_seed) * 0.10


func _get_body_color() -> Color:
	return Color(0.95, 0.87, 0.34, 1.0)
