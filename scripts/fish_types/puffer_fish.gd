extends Fish
class_name PufferFish


func _speed_multiplier() -> float:
	return 0.72


func _score_multiplier() -> float:
	return 1.35


func _move(delta: float) -> void:
	var push := 0.48 + absf(sin(_age * 2.0 + _bob_seed)) * 0.72
	position += drift * speed * push * delta
