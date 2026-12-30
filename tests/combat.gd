extends SceneTree
func _initialize() -> void:
	call_deferred("_test")
func _click(button: Button, touch: bool) -> void:
	var position := button.get_global_rect().get_center()
	if touch:
		for down in [true, false]:
			var event := InputEventScreenTouch.new()
			event.position = position
			event.pressed = down
			Input.parse_input_event(event)
			await process_frame
	else:
		for down in [true, false]:
			var event := InputEventMouseButton.new()
			event.button_index = MOUSE_BUTTON_LEFT
			event.position = position
			event.global_position = position
			event.pressed = down
			Input.parse_input_event(event)
			await process_frame

func _test() -> void:
	root.size = Vector2i(960,600)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var fight = game.battle
	game.player.position = game.enemy.position
	await process_frame
	await process_frame
	assert(fight.active, "Kontakt startet Kampf")
	for i in 4:
		fight._choose(0)
	assert(fight.ended and fight.hp == 5, "Sieg nach vier Angriffen")
	await _click(fight.buttons[0], false)
	assert(not fight.active and not fight.root.visible and not game.enemy_alive, "Weiter nach Sieg per Maus")
	assert(game.player.process_mode == Node.PROCESS_MODE_INHERIT and game.world.get_node("Clearing").process_mode == Node.PROCESS_MODE_INHERIT, "Welt läuft weiter")
	game.enemy_alive = true
	fight.hp = 20
	fight.potions = 1
	fight.begin()
	fight._choose(1)
	assert(fight.hp == 19, "Verteidigen")
	fight._choose(2)
	assert(fight.hp == 11 and fight.potions == 0, "Heiltrank und Gegnerzug")
	fight._choose(3)
	await _click(fight.buttons[0], true)
	assert(not fight.active and game.enemy_cooldown, "Flucht")
	game.enemy_cooldown = false
	fight.hp = 2
	fight.begin()
	fight._choose(0)
	var confirm := InputEventKey.new()
	confirm.physical_keycode = KEY_E
	confirm.pressed = true
	Input.parse_input_event(confirm)
	await process_frame
	assert(not fight.active and fight.hp == 20 and game.player.position == Vector2(320,252), "Niederlage")
	print("PASS: Angriff, Sieg, Verteidigung, Heiltrank, Flucht und Niederlage")
	quit()
