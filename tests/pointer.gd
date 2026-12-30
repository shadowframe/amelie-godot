extends SceneTree

func _initialize() -> void:
	call_deferred("_test")

func _tap(pos: Vector2) -> void:
	for down in [true, false]:
		var tap := InputEventScreenTouch.new()
		tap.position = pos
		tap.pressed = down
		Input.parse_input_event(tap)
		await physics_frame
		await physics_frame

func _test() -> void:
	root.size = Vector2i(960,600)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await physics_frame
	await physics_frame
	var target := Vector2(320,132)
	var point: Vector2 = game.world.canvas_transform * target
	await _tap(game.surface.position + point * game.get_node("Screen").scale)
	assert(not game.player.path.is_empty(), "Touch")
	for i in 200:
		await physics_frame
	assert(game.player.position.distance_to(target)<1, "Brunnen umgehen")
	await _tap(game.toolbar.get_child(0).get_global_rect().get_center())
	assert(game.menu, "Menü")
	await _tap(game.choices[3].get_global_rect().get_center())
	assert(game.guide.visible, "Steuerung")
	var next = game.guide.get_node("Next")
	var previous = game.guide.get_node("Previous")
	for button in [previous, next]:
		assert(button.get_child(0) is Line2D and button.text.is_empty())
	for page in [1, 2, 0]:
		await _tap(next.get_global_rect().get_center())
		assert(game.help_page == page, "Nächste Seite")
		for value in game.guide_values:
			assert(value.position.x + value.get_minimum_size().x <= game.guide.size.x - 8)
	await _tap(previous.get_global_rect().get_center())
	assert(game.help_page == 2, "Vorherige Seite")
	await _tap(game.guide.get_child(-1).get_global_rect().get_center())
	assert(game.panel.visible, "Zurück")
	await _tap(game.choices[0].get_global_rect().get_center())
	assert(not game.menu, "Weiter")
	print("PASS: Touch, Brunnen, Menü")
	quit()
