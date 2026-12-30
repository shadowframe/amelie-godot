extends Node

const DIRECTIONS = ["west", "east", "north", "south"]
@onready var world = $Screen/World
@onready var player = $Screen/World/Clearing/Player
@onready var camera = $Screen/World/Camera
var close_view := false
var deadzone := 0.22
var pad := false
var menu := false
var selected := 0
var panel := ColorRect.new()
var label := Label.new()
var hint := Label.new()
var surface := Control.new()
var toolbar := HBoxContainer.new()
var choices: Array[Button] = []
var hint_time := 6.0

func _ready() -> void:
	_bind("west", [KEY_A, KEY_LEFT], JOY_BUTTON_DPAD_LEFT, -1)
	_bind("east", [KEY_D, KEY_RIGHT], JOY_BUTTON_DPAD_RIGHT, 1)
	_bind("north", [KEY_W, KEY_UP], JOY_BUTTON_DPAD_UP, -2)
	_bind("south", [KEY_S, KEY_DOWN], JOY_BUTTON_DPAD_DOWN, 2)
	_bind("sprint", [KEY_SHIFT], JOY_BUTTON_B)
	_bind("pause_game", [KEY_ESCAPE, KEY_P], JOY_BUTTON_START)
	_bind("accept_game", [KEY_ENTER, KEY_E], JOY_BUTTON_A)
	_bind("zoom_game", [KEY_Z], JOY_BUTTON_Y)
	_bind("fullscreen", [KEY_F11], JOY_BUTTON_BACK)
	pad = not Input.get_connected_joypads().is_empty()
	Input.joy_connection_changed.connect(_connection)
	surface.gui_input.connect(_point)
	add_child(surface)
	move_child(surface, $UI.get_index())
	Input.emulate_mouse_from_touch = true
	$UI.add_child(toolbar)
	_button(toolbar, "Zoom", Vector2(52, 27), _activate.bind(1))
	_button(toolbar, "Menü", Vector2(54, 27), _open_menu)
	for i in 4:
		var b := _button(panel, "", Vector2(212 if i == 2 else 256, 28), _activate.bind(i))
		b.position = Vector2(12, 31 + 32*i)
		choices.append(b)
	_button(panel, "−", Vector2(36,28), _activate.bind(2,-1)).position = Vector2(12,95)
	choices[2].position.x = 52
	choices[2].custom_minimum_size.x = 176
	_button(panel, "+", Vector2(36,28), _activate.bind(2,1)).position = Vector2(232,95)
	panel.color = Color("201e32f7")
	panel.size = Vector2(280, 164)
	$UI.add_child(panel)
	panel.add_child(label)
	label.position = Vector2(16, 10)
	$UI.add_child(hint)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for item in [label, hint]:
		item.add_theme_font_size_override("font_size", 12)
		item.add_theme_color_override("font_color", Color("fff3cb"))
		item.add_theme_color_override("font_outline_color", Color("201e32"))
		item.add_theme_constant_override("outline_size", 3)
	get_viewport().size_changed.connect(_layout)
	_layout()
	_refresh()

func _bind(action: String, keys: Array, button: int, axis := 0) -> void:
	InputMap.add_action(action, deadzone)
	for key in keys:
		var k := InputEventKey.new()
		k.physical_keycode = key
		InputMap.action_add_event(action, k)
	var b := InputEventJoypadButton.new()
	b.button_index = button
	InputMap.action_add_event(action, b)
	if axis:
		var a := InputEventJoypadMotion.new()
		a.axis = absi(axis) - 1
		a.axis_value = signi(axis)
		InputMap.action_add_event(action, a)

func _layout() -> void:
	var window := get_viewport().get_visible_rect().size
	# Keep roughly the same amount of world visible in either orientation.
	if window.x <= 0 or window.y <= 0:
		return
	var reference := sqrt(window.x * window.y / (320.0 * 200.0))
	var bounds: Vector2 = world.get_node("Clearing").BOUNDS
	var minimum := ceilf(maxf(window.x / bounds.x, window.y / bounds.y))
	var wide := maxf(minimum, roundf(reference))
	var factor := maxf(wide + 1, roundf(reference * 4 / 3)) if close_view else wide
	# Even dimensions keep the camera center on an integer world pixel.
	var base := (window / (2 * factor)).ceil() * 2
	world.size = Vector2i(base)
	$Screen.size = base
	$Screen.scale = Vector2.ONE * factor
	$Screen.position = ((window - base * factor) / 2).floor()
	surface.position = $Screen.position
	surface.size = base * factor
	_layout_ui(window, reference)
	_follow()

func _layout_ui(window: Vector2, reference: float) -> void:
	var ui_scale := minf(maxf(1.65, reference), minf(window.x / 304, window.y / 188))
	# Taller touch targets when portrait width limits the panel scale.
	var extra := clampf(floorf((window.y / ui_scale - 188) / 4), 0, 16)
	panel.size.y = 164 + 4 * extra
	for item in panel.get_children():
		if item is Button:
			var row := choices.find(item)
			if row < 0:
				row = 2
			item.position.y = 31 + (32 + extra) * row
			item.custom_minimum_size.y = 28 + extra
			item.size.y = 28 + extra
	panel.scale = Vector2.ONE * ui_scale
	panel.position = ((window - panel.size * ui_scale) / 2).floor()
	var bar_scale := minf(maxf(1.65, reference), minf(window.x / 230, window.y / 170))
	toolbar.scale = Vector2.ONE * bar_scale
	toolbar.position = Vector2(window.x - 118 * bar_scale, 7 * bar_scale).floor()
	hint.scale = Vector2.ONE * ui_scale
	hint.position = Vector2((window.x - hint.get_minimum_size().x * ui_scale) / 2, window.y - 26 * ui_scale).floor()

func _follow() -> void:
	var half := Vector2(world.size) / 2
	var offset := Vector2(0, minf(34, floorf(half.y * 0.45)))
	camera.position = (player.position.round() - offset).clamp(half, world.get_node("Clearing").BOUNDS - half)
	camera.force_update_scroll()

func _process(delta: float) -> void:
	_follow()
	if not menu:
		hint_time -= delta
		hint.visible = hint_time > 0

func _connection(_id: int, connected: bool) -> void:
	if not connected and pad:
		menu = true
		selected = 0
	pad = not Input.get_connected_joypads().is_empty()
	_refresh()

func _input(event: InputEvent) -> void:
	if not is_node_ready():
		return
	if event is InputEventJoypadMotion and absf(event.axis_value) < 0.45:
		return
	var was_pad := pad
	if event is InputEventJoypadButton or event is InputEventJoypadMotion:
		pad = true
	elif event is InputEventKey:
		pad = false
	if was_pad != pad:
		_refresh()

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause_game") or (menu and Input.is_action_just_pressed("sprint")):
		menu = not menu
		selected = 0
	elif Input.is_action_just_pressed("zoom_game"):
		close_view = not close_view
		_layout()
	elif Input.is_action_just_pressed("fullscreen"):
		_fullscreen()
	elif menu:
		var change := int(Input.is_action_just_pressed("south")) - int(Input.is_action_just_pressed("north"))
		var step := int(Input.is_action_just_pressed("east")) - int(Input.is_action_just_pressed("west"))
		var confirm := Input.is_action_just_pressed("accept_game")
		if change:
			selected = posmod(selected + change, 4)
		elif confirm or (step and selected in [1,2]):
			_activate(selected, step if step else 1)
			return
		else:
			return
	else:
		return
	_refresh()

func _button(parent: Control, title: String, extent: Vector2, callback: Callable) -> Button:
	var button := Button.new()
	button.text = title
	button.custom_minimum_size = extent
	button.focus_mode = Control.FOCUS_NONE
	button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color("fff3cb"))
	button.pressed.connect(callback)
	parent.add_child(button)
	return button

func _point(event: InputEvent) -> void:
	if menu or not event is InputEventMouseButton or not event.pressed:
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		var local: Vector2 = event.position / $Screen.scale
		player.walk_to(world.canvas_transform.affine_inverse() * local, event.double_click)
		hint_time = 0

func _open_menu() -> void:
	menu = true
	selected = 0
	_refresh()

func _activate(index: int, step := 1) -> void:
	if menu:
		selected = index
	match index:
		0:
			menu = false
		1:
			close_view = not close_view
			_layout()
		2:
			deadzone = clampf(deadzone + step * 0.02, 0.1, 0.5)
			for action in DIRECTIONS:
				InputMap.action_set_deadzone(action, deadzone)
		3:
			_fullscreen()
	_refresh()

func _fullscreen() -> void:
	var window := get_window()
	window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

func _refresh() -> void:
	world.get_node("Clearing").process_mode = PROCESS_MODE_DISABLED if menu else PROCESS_MODE_INHERIT
	panel.visible = menu
	hint.visible = not menu and hint_time > 0
	hint.text = "Stick / Kreuz   ·   Y Zoom   ·   Start Menü" if pad else "Tippen oder klicken   ·   WASD"
	hint.add_theme_color_override("font_outline_color", Color("171421"))
	_layout()
	toolbar.visible = not menu
	label.text = "AMELIE     /     Waldlichtung     ·     0.1.1"
	var rows := ["Weiter", "Ansicht   ·   %s" % ("Nah" if close_view else "Weit"), "Stick-Totzone   %d %%" % roundi(deadzone * 100), "Vollbild umschalten"]
	for i in rows.size():
		choices[i].text = ("›   " if i == selected else "") + rows[i]
