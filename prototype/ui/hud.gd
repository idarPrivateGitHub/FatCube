extends Node2D

signal jump
signal restart

const INK := Color("202449")
const GOLD := Color("ffe274")
const RADIUS := 60.0
var side := 48.0
var collected := 0
var total := 0
var progress := 0.0
var finished := false
var _touches := {}


func _centers() -> Array[Vector2]:
	var size := get_viewport_rect().size
	return [Vector2(104, size.y - 91), Vector2(252, size.y - 91), size - Vector2(112, 91)]


func axis() -> float:
	var left := Input.is_key_pressed(KEY_LEFT) or Input.is_key_pressed(KEY_A) or _touches.values().has(0)
	var right := Input.is_key_pressed(KEY_RIGHT) or Input.is_key_pressed(KEY_D) or _touches.values().has(1)
	return float(right) - float(left)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_touches.clear()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_R or (finished and event.keycode == KEY_SPACE):
			restart.emit()
		elif event.keycode in [KEY_SPACE, KEY_W, KEY_UP]:
			jump.emit()
	elif event is InputEventScreenTouch:
		_pointer(event.index, event.position, event.pressed)
	elif event is InputEventScreenDrag:
		_pointer(event.index, event.position, true, true)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_pointer(-1, event.position, event.pressed)


func _pointer(index: int, at: Vector2, pressed: bool, dragged := false) -> void:
	var previous: int = _touches.get(index, -1)
	_touches.erase(index)
	if not pressed:
		return
	var size := get_viewport_rect().size
	if not dragged and (at.distance_to(Vector2(size.x - 74, 62)) < 45 or
			(finished and at.distance_to(size / 2 + Vector2(0, 55)) < 110)):
		restart.emit()
		return
	var centers := _centers()
	for i in centers.size():
		if centers[i].distance_to(at) <= RADIUS + 12:
			_touches[index] = i
			if i == 2 and previous != 2:
				jump.emit()
			break


func _process(_delta: float) -> void:
	queue_redraw()


func _label(at: Vector2, text: String, size := 23, color := Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _draw() -> void:
	var size := get_viewport_rect().size
	draw_rect(Rect2(44, 30, 374, 62), INK)
	_label(Vector2(63, 70), "FATCUBE", 24, GOLD)
	_label(Vector2(197, 70), "%02d / %02d     %d px" % [collected, total, roundi(side)])
	draw_rect(Rect2(455, 55, size.x - 625, 13), INK)
	draw_rect(Rect2(455, 55, (size.x - 625) * progress, 13), GOLD)
	draw_circle(Vector2(size.x - 74, 62), 39, INK)
	_label(Vector2(size.x - 101, 68), "RESET", 17)
	if finished:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.06, 0.09, 0.21, 0.64))
		var mid := size / 2
		draw_rect(Rect2(mid - Vector2(240, 130), Vector2(480, 260)), INK)
		_label(mid + Vector2(-150, -51), "Garden cleared!", 37, GOLD)
		_label(mid + Vector2(-149, 0), "%d / %d shapes    •    %d px" % [collected, total, roundi(side)], 25)
		draw_rect(Rect2(mid + Vector2(-110, 25), Vector2(220, 62)), GOLD)
		_label(mid + Vector2(-71, 64), "PLAY AGAIN", 23, INK)
		return
	var centers := _centers()
	for i in centers.size():
		var center := centers[i]
		var active := _touches.values().has(i)
		draw_circle(center, RADIUS, INK)
		draw_circle(center, RADIUS - 5, GOLD if active else Color("466187"))
		var dir := [Vector2.LEFT, Vector2.RIGHT, Vector2.UP][i] as Vector2
		var tip := center + dir * 23
		var wing := dir.orthogonal() * 23
		var tail := center - dir * 13
		draw_polyline(PackedVector2Array([tail + wing, tip, tail - wing]), INK if active else Color.WHITE, 10, true)
