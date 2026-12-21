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
	var horizon := Color("ffdfaa")
	var zenith := Color("4985bd")
	draw_polygon(PackedVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]),
			PackedColorArray([zenith, zenith, horizon, horizon]))
	for r in 12:
		draw_circle(Vector2(size.x * 0.75, 176), 215 - r * 11, Color(1, 0.9, 0.61, 0.06))
	draw_circle(Vector2(size.x * 0.75, 176), 74, Color("fff5ba"))
	for i in range(-1, ceili(size.x / 430) + 3):
		var p := Vector2(i * 430 + 120 - fmod(scroll * 0.12, 430), 140 + (i % 2) * 75)
		for j in 3:
			draw_circle(p + Vector2(j * 38, 0), 42 if j == 1 else 25, Color("fff0d4"))
	for layer in 2:
		var spacing := 310 - 90 * layer
		var offset := scroll * (0.22 + 0.18 * layer)
		var c := Color("84b5bd") if layer == 0 else Color("3d8b97")
		for i in range(floori(offset / spacing) - 1, ceili((offset + size.x) / spacing) + 2):
			var peak := Vector2(i * spacing - offset, 286 + sin(i * 17.0) * 65 + layer * 115)
			var left := Vector2(peak.x - spacing, size.y)
			var right := Vector2(peak.x + spacing, size.y)
			draw_colored_polygon(PackedVector2Array([left, peak, right]), c)
			draw_colored_polygon(PackedVector2Array([peak, right, Vector2(peak.x + 50, size.y)]), c.darkened(0.07))
			if layer == 0:
				var base_center := left.lerp(right, 0.5)
				draw_colored_polygon(PackedVector2Array([peak, peak.lerp(right, 0.2),
						peak.lerp(base_center, 0.11), peak.lerp(left, 0.16)]), Color("e2efe4"))
	for i in range(-1, ceili(size.x / 66) + 2):
		var foot := Vector2(i * 66 - fmod(scroll * 0.62, 66), size.y * 0.86)
		var height := 130 + sin((i + floorf(scroll * 0.62 / 66)) * 4) * 42
		for j in 3:
			var base := foot - Vector2(0, height * j * 0.25)
			var w := 62 - j * 12
			draw_colored_polygon(PackedVector2Array([base - Vector2(w, 0),
					base - Vector2(0, height * 0.58), base + Vector2(w, 0)]), Color("266579"))
	draw_rect(Rect2(0, size.y * 0.86, size.x, size.y * 0.14), Color("266579"))
