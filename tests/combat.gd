extends SceneTree
const Rules = preload("res://scripts/battle_rules.gd")

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var r = Rules.new()
	r.setup()
	assert(r.current == 0 and r.units[0].energie == 0)
	assert(not r.act("feuer", 1).ok and r.current == 0)
	var first: Dictionary = r.act("angriff", 1)
	assert(first.ok and r.units[1].tp == 38 and r.units[0].energie == 1)
	assert(r.current == 1)
	r.act("angriff", 0)
	assert(r.current == 0 and r.units[0].tp == 52)
	var hit: Dictionary = r.act("feuer", 1)
	assert(hit.bonus and r.current == 0 and r.units[1].break and r.units[0].energie == 0)
	r.units[0].energie = 1
	var second: Dictionary = r.act("feuer", 1)
	assert(not second.bonus and not r.bonus, "Maximal eine Zusatzaktion")
	assert(not r.units[1].break, "Break verfällt nach übersprungenem Zug")
	r.setup()
	r.units[0].energie = 3
	r.act("angriff", 1)
	assert(r.units[0].energie == 3, "Energiegrenze")
	r.setup()
	r.units[0].tempo = 20
	r.units[1].tempo = 5
	var ahead: Array[String] = r.timeline(5)
	assert(ahead.count("Amelie") > ahead.count("Schleim"), "Tempo beeinflusst Zugfolge")
	r.setup()
	r.units[1].schutz = 20
	r.act("angriff", 1)
	assert(r.units[1].tp == 47, "Mindestschaden")
	r.setup()
	r.act("abwehr", 0)
	assert(r.units[0].energie == 1 and r.units[0].abwehr)
	r.act("angriff", 0)
	assert(r.units[0].tp == 56 and not r.units[0].abwehr, "Abwehr endet beim nächsten eigenen Zug")
	r.setup()
	r.units[0].energie = 3
	var before: int = r.units[0].energie
	assert(not r.act("heilung", 0).ok and r.units[0].energie == before)
	r.units[0].tp = 30
	assert(r.act("heilung", 0).ok and r.units[0].tp == 48)
	r.setup()
	r.units[0].tp = 40
	r.act("trank", 0)
	assert(r.units[0].tp == 52 and r.inventory.trank == 0)
	r.setup()
	r.units[0].energie = 3
	r.act("staerkung", 0)
	while r.current != 0:
		r.act("angriff", 0)
	r.act("angriff", 1)
	assert(r.units[1].tp == 34 and r.units[0].buff == 0)
	r.setup()
	r.units[1].tp = 1
	r.units[0].energie = 1
	var last: Dictionary = r.act("feuer", 1)
	assert(r.finished and not last.bonus and not r.units[1].break)
	root.size = Vector2i(960,600)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.player.position = game.enemy.position
	await process_frame
	await process_frame
	assert(game.battle.active, "Kontakt startet Kampf")
	game.battle._choose(0)
	assert(game.battle.rules.units[0].energie == 1)
	game.battle._choose(1)
	game.battle._choose(0)
	assert(game.battle.rules.bonus and game.battle.active, "Break und Zusatzaktion in UI")
	game.battle.rules.units[1].tp = 1
	game.battle._choose(0)
	assert(game.battle.ended)
	var button = game.battle.buttons[0]
	var point: Vector2 = button.get_global_rect().get_center()
	for down in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.global_position = point
		click.pressed = down
		Input.parse_input_event(click)
		await process_frame
	assert(not game.battle.active and not game.enemy_alive, "Weiter nach Sieg")
	print("PASS: Zeitlinie, Ressourcen, Break, Zusatzaktion, Schaden, Abwehr, Skills und Kampfansicht")
	quit()
