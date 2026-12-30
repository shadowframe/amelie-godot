extends SceneTree

func _initialize() -> void:
	call_deferred("_test")

func _test() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var hero = game.player
	hero.facing = "rechts"
	for direction in [Vector2(0.71,-0.70), Vector2(0.70,-0.71), Vector2(0.69,-0.72), Vector2(0.72,-0.69)]:
		hero._update_facing(direction)
		assert(hero.facing == "rechts", "Diagonale bleibt stabil")
	hero._update_facing(Vector2(0.2,-1))
	assert(hero.facing == "oben", "Klare Richtungsänderung")
	hero._update_facing(Vector2(-1,0))
	assert(hero.facing == "links", "Richtungswechsel")
	hero._update_facing(Vector2.ZERO)
	assert(hero.facing == "links", "Stillstand")
	game.player.position = Vector2(320,252)
	game.player.walk_to(Vector2(320,132), false)
	for i in 200:
		await physics_frame
	assert(game.player.position.distance_to(Vector2(320,132)) < 1, "Weg um Brunnen bleibt frei")
	print("PASS: stabile Diagonale, Richtungswechsel und Wegfindung")
	quit()
