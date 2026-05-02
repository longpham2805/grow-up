extends CanvasLayer
class_name GameHud

signal pause_requested

@onready var _score_label: Label = %ScoreLabel
@onready var _size_label: Label = %SizeLabel
@onready var _hint_label: Label = %HintLabel

func set_stats(score: int, level: int) -> void:
	_score_label.text = "Score %d" % score
	_size_label.text = "Size %d" % level


func set_hint_visible(visible: bool) -> void:
	_hint_label.visible = visible


func _on_pause_pressed() -> void:
	pause_requested.emit()
