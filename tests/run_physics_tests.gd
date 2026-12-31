extends SceneTree

## Headless physics tests that need simulated frames. Run with --fixed-fps 120.

const LEVEL: PackedScene = preload("res://scenes/levels/level_01.tscn")

# Drops onto the left side of the ball and pushes it off the platform.
const SOLUTION: Array[Vector2] = [Vector2(455.0, 270.0), Vector2(495.0, 330.0)]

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


func _new_level() -> Level:
	var level: Level = LEVEL.instantiate() as Level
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


func _test_level_is_solvable() -> void:
	var level: Level = await _new_level()
	var result: Array[bool] = [false]
	level.completed.connect(func() -> void: result[0] = true)
	_draw(level, PackedVector2Array(SOLUTION))
	await _seconds(12.0)
	_check(result[0], "Level 1 ist mit einer Form lösbar")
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
