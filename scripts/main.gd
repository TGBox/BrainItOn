extends Node

## Switches between menu, level selection and game and saves the progress.

@export var levels: Array[PackedScene] = []
@export var save_path: String = SaveGame.DEFAULT_PATH
@export var settings_path: String = GameSettings.DEFAULT_PATH

var _progress: Progress
var _save_game: SaveGame
var _level_index: int = 0

@onready var _main_menu: MainMenu = $Menus/MainMenu
@onready var _level_select: LevelSelect = $Menus/LevelSelect
@onready var _settings_panel: SettingsPanel = $Overlay/SettingsPanel
@onready var _game_view: GameView = $GameView


func _ready() -> void:
	var level_ids: Array[String] = []
	for level: PackedScene in levels:
		level_ids.append(level.resource_path.get_file().get_basename())
	_progress = Progress.new(level_ids)
	_save_game = SaveGame.new(save_path)
	_save_game.load_into(_progress)

	var settings: GameSettings = GameSettings.new(settings_path)
	settings.load_file()
	settings.apply_volume()
	if settings.is_fullscreen:
		ScreenModeController.set_fullscreen(true)
	_settings_panel.setup(settings)

	_main_menu.play_pressed.connect(_on_play_pressed)
	_main_menu.levels_pressed.connect(_open_level_select)
	_main_menu.settings_pressed.connect(_settings_panel.open)
	_main_menu.quit_pressed.connect(get_tree().quit)
	_level_select.level_selected.connect(_open_level)
	_level_select.back_pressed.connect(_open_main_menu)
	_game_view.level_completed.connect(_on_level_completed)
	_game_view.next_requested.connect(_on_next_requested)
	_game_view.select_requested.connect(_open_level_select)
	_game_view.settings_requested.connect(_settings_panel.open)
	_settings_panel.closed.connect(_on_settings_closed)
	_open_main_menu()


func _open_main_menu() -> void:
	_level_select.hide()
	_game_view.close()
	_main_menu.open(_progress)


func _open_level_select() -> void:
	_main_menu.hide()
	_game_view.close()
	_level_select.open(_progress)


func _open_level(index: int) -> void:
	if not _progress.is_unlocked(index):
		return
	_level_index = index
	_main_menu.hide()
	_level_select.hide()
	_game_view.open(levels[index], index + 1)


func _on_settings_closed() -> void:
	if _main_menu.visible:
		_main_menu.focus()
	else:
		_game_view.focus_pause_menu()


func _on_play_pressed() -> void:
	_open_level(_progress.get_next_index())


func _on_next_requested() -> void:
	_open_level(_level_index + 1)


func _on_level_completed(result: LevelResult) -> void:
	if _progress.record(_progress.level_ids[_level_index], result.get_stars()):
		_save_game.save(_progress)
	_game_view.show_next_button(_progress.is_unlocked(_level_index + 1))
