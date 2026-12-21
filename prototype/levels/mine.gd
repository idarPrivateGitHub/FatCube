extends Node2D

const DROP := 6900
const ENTRANCE := 7560
const BOTTOM := 1646
const LIFT := 13200
const EXIT := 13900
const ROOF := 932
const ROCKS := [
	Rect2(ENTRANCE, 160, LIFT - ENTRANCE, ROOF - 160),
	Rect2(DROP, BOTTOM, EXIT - DROP, 800),
	Rect2(8380, 1536, 190, 110), Rect2(10180, 1530, 205, 116),
	Rect2(10510, 1426, 670, 220), Rect2(12300, 1520, 195, 126)
]
const BRIDGES := [
	Rect2(8760, 1420, 265, 30), Rect2(9170, 1330, 240, 30),
	Rect2(11300, 1500, 225, 30), Rect2(11900, 1550, 250, 30)
]
const TIMBER := Color("593735")
const EDGE := Color("996246")


func _draw() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 73
	draw_rect(Rect2(DROP, 546, EXIT - DROP, 1700), Color("101125"))
	for x in range(DROP, EXIT, 110):
		var tip := Vector2(x + 55, rng.randf_range(1100, 1510))
		draw_colored_polygon(PackedVector2Array([Vector2(x - 80, 880), tip,
				Vector2(x + 150, 880)]), Color("1c1b35"))
		draw_colored_polygon(PackedVector2Array([Vector2(x, 880), tip,
				Vector2(x + 150, 880)]), Color("26203b"))
		for i in 5:
			draw_circle(Vector2(x + rng.randf_range(0, 100), rng.randf_range(1080, 1600)),
					rng.randf_range(1, 3), Color("8375a2"))
	for x in range(DROP, EXIT, 200):
		var base := Vector2(x, BOTTOM)
		for i in 4:
			var gem := base + Vector2(rng.randf_range(0, 170), 0)
			var tip := gem + Vector2(rng.randf_range(-40, 40), -rng.randf_range(50, 208))
			draw_colored_polygon(PackedVector2Array([gem - Vector2(40, 0), tip, gem]), Color("244365"))
			draw_colored_polygon(PackedVector2Array([gem, tip, gem + Vector2(38, 0)]), Color("1b2a49"))
	for x in range(ENTRANCE + 80, LIFT, 560):
		_beam(Vector2(x, ROOF), Vector2(x, BOTTOM), 36)
		for s in [-1, 1]:
			_beam(Vector2(x, ROOF + 225), Vector2(x + s * 162, ROOF + 65), 22)
		for y in range(ROOF + 190, BOTTOM, 230):
			draw_rect(Rect2(x - 22, y, 44, 30), Color("343042"))
			draw_circle(Vector2(x, y + 15), 5, Color("96878a"))
	_beam(Vector2(ENTRANCE, ROOF + 55), Vector2(LIFT, ROOF + 55), 52)
	for x in range(ENTRANCE, LIFT - 559, 560):
		var cable := PackedVector2Array()
		for i in 21:
			cable.append(Vector2(x + 80 + i * 28, ROOF + 74 + sin(i * PI / 20) * 115))
		draw_polyline(cable, Color("0e101f"), 6)
		var lamp := cable[10]
		draw_rect(Rect2(lamp - Vector2(13, 0), Vector2(26, 32)), Color("ffb143"))
		draw_rect(Rect2(lamp - Vector2(18, 5), Vector2(36, 10)), Color("342536"))
		for r in [85, 56, 34]:
			draw_circle(lamp + Vector2(0, 16), r, Color(1, 0.64, 0.21, 0.08))
	for rock in ROCKS:
		draw_rect(rock, Color("15152a"))
		for x in range(int(rock.position.x), int(rock.end.x) - 30, 74):
			for y in range(int(rock.position.y), int(rock.end.y) - 34, 62):
				var center := Vector2(x + 33, y + 31)
				var verts := PackedVector2Array()
				for i in 6:
					verts.append(center + Vector2.RIGHT.rotated(i * PI / 3) * rng.randf_range(19, 38))
				draw_colored_polygon(verts, Color("25223a").darkened(rng.randf_range(0, 0.36)))
		draw_rect(Rect2(rock.position, Vector2(rock.size.x, 17)), Color("a15b43"))
		draw_rect(Rect2(rock.position, Vector2(rock.size.x, 5)), Color("ffc06f"))
	for bridge in BRIDGES:
		draw_rect(bridge, TIMBER)
		for x in range(int(bridge.position.x), int(bridge.end.x) - 18, 22):
			draw_rect(Rect2(x, bridge.position.y, 20, 21), EDGE)
			draw_circle(Vector2(x + 10, bridge.position.y + 10), 3, TIMBER)
		draw_line(bridge.position, bridge.position + Vector2(bridge.size.x, 0), Color("ffd799"), 4)
	for y in [530, 665, 800, 935]:
		var point := Vector2(DROP + 224, y)
		draw_polyline(PackedVector2Array([point, point + Vector2(64, 40), point + Vector2(128, 0)]),
				Color("ffdc69"), 13, true)
	for x in [LIFT + 35, EXIT - 35]:
		_beam(Vector2(x, 72), Vector2(x, BOTTOM), 44)
		for y in range(95, BOTTOM, 82):
			draw_rect(Rect2(x - 23, y, 46, 15), Color("332635"))
	_beam(Vector2(LIFT, 72), Vector2(EXIT, 72), 50)
	_sign(Vector2(DROP - 138, 399), "MINE  ↓")
	_sign(Vector2(LIFT + 325, BOTTOM - 330), "LIFT  ↑")


func _beam(a: Vector2, b: Vector2, width: float) -> void:
	draw_line(a, b, Color("241c2e"), width + 9)
	draw_line(a, b, TIMBER, width)
	var offset := (b - a).normalized().orthogonal() * width * 0.36
	draw_line(a + offset, b + offset, EDGE, 5)


func _sign(at: Vector2, text: String) -> void:
	draw_rect(Rect2(at - Vector2(84, 36), Vector2(168, 55)), Color("201a33"))
	draw_rect(Rect2(at - Vector2(84, 36), Vector2(168, 55)), Color("ffc353"), false, 3)
	draw_string(ThemeDB.fallback_font, at - Vector2(80, 0), text,
			HORIZONTAL_ALIGNMENT_CENTER, 160, 26, Color("ffda76"))
