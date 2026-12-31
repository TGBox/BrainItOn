extends SceneTree

## Headless test of the way through menus, game and save file. Run with --fixed-fps 120.

const SAVE_PATH: String = "user://test_flow.cfg"
const SETTINGS_PATH: String = "user://test_settings.cfg"

var _failed: int = 0
var _passed: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	DirAccess.remove_absolute(SAVE_PATH)
	DirAccess.remove_absolute(SETTINGS_PATH)
	var main: Node = await _start_game()
	var menu: Control = main.get_node("Menus/MainMenu") as Control
	var select: Control = main.get_node("Menus/LevelSelect") as Control
	var game: Node = main.get_node("GameView")
	_check(menu.visible and not select.visible and _get_level(game) == null, "Spiel beginnt im Hauptmenü")

	_press(menu, "LevelsButton")
	var grid: Node = select.get_node("%Grid")
	_check(select.visible and not _is_locked(grid, 1) and _is_locked(grid, 2), "Level 3 ist am Anfang gesperrt")
	(grid.get_child(0) as Button).pressed.emit()
	_check(_get_level(game) != null and not select.visible, "Auswahl startet das Level")

	await _press_key(KEY_ESCAPE)
	var elapsed: float = _get_level(game).elapsed
	_check(paused and (game.get_node("%PausePanel") as Control).visible, "Esc pausiert")
	await _press_key(KEY_R)
	_check(not paused and _get_level(game) != null, "Neustart beendet die Pause")
	_check(elapsed == 0.0, "Zeit steht vor dem ersten Strich")

	await _press_key(KEY_ESCAPE)
	_press(game, "SettingsButton")
	var settings: Control = main.get_node("Overlay/SettingsPanel") as Control
	_check(settings.visible and paused, "Einstellungen öffnen sich in der Pause")
	(settings.get_node("%MusicSlider") as HSlider).value = 0.25
	_check(is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index(&"Music")), 0.25), "Regler ändert die Musiklautstärke")
	await _press_key(KEY_ESCAPE)
	_check(not settings.visible and paused, "Esc schließt nur die Einstellungen")
	_press(game, "PauseSelectButton")
	_check(not paused and select.visible and _get_level(game) == null, "Aus der Pause zur Levelauswahl")
	await _press_key(KEY_ESCAPE)
	_check(menu.visible and not paused, "Esc führt zurück ins Hauptmenü")

	_press(menu, "PlayButton")
	await _wait(0.1)
	var controller: DrawController = _get_level(game).get_node("DrawController") as DrawController
	controller.begin_stroke(Vector2(455.0, 270.0))
	controller.extend_stroke(Vector2(495.0, 330.0))
	controller.end_stroke()
	await _wait(10.0)
	_check((game.get_node("%ResultPanel") as Control).visible, "Ergebnistafel erscheint")
	await _press_key(KEY_ESCAPE)
	_check(not paused, "Nach dem Lösen gibt es keine Pause")
	_press(game, "NextButton")
	_check(_get_level(game).name == &"Level02", "Weiter zum nächsten Level")

	main.free()
	main = await _start_game()
	_press(main.get_node("Menus/MainMenu"), "LevelsButton")
	grid = main.get_node("Menus/LevelSelect").get_node("%Grid")
	_check(not _is_locked(grid, 2), "Fortschritt übersteht einen Neustart")
	_check(grid.get_child_count() == 50, "Die Auswahl zeigt 50 Level")
	var stored: GameSettings = GameSettings.new(SETTINGS_PATH)
	stored.load_file()
	_check(is_equal_approx(stored.music_volume, 0.25), "Einstellungen überstehen einen Neustart")
	main.free()
	DirAccess.remove_absolute(SETTINGS_PATH)
	DirAccess.remove_absolute(SAVE_PATH)
	print("Ergebnis: %d bestanden, %d fehlgeschlagen" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _start_game() -> Node:
	var main: Node = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	main.set("save_path", SAVE_PATH)
	main.set("settings_path", SETTINGS_PATH)
	root.add_child(main)
	await process_frame
	return main


func _check(ok: bool, message: String) -> void:
	if ok:
		_passed += 1
		print("[OK] %s" % message)
	else:
		_failed += 1
		push_error("[FEHLER] %s" % message)


func _wait(seconds: float) -> void:
	for i: int in int(seconds * Engine.physics_ticks_per_second):
		await physics_frame


func _press(screen: Node, button_name: String) -> void:
	(screen.get_node("%" + button_name) as Button).pressed.emit()


func _press_key(key: Key) -> void:
	for is_pressed: bool in [true, false]:
		var event: InputEventKey = InputEventKey.new()
		event.keycode = key
		event.physical_keycode = key
		event.pressed = is_pressed
		Input.parse_input_event(event)
		await process_frame


func _is_locked(grid: Node, index: int) -> bool:
	return (grid.get_child(index) as Button).disabled


func _get_level(game: Node) -> Level:
	for child: Node in game.get_children():
		if child is Level:
			return child
	return null
