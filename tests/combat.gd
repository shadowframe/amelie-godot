extends SceneTree
func _initialize() -> void:
	call_deferred("_test")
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
	fight._finish()
	assert(not game.enemy_alive)
	game.enemy_alive = true
	fight.hp = 20
	fight.potions = 1
	fight.begin()
	fight._choose(1)
	assert(fight.hp == 19, "Verteidigen")
	fight._choose(2)
	assert(fight.hp == 11 and fight.potions == 0, "Heiltrank und Gegnerzug")
	fight._choose(3)
	fight._finish()
	assert(not fight.active and game.enemy_cooldown, "Flucht")
	game.enemy_cooldown = false
	fight.hp = 2
	fight.begin()
	fight._choose(0)
	fight._finish()
	assert(fight.hp == 20 and game.player.position == Vector2(320,252), "Niederlage")
	print("PASS: Angriff, Sieg, Verteidigung, Heiltrank, Flucht und Niederlage")
	quit()
