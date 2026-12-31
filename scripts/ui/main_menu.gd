class_name MainMenu
extends Control

## Start screen with the total star count.

signal play_pressed
signal levels_pressed
signal settings_pressed
signal quit_pressed

@onready var _play_button: Button = %PlayButton
@onready var _stars_label: Label = %StarsLabel


func _ready() -> void:
	_play_button.pressed.connect(play_pressed.emit)
	(%LevelsButton as Button).pressed.connect(levels_pressed.emit)
	(%SettingsButton as Button).pressed.connect(settings_pressed.emit)
	(%QuitButton as Button).pressed.connect(quit_pressed.emit)


func open(progress: Progress) -> void:
	_stars_label.text = "Sterne: %d von %d" % [progress.get_total_stars(), progress.level_ids.size() * LevelResult.MAX_STARS]
	show()
	focus()


func focus() -> void:
	_play_button.grab_focus()
