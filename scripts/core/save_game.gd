class_name SaveGame
extends RefCounted

## Reads and writes the progress file below user://.

const DEFAULT_PATH: String = "user://progress.cfg"
const SECTION: String = "stars"

var _path: String


func _init(path: String = DEFAULT_PATH) -> void:
	_path = path


## Fills the progress from disk; an unreadable file is kept as a .bak copy.
func load_into(progress: Progress) -> void:
	if not FileAccess.file_exists(_path):
		return
	var file: ConfigFile = ConfigFile.new()
	var error: Error = file.load(_path)
	if error != OK:
		push_warning("Spielstand ist nicht lesbar (%s), es wird neu begonnen." % error_string(error))
		DirAccess.copy_absolute(_path, _path + ".bak")
		return
	for level_id: String in progress.level_ids:
		var stars: Variant = file.get_value(SECTION, level_id, 0)
		if stars is int:
			progress.record(level_id, stars)


func save(progress: Progress) -> void:
	var file: ConfigFile = ConfigFile.new()
	# Keeps entries of levels that are not part of this version.
	file.load(_path)
	for level_id: String in progress.level_ids:
		if progress.get_stars(level_id) > 0:
			file.set_value(SECTION, level_id, progress.get_stars(level_id))
	var error: Error = file.save(_path)
	if error != OK:
		push_warning("Spielstand konnte nicht gespeichert werden: %s" % error_string(error))
