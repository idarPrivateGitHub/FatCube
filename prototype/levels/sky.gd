extends Node2D

const VALLEY := preload("res://art/valley.webp")
const OAK := preload("res://art/oak.webp")
const GATE := preload("res://art/gate.webp")
const FERN := preload("res://art/fern.webp")
const MIST := preload("res://art/mist.webp")
const LIGHT := preload("res://art/light.png")

var scroll := 0.0
var elevation := 0.0
var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	var size := get_viewport_rect().size
	var span := maxf(size.x + 570, size.y * 1.8)
	var travel := 92 + minf(scroll * 0.064, 478)
	var top := (size.y - span * 2 / 3) * 0.49 + elevation * 0.13
	draw_texture_rect(VALLEY, Rect2(-travel, top, span, span * 2 / 3), false, Color("e6dfcf"))

	var base := size.y * 0.86 + elevation * 0.38
	for i in range(-1, ceili(size.x / 1590) + 1):
		var x := 1590 * i + 935 - fmod(scroll * 0.32, 1590)
		draw_texture_rect(GATE, Rect2(x, base - 482, 550, 490), false, Color(0.77, 0.78, 0.64, 0.72))
	for i in range(-1, ceili(size.x / 1520) + 2):
		var x := 1520 * i - 395 - fmod(scroll * 0.55, 1520)
		draw_texture_rect(OAK, Rect2(x, base - 866, 1020, 875), false, Color("aab298"))

	for i in range(-1, ceili(size.x / 720) + 1):
		var x := i * 720 - fmod(scroll * 0.41 + _time * 13, 720)
		draw_texture_rect(MIST, Rect2(x, base - 290, 1130, 315), false, Color(1, 0.9, 0.63, 0.58))
	var drift := scroll * 0.82
	for i in range(floori(drift / 310) - 2, ceili((size.x + drift) / 310) + 1):
		var x := 310 * i - drift + 82 * sin(i * 14.7)
		var h := 169 + 54 * sin(i * 4.5 + 1.6)
		var w := h * (1.42 if i % 2 == 0 else -1.42)
		draw_texture_rect(FERN, Rect2(x, base - h, w, h * 1.12), false, Color("9b9952bb"))

	# Feather each shaft across its width and fade it before the playing surface.
	for i in 5:
		var x := size.x * (0.19 + 0.18 * i) - fmod(scroll * 0.03, 330) + 15 * sin(_time * 0.26 + i)
		var w := 24 + i * 11
		var lit := Color(1, 0.93, 0.67, 0.16)
		var clear := Color(1, 0.93, 0.67, 0)
		for s in [-1, 1]:
			draw_polygon(PackedVector2Array([Vector2(x, 0), Vector2(x + s * w, 0),
					Vector2(x - 300 + 2 * s * w, base), Vector2(x - 300, base)]),
					PackedColorArray([lit, clear, clear, clear]))
	for i in 65:
		var x := fposmod(i * 397.7 - scroll * 0.74 + sin(_time + i) * 14, size.x)
		var y := fposmod(i * 211.3 - _time * (7 + i % 10), size.y)
		var p := Vector2(x, y)
		var glow := 0.58 + 0.35 * sin(_time * 1.7 + i)
		draw_texture_rect(LIGHT, Rect2(p - Vector2.ONE * 9, Vector2.ONE * 18), false, Color(1, 0.74, 0.26, glow))
		draw_circle(p, 1.0 + 0.4 * (i % 3), Color(1, 1, 0.76, glow))
