extends Control
class_name GameOverScreen

signal restart_requested
signal main_menu_requested

var _score := 0

@onready var _final_score_label: Label = %FinalScoreLabel

func _ready() -> void:
	_sync_score_label()


func set_score(score: int) -> void:
	_score = score
	if is_node_ready():
		_sync_score_label()


func _sync_score_label() -> void:
	_final_score_label.text = "Score %d" % _score


func _on_retry_pressed() -> void:
	restart_requested.emit()


func _on_main_menu_pressed() -> void:
	main_menu_requested.emit()
