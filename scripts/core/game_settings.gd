class_name GameSettings
extends RefCounted

## Volume and window settings stored below user://.

const DEFAULT_PATH: String = "user://settings.cfg"
const SECTION: String = "settings"

var music_volume: float = 0.5
var sfx_volume: float = 0.8
var is_fullscreen: bool = false

var _path: String


func _init(path: String = DEFAULT_PATH) -> void:
	_path = path


## Keeps the defaults for a missing file and for values of the wrong type.
func load_file() -> void:
	var file: ConfigFile = ConfigFile.new()
	if not FileAccess.file_exists(_path) or file.load(_path) != OK:
		return
	music_volume = _read_volume(file, "music_volume", music_volume)
	sfx_volume = _read_volume(file, "sfx_volume", sfx_volume)
	var fullscreen: Variant = file.get_value(SECTION, "fullscreen", is_fullscreen)
	if fullscreen is bool:
		is_fullscreen = fullscreen


func save() -> void:
	var file: ConfigFile = ConfigFile.new()
	file.set_value(SECTION, "music_volume", music_volume)
	file.set_value(SECTION, "sfx_volume", sfx_volume)
	file.set_value(SECTION, "fullscreen", is_fullscreen)
	var error: Error = file.save(_path)
	if error != OK:
		push_warning("Einstellungen konnten nicht gespeichert werden: %s" % error_string(error))


func apply_volume() -> void:
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(&"Music"), music_volume)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(&"Sfx"), sfx_volume)


func _read_volume(file: ConfigFile, key: String, fallback: float) -> float:
	var value: Variant = file.get_value(SECTION, key, fallback)
	return clampf(value, 0.0, 1.0) if value is float or value is int else fallback
