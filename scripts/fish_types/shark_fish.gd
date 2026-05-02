extends Fish
class_name SharkFish


func _speed_multiplier() -> float:
	return 0.96


func _score_multiplier() -> float:
	return 1.5


func _move(delta: float) -> void:
	if is_instance_valid(_target):
		var desired := (_target.global_position - global_position).normalized()
		if desired != Vector2.ZERO:
			drift = drift.lerp(desired, minf(1.0, delta * 0.72)).normalized()
	position += drift * speed * delta
