extends CanvasLayer
class_name GameHud

signal pause_requested

@onready var _score_label: Label = %ScoreLabel
@onready var _size_label: Label = %SizeLabel
@onready var _level_label: Label = %LevelLabel
@onready var _goal_label: Label = %GoalLabel
@onready var _hint_label: Label = %HintLabel

func set_stats(score: int, growth_level: int) -> void:
	_score_label.text = "Score %d" % score
	_size_label.text = "Size %d" % growth_level


func set_level(level_number: int, level_name: String, goal_text: String) -> void:
	_level_label.text = "Level %d: %s" % [level_number, level_name]
	_goal_label.text = goal_text


func set_hint_text(text: String) -> void:
	_hint_label.text = text


func set_hint_visible(visible: bool) -> void:
	_hint_label.visible = visible


func _on_pause_pressed() -> void:
	pause_requested.emit()
