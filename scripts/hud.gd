extends CanvasLayer
class_name HUD

signal restart_requested

@onready var _score_label: Label = %ScoreLabel
@onready var _size_label: Label = %SizeLabel
@onready var _hint_label: Label = %HintLabel
@onready var _game_over_overlay: Control = %GameOverOverlay
@onready var _final_score_label: Label = %FinalScoreLabel

func set_stats(score: int, level: int) -> void:
	_score_label.text = "Score %d" % score
	_size_label.text = "Size %d" % level


func show_game_over(score: int) -> void:
	_final_score_label.text = "Score %d" % score
	_hint_label.visible = false
	_game_over_overlay.visible = true


func hide_game_over() -> void:
	_hint_label.visible = true
	_game_over_overlay.visible = false


func _on_restart_pressed() -> void:
	restart_requested.emit()
