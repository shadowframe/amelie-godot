extends Node2D

const BOUNDS = Vector2(640, 448)
const BLUE = preload("res://assets/forestVillage_ [version 2.0]/buildings_/blueHouse_0_0.png")
const RED = preload("res://assets/forestVillage_ [version 2.0]/buildings_/redHouse_1_0.png")
const OBJECTS = preload("res://assets/fantasy_ [version 2.0]/forest_/forest_ [resources].png")
const FOUNTAIN = preload("res://assets/fantasy_ [version 2.0]/forest_/forest_ [fountain].png")
const FENCES = preload("res://assets/fantasy_ [version 2.0]/forest_/forest_ [fencesAndWalls].png")
var rng := RandomNumberGenerator.new()
var animated: Array[Sprite2D] = []
var elapsed := 0.0

func _ready() -> void:
	rng.seed = 1987
	_meadow()
	for x in [0, 640]:
		_obstacle(Vector2(x, 448), Vector2(52,448))
	for y in [26,448]:
		_obstacle(Vector2(320, y), Vector2(640,26))
	_prop(BLUE, Rect2(16, 16, 96, 96), Vector2(223,207), Vector2(76,45))
	_prop(RED, Rect2(16, 16, 96, 112), Vector2(425,192), Vector2(76,66))
	_prop(FOUNTAIN, Rect2(16, 16, 64, 64), Vector2(317,215), Vector2(60,57))
	for start in [Vector2(146,235),Vector2(394,232),Vector2(135,342),Vector2(399,340)]:
		for i in 4:
			_prop(FENCES, Rect2(20,16,16,16), start + Vector2(i*16,0), Vector2(16,6))
	for p in [Vector2(260,213), Vector2(378,196), Vector2(393,196), Vector2(271,325)]:
		_prop(OBJECTS, Rect2(16,96,16,16), p, Vector2(12,9))
	var trees := [_oak(0),_oak(1),_oak(2)]
	for y in range(24,480,22):
		for x in range(0,670,26):
			var edge := x < 36 or x > 610 or y < 44 or y > 425
			if not edge and (abs(x-320)<45 or abs(y-270)<36 or (x>130 and x<490 and y>110 and y<365) or rng.randf()<0.34):
				continue
			var pos := Vector2(x+rng.randi_range(-9,9), y+rng.randi_range(-6,6))
			_prop(trees[rng.randi_range(0,2)], Rect2(0,0,42,52), pos, Vector2(17,10))
	for p in [Vector2(184,206), Vector2(466,194), Vector2(124,239), Vector2(498,238), Vector2(232,350), Vector2(427,361)]:
		_prop(trees[rng.randi_range(0,2)], Rect2(0,0,42,52), p, Vector2(17,10))
	for i in 45:
		var pos := Vector2(rng.randi_range(32,608),rng.randi_range(46,412))
		if _path(pos) or (pos.x>120 and pos.x<510 and pos.y<360):
			continue
		_prop(OBJECTS, Rect2(64,48,16,16), pos, Vector2(10,6))

func _obstacle(pos: Vector2, extent: Vector2) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.position = pos
	add_child(body)
	if extent != Vector2.ZERO:
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = extent
		shape.position.y = -extent.y/2
		body.add_child(shape)
	return body

func _prop(sheet: Texture2D, region: Rect2, pos: Vector2, extent: Vector2) -> void:
	var sprite := Sprite2D.new()
	sprite.texture = sheet
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.position.y = -region.size.y/2
	_obstacle(pos, extent).add_child(sprite)
	if sheet == BLUE or sheet == RED or sheet == FOUNTAIN:
		animated.append(sprite)

func _process(delta: float) -> void:
	elapsed += delta
	for sprite in animated:
		var frame := int(elapsed * 6) % (4 if sprite.texture == FOUNTAIN else 8)
		var rect := sprite.region_rect
		rect.position = Vector2(16, 16) + Vector2(frame % 4, floori(frame / 4.0)) * rect.size
		sprite.region_rect = rect

func _path(p: Vector2) -> bool:
	return absf(p.y-269-7*sin(p.x*0.031)) < 14 or absf(p.x-318-6*sin(p.y*0.044)) < 14 or p.distance_to(Vector2(318,193)) < 58 or (absf(p.x-203)<10 and p.y>180 and p.y<270) or (absf(p.x-405)<10 and p.y>176 and p.y<270)

func _meadow() -> void:
	var image := Image.create_empty(640,448,false,Image.FORMAT_RGBA8)
	var grass := Color("909849")
	var dirt := Color("bf995e")
	for y in 448:
		for x in 640:
			var p := Vector2(x,y)
			var on_path := _path(p + Vector2(rng.randi_range(-1,1),rng.randi_range(-1,1)))
			var col := dirt if on_path else grass
			if not on_path and sin(x*0.067 + sin(y*0.1)) + cos(y*0.084 + sin(x*0.1)) > 1:
				col = Color("889346")
			if rng.randf() < 0.028:
				col = col.lightened(0.13) if rng.randf()<0.5 else col.darkened(0.12)
			image.set_pixel(x,y,col)
	for i in 1700:
		var p := Vector2i(rng.randi_range(3,636),rng.randi_range(4,444))
		if _path(p):
			continue
		image.set_pixelv(p,Color("586535"))
		image.set_pixelv(p+Vector2i(-1,-1),Color("697735"))
		image.set_pixelv(p+Vector2i(1,-1),Color("b8bb58"))
		if i%6 == 0:
			image.set_pixelv(p+Vector2i(0,-2),Color("fff1ba") if i%4 else Color("ee9661"))
	var ground := Sprite2D.new()
	ground.texture = ImageTexture.create_from_image(image)
	ground.centered = false
	ground.z_index = -1
	add_child(ground)

func _oak(variant: int) -> Texture2D:
	var img := Image.create_empty(42,52,false,Image.FORMAT_RGBA8)
	img.fill_rect(Rect2i(16,29,10,22), Color("362e37"))
	img.fill_rect(Rect2i(18,34,4,16), Color("875135"))
	img.fill_rect(Rect2i(22,36,2,14), Color("593735"))
	var light := [Color("95ae4a"), Color("c29f47"), Color("70a157")]
	var mid := [Color("64863c"),Color("95803a"),Color("467853")]
	for center in [Vector2i(21,29),Vector2i(11,26),Vector2i(30,25),Vector2i(17,18),Vector2i(27,16),Vector2i(20,11)]:
		for y in range(-10,11):
			for x in range(-10,11):
				var r := x*x+y*y
				if r>109: continue
				var color := Color("283b38")
				var shade := y+x*0.32+r*0.05+rng.randi_range(-2,2)
				if r<88:
					color = Color("365538") if shade>6 else mid[variant]
					if shade < -1: color = light[variant]
				img.set_pixelv(center+Vector2i(x,y),color)
	return ImageTexture.create_from_image(img)

# Rasterpunkte bezeichnen die Fußposition. Die Hindernisse um die Füße erweitern.
const STEP := 4
var grid := AStarGrid2D.new()

func _build_grid() -> void:
	grid.region = Rect2i(Vector2i.ZERO, Vector2i(BOUNDS) / STEP)
	grid.cell_size = Vector2.ONE * STEP
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for body in get_children():
		if not body is StaticBody2D or not body.get_child_count():
			continue
		var collider = body.get_child(0)
		if not collider is CollisionShape2D:
			continue
		var extent: Vector2 = collider.shape.size
		var corner: Vector2 = body.position + collider.position - extent / 2
		var first := Vector2i(((corner - Vector2(5, 0)) / STEP).ceil())
		var last := Vector2i(((corner + extent + Vector2(5, 5)) / STEP).floor())
		grid.fill_solid_region(Rect2i(first, last - first + Vector2i.ONE).intersection(grid.region))

func _nearest_free(pos: Vector2) -> Vector2i:
	var cell := Vector2i((pos / STEP).round())
	var best := Vector2i(-1,-1)
	var distance := INF
	for radius in 13:
		for y in range(cell.y-radius, cell.y+radius+1):
			for x in range(cell.x-radius, cell.x+radius+1):
				var point := Vector2i(x,y)
				if grid.region.has_point(point) and not grid.is_point_solid(point):
					var d := pos.distance_squared_to(Vector2(point) * STEP)
					if d < distance:
						distance = d
						best = point
		if best.x >= 0:
			break
	return best

func route(start: Vector2, target: Vector2) -> PackedVector2Array:
	if grid.is_dirty() or grid.region.size == Vector2i.ZERO:
		_build_grid()
	var a := _nearest_free(start)
	var b := _nearest_free(target)
	if a.x < 0 or b.x < 0:
		return PackedVector2Array()
	return grid.get_point_path(a, b, true)
