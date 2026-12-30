extends SceneTree

func _initialize() -> void:
	call_deferred("_test_game")

func _frames(count: int) -> void:
	for i in count:
		await physics_frame

func _key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)

func _test_game() -> void:
	root.size = Vector2i(960,600)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await _frames(3)
	var hero = game.player
	_key(KEY_W,true)
	await _frames(60)
	_key(KEY_W,false)
	await _frames(3)
	assert(hero.position.y >= 219 and hero.position.y <= 222, "Brunnenkollision")
	var origin: Vector2 = hero.position
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 0.1
	Input.parse_input_event(stick)
	await _frames(5)
	assert(hero.position.is_equal_approx(origin), "Totzone")
	stick.axis_value = 0.8
	Input.parse_input_event(stick)
	await _frames(15)
	assert(hero.position.x > origin.x and game.pad, "Stick")
	_key(KEY_M,true)
	await _frames(3)
	_key(KEY_M,false)
	origin = hero.position
	await _frames(8)
	assert(game.menu and origin == hero.position, "Pause")
	stick.axis_value = 0.0
	Input.parse_input_event(stick)
	await _frames(3)
	for code in [KEY_UP, KEY_UP, KEY_ENTER, KEY_RIGHT, KEY_RIGHT]:
		_key(code,true)
		await _frames(2)
		_key(code,false)
		await _frames(2)
	assert(game.guide.visible and game.help_page == 2, "Steuerung durchblättern")
	assert(hero.position == origin, "Pause während der Hilfe")
	_key(KEY_ESCAPE,true)
	await _frames(2)
	_key(KEY_ESCAPE,false)
	assert(game.panel.visible and game.selected == 3, "Zurück zur Auswahl")
	var down := InputEventJoypadButton.new()
	down.button_index = JOY_BUTTON_DPAD_DOWN
	down.pressed = true
	Input.parse_input_event(down)
	await _frames(3)
	assert(game.selected == 4, "Joypad-Auswahl")
	assert(game.choices[0].text == "Weiter")
	assert(game.choices[game.selected].get_rect().has_point(game.selection_arrow.position), "Auswahlpfeil")
	game.selected = 0
	game._refresh()
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_A
	button.pressed = true
	Input.parse_input_event(button)
	await _frames(3)
	assert(not game.menu and game.world.size == Vector2i(320,200), "Weiter")
	print("PASS: Bewegung, Kollision, Stick, Totzone, Pause, Weiter")
	quit()
