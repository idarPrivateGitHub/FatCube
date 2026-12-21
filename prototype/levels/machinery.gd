extends Node2D

const Mine = preload("res://levels/mine.gd")
const SAWS := [8060, 9880, 12800]
const PRESSES := [9270, 11530]
const STEEL := Color("4e526d")
const GOLD := Color("ffbc42")
var deck := float(Mine.BOTTOM)
var clock := 0.0


func _physics_process(delta: float) -> void:
	clock += delta
	queue_redraw()


func _phase(x: int) -> float:
	return fmod(clock + x * 0.001, 3.8)


func _press(x: int) -> Rect2:
	var t := _phase(x)
	var drop := smoothstep(2.3, 2.55, t) - smoothstep(3.05, 3.78, t)
	return Rect2(x - 72, lerpf(1010, Mine.BOTTOM - 95, drop), 144, 95)


func check_hazards(cube: CharacterBody2D) -> void:
	var box := Rect2(cube.position - Vector2.ONE * cube.side / 2, Vector2.ONE * cube.side)
	for x in SAWS:
		var nearest := clampf(x, box.position.x, box.end.x)
		if Vector2(nearest, box.end.y).distance_to(Vector2(x, Mine.BOTTOM)) < 51:
			cube.hurt(x)
	for x in PRESSES:
		if box.intersects(_press(x)):
			cube.hurt(x)


func _draw() -> void:
	var view := get_canvas_transform().affine_inverse() * get_viewport_rect()
	for x in range(Mine.ENTRANCE + 80, Mine.LIFT, 560):
		var point := Vector2(x, 1370 if x < 10300 or x > 11200 else 1190)
		if view.grow(200).has_point(point):
			_flame(point)
	for x in SAWS:
		if view.grow(65).has_point(Vector2(x, Mine.BOTTOM)):
			_saw(Vector2(x, Mine.BOTTOM))
	for x in PRESSES:
		if x < view.position.x - 100 or x > view.end.x + 100:
			continue
		var head := _press(x)
		if _phase(x) > 1.48 and _phase(x) < 3.05:
			draw_rect(Rect2(x - 72, head.end.y, 144, Mine.BOTTOM - head.end.y),
					Color(1, 0.12, 0.09, 0.19 + sin(clock * 22) * 0.09))
			draw_line(Vector2(x - 72, Mine.BOTTOM), Vector2(x + 72, Mine.BOTTOM), Color("ff4a37"), 8)
		draw_rect(Rect2(x - 27, Mine.ROOF, 54, head.position.y - Mine.ROOF), STEEL)
		draw_rect(Rect2(x - 18, Mine.ROOF, 10, head.position.y - Mine.ROOF), Color("979aad"))
		draw_rect(head, Color("14152b"))
		draw_rect(head.grow(-6), STEEL)
		_stripes(head.position + Vector2(6, 50), 132)
		draw_circle(head.get_center() - Vector2(0, 20), 11, Color("ff4628") if _phase(x) > 1.48 else GOLD)
	for x in [Mine.LIFT + 80, Mine.EXIT - 80]:
		draw_line(Vector2(x, 72), Vector2(x, deck), Color("24223a"), 9)
		draw_circle(Vector2(x, 72), 26, STEEL)
		draw_circle(Vector2(x, 72), 13, GOLD)
	draw_rect(Rect2(Mine.LIFT, deck, Mine.EXIT - Mine.LIFT, 46), STEEL)
	_stripes(Vector2(Mine.LIFT, deck + 7), Mine.EXIT - Mine.LIFT)


func _stripes(at: Vector2, width: int) -> void:
	draw_rect(Rect2(at, Vector2(width, 30)), Color("191729"))
	for i in range(10, width - 20, 36):
		draw_line(at + Vector2(i, 26), at + Vector2(i + 18, 4), GOLD, 13)


func _saw(at: Vector2) -> void:
	draw_set_transform(at, clock * 5.0)
	var teeth := PackedVector2Array()
	for i in 24:
		teeth.append(Vector2.RIGHT.rotated(i * TAU / 24) * (55 if i % 2 else 40))
	draw_colored_polygon(teeth, Color("e2e5fd"))
	draw_circle(Vector2.ZERO, 38, Color("bc2644"))
	draw_circle(Vector2.ZERO, 29, STEEL)
	draw_circle(Vector2.ZERO, 14, Color("ff734a"))
	draw_set_transform(Vector2.ZERO)


func _flame(at: Vector2) -> void:
	var t := clock * 8 + at.x
	var height := 42 + 8 * sin(t) + 5 * sin(t * 2.7)
	for i in 14:
		draw_circle(at, 175 - 11 * i + height * 0.22, Color(1, 0.39, 0.06, 0.043))
	draw_line(at + Vector2.DOWN * 57, at, Color("2c1c2b"), 16)
	draw_rect(Rect2(at - Vector2(18, 3), Vector2(36, 18)), STEEL)
	for i in 3:
		var r := 18.0 - i * 5
		var c := [Color("ff5421"), GOLD, Color("fff3ae")][i] as Color
		var tip := at + Vector2(sin(t + i) * 10, -height + 7 * i)
		draw_colored_polygon(PackedVector2Array([at - Vector2(r, 9), tip, at + Vector2(r, -9)]), c)
		draw_circle(at - Vector2(0, 9), r, c)
		var age := fmod(clock + i * 0.33, 1)
		draw_circle(at + Vector2(sin(t / 3 + i) * 16, -35 - age * 76), 3 * (1 - age), GOLD)
