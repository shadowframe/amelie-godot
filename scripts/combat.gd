extends Node

signal finished(result: String)

var hp := 20
var enemy_hp := 16
var potions := 1
var turn := 0
var active := false
var ended := false
var choice := 0
var outcome := ""
var root := Control.new()
var box := ColorRect.new()
var info := Label.new()
var buttons: Array[Button] = []
var hero := AnimatedSprite2D.new()
var slime := Polygon2D.new()
const LABELS := ["Angriff", "Verteidigen", "Heiltrank", "Fliehen"]

func _ready() -> void:
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.color = Color("201e32")
	box.size = Vector2(280, 220)
	root.add_child(box)
	var bg := ColorRect.new()
	bg.color = Color("788844")
	bg.position = Vector2(8, 8)
	bg.size = Vector2(264, 65)
	box.add_child(bg)
	hero.sprite_frames = get_parent().player.create_frames()
	hero.position = Vector2(70, 47)
	hero.play("idle_rechts")
	box.add_child(hero)
	slime.polygon = PackedVector2Array([Vector2(-13,6), Vector2(-13,-2), Vector2(-9,-7), Vector2(-5,-10), Vector2(5,-10), Vector2(10,-6), Vector2(13,0), Vector2(12,6)])
	slime.color = Color("7ed5a0")
	slime.position = Vector2(202, 53)
	box.add_child(slime)
	info.position = Vector2(12, 76)
	info.add_theme_font_size_override("font_size", 11)
	info.add_theme_color_override("font_color", Color("fff3cb"))
	box.add_child(info)
	for i in 4:
		var b := Button.new()
		b.position = Vector2(12 + (i % 2)*130, 126 + int(i/2)*34)
		b.size = Vector2(126, 30)
		b.text = LABELS[i]
		b.add_theme_font_size_override("font_size", 11)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(_choose.bind(i))
		box.add_child(b)
		buttons.append(b)
	get_viewport().size_changed.connect(_layout)
	_layout()
	root.hide()

func _layout() -> void:
	var size := get_viewport().get_visible_rect().size
	var scale_factor := minf(maxf(1.0, sqrt(size.x * size.y / 64000.0)), minf(size.x / 296, size.y / 236))
	box.scale = Vector2.ONE * scale_factor
	box.position = ((size - box.size * scale_factor) / 2).floor()

func begin() -> void:
	active = true
	ended = false
	enemy_hp = 16
	turn = 0
	choice = 0
	root.show()
	_update()

func _input(event: InputEvent) -> void:
	if not active or not event.is_pressed() or event.is_echo():
		return
	if ended:
		if event.is_action_pressed("accept_game"):
			_finish()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("west") or event.is_action_pressed("east"):
		choice = (choice + 1) % 4
	elif event.is_action_pressed("north") or event.is_action_pressed("south"):
		choice = (choice + 2) % 4
	elif event.is_action_pressed("accept_game"):
		_choose(choice)
	else:
		return
	get_viewport().set_input_as_handled()

func _choose(index: int) -> void:
	if not active:
		return
	if ended:
		if index == 0:
			_finish()
		return
	choice = index
	if index == 3:
		_end("flucht")
		return
	if index == 2:
		if potions == 0 or hp == 20:
			_update("Heiltrank gerade nicht nutzbar.")
			return
		potions -= 1
		hp = mini(20, hp + 8)
	if index == 0:
		enemy_hp = maxi(0, enemy_hp - 4)
		if enemy_hp == 0:
			_end("sieg")
			return
	var damage := 3 if turn % 2 == 0 else 9
	if index == 1:
		damage = mini(damage, 1)
	hp = maxi(0, hp - damage)
	turn += 1
	if hp == 0:
		_end("niederlage")
		return
	_update("Der Schleim verursacht %d Schaden." % damage)

func _end(result: String) -> void:
	ended = true
	outcome = result
	info.text = {"sieg": "Gewonnen! Der Weg ist frei.", "flucht": "Amelie entkommt.", "niederlage": "Amelie erwacht am Brunnen."}[result]
	for i in 4:
		buttons[i].visible = i == 0
	buttons[0].text = "Weiter"

func _finish() -> void:
	active = false
	root.hide()
	for button in buttons:
		button.show()
	if outcome == "niederlage":
		hp = 20
		potions = 1
	finished.emit(outcome)

func _update(message := "") -> void:
	info.text = "Amelie  %d / 20 LP       Schleim  %d / 16 LP\nHeiltränke  %d     Nächster Angriff  %d\n%s" % [hp, enemy_hp, potions, 3 if turn % 2 == 0 else 9, message]
	for i in 4:
		buttons[i].text = ("> " if choice == i else "") + LABELS[i]
