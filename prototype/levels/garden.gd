extends Node2D

const Food = preload("res://actors/food.gd")
const Monster = preload("res://actors/monster.gd")
const Cube = preload("res://actors/cube.gd")
const HUD = preload("res://ui/hud.gd")
const BANK := preload("res://art/bank.webp")
const IVY := preload("res://art/ivy.webp")
const NEAR := preload("res://art/near.webp")
const FLOOR := 546
const Mine = preload("res://levels/mine.gd")
const GOAL := 14500
const END := GOAL + 300
const STEPS := [
	Rect2(4460, 446, 245, 100), Rect2(4705, 336, 220, 210),
	Rect2(4925, 212, 520, 334),
	Rect2(5445, 322, 205, 224), Rect2(5650, 446, 200, 100),
]
const WALLS := [
	Rect2(0, FLOOR, Mine.DROP, 1600),
	Rect2(Mine.EXIT, FLOOR, END - Mine.EXIT, 1600),
	Rect2(535, 464, 94, 82), Rect2(1210, 438, 108, 108),
	Rect2(2040, 422, 102, 124), Rect2(2660, 454, 85, 92),
	Rect2(3390, 428, 108, 118), Rect2(3900, 448, 90, 98),
	Rect2(6150, 410, 105, 136),
]
const LEDGES := [
	Rect2(756, 368, 212, 31), Rect2(1450, 338, 195, 31),
	Rect2(1740, 265, 175, 31), Rect2(2245, 325, 190, 31),
	Rect2(2860, 362, 176, 31), Rect2(3140, 300, 166, 31),
	Rect2(3595, 335, 180, 31), Rect2(4100, 355, 155, 31),
]

@onready var cube: Cube = $Cube
@onready var hud: HUD = $Interface/HUD
@onready var machines := $Machinery
var riding := false
var surfaced := false
var _ride_time := 0.0
var _ride_start := 0.0
var _depth := 0.0
var collected := 0
var total := 0
var finished := false
var food: Array[Food] = []
var enemies: Array[Monster] = []


func _ready() -> void:
	for rect in WALLS + STEPS:
		_solid(rect)
	for rect in LEDGES:
		_solid(rect, true)
	for rect in Mine.ROCKS:
		_solid(rect)
	for rect in Mine.BRIDGES:
		_solid(rect, true)
	_solid(Rect2(-80, -500, 80, 1100))
	_solid(Rect2(END, -500, 80, 1100))

	# A safe introduction, a two-tier route, then a sequence of shorter jumps.
	_add_food(264, 506, Food.Kind.CIRCLE, 28)
	_add_food(382, 506, Food.Kind.TRAPEZOID, 34)
	_add_food(582, 406, Food.Kind.CUBE, 44)
	_add_food(865, 308, Food.Kind.STAR, 50)
	_add_food(1050, 496, Food.Kind.CYLINDER, 40)
	_add_food(1264, 380, Food.Kind.CIRCLE, 38)
	_add_food(1550, 278, Food.Kind.TRAPEZOID, 48)
	_add_food(1828, 205, Food.Kind.STAR, 54)
	_add_food(1980, 492, Food.Kind.CUBE, 30)
	_add_food(2095, 364, Food.Kind.CYLINDER, 44)
	_add_food(2330, 265, Food.Kind.CUBE, 46)
	_add_food(2520, 492, Food.Kind.CIRCLE, 32)
	_add_food(2704, 394, Food.Kind.STAR, 38)
	_add_food(2940, 302, Food.Kind.CYLINDER, 48)
	_add_food(3220, 240, Food.Kind.CIRCLE, 52)
	_add_food(3450, 368, Food.Kind.TRAPEZOID, 42)
	_add_food(3685, 275, Food.Kind.STAR, 48)
	_add_food(3950, 385, Food.Kind.CUBE, 44)
	_add_food(4180, 293, Food.Kind.STAR, 56)
	_add_food(4580, 382, Food.Kind.CIRCLE, 34)
	_add_food(4815, 270, Food.Kind.CYLINDER, 40)
	_add_food(5010, 145, Food.Kind.CUBE, 46)
	_add_food(5240, 62, Food.Kind.STAR, 52)
	_add_food(5545, 258, Food.Kind.TRAPEZOID, 42)
	_add_food(5750, 382, Food.Kind.CIRCLE, 34)
	_add_food(6200, 344, Food.Kind.CUBE, 48)
	_add_food(6510, 394, Food.Kind.STAR, 56)
	_add_food(7200, 874, Food.Kind.CIRCLE, 78)
	_add_food(7440, 1320, Food.Kind.CUBE, 90)
	_add_food(7740, 1570, Food.Kind.TRAPEZOID, 62)
	_add_food(8060, 1485, Food.Kind.STAR, 96)
	_add_food(8470, 1450, Food.Kind.CYLINDER, 84)
	_add_food(8900, 1330, Food.Kind.CUBE, 102)
	_add_food(9530, 1550, Food.Kind.CIRCLE, 56)
	_add_food(9880, 1470, Food.Kind.STAR, 110)
	_add_food(10280, 1440, Food.Kind.TRAPEZOID, 86)
	_add_food(10620, 1340, Food.Kind.CYLINDER, 76)
	_add_food(11020, 1260, Food.Kind.STAR, 120)
	_add_food(11530, 1500, Food.Kind.CIRCLE, 60)
	_add_food(12040, 1485, Food.Kind.CUBE, 96)
	_add_food(12400, 1430, Food.Kind.CYLINDER, 78)
	_add_food(12800, 1490, Food.Kind.STAR, 112)
	_add_food(13110, 1560, Food.Kind.CIRCLE, 52)
	total = food.size()
	for bounds in [Vector2(795, 1015), Vector2(1485, 1800), Vector2(2260, 2490),
			Vector2(2890, 3220), Vector2(3600, 3790)]:
		_patrol(bounds, FLOOR, 82)
	_patrol(Vector2(5110, 5395), STEPS[2].position.y, 155)
	_patrol(Vector2(5910, 6060), FLOOR, 165)
	_patrol(Vector2(6350, 6630), FLOOR, 195)
	_patrol(Vector2(7690, 7900), Mine.BOTTOM, 160)
	_patrol(Vector2(8660, 9070), Mine.BOTTOM, 205)
	_patrol(Vector2(9510, 9740), Mine.BOTTOM, 180)
	_patrol(Vector2(10900, 11120), 1426, 150)
	_patrol(Vector2(11610, 11860), Mine.BOTTOM, 218)
	_patrol(Vector2(12580, 12700), Mine.BOTTOM, 180)
	hud.jump.connect(cube.request_jump)
	hud.restart.connect(_restart)
	cube.size_changed.connect(_update_size)
	_update_size(cube.side)
	hud.total = total
	# Run contact checks after the actors have moved.
	process_physics_priority = 1


func _patrol(bounds: Vector2, surface: float, speed: float) -> void:
	var enemy := Monster.new()
	enemy.patrol = bounds
	enemy.speed = speed
	enemy.position = Vector2(bounds.x, surface - Monster.HALF.y)
	add_child(enemy)
	enemies.append(enemy)


func _solid(rect: Rect2, one_way := false) -> void:
	var body := StaticBody2D.new()
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var collider := CollisionShape2D.new()
	collider.shape = shape
	collider.one_way_collision = one_way
	body.position = rect.get_center()
	body.add_child(collider)
	add_child(body)


func _add_food(x: float, y: float, kind: Food.Kind, diameter: float) -> void:
	var pickup := Food.new()
	pickup.setup(Vector2(x, y), kind, diameter)
	add_child(pickup)
	food.append(pickup)


func _update_size(value: float) -> void:
	hud.side = value


func _restart() -> void:
	get_tree().reload_current_scene.call_deferred()


func _physics_process(delta: float) -> void:
	if finished:
		return
	if riding:
		_ride(delta)
		_track_camera()
		return
	cube.direction = hud.axis()
	var half := cube.side / 2
	var bounds := Rect2(cube.position - Vector2.ONE * half, Vector2.ONE * cube.side)
	for item in food:
		if bounds.grow(item.diameter * 0.45).has_point(item.position):
			cube.eat(item.diameter)
			$Pickup.pitch_scale = remap(item.diameter, 28, 120, 1.18, 0.72)
			$Pickup.play()
			collected += 1
			hud.collected = collected
			food.erase(item)
			item.queue_free()
			break
	for enemy in enemies:
		var top := enemy.position.y - Monster.HALF.y
		if not bounds.intersects(Rect2(enemy.position - Monster.HALF, Monster.HALF * 2)):
			continue
		if cube.velocity.y > 0 and bounds.end.y - cube.velocity.y * delta <= top + 6:
			cube.bounce()
			$Stomp.play()
			enemies.erase(enemy)
			enemy.queue_free()
			break
		cube.hurt(enemy.position.x)

	if not surfaced and cube.position.y > FLOOR:
		machines.check_hazards(cube)
		if cube.position.x >= Mine.LIFT + cube.side / 2 and cube.is_on_floor():
			riding = true
			_ride_start = cube.position.x
			cube.velocity = Vector2.ZERO
			cube.set_physics_process(false)
	_track_camera()
	hud.progress = clampf(cube.position.x / GOAL, 0, 1)
	if surfaced and cube.position.x >= GOAL:
		finished = true
		hud.finished = true
		for actor in food + enemies + [cube]:
			actor.set_physics_process(false)


func _ride(delta: float) -> void:
	_ride_time += delta
	var center := (Mine.LIFT + Mine.EXIT) * 0.5
	cube.position.x = lerpf(_ride_start, center, smoothstep(0, 0.55, _ride_time))
	machines.deck = lerpf(Mine.BOTTOM, FLOOR, smoothstep(0.55, 4.0, _ride_time))
	cube.position.y = machines.deck - cube.side / 2
	cube.queue_redraw()
	if _ride_time >= 4.0:
		_solid(Rect2(Mine.LIFT, FLOOR, Mine.EXIT - Mine.LIFT, 36))
		surfaced = true
		riding = false
		cube.set_physics_process(true)


func _track_camera() -> void:
	var width := get_viewport_rect().size.x
	var center := clampf(cube.position.x + width * 0.19, width / 2, maxf(width / 2, END - width / 2))
	var climb := clampf((cube.position.x - 4210) / 710, 0, 1)
	var descent := clampf((5860 - cube.position.x) / 500, 0, 1)
	# Follow only the descent in the shaft, not each subsequent jump.
	if riding or surfaced:
		_depth = machines.deck - FLOOR
	elif cube.position.x >= Mine.DROP:
		_depth = maxf(_depth, cube.position.y + cube.side / 2 - FLOOR)
	var rise := smoothstep(10000, 10850, cube.position.x) * (1 - smoothstep(11150, 11600, cube.position.x))
	var camera_y := 360 + _depth - 246 * minf(climb, descent) - 145 * rise
	var headroom := cube.position.y - cube.side * 0.65 + 238
	$Camera.position = Vector2(center, minf(camera_y, headroom))
	$Sky/Vista.scroll = center - width / 2
	$Sky/Vista.elevation = 360 - $Camera.position.y
	$Sky.visible = _depth < 880
	var mix := smoothstep(40, 920, _depth)
	$Daybreak.volume_db = -11 + linear_to_db(maxf(0.0001, 1.0 - mix))
	$Depths.volume_db = -10 + linear_to_db(maxf(0.0001, mix))


func _draw() -> void:
	for rect in WALLS + STEPS + LEDGES:
		_draw_bank(rect)
	for x in range(0, Mine.DROP - 340, 490):
		var h := 146 + sin(x) * 38
		draw_texture_rect(NEAR, Rect2(x - 64, FLOOR + 170 - h, 330, 240), false, Color("464837"))
	draw_line(Vector2(GOAL, FLOOR), Vector2(GOAL, 300), Color("203457"), 9)
	draw_colored_polygon(PackedVector2Array([Vector2(GOAL, 302), Vector2(GOAL + 120, 343), Vector2(GOAL, 382)]), Color("ff5c57"))
	draw_circle(Vector2(GOAL, 296), 12, Color("ffc94e"))
	draw_string(ThemeDB.fallback_font, Vector2(GOAL + 15, 350), "FINISH", HORIZONTAL_ALIGNMENT_LEFT, -1, 19)


func _draw_bank(rect: Rect2) -> void:
	# The walkable lip is at row 77 of the illustration. Crop instead of stretching it.
	draw_rect(rect, Color("111419"))
	var height := minf(rect.size.y, 220)
	var x := rect.position.x
	while x < rect.end.x:
		var span := minf(900, rect.end.x - x)
		var start := fmod(x * 1.37, BANK.get_width() - span * 1.6)
		var source := Rect2(start, 29, span * 1.6, height * 1.6 + 48)
		draw_texture_rect_region(BANK, Rect2(x, rect.position.y - 30, span, height + 30), source)
		x += span
	draw_line(rect.position, rect.position + Vector2.RIGHT * rect.size.x, Color("ffdf85ad"), 2)
	if rect in LEDGES:
		var start := fmod(rect.position.x, IVY.get_width() - rect.size.x * 2)
		draw_texture_rect_region(IVY, Rect2(rect.position.x, rect.end.y - 7, rect.size.x, 89),
				Rect2(start, 0, rect.size.x * 2, 230))
