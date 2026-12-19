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
	var dark := Color("292046")
	for s in [-1, 1]:
		draw_circle(Vector2(14 * s, 14 + s * sin(phase) * 3), 8, dark)
	draw_set_transform(Vector2(0, -3), 0, Vector2(1, 1 + 0.05 * sin(phase)))
	var body := StyleBoxFlat.new()
	body.bg_color = Color("7245b9")
	body.border_color = dark
	body.set_border_width_all(3)
	body.set_corner_radius_all(16)
	draw_style_box(body, Rect2(-27, -19, 54, 38))
	for s in [-1, 1]:
		draw_circle(Vector2(s * 10, 0), 7, Color("fff39e"))
		draw_circle(Vector2(s * 10 + signf(speed) * 2, 0), 3, dark)
		draw_line(Vector2(s * 3, -4), Vector2(s * 18, -11), dark, 4)
		draw_line(Vector2(s * 3, 12), Vector2(s * 3, 8), Color.WHITE, 3)
