extends Node

const DIRECTIONS = ["west", "east", "north", "south"]
@onready var world = $Screen/World
@onready var player = $Screen/World/Clearing/Amelie
@onready var camera = $Screen/World/Camera
var battle = preload("res://scripts/combat.gd").new()
var enemy := Node2D.new()
var enemy_alive := true
var enemy_cooldown := false
var enemy_time := 0.0
var deadzone := 0.22
var pad := false
var menu := false
var selected := 0
var selection_arrow := Polygon2D.new()
var panel := ColorRect.new()
var label := Label.new()
var hint := Label.new()
var surface := Control.new()
var toolbar := HBoxContainer.new()
var choices: Array[Button] = []
var character_test := false
var test_panel := ColorRect.new()
var character_select := Button.new()
var animation_select := Button.new()
var preview := AnimatedSprite2D.new()
var test_back := Button.new()
var selection_background := ColorRect.new()
var selection_list := ScrollContainer.new()
var selection_items := VBoxContainer.new()
var character_index := 0
var animation_names: Array[String] = []
var list_open := false
var list_characters := false
var list_index := 0
var test_focus := 0
var suppress_menu_input := false
var help_page := -1
var guide := ColorRect.new()
var guide_title := Label.new()
var guide_values: Array[Label] = []
const DEVICES := ["Tastatur", "Joypad", "Maus & Touch"]
const ACTIONS := ["Gehen", "Rennen", "Menü", "Auswahl", "Bestätigen", "Zurück", "Totzone", "Vollbild"]
const INPUTS := [
	["WASD / Pfeile", "Umschalt halten", "M", "W / S oder hoch / runter", "E / Eingabe", "Esc", "A / D oder links / rechts", "F11"],
	["Linker Stick / Steuerkreuz", "B halten", "Start", "Stick / Kreuz hoch / runter", "A", "B", "Stick / Kreuz links / rechts", "Back / Select"],
	["Ziel anklicken / antippen", "Doppelklick", "Menü", "Eintrag berühren", "Klick / Tipp", "Zurück / Weiter", "- / +", "Vollbild umschalten"]
]
var hint_time := 6.0

func _ready() -> void:
	_bind("west", [KEY_A, KEY_LEFT], JOY_BUTTON_DPAD_LEFT, -1)
	_bind("east", [KEY_D, KEY_RIGHT], JOY_BUTTON_DPAD_RIGHT, 1)
	_bind("north", [KEY_W, KEY_UP], JOY_BUTTON_DPAD_UP, -2)
	_bind("south", [KEY_S, KEY_DOWN], JOY_BUTTON_DPAD_DOWN, 2)
	_bind("sprint", [KEY_SHIFT], JOY_BUTTON_B)
	_bind("pause_game", [KEY_M], JOY_BUTTON_START)
	_bind("back_game", [KEY_ESCAPE], JOY_BUTTON_B)
	_bind("accept_game", [KEY_ENTER, KEY_E], JOY_BUTTON_A)
	_bind("fullscreen", [KEY_F11], JOY_BUTTON_BACK)
	pad = not Input.get_connected_joypads().is_empty()
	Input.joy_connection_changed.connect(_connection)
	surface.gui_input.connect(_point)
	add_child(surface)
	move_child(surface, $UI.get_index())
	Input.emulate_mouse_from_touch = true
	$UI.add_child(toolbar)
	var toggle := _button(toolbar, "", Vector2(54, 27), _open_menu)
	toggle.tooltip_text = "Menü (M)"
	var caption := RichTextLabel.new()
	caption.bbcode_enabled = true
	caption.text = "[center][color=#ff754b][b]M[/b][/color]enü[/center]"
	caption.add_theme_font_size_override("normal_font_size", 13)
	caption.add_theme_font_size_override("bold_font_size", 13)
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.position = Vector2(0, 4)
	caption.size = Vector2(54, 22)
	toggle.add_child(caption)
	for i in 5:
		var b := _button(panel, "", Vector2(212 if i == 1 else 256, 28), _activate.bind(i))
		b.position = Vector2(12, 31 + 32*i)
		choices.append(b)
	_button(panel, "-", Vector2(36,28), _activate.bind(1,-1)).position = Vector2(12,63)
	choices[1].position.x = 52
	choices[1].custom_minimum_size.x = 176
	_button(panel, "+", Vector2(36,28), _activate.bind(1,1)).position = Vector2(232,63)
	# Draw the pointer independently of the browser's available font glyphs.
	selection_arrow.polygon = PackedVector2Array([Vector2(0,-5), Vector2(8,0), Vector2(0,5)])
	selection_arrow.color = Color("21192b")
	panel.add_child(selection_arrow)
	panel.color = Color("201e32f7")
	panel.size = Vector2(280, 196)
	$UI.add_child(panel)
	panel.add_child(label)
	label.position = Vector2(16, 10)
	add_child(battle)
	battle.finished.connect(_battle_finished)
	_spawn_enemy()
	_build_guide()
	_build_character_test()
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
	var factor := maxf(minimum, roundf(reference))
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
	var ui_scale := minf(maxf(1.65, reference), minf(window.x / 304, window.y / 220))
	# Taller touch targets when portrait width limits the panel scale.
	var extra := clampf(floorf((window.y / ui_scale - 220) / 5), 0, 16)
	panel.size.y = 196 + 5 * extra
	for item in panel.get_children():
		if item is Button:
			var row := choices.find(item)
			if row < 0:
				row = 1
			item.position.y = 31 + (32 + extra) * row
			item.custom_minimum_size.y = 28 + extra
			item.size.y = 28 + extra
	var active := choices[selected]
	selection_arrow.position = active.position + Vector2(10, floorf(active.size.y / 2))
	panel.scale = Vector2.ONE * ui_scale
	panel.position = ((window - panel.size * ui_scale) / 2).floor()
	var guide_scale := minf(maxf(1.65, reference), minf(window.x / 304, window.y / 236))
	guide.scale = Vector2.ONE * guide_scale
	guide.position = ((window - guide.size * guide_scale) / 2).floor()
	test_panel.scale = Vector2.ONE * guide_scale
	test_panel.position = ((window - test_panel.size * guide_scale) / 2).floor()
	var bar_scale := minf(maxf(1.65, reference), minf(window.x / 230, window.y / 170))
	toolbar.scale = Vector2.ONE * bar_scale
	toolbar.position = Vector2(window.x - 62 * bar_scale, 7 * bar_scale).floor()
	hint.scale = Vector2.ONE * ui_scale
	hint.position = Vector2((window.x - hint.get_minimum_size().x * ui_scale) / 2, window.y - 26 * ui_scale).floor()

func _follow() -> void:
	var half := Vector2(world.size) / 2
	var offset := Vector2(0, minf(34, floorf(half.y * 0.45)))
	camera.position = (player.position.round() - offset).clamp(half, world.get_node("Clearing").BOUNDS - half)
	camera.force_update_scroll()

func _process(delta: float) -> void:
	_follow()
	if enemy_alive and not menu and not battle.active:
		enemy_time += delta
		enemy.position.x = 530 + 15 * sin(enemy_time)
		var distance: float = player.position.distance_to(enemy.position)
		if enemy_cooldown and distance > 36:
			enemy_cooldown = false
		if not enemy_cooldown and distance < 15:
			player.path.clear()
			player.marker.hide()
			world.get_node("Clearing").process_mode = PROCESS_MODE_DISABLED
			toolbar.hide()
			hint.hide()
			battle.begin()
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
	if not is_node_ready() or battle.active:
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
	if menu and character_test and event.is_pressed() and not event.is_echo():
		_character_input(event)

func _physics_process(_delta: float) -> void:
	if battle.active:
		return
	if suppress_menu_input:
		suppress_menu_input = false
		return
	if menu and character_test:
		return
	if Input.is_action_just_pressed("pause_game"):
		help_page = -1
		character_test = false
		menu = not menu
		selected = 0
	elif menu and Input.is_action_just_pressed("back_game"):
		_back()
		return
	elif Input.is_action_just_pressed("fullscreen"):
		_fullscreen()
	elif menu:
		if character_test:
			return
		var change := int(Input.is_action_just_pressed("south")) - int(Input.is_action_just_pressed("north"))
		var step := int(Input.is_action_just_pressed("east")) - int(Input.is_action_just_pressed("west"))
		var confirm := Input.is_action_just_pressed("accept_game")
		if help_page >= 0:
			if confirm:
				_back()
			elif step or change:
				_page(step if step else change)
			return
		if change:
			selected = posmod(selected + change, choices.size())
		elif confirm or (step and selected == 1):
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
	var style := StyleBoxFlat.new()
	style.bg_color = Color("353249")
	style.set_corner_radius_all(3)
	for state in ["normal", "hover", "pressed"]:
		button.add_theme_stylebox_override(state, style)
	if parent == panel:
		button.gui_input.connect(_hover.bind(button))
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
			deadzone = clampf(deadzone + step * 0.02, 0.1, 0.5)
			for action in DIRECTIONS:
				InputMap.action_set_deadzone(action, deadzone)
		2:
			_fullscreen()
		3:
			help_page = 1 if pad else 0
		4:
			character_test = true
			test_focus = 0
			character_select.grab_focus()
	_refresh()

func _fullscreen() -> void:
	var window := get_window()
	window.mode = Window.MODE_WINDOWED if window.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN

func _refresh() -> void:
	world.get_node("Clearing").process_mode = PROCESS_MODE_DISABLED if menu else PROCESS_MODE_INHERIT
	panel.visible = menu and help_page < 0 and not character_test
	guide.visible = menu and help_page >= 0 and not character_test
	test_panel.visible = menu and character_test
	if guide.visible:
		guide_title.text = DEVICES[help_page] + "   " + str(help_page + 1) + "/3"
		for i in ACTIONS.size():
			guide_values[i].text = INPUTS[help_page][i]
	hint.visible = not menu and hint_time > 0
	hint.text = "Stick / Kreuz   ·   Start Menü" if pad else "Tippen oder klicken   ·   WASD"
	hint.add_theme_color_override("font_outline_color", Color("171421"))
	_layout()
	toolbar.visible = not menu
	label.text = "AMELIE     /     Waldlichtung     ·     0.1.1"
	var rows := ["Weiter", "Stick-Totzone   %d %%" % roundi(deadzone * 100), "Vollbild umschalten", "Steuerung", "Charakter Test"]
	for i in rows.size():
		choices[i].text = rows[i]
	for item in panel.get_children():
		if item is Button:
			_highlight(item, choices[selected] == item or (selected == 1 and not choices.has(item)))

func _highlight(button: Button, active: bool) -> void:
	var style := button.get_theme_stylebox("normal") as StyleBoxFlat
	style.bg_color = Color("ff8659") if active else Color("353249")
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, Color("21192b") if active else Color("fff3cb"))

func _hover(event: InputEvent, button: Button) -> void:
	if event is InputEventMouseMotion and event.relative != Vector2.ZERO:
		var row := choices.find(button)
		if row < 0:
			row = 1
		if selected != row:
			selected = row
			_refresh()

func _page(step: int) -> void:
	help_page = posmod(help_page + step, DEVICES.size())
	_refresh()

func _back() -> void:
	if character_test and list_open:
		_close_selection()
		return
	elif character_test:
		character_test = false
	elif help_page >= 0:
		help_page = -1
	else:
		menu = false
	_refresh()

func _build_guide() -> void:
	guide.color = Color("201e32fc")
	guide.size = Vector2(280, 220)
	$UI.add_child(guide)
	guide_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guide_title.position = Vector2(42, 12)
	guide_title.size = Vector2(196, 20)
	guide_title.add_theme_font_size_override("font_size", 13)
	guide_title.add_theme_color_override("font_color", Color("ff8659"))
	guide.add_child(guide_title)
	for step in [-1, 1]:
		var button := _button(guide, "", Vector2(34,28), _page.bind(step))
		button.name = "Previous" if step < 0 else "Next"
		button.tooltip_text = "Vorherige Seite" if step < 0 else "Nächste Seite"
		button.position = Vector2(8 if step < 0 else 238, 7)
		var arrow := Line2D.new()
		arrow.points = PackedVector2Array([Vector2(-3,-6), Vector2(3,0), Vector2(-3,6)])
		arrow.position = Vector2(17,14)
		arrow.scale.x = step
		arrow.width = 2
		arrow.default_color = Color("fff3cb")
		button.add_child(arrow)
	for i in ACTIONS.size():
		var action := Label.new()
		action.text = ACTIONS[i]
		action.position = Vector2(14, 40 + i * 18)
		action.add_theme_font_size_override("font_size", 11)
		action.add_theme_color_override("font_color", Color("fdb98d"))
		guide.add_child(action)
		var value := Label.new()
		value.position = Vector2(101, action.position.y)
		value.add_theme_font_size_override("font_size", 11)
		guide.add_child(value)
		guide_values.append(value)
	var back := _button(guide, "Zurück", Vector2(264, 28), _back)
	back.position = Vector2(8, 185)
	_highlight(back, true)

func _build_character_test() -> void:
	test_panel.color = Color("201e32fc")
	test_panel.size = Vector2(280, 220)
	$UI.add_child(test_panel)
	var title := Label.new()
	title.text = "CHARAKTER TEST"
	title.position = Vector2(14, 8)
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color("ff8659"))
	test_panel.add_child(title)
	var labels := ["Charakter", "Aktion und Richtung"]
	for i in labels.size():
		var caption := Label.new()
		caption.text = labels[i]
		caption.position = Vector2(14, 29 + i * 44)
		caption.add_theme_font_size_override("font_size", 11)
		test_panel.add_child(caption)
	for dropdown in [character_select, animation_select]:
		dropdown.position = Vector2(14, 44 if dropdown == character_select else 88)
		dropdown.size = Vector2(252, 25)
		dropdown.add_theme_font_size_override("font_size", 11)
		test_panel.add_child(dropdown)
	character_select.text = "Amelie   v"
	animation_select.text = "Animation   v"
	character_select.pressed.connect(_open_selection.bind(true))
	animation_select.pressed.connect(_open_selection.bind(false))
	preview.position = Vector2(140, 150)
	preview.scale = Vector2(2, 2)
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	test_panel.add_child(preview)
	test_back = _button(test_panel, "Zurück", Vector2(252, 28), _back)
	test_back.focus_mode = Control.FOCUS_ALL
	test_back.position = Vector2(14, 185)
	character_select.focus_neighbor_bottom = animation_select.get_path()
	animation_select.focus_neighbor_top = character_select.get_path()
	animation_select.focus_neighbor_bottom = test_back.get_path()
	test_back.focus_neighbor_top = animation_select.get_path()
	selection_list.position = Vector2(14, 89)
	selection_list.size = Vector2(252, 92)
	selection_list.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	selection_list.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	selection_list.visible = false
	selection_background.color = Color("29263b")
	selection_background.visible = false
	test_panel.add_child(selection_background)
	test_panel.add_child(selection_list)
	selection_list.add_child(selection_items)
	selection_items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_test_character_selected(0)

func _test_character_selected(index: int) -> void:
	character_index = index
	character_select.text = ("Amelie" if index == 0 else "Guinevere") + "   v"
	animation_names.clear()
	if index == 0:
		preview.sprite_frames = player.create_frames()
	else:
		var old := SpriteFrames.new()
		var image := load("res://assets/camelot_ [version 1.0]/guinevere_.png") as Texture2D
		for side in ["rechts", "links"]:
			for action in ["idle", "gehen"]:
				var name: String = action + "_" + side
				old.add_animation(name)
				old.set_animation_speed(name, 10 if action == "gehen" else 4)
				for i in (8 if action == "gehen" else 4):
					var frame := AtlasTexture.new()
					frame.atlas = image
					frame.region = Rect2((i % 4 + (4 if side == "links" else 0))*32, (int(i/4) + (1 if action == "gehen" else 0))*32, 32, 32)
					old.add_frame(name, frame)
		preview.sprite_frames = old
	for name in preview.sprite_frames.get_animation_names():
		if name != "default":
			animation_names.append(name)
	if not animation_names.is_empty():
		_test_animation_selected(0)

func _test_animation_selected(index: int) -> void:
	var name: String = animation_names[index]
	animation_select.text = name.replace("_", " · ") + "   v"
	preview.sprite_frames.set_animation_loop(name, true)
	preview.play(name)

func _open_selection(characters: bool) -> void:
	list_characters = characters
	list_index = character_index if characters else animation_names.find(preview.animation)
	list_index = maxi(0, list_index)
	for child in selection_items.get_children():
		selection_items.remove_child(child)
		child.queue_free()
	var entries: Array = ["Amelie", "Guinevere"] if characters else animation_names
	for i in entries.size():
		var entry := Button.new()
		entry.text = str(entries[i]).replace("_", " · ")
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		entry.custom_minimum_size = Vector2(224, 28)
		entry.add_theme_font_size_override("font_size", 11)
		entry.pressed.connect(_choose_selection.bind(characters, i))
		selection_items.add_child(entry)
	selection_list.position.y = 70 if characters else 114
	selection_list.size.y = 110 if characters else 66
	selection_list.scroll_vertical = 0
	selection_background.position = selection_list.position
	selection_background.size = selection_list.size
	selection_background.visible = true
	selection_list.visible = true
	list_open = true
	if selection_items.get_child_count():
		_focus_list_entry()

func _choose_selection(characters: bool, index: int) -> void:
	if characters:
		_test_character_selected(index)
	else:
		_test_animation_selected(index)
	_close_selection()
	test_focus = 0 if characters else 1
	_focus_test_control()

func _close_selection() -> void:
	selection_list.visible = false
	selection_background.visible = false
	list_open = false
	_focus_test_control()

func _focus_test_control() -> void:
	var controls: Array[Control] = [character_select, animation_select, test_back]
	controls[test_focus].grab_focus()

func _focus_list_entry() -> void:
	var entry := selection_items.get_child(list_index) as Control
	entry.grab_focus()
	selection_list.ensure_control_visible.call_deferred(entry)

func _character_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_game"):
		_close_selection()
		character_test = false
		menu = false
		_refresh()
	elif event.is_action_pressed("back_game"):
		_back()
	elif event.is_action_pressed("fullscreen"):
		_fullscreen()
	elif list_open:
		if event.is_action_pressed("south") or event.is_action_pressed("north"):
			var step := 1 if event.is_action_pressed("south") else -1
			list_index = posmod(list_index + step, selection_items.get_child_count())
			_focus_list_entry()
		elif event.is_action_pressed("accept_game"):
			_choose_selection(list_characters, list_index)
		else:
			return
	else:
		if event.is_action_pressed("south") or event.is_action_pressed("north"):
			var step := 1 if event.is_action_pressed("south") else -1
			test_focus = posmod(test_focus + step, 3)
			_focus_test_control()
		elif event.is_action_pressed("accept_game"):
			if test_focus == 2:
				_back()
			else:
				_open_selection(test_focus == 0)
		else:
			return
	suppress_menu_input = true
	get_viewport().set_input_as_handled()

func _spawn_enemy() -> void:
	enemy.position = Vector2(530, 270)
	var body := Polygon2D.new()
	body.polygon = PackedVector2Array([Vector2(-10, 0), Vector2(-11, -7), Vector2(-7, -13), Vector2(0, -16), Vector2(8, -12), Vector2(11, -6), Vector2(10, 0)])
	body.color = Color("7ed5a0")
	enemy.add_child(body)
	for x in [-4, 4]:
		var eye := Polygon2D.new()
		eye.polygon = PackedVector2Array([Vector2(-1,-1), Vector2(1,-1), Vector2(1,1), Vector2(-1,1)])
		eye.position = Vector2(x,-8)
		eye.color = Color("263844")
		enemy.add_child(eye)
	world.get_node("Clearing").add_child(enemy)

func _battle_finished(result: String) -> void:
	if result == "sieg":
		enemy_alive = false
		enemy.hide()
	elif result == "niederlage":
		player.position = Vector2(320, 252)
	else:
		enemy_cooldown = true
		player.position = enemy.position + Vector2(-22, 0)
	world.get_node("Clearing").process_mode = PROCESS_MODE_INHERIT
	toolbar.show()
	_follow()
