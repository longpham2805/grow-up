extends Fish
class_name BarracudaFish


func _speed_multiplier() -> float:
	return 1.22


func _score_multiplier() -> float:
	return 1.12


func _move(delta: float) -> void:
	var burst_window := fmod(_age + _bob_seed, 2.2)
	var burst := 1.85 if burst_window < 0.34 else 0.92
	position += drift * speed * burst * delta


func _get_bob_offset() -> float:
	return sin(_age * 10.0 + _bob_seed) * 1.8


func _get_body_color() -> Color:
	return Color(0.72, 0.88, 0.94, 1.0)
