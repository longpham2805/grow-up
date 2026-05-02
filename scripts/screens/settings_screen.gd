extends Control
class_name SettingsScreen

signal settings_changed(settings: Dictionary)
signal back_requested

var _settings: Dictionary = {
	"show_hints": true,
	"drag_sensitivity": 1.0,
}
var _syncing_controls := false

@onready var _show_hints_check_box: CheckBox = %ShowHintsCheckBox
@onready var _drag_slider: HSlider = %DragSlider
@onready var _drag_value_label: Label = %DragValueLabel

func _ready() -> void:
	_apply_settings_to_controls()


func set_settings(settings: Dictionary) -> void:
	_settings = settings.duplicate()
	if is_node_ready():
		_apply_settings_to_controls()


func _apply_settings_to_controls() -> void:
	_syncing_controls = true
	_show_hints_check_box.button_pressed = bool(_settings.get("show_hints", true))
	_drag_slider.value = float(_settings.get("drag_sensitivity", 1.0))
	_syncing_controls = false
	_sync_drag_value_label()


func _sync_drag_value_label() -> void:
	_drag_value_label.text = "%d%%" % roundi(_drag_slider.value * 100.0)


func _emit_settings_changed() -> void:
	settings_changed.emit(_settings.duplicate())


func _on_show_hints_toggled(button_pressed: bool) -> void:
	if _syncing_controls:
		return

	_settings["show_hints"] = button_pressed
	_emit_settings_changed()


func _on_drag_slider_value_changed(value: float) -> void:
	if _syncing_controls:
		return

	_settings["drag_sensitivity"] = value
	_sync_drag_value_label()
	_emit_settings_changed()


func _on_back_pressed() -> void:
	back_requested.emit()
