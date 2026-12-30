extends CharacterBody2D

const SHEET = preload("res://assets/amelie/animation/amelie.png")
const DIRECTIONS = ["unten", "links", "rechts", "oben"]
const ACTIONS = ["idle", "gehen", "rennen", "interaktion", "treffer"]
const COUNTS = [4, 8, 8, 4, 3]
var sprite := AnimatedSprite2D.new()
var facing := "unten"
var running := false

static func create_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	var index := 0
	for direction in DIRECTIONS:
		for action in ACTIONS.size():
			var name: String = ACTIONS[action] + "_" + direction
			frames.add_animation(name)
			frames.set_animation_speed(name, 1.0 / [0.18, 0.12, 0.085, 0.12, 0.12][action])
			frames.set_animation_loop(name, action < 3)
			for i in COUNTS[action]:
				var texture := AtlasTexture.new()
				texture.atlas = SHEET
				texture.region = Rect2(index * 32, 0, 32, 32)
				frames.add_frame(name, texture)
				index += 1
	return frames

func _ready() -> void:
	add_child(marker)
	marker.top_level = true
	marker.hide()
	sprite.sprite_frames = create_frames()
	sprite.position.y = -14
	add_child(sprite)
	sprite.play("idle_unten")

var path := PackedVector2Array()
var marker := Line2D.new()
var fast := false

func walk_to(target: Vector2, sprint: bool) -> void:
	path = get_parent().route(position, target)
	fast = sprint
	if marker.points.is_empty():
		marker.points = PackedVector2Array([Vector2(0,-3),Vector2(5,0),Vector2(0,3),Vector2(-5,0),Vector2(0,-3)])
		marker.width = 1.5
		marker.default_color = Color("fff7ae")
		marker.z_index = 2
	marker.visible = not path.is_empty()
	if marker.visible:
		marker.position = path[-1]

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("west", "east", "north", "south")
	if direction != Vector2.ZERO:
		path.clear()
	while not path.is_empty() and position.distance_to(path[0]) < 0.1:
		path.remove_at(0)
	running = Input.is_action_pressed("sprint") or (fast and not path.is_empty())
	var speed := 112.0 if running else 70.0
	if not path.is_empty():
		direction = position.direction_to(path[0])
		speed = minf(speed, position.distance_to(path[0]) / delta)
	if direction.length_squared() > 0.0025:
		if absf(direction.x) > absf(direction.y):
			facing = "links" if direction.x < 0 else "rechts"
		else:
			facing = "oben" if direction.y < 0 else "unten"
	velocity = direction * speed
	move_and_slide()
	if not path.is_empty() and get_position_delta().length() < 0.001:
		path.clear()
	marker.visible = not path.is_empty()
	sprite.play(("rennen" if running else "gehen") + "_" + facing if get_position_delta().length_squared() > 0.00001 else "idle_" + facing)
	sprite.speed_scale = 1.0
