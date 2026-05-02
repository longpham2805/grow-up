extends Control
class_name MainMenuScreen

signal play_requested
signal settings_requested
signal how_to_play_requested

func _on_play_pressed() -> void:
	play_requested.emit()


func _on_settings_pressed() -> void:
	settings_requested.emit()


func _on_how_to_play_pressed() -> void:
	how_to_play_requested.emit()
