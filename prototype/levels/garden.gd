extends Node2D

const Food = preload("res://actors/food.gd")
const Monster = preload("res://actors/monster.gd")
const Cube = preload("res://actors/cube.gd")
const HUD = preload("res://ui/hud.gd")
const FLOOR := 546
const GOAL := 6740
const END := GOAL + 300
const STEPS := [
	Rect2(4460, 446, 245, 100), Rect2(4705, 336, 220, 210),
	Rect2(4925, 212, 520, 334),
	Rect2(5445, 322, 205, 224), Rect2(5650, 446, 200, 100),
]
const WALLS := [
	Rect2(0, FLOOR, END, 600),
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
	total = food.size()
	for bounds in [Vector2(795, 1015), Vector2(1485, 1800), Vector2(2260, 2490),
			Vector2(2890, 3220), Vector2(3600, 3790)]:
		_patrol(bounds, FLOOR, 82)
	_patrol(Vector2(5110, 5395), STEPS[2].position.y, 155)
	_patrol(Vector2(5910, 6060), FLOOR, 165)
	_patrol(Vector2(6350, 6630), FLOOR, 195)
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
	cube.direction = hud.axis()
	var half := cube.side / 2
	var bounds := Rect2(cube.position - Vector2.ONE * half, Vector2.ONE * cube.side)
	for item in food:
		if bounds.grow(item.diameter * 0.45).has_point(item.position):
			cube.eat(item.diameter)
			$Pickup.pitch_scale = remap(item.diameter, 28, 56, 1.18, 0.9)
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

	var width := get_viewport_rect().size.x
	var center := clampf(cube.position.x + width * 0.19, width / 2, maxf(width / 2, END - width / 2))
	$Camera.position.x = center
	# Keep the summit visible without following every jump on flat ground.
	var climb := clampf((cube.position.x - 4210) / 710, 0, 1)
	var descent := clampf((5860 - cube.position.x) / 500, 0, 1)
	$Camera.position.y = 360 - 246 * minf(climb, descent)
	$Sky/Vista.scroll = center - width / 2
	hud.progress = clampf(cube.position.x / GOAL, 0, 1)
	if cube.position.x >= GOAL:
		finished = true
		hud.finished = true
		for actor in food + enemies + [cube]:
			actor.set_physics_process(false)


func _draw() -> void:
	for rect in WALLS + STEPS + LEDGES:
		draw_rect(rect, Color("25415a"))
		draw_rect(rect.grow(-4), Color("326079"))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 14)), Color("4bd5a0"))
		draw_rect(Rect2(rect.position, Vector2(rect.size.x, 5)), Color("d5fc93"))
		for x in range(int(rect.position.x) + 12, int(rect.end.x) - 8, 35):
			draw_circle(Vector2(x, rect.position.y + 21), 3, Color("1d3d59"))
			if rect.size.y > 60:
				draw_line(Vector2(x, rect.position.y + 48), Vector2(x + 13, rect.position.y + 35), Color("41738c"), 5)
	draw_line(Vector2(GOAL, FLOOR), Vector2(GOAL, 300), Color("203457"), 9)
	draw_colored_polygon(PackedVector2Array([Vector2(GOAL, 302), Vector2(GOAL + 120, 343), Vector2(GOAL, 382)]), Color("ff5c57"))
	draw_circle(Vector2(GOAL, 296), 12, Color("ffc94e"))
	draw_string(ThemeDB.fallback_font, Vector2(GOAL + 15, 350), "FINISH", HORIZONTAL_ALIGNMENT_LEFT, -1, 19)
