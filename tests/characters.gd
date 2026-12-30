extends SceneTree

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	root.size = Vector2i(960, 600)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	assert(game.player.name == "Amelie")
	game._open_menu()
	game._activate(4)
	assert(game.test_panel.visible and game.character_select.text.begins_with("Amelie"))
	assert(game.animation_names.size() == 20)
	game._open_selection(false)
	await process_frame
	await process_frame
	assert(game.selection_list.get_v_scroll_bar().max_value > game.selection_list.get_v_scroll_bar().page)
	game.selection_list.scroll_vertical = int(game.selection_list.get_v_scroll_bar().max_value)
	await process_frame
	game._choose_selection(false, 19)
	assert(game.preview.animation == game.animation_names[19])
	assert(not game.list_open)
	for screen in [Vector2i(320,568), Vector2i(844,390)]:
		root.size = screen
		await process_frame
		game._open_selection(false)
		assert(game.test_panel.get_global_rect().encloses(game.selection_list.get_global_rect()))
		game._close_selection()
	game._test_animation_selected(5)
	assert(game.preview.is_playing())
	game._test_character_selected(1)
	assert(game.animation_names.size() == 4)
	assert(game.preview.is_playing())
	game._open_selection(false)
	assert(game.list_open and game.selection_items.get_child_count() == 4)
	game._choose_selection(false, 3)
	assert(not game.list_open and game.preview.is_playing())
	game._open_selection(true)
	assert(game.selection_items.get_child_count() == 2)
	game._back()
	assert(not game.list_open and game.character_test)
	game._back()
	assert(game.panel.visible and not game.test_panel.visible)
	for direction in ["oben", "unten", "links", "rechts"]:
		for action in ["idle", "gehen", "rennen", "interaktion", "treffer"]:
			assert(game.player.sprite.sprite_frames.has_animation(action + "_" + direction))
	print("PASS: Charakterauswahl, Vorschau und Amelies Animationen")
	quit()
