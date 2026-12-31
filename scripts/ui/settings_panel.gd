class_name SettingsPanel
extends Control

## Overlay for volume and fullscreen; every change applies at once and is saved on closing.

signal closed

var _settings: GameSettings

@onready var _music_slider: HSlider = %MusicSlider
@onready var _sfx_slider: HSlider = %SfxSlider
@onready var _fullscreen_check: CheckButton = %FullscreenCheck


func _ready() -> void:
	# The panel also opens from the pause menu.
	process_mode = Node.PROCESS_MODE_ALWAYS
	_music_slider.value_changed.connect(_on_music_changed)
	_sfx_slider.value_changed.connect(_on_sfx_changed)
	_sfx_slider.drag_ended.connect(func(_changed: bool) -> void: SoundBoard.play(&"goal"))
	_fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	ScreenModeController.screen_mode_changed.connect(_on_screen_mode_changed)
	(%CloseButton as Button).pressed.connect(close)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()


func setup(settings: GameSettings) -> void:
	_settings = settings


func open() -> void:
	_music_slider.set_value_no_signal(_settings.music_volume)
	_sfx_slider.set_value_no_signal(_settings.sfx_volume)
	_fullscreen_check.set_pressed_no_signal(_settings.is_fullscreen)
	show()
	_music_slider.grab_focus()


func close() -> void:
	hide()
	_settings.save()
	closed.emit()


func _on_music_changed(value: float) -> void:
	_settings.music_volume = value
	_settings.apply_volume()


func _on_sfx_changed(value: float) -> void:
	_settings.sfx_volume = value
	_settings.apply_volume()


func _on_fullscreen_toggled(enabled: bool) -> void:
	ScreenModeController.set_fullscreen(enabled)


## Also follows F11, which works outside of this panel.
func _on_screen_mode_changed(enabled: bool) -> void:
	if _settings == null:
		return
	_settings.is_fullscreen = enabled
	_settings.save()
	_fullscreen_check.set_pressed_no_signal(enabled)
