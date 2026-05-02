extends Control
class_name App

@export var main_menu_scene: PackedScene
@export var game_screen_scene: PackedScene
@export var settings_screen_scene: PackedScene
@export var how_to_play_screen_scene: PackedScene
@export var pause_menu_scene: PackedScene
@export var game_over_scene: PackedScene

var _settings: Dictionary = {
	"show_hints": true,
	"drag_sensitivity": 1.0,
}

var _game_screen

@onready var _screen_root: Control = $ScreenRoot
@onready var _overlay_root: Control = $OverlayRoot

func _ready() -> void:
	_show_main_menu()


func _show_main_menu() -> void:
	_clear_overlays()
	_clear_screen()
	_game_screen = null

	var screen = main_menu_scene.instantiate()
	_screen_root.add_child(screen)

	screen.play_requested.connect(_show_game)
	screen.settings_requested.connect(_on_main_menu_settings_requested)
	screen.how_to_play_requested.connect(_show_how_to_play)


func _show_game() -> void:
	_clear_overlays()
	_clear_screen()

	var screen = game_screen_scene.instantiate()
	_screen_root.add_child(screen)
	_game_screen = screen

	screen.set_settings(_settings)
	screen.pause_requested.connect(_show_pause_menu)
	screen.game_over.connect(_show_game_over)


func _show_how_to_play() -> void:
	_clear_overlays()
	_clear_screen()
	_game_screen = null

	var screen = how_to_play_screen_scene.instantiate()
	_screen_root.add_child(screen)

	screen.back_requested.connect(_show_main_menu)


func _show_settings(return_target: StringName) -> void:
	var container := _screen_root
	if return_target == &"pause_menu":
		container = _overlay_root
		_clear_overlays()
	elif return_target == &"main_menu":
		_clear_overlays()
		_clear_screen()
		_game_screen = null

	var screen = settings_screen_scene.instantiate()
	container.add_child(screen)

	screen.set_settings(_settings)
	screen.settings_changed.connect(_on_settings_changed)
	screen.back_requested.connect(_on_settings_back_requested.bind(return_target))


func _show_pause_menu() -> void:
	if not is_instance_valid(_game_screen):
		_show_main_menu()
		return

	_game_screen.set_game_paused(true)
	_clear_overlays()

	var screen = pause_menu_scene.instantiate()
	_overlay_root.add_child(screen)

	screen.resume_requested.connect(_resume_game)
	screen.restart_requested.connect(_restart_game)
	screen.settings_requested.connect(_on_pause_settings_requested)
	screen.main_menu_requested.connect(_show_main_menu)


func _show_game_over(score: int) -> void:
	if is_instance_valid(_game_screen):
		_game_screen.set_game_paused(true)

	_clear_overlays()

	var screen = game_over_scene.instantiate()
	_overlay_root.add_child(screen)
	screen.set_score(score)

	screen.restart_requested.connect(_restart_game)
	screen.main_menu_requested.connect(_show_main_menu)


func _resume_game() -> void:
	_clear_overlays()
	if is_instance_valid(_game_screen):
		_game_screen.set_game_paused(false)


func _restart_game() -> void:
	_clear_overlays()
	if is_instance_valid(_game_screen):
		_game_screen.restart_game()
		_game_screen.set_settings(_settings)
		_game_screen.set_game_paused(false)
	else:
		_show_game()


func _on_main_menu_settings_requested() -> void:
	_show_settings(&"main_menu")


func _on_pause_settings_requested() -> void:
	_show_settings(&"pause_menu")


func _on_settings_changed(settings: Dictionary) -> void:
	_settings = settings.duplicate()
	if is_instance_valid(_game_screen):
		_game_screen.set_settings(_settings)


func _on_settings_back_requested(return_target: StringName) -> void:
	if return_target == &"pause_menu":
		_show_pause_menu()
	else:
		_show_main_menu()


func _clear_screen() -> void:
	_clear_container(_screen_root)


func _clear_overlays() -> void:
	_clear_container(_overlay_root)


func _clear_container(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()
