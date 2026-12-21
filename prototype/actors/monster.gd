extends Node2D

const HALF := Vector2(27, 21)
var patrol: Vector2
var speed := 82.0
var phase := 0.0


func _physics_process(delta: float) -> void:
	position.x = clampf(position.x + speed * delta, patrol.x, patrol.y)
	if position.x == patrol.x or position.x == patrol.y:
		speed = -speed
	phase += delta * 10
	queue_redraw()


func _draw() -> void:
	var dark := Color("1a1224")
	for s in [-1, 1]:
		draw_circle(Vector2(14 * s, 14 + s * sin(phase) * 3), 8, dark)
	draw_set_transform(Vector2(0, -3), 0, Vector2(1, 1 + 0.05 * sin(phase)))
	var body := StyleBoxFlat.new()
	body.bg_color = Color("392038")
	body.border_color = dark
	body.set_border_width_all(3)
	body.set_corner_radius_all(15)
	draw_style_box(body, Rect2(-27, -19, 54, 38))
	draw_arc(Vector2(0, 7), 25, -2.46, -0.68, 18, Color("ab4a51"), 3, true)
	for s in [-1, 1]:
		draw_colored_polygon(PackedVector2Array([Vector2(s * 13, -12),
				Vector2(s * 26, -24), Vector2(s * 23, -6)]), dark)
		draw_circle(Vector2(s * 10, 0), 11, Color("fa371030"))
		draw_circle(Vector2(s * 10, 0), 7, Color("ff8624"))
		draw_circle(Vector2(s * 10 + signf(speed) * 2, 0), 4, Color("fff7b2"))
		draw_line(Vector2(s * 2, -3), Vector2(s * 19, -11), dark, 5)
		draw_colored_polygon(PackedVector2Array([Vector2(s * 3, 10),
				Vector2(s * 6, 16), Vector2(s * 9, 10)]), Color("ffe6b5"))
