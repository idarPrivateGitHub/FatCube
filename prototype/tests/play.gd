extends SceneTree

const Level = preload("res://levels/garden.tscn")
var level = Level.instantiate()
var errors := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)


func _touch(index: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = pressed
	level.hud._input(event)


func _run() -> void:
	root.add_child(level)
	var cube = level.cube
	for frame in 5:
		await physics_frame
	var buttons: Array[Vector2] = level.hud._centers()
	_touch(0, buttons[0], true)
	for frame in 10:
		await physics_frame
	_check(cube.position.x < 100, "Left control did not move the cube")
	_touch(0, buttons[0], false)
	_touch(0, buttons[1], true)
	var heard_pickup := false
	var saw_squash := false
	var saw_rebound := false
	for frame in 95:
		await physics_frame
		heard_pickup = heard_pickup or level.get_node("Pickup").playing
		saw_squash = saw_squash or cube._squash > 0.05
		saw_rebound = saw_rebound or (saw_squash and cube._squash < -0.02)
	_check(heard_pickup, "No sound on pickup")
	_check(saw_rebound, "Pickup should squash and rebound")
	_check(level.collected == 2 and is_equal_approx(cube.side, 48 + (28 + 34) * cube.growth_per_pixel),
			"Opening pickups did not grow cube in proportion to diameter")
	_check(absf(cube.position.x + cube.side / 2 - 535) < 1, "Wall did not stop player")
	var old_size: float = cube.side
	cube.eat(40)
	_check(cube.side > old_size and cube.position.x + cube.side / 2 <= 535.01,
			"Growth against wall must expand away from it")
	_touch(1, buttons[2], true)
	_touch(1, buttons[2], false)
	for frame in 24:
		await physics_frame
	_check(cube.position.y < 400 and cube.position.x > 535, "Simultaneous jump and move failed")
	_touch(0, buttons[1], false)
	var before: float = cube.side
	var count_before: int = level.enemies.size()
	var enemy = level.enemies.front()
	cube.position = enemy.position - Vector2(0, 92)
	cube.velocity = Vector2.DOWN * 300
	for frame in 10:
		await physics_frame
	_check(level.enemies.size() == count_before - 1 and cube.velocity.y < 0, "Stomp did not bounce")
	_check(level.get_node("Stomp").playing, "No sound on stomp")
	_check(cube.side == before, "Stomp damaged cube")
	enemy = level.enemies.front()
	cube.position = enemy.position - Vector2(40, 12)
	cube.velocity = Vector2.ZERO
	for frame in 3:
		await physics_frame
	_check(cube.side < before and cube.immunity > 0, "Side contact failed")
	_touch(0, buttons[1], false)
	cube.immunity = 0
	cube.position = Vector2(8060, level.Mine.BOTTOM - cube.side / 2)
	cube.velocity = Vector2.ZERO
	await physics_frame
	await physics_frame
	_check(cube.immunity > 0, "Saw failed to damage cube")
	_check(level.get_node("Depths").volume_db > level.get_node("Daybreak").volume_db,
			"Underground music did not take over")
	before = cube.side
	cube.eat(120)
	_check(is_equal_approx(cube.side - before, 120 * cube.growth_per_pixel), "Large pickup growth")
	level.free()

	level = Level.instantiate()
	root.add_child(level)
	_touch(0, buttons[1], true)
	var landed_on_ledge := false
	var reached_summit := false
	var entered_mine := false
	var rode_lift := false
	for frame in 4500:
		await physics_frame
		entered_mine = entered_mine or level.cube.position.y > 1450
		rode_lift = rode_lift or (level.riding and level.machines.deck < 1200)
		if level.finished:
			break
		if level.cube.is_on_floor():
			var feet: float = level.cube.position.y + level.cube.side / 2
			if absf(feet - level.STEPS[2].position.y) < 1:
				reached_summit = true
			for ledge in level.LEDGES:
				if absf(feet - ledge.position.y) < 1:
					landed_on_ledge = true
			level.cube.request_jump()
	_check(landed_on_ledge, "Never landed on a platform")
	_check(reached_summit, "Never climbed the staircase")
	_check(entered_mine and rode_lift and level.surfaced, "Expected mine traversal and lift to surface")
	_check(level.get_node("Daybreak").volume_db > level.get_node("Depths").volume_db,
			"Surface music did not return")
	_check(level.finished, "Could not reach finish using movement and jump")
	print("Final x: ", level.cube.position.x, " | shapes: ", level.collected, " | failures: ", errors)
	level.free()
	# Fixed-FPS simulations can finish before the real-time audio mixer drains.
	OS.delay_msec(150)
	await process_frame
	quit(1 if errors else 0)
