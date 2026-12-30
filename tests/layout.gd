extends SceneTree

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	for size in [Vector2i(390,844), Vector2i(844,390), Vector2i(320,568),
			Vector2i(1170,2532), Vector2i(1280,720), Vector2i(1920,1200),
			Vector2i(3440,1440), Vector2i(486,805)]:
		root.size = size
		await process_frame
		var window := Rect2(Vector2.ZERO, Vector2(size))
		assert(game.surface.get_global_rect().encloses(window), "Bildschirm ausfüllen")
		assert(window.encloses(game.toolbar.get_global_rect()), "Werkzeugleiste")
		assert(window.encloses(game.panel.get_global_rect()), "Pausenmenü")
		assert(window.encloses(game.guide.get_global_rect()), "Steuerung")
		var screen = game.get_node("Screen")
		assert(screen.scale.x == screen.scale.y and screen.scale == screen.scale.floor())
		assert(Vector2(game.world.size) == Vector2(game.world.size).min(game.world.get_node("Clearing").BOUNDS))
		if size == Vector2i(1920,1200):
			assert(screen.scale.x == 6)
		var target := Vector2(344,256)
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = true
		click.position = (game.world.canvas_transform * target) * screen.scale
		game._point(click)
		assert(game.player.path[-1] == target, "Ziel nach Größenänderung")
		game.player.path.clear()
	print("PASS: Fenster, Hochformat, Querformat, UI und Weltkoordinaten")
	quit()
