extends SceneTree

func _initialize() -> void:
	call_deferred("_test")

func _key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.physical_keycode = code
		event.pressed = down
		Input.parse_input_event(event)
		await process_frame
		await physics_frame

func _test() -> void:
	root.size = Vector2i(960, 600)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._open_menu()
	game._activate(4)
	await _key(KEY_E)
	assert(game.list_open and game.list_characters, "Charakterliste öffnen")
	await _key(KEY_S)
	await _key(KEY_E)
	assert(not game.list_open and game.character_index == 1, "Charakter auswählen")
	await _key(KEY_E)
	await _key(KEY_W)
	await _key(KEY_E)
	assert(game.character_index == 0, "Amelie wählen")
	await _key(KEY_S)
	await _key(KEY_E)
	assert(game.list_open and not game.list_characters, "Animationsliste öffnen")
	await _key(KEY_W)
	assert(game.list_index == game.animation_names.size() - 1, "Letzte Animation erreichen")
	await _key(KEY_E)
	assert(game.preview.animation == game.animation_names[-1] and not game.list_open)
	await _key(KEY_E)
	await _key(KEY_ESCAPE)
	assert(not game.list_open and game.character_test, "Esc schließt Liste")
	await _key(KEY_ESCAPE)
	assert(game.panel.visible and not game.character_test, "Esc schließt Charaktertest")
	print("PASS: Charaktertest vollständig mit Tastatur bedienbar")
	quit()
