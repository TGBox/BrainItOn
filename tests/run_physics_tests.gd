extends SceneTree

## Headless physics tests that need simulated frames. Run with --fixed-fps 120.

const LEVEL: PackedScene = preload("res://scenes/levels/level_01.tscn")
const TOUCH_LEVEL: PackedScene = preload("res://scenes/levels/level_02.tscn")
const PUSH_LEVEL: PackedScene = preload("res://scenes/levels/level_03.tscn")
const SEESAW_LEVEL: PackedScene = preload("res://scenes/levels/level_04.tscn")
const LID_LEVEL: PackedScene = preload("res://scenes/levels/level_05.tscn")

# Drops onto the left side of the ball and pushes it off the platform.
const SOLUTION: Array[Vector2] = [Vector2(455.0, 270.0), Vector2(495.0, 330.0)]

const LEVEL_COUNT: int = 15

# Waiting time before drawing, then one filled disc (center x, center y, radius) or line per stroke.
const LATER_SOLUTIONS: Dictionary[int, Array] = {
	6: [0.2, Vector3(438.0, 367.0, 30.0)],
	7: [0.2, Vector3(152.0, 126.0, 40.0)],
	8: [0.2, Vector3(260.0, 146.0, 40.0)],
	9: [2.47, Vector3(406.0, 184.0, 20.0)],
	10: [0.2, [Vector2(305.0, 270.0), Vector2(345.0, 330.0)], [Vector2(975.0, 270.0), Vector2(935.0, 330.0)]],
	11: [0.2, Vector3(290.0, 200.0, 30.0), Vector3(1178.0, 201.0, 40.0)],
	12: [0.2, Vector3(155.0, 169.0, 30.0)],
	13: [0.8, Vector3(353.0, 187.0, 40.0)],
	14: [0.2, Vector3(443.0, 189.0, 50.0)],
	15: [3.73, Vector3(419.0, 272.0, 40.0), Vector3(1144.0, 207.0, 50.0)],
}

var _failed: int = 0
var _passed: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await _test_shapes_come_to_rest()
	await _test_fast_ball_is_stopped()
	await _test_line_crosses_objects()
	await _test_line_follows_edge()
	await _test_loop_around_ball_edge()
	await _test_filling_adds_mass()
	await _test_stroke_joins_shapes()
	await _test_level_waits_without_input()
	await _test_level_is_solvable()
	await _test_touch_level_is_solvable()
	await _test_push_level_needs_a_heavy_shape()
	await _test_seesaw_level_needs_a_heavy_shape()
	await _test_lid_level_needs_timing()
	await _test_later_levels_are_solvable()
	await _test_unsolved_levels_stay_open()
	await _test_no_draw_zone_cuts_line()
	await _test_only_extending_strokes_count()
	await _test_many_shapes()
	print("Ergebnis: %d bestanden, %d fehlgeschlagen" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _check(ok: bool, message: String) -> void:
	if ok:
		_passed += 1
		print("[OK] %s" % message)
	else:
		_failed += 1
		push_error("[FEHLER] %s" % message)


func _seconds(duration: float) -> void:
	for i: int in int(duration * Engine.physics_ticks_per_second):
		await physics_frame


func _new_level(scene: PackedScene = LEVEL) -> Level:
	var level: Level = scene.instantiate() as Level
	root.add_child(level)
	await _seconds(0.1)
	return level


func _free_level(level: Level) -> void:
	level.queue_free()
	await _seconds(0.05)


func _draw(level: Level, points: PackedVector2Array) -> void:
	var controller: DrawController = level.get_node("DrawController") as DrawController
	controller.begin_stroke(points[0])
	for point: Vector2 in points:
		controller.extend_stroke(point)
	controller.end_stroke()


func _arc(center: Vector2, radius: float, from: float, to: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	for i: int in 41:
		points.append(center + Vector2.from_angle(lerpf(from, to, i / 40.0)) * radius)
	return points


func _test_shapes_come_to_rest() -> void:
	var zigzag: PackedVector2Array = PackedVector2Array()
	for i: int in 7:
		zigzag.append(Vector2(860.0 + i * 40.0, 300.0 + (i % 2) * 60.0))
	var strokes: Dictionary[String, PackedVector2Array] = {
		"Strich": PackedVector2Array([Vector2(900.0, 300.0), Vector2(1100.0, 340.0)]),
		"Haken": PackedVector2Array([Vector2(1000.0, 200.0), Vector2(1000.0, 400.0), Vector2(1080.0, 400.0), Vector2(1080.0, 340.0)]),
		"Schale": _arc(Vector2(1000.0, 300.0), 80.0, PI, 0.0),
		"Kreis": _arc(Vector2(1000.0, 300.0), 60.0, 0.0, TAU - 0.1),
		"Zickzack": zigzag,
	}
	for shape_name: String in strokes:
		var level: Level = await _new_level()
		_draw(level, strokes[shape_name])
		await _seconds(12.0)
		var body: RigidBody2D = level.get_node("Shapes").get_child(0) as RigidBody2D
		var start: Transform2D = body.global_transform
		var top_speed: float = 0.0
		for i: int in 240:
			await physics_frame
			top_speed = maxf(top_speed, body.linear_velocity.length())
		var moved: float = start.origin.distance_to(body.global_position)
		_check(top_speed < 1.0 and moved < 0.5, "%s liegt ruhig (Tempo %.3f, Weg %.3f)" % [shape_name, top_speed, moved])
		await _free_level(level)


func _test_fast_ball_is_stopped() -> void:
	for speed: float in [1000.0, 2000.0, 4000.0]:
		var level: Level = await _new_level()
		_draw(level, PackedVector2Array([Vector2(1100.0, 200.0), Vector2(1100.0, 500.0)]))
		var line: RigidBody2D = level.get_node("Shapes").get_child(0) as RigidBody2D
		line.freeze = true
		var ball: Ball = level.get_node("Ball") as Ball
		PhysicsServer2D.body_set_state(ball.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM, Transform2D(0.0, Vector2(800.0, 330.0)))
		ball.linear_velocity = Vector2(speed, 0.0)
		var farthest: float = 0.0
		for i: int in 60:
			await physics_frame
			farthest = maxf(farthest, ball.global_position.x)
		_check(farthest > 1050.0 and farthest < 1100.0, "Ball mit Tempo %d prallt an der Linie ab (x max %.0f)" % [speed, farthest])
		await _free_level(level)


func _shapes(level: Level) -> Array[Node]:
	return level.get_node("Shapes").get_children()


func _is_calm(level: Level) -> bool:
	var top_speed: float = 0.0
	for i: int in 120:
		await physics_frame
		for shape: DrawnShape in _shapes(level):
			top_speed = maxf(top_speed, shape.linear_velocity.length())
	return top_speed < 1.0


func _test_line_crosses_objects() -> void:
	var level: Level = await _new_level()
	_draw(level, PackedVector2Array([Vector2(350.0, 250.0), Vector2(350.0, 600.0)]))
	_check(_shapes(level).size() == 2, "Linie geht durch die Plattform und wird zu zwei Teilen")
	_check(level.shape_count == 1, "Ein Strich zählt als eine Form")
	await _seconds(0.1)
	var top_speed: float = 0.0
	for shape: DrawnShape in _shapes(level):
		top_speed = maxf(top_speed, shape.linear_velocity.length())
	_check(top_speed < 250.0, "Teile werden nicht weggeschleudert (Tempo %.0f)" % top_speed)
	await _seconds(10.0)
	_check(await _is_calm(level), "Beide Teile kommen zur Ruhe")
	await _free_level(level)


func _test_line_follows_edge() -> void:
	var level: Level = await _new_level()
	_draw(level, PackedVector2Array([Vector2(280.0, 380.0), Vector2(320.0, 412.0), Vector2(400.0, 380.0)]))
	_check(_shapes(level).size() == 1, "Gestreifte Kante teilt die Linie nicht")
	await _free_level(level)


func _test_loop_around_ball_edge() -> void:
	var level: Level = await _new_level()
	var ball: Ball = level.get_node("Ball") as Ball
	_draw(level, _arc(ball.global_position + Vector2(0.0, -60.0), 60.0, -PI / 2.0, TAU - PI / 2.0))
	_check(_shapes(level).size() == 1, "Kreis über dem Ball bleibt ein Stück")
	await _seconds(0.1)
	_check(ball.linear_velocity.length() < 200.0, "Ball wird nicht weggeschleudert (Tempo %.0f)" % ball.linear_velocity.length())
	await _free_level(level)


func _test_filling_adds_mass() -> void:
	var level: Level = await _new_level()
	_draw(level, PackedVector2Array([Vector2(900.0, 500.0), Vector2(1040.0, 500.0), Vector2(1040.0, 640.0), Vector2(900.0, 640.0), Vector2(900.0, 500.0)]))
	await _seconds(3.0)
	var shape: DrawnShape = _shapes(level)[0] as DrawnShape
	var hollow_mass: float = shape.mass
	var center: Vector2 = shape.global_position
	_draw(level, PackedVector2Array([center + Vector2(-20.0, 0.0), center + Vector2(20.0, 0.0)]))
	_check(_shapes(level).size() == 1 and shape.mass > hollow_mass, "Strich im Inneren gehört zur Form")
	var scribble: PackedVector2Array = PackedVector2Array()
	for i: int in 15:
		var side: float = -64.0 if i % 2 == 0 else 64.0
		scribble.append(center + Vector2(side, -64.0 + i * 9.0))
		scribble.append(center + Vector2(-side, -64.0 + i * 9.0))
	_draw(level, scribble)
	var full_mass: float = shape.mass
	_check(full_mass > hollow_mass * 2.0, "Ausfüllen macht schwerer (%.1f -> %.1f)" % [hollow_mass, full_mass])
	_draw(level, scribble)
	_check(shape.mass < full_mass * 1.05, "Übermalen derselben Stelle zählt nicht doppelt")
	_check(level.shape_count == 1, "Ausfüllen erhöht die Formenzahl nicht")
	await _seconds(6.0)
	_check(await _is_calm(level), "Gefüllte Form liegt ruhig")
	await _free_level(level)


func _test_stroke_joins_shapes() -> void:
	var level: Level = await _new_level()
	_draw(level, _arc(Vector2(880.0, 600.0), 50.0, 0.0, TAU - 0.1))
	_draw(level, _arc(Vector2(1080.0, 600.0), 50.0, 0.0, TAU - 0.1))
	await _seconds(4.0)
	var left: Vector2 = (_shapes(level)[0] as DrawnShape).global_position
	var right: Vector2 = (_shapes(level)[1] as DrawnShape).global_position
	_draw(level, PackedVector2Array([left, right]))
	_check(_shapes(level).size() == 1, "Strich verbindet zwei Formen")
	await _seconds(6.0)
	_check(await _is_calm(level), "Verbundene Form liegt ruhig")
	await _free_level(level)


func _test_level_waits_without_input() -> void:
	var level: Level = await _new_level()
	var ball: Ball = level.get_node("Ball") as Ball
	var start: Vector2 = ball.global_position
	await _seconds(5.0)
	_check(start.distance_to(ball.global_position) < 3.0, "Ball wartet ohne Eingabe")
	await _free_level(level)


## Draws one stroke and returns the result, or null when the level stays unsolved.
func _solve(scene: PackedScene, points: PackedVector2Array, seconds: float = 12.0, wait: float = 0.0) -> LevelResult:
	var level: Level = await _new_level(scene)
	await _seconds(wait)
	var results: Array[LevelResult] = []
	level.completed.connect(func(result: LevelResult) -> void: results.append(result))
	if not points.is_empty():
		_draw(level, points)
	await _seconds(seconds)
	await _free_level(level)
	return results[0] if results.size() == 1 else null


func _disc(center: Vector2, radius: float) -> PackedVector2Array:
	var points: PackedVector2Array = PackedVector2Array()
	var ring: float = radius
	while ring > 0.0:
		points.append_array(_arc(center, ring, 0.0, TAU))
		ring -= 9.0
	return points


func _test_level_is_solvable() -> void:
	var result: LevelResult = await _solve(LEVEL, PackedVector2Array(SOLUTION))
	_check(result != null and result.get_stars() == 3, "Level 1 ist mit drei Sternen lösbar")


func _test_touch_level_is_solvable() -> void:
	var result: LevelResult = await _solve(TOUCH_LEVEL, PackedVector2Array([Vector2(290.0, 70.0), Vector2(350.0, 165.0)]))
	_check(result != null and result.get_stars() == 3, "Level 2 ist mit drei Sternen lösbar")


func _test_push_level_needs_a_heavy_shape() -> void:
	var result: LevelResult = await _solve(PUSH_LEVEL, _disc(Vector2(350.0, 150.0), 40.0))
	_check(result != null and result.get_stars() == 3, "Level 3 ist mit drei Sternen lösbar")
	_check(await _solve(PUSH_LEVEL, _arc(Vector2(350.0, 150.0), 28.0, 0.0, TAU)) == null, "Level 3: ein leerer Ring ist zu leicht")


func _test_seesaw_level_needs_a_heavy_shape() -> void:
	var result: LevelResult = await _solve(SEESAW_LEVEL, _disc(Vector2(755.0, 200.0), 40.0))
	_check(result != null and result.get_stars() == 3, "Level 4 ist mit drei Sternen lösbar")
	_check(await _solve(SEESAW_LEVEL, _arc(Vector2(755.0, 200.0), 20.0, 0.0, TAU)) == null, "Level 4: eine leichte Form reicht nicht")


func _test_lid_level_needs_timing() -> void:
	var stroke: PackedVector2Array = PackedVector2Array([Vector2(840.0, 235.0), Vector2(800.0, 295.0)])
	var result: LevelResult = await _solve(LID_LEVEL, stroke, 12.0, 2.5)
	_check(result != null and result.get_stars() == 3, "Level 5 ist mit drei Sternen lösbar")
	_check(await _solve(LID_LEVEL, stroke, 12.0, 0.5) == null, "Level 5: zur falschen Zeit versperrt der Deckel den Weg")


func _load_level_scene(number: int) -> PackedScene:
	return load("res://scenes/levels/level_%02d.tscn" % number) as PackedScene


func _test_later_levels_are_solvable() -> void:
	for number: int in LATER_SOLUTIONS:
		var solution: Array = LATER_SOLUTIONS[number]
		var level: Level = await _new_level(_load_level_scene(number))
		var results: Array[LevelResult] = []
		level.completed.connect(func(result: LevelResult) -> void: results.append(result))
		await _seconds(solution[0])
		for stroke: Variant in solution.slice(1):
			if stroke is Vector3:
				_draw(level, _disc(Vector2(stroke.x, stroke.y), stroke.z))
			else:
				_draw(level, PackedVector2Array(stroke))
		await _seconds(14.0)
		var stars: int = results[0].get_stars() if results.size() == 1 else 0
		_check(stars == LevelResult.MAX_STARS, "Level %d ist mit drei Sternen lösbar (%d)" % [number, stars])
		await _free_level(level)


func _test_unsolved_levels_stay_open() -> void:
	for number: int in range(1, LEVEL_COUNT + 1):
		var scene: PackedScene = _load_level_scene(number)
		_check(await _solve(scene, PackedVector2Array(), 4.0) == null, "%s löst sich nicht von selbst" % scene.resource_path.get_file())


func _test_no_draw_zone_cuts_line() -> void:
	var level: Level = await _new_level(TOUCH_LEVEL)
	_check(level.elapsed == 0.0, "Zeit steht vor dem ersten Strich")
	_draw(level, PackedVector2Array([Vector2(200.0, 300.0), Vector2(500.0, 300.0)]))
	_check(_shapes(level).size() == 2, "Verbotszone schneidet die Linie")
	_draw(level, PackedVector2Array([Vector2(310.0, 300.0), Vector2(350.0, 320.0)]))
	_check(_shapes(level).size() == 2 and level.shape_count == 1, "In der Verbotszone entsteht keine Form")
	await _seconds(1.0)
	_check(absf(level.elapsed - 1.0) < 0.05, "Zeit läuft ab dem ersten Strich")
	await _free_level(level)


func _test_only_extending_strokes_count() -> void:
	var level: Level = await _new_level()
	_draw(level, _arc(Vector2(980.0, 610.0), 60.0, 0.0, TAU))
	await _seconds(2.0)
	var center: Vector2 = (_shapes(level)[0] as DrawnShape).global_position
	_draw(level, PackedVector2Array([center + Vector2(-66.0, 0.0), center + Vector2(66.0, 0.0)]))
	_check(level.shape_count == 1, "Ausfüllen mit kleinem Überstand ist kostenlos")
	_draw(level, PackedVector2Array([center, center + Vector2(140.0, 0.0)]))
	_check(level.shape_count == 2 and _shapes(level).size() == 1, "Verlängern zählt als Form")
	await _free_level(level)


func _test_many_shapes() -> void:
	var level: Level = await _new_level()
	for i: int in 20:
		_draw(level, _arc(Vector2(700.0 + (i % 4) * 140.0, 100.0), 45.0, 0.0, TAU - 0.1))
		await _seconds(0.6)
	var start: int = Time.get_ticks_usec()
	await _seconds(2.0)
	var average_ms: float = (Time.get_ticks_usec() - start) / 1000.0 / 240.0
	_check(level.shape_count == 20, "20 Formen gemalt (%d)" % level.shape_count)
	_check(average_ms < 8.0, "20 Formen: %.2f ms pro Physikschritt" % average_ms)
	await _free_level(level)
