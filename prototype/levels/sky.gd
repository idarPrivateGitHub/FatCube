extends Node2D

var scroll := 0.0:
	set(value):
		if scroll != value:
			scroll = value
			queue_redraw()


func _ready() -> void:
	get_viewport().size_changed.connect(queue_redraw)


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(Vector2.ZERO, size), Color("93e5ed"))
	draw_circle(Vector2(size.x * 0.75, 176), 96, Color("b6f3e7"))
	draw_circle(Vector2(size.x * 0.75, 176), 74, Color("fff5ba"))
	for i in range(-1, ceili(size.x / 430) + 3):
		var p := Vector2(i * 430 + 120 - fmod(scroll * 0.12, 430), 140 + (i % 2) * 75)
		for j in 3:
			draw_circle(p + Vector2(j * 38, 0), 42 if j == 1 else 25, Color("dffaf4"))
	for layer in 2:
		var spacing := 310 - 90 * layer
		var offset := scroll * (0.22 + 0.18 * layer)
		var c := Color("68cbd3") if layer == 0 else Color("42abb9")
		for i in range(floori(offset / spacing) - 1, ceili((offset + size.x) / spacing) + 2):
			var peak := Vector2(i * spacing - offset, 286 + sin(i * 17.0) * 65 + layer * 115)
			var left := Vector2(peak.x - spacing, size.y)
			var right := Vector2(peak.x + spacing, size.y)
			draw_colored_polygon(PackedVector2Array([left, peak, right]), c)
			draw_colored_polygon(PackedVector2Array([peak, right, Vector2(peak.x + 50, size.y)]), c.darkened(0.07))
