extends Node2D

enum Kind { CIRCLE, STAR, CYLINDER, CUBE, TRAPEZOID }
const COLORS := ["51ffe2", "ffbc20", "d8a1ff", "aafa55", "ff8896"]
const LIGHT := preload("res://art/light.png")
var kind: Kind
var diameter: float
var rest_y: float
var phase: float


func setup(at: Vector2, type: Kind, size: float) -> void:
	position = at
	kind = type
	diameter = size
	rest_y = at.y
	phase = at.x


func _physics_process(delta: float) -> void:
	phase += delta * 3
	position.y = rest_y + sin(phase) * 5


func _draw() -> void:
	var c := Color(COLORS[kind])
	var ink := Color("342438")
	var points := PackedVector2Array()
	var r := diameter / 2
	draw_texture_rect(LIGHT, Rect2(-3*r, -3*r, 6*r, 6*r), false, c)
	match kind:
		Kind.STAR:
			for i in 10:
				points.append(Vector2.UP.rotated(i * PI / 5) * r * (1.14 if i % 2 == 0 else 0.6))
		Kind.CYLINDER:
			for i in 26:
				var a := PI * (i % 13) / 12 + (PI if i >= 13 else 0.0)
				points.append(Vector2(cos(a) * r * 0.83, (sin(a) * 0.3 + (0.7 if i < 13 else -0.7)) * r))
		Kind.CIRCLE:
			for i in 32:
				points.append(Vector2.RIGHT.rotated(i * TAU / 32) * r)
		Kind.CUBE:
			for i in 6:
				points.append(Vector2.UP.rotated(i * TAU / 6) * r)
		Kind.TRAPEZOID:
			points = PackedVector2Array([Vector2(-0.53, -0.8)*r, Vector2(0.53, -0.8)*r, Vector2(1, 0.8)*r, Vector2(-1, 0.8)*r])
	draw_colored_polygon(points, c)
	for i in points.size():
		var a := points[i]
		var b := points[(i + 1) % points.size()]
		var facet := c.darkened(0.32) if a.y + b.y > 0 else c.lightened(0.4)
		draw_polygon(PackedVector2Array([Vector2.ZERO, a, b]), PackedColorArray([c, facet, c]))
	points.append(points[0])
	draw_polyline(points, ink, 4, true)
	draw_polyline(points, Color("fff2ad"), 1.8, true)
	if kind == Kind.CYLINDER:
		draw_polyline(points.slice(0, 13) * Transform2D(0, Vector2.DOWN * 1.4 * r), ink, 2)
	if kind == Kind.CUBE:
		for i in [1, 3, 5]:
			draw_line(Vector2.ZERO, points[i], ink, 2)
	draw_circle(Vector2(-0.22, -0.3) * r, 0.15 * r, Color.WHITE)
