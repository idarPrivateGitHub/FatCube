extends CharacterBody2D

signal size_changed(side: float)

@export_range(100, 700, 10) var move_speed := 350.0
@export var jump_speed := 735.0
@export var gravity := 1730.0
@export var growth_per_pixel := 0.12
@export_range(0.0, 1.5, 0.05) var jiggle_strength := 1.0
const START := 48.0
const GRACE := 0.105

var side := START
var direction := 0.0
var immunity := 0.0
var _queued_jump := 0.0
var _grace := 0.0
var _turn := 0.0
var _facing := 1
var _pending := 0.0
var _pulse := 0.0
var _squash := 0.0
var _spring_speed := 0.0
var _box := RectangleShape2D.new()


func _ready() -> void:
	var collider := CollisionShape2D.new()
	_box.size = Vector2.ONE * side
	collider.shape = _box
	add_child(collider)


func request_jump() -> void:
	_queued_jump = GRACE


func bounce() -> void:
	_spring_speed += 7.0
	velocity.y = -jump_speed * 0.76
	_grace = 0.0


func eat(diameter: float) -> void:
	_spring_speed += diameter * 0.115
	_pending += diameter * growth_per_pixel
	_pulse = 0.18
	_apply_growth()


func _apply_growth() -> void:
	if _pending <= 0:
		return
	# Keep feet planted. At a wall, expand away from it instead of embedding.
	var half := _pending / 2
	var query := PhysicsShapeQueryParameters2D.new()
	var future := RectangleShape2D.new()
	future.size = Vector2.ONE * (side + _pending - 0.05)
	query.shape = future
	query.exclude = [get_rid()]
	for shift in [0.0, half, -half]:
		var center := position + Vector2(shift, -half)
		query.transform = Transform2D(0, center)
		if get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty():
			position = center
			side += _pending
			_pending = 0.0
			_box.size = Vector2.ONE * side
			size_changed.emit(side)
			return


func hurt(from_x: float) -> void:
	if immunity > 0:
		return
	immunity = 1.3
	velocity = Vector2(-340 if position.x <= from_x else 340, -380)
	_pending = 0.0
	side = maxf(START, side - 10)
	_box.size = Vector2.ONE * side
	size_changed.emit(side)


func _physics_process(delta: float) -> void:
	_apply_growth()
	immunity = maxf(0, immunity - delta)
	_pulse = maxf(0, _pulse - delta)
	_grace = GRACE if is_on_floor() else _grace - delta
	if immunity < 1.08:
		velocity.x = move_toward(velocity.x, direction * move_speed, delta * 3200)
	velocity.y += gravity * delta
	if _queued_jump > 0 and _grace > 0:
		_spring_speed -= 5.0
		velocity.y = -jump_speed
		_grace = 0
		_queued_jump = 0
	_queued_jump -= delta
	var grounded := is_on_floor()
	var impact_speed := velocity.y
	move_and_slide()
	if not grounded and is_on_floor():
		_spring_speed += clampf(impact_speed / 100.0, 0, 9)
	# A damped spring deforms the drawing, never the physics body.
	_spring_speed -= (480.0 * _squash + 13.0 * _spring_speed) * delta
	_squash = clampf(_squash + _spring_speed * delta, -0.23, 0.27)
	if absf(velocity.x) > 1:
		_facing = signi(int(velocity.x))
	if is_on_floor():
		_turn += velocity.x * delta / side * PI / 2
		if absf(velocity.x) < 1:
			_turn = move_toward(_turn, snappedf(_turn, PI / 2), delta * 12)
	else:
		_turn += _facing * delta * 8.0
	queue_redraw()


func _draw() -> void:
	if immunity > 0 and int(immunity * 12) % 2:
		return
	var r := side / 2
	var stretch := absf(sin(_turn)) + absf(cos(_turn))
	var width := 1.0 + jiggle_strength * _squash
	var offset := Vector2.UP * r * (stretch / width - 1) if is_on_floor() else Vector2.ZERO
	var pose := Transform2D(0, Vector2(width, 1.0 / width) * side / START, 0, offset)
	draw_set_transform_matrix(pose.rotated_local(_turn))
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(9)
	style.set_border_width_all(3)
	style.border_color = Color("291833")
	style.bg_color = Color("bb254a")
	draw_style_box(style, Rect2(-24, -24, 48, 48))
	style.bg_color = Color("ff543c")
	style.set_border_width_all(0)
	draw_style_box(style, Rect2(-21, -21, 39, 36))
	draw_colored_polygon(PackedVector2Array([Vector2(-20, -13), Vector2(-14, -20),
			Vector2(11, -20), Vector2(-20, 9)]), Color("ff8951"))
	draw_polyline(PackedVector2Array([Vector2(-16, -6), Vector2(-16, -14),
			Vector2(-13, -16), Vector2(-4, -16)]), Color("ffe799"), 3, true)
	draw_line(Vector2(5, 18), Vector2(14, 18), Color("fb7065"), 2)
	if _pulse > 0:
		draw_set_transform_matrix(pose)
		draw_arc(Vector2.ZERO, 48 - _pulse * 110, 0, TAU, 36, Color(1, 1, 1, _pulse * 5), 3)
		for i in 8:
			var ray := Vector2.RIGHT.rotated(i * TAU / 8)
			draw_line(ray * (60 - _pulse * 160), ray * (60 - _pulse * 100), Color("ffdf76"), 2)
