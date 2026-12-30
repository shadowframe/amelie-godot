extends CharacterBody2D

const SHEET = preload("res://assets/camelot_ [version 1.0]/guinevere_.png")
var sprite := AnimatedSprite2D.new()
var facing := "right"
var running := false

func _ready() -> void:
	add_child(marker)
	marker.top_level = true
	marker.hide()
	var frames := SpriteFrames.new()
	for side in ["right", "left"]:
		for action in ["idle", "run"]:
			var anim: String = action + side
			frames.add_animation(anim)
			frames.set_animation_speed(anim, 10 if action == "run" else 4)
			for i in range(8 if action == "run" else 4):
				var frame := AtlasTexture.new()
				frame.atlas = SHEET
				var column := i % 4 + (4 if side == "left" else 0)
				var row := i / 4 + (1 if action == "run" else 0)
				frame.region = Rect2(column * 32, row * 32, 32, 32)
				frames.add_frame(anim, frame)
	sprite.sprite_frames = frames
	sprite.position.y = -12
	add_child(sprite)
	sprite.play("idleright")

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
	if absf(direction.x) > 0.05:
		facing = "left" if direction.x < 0 else "right"
	velocity = direction * speed
	move_and_slide()
	if not path.is_empty() and get_position_delta().length() < 0.001:
		path.clear()
	marker.visible = not path.is_empty()
	sprite.play(("run" if get_position_delta().length_squared() > 0.00001 else "idle") + facing)
	sprite.speed_scale = 1.45 if running and velocity != Vector2.ZERO else 1.0
