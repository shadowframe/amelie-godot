extends Node

signal finished(result: String)

const Rules = preload("res://scripts/battle_rules.gd")
const MAIN_ACTIONS := ["Angriff", "Skill", "Abwehr", "Item"]
const SKILL_ACTIONS := ["Feuer  1 E", "Heilung  2 E", "Stärkung  3 E", "Zurück"]
var rules = Rules.new()
var active := false
var ended := false
var choice := 0
var skill_menu := false
var outcome := ""
var root := Control.new()
var box := ColorRect.new()
var info := Label.new()
var timeline_label := Label.new()
var message := Label.new()
var buttons: Array[Button] = []
var hero := AnimatedSprite2D.new()
var slime := Polygon2D.new()

func _ready() -> void:
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.color = Color("201e32")
	box.size = Vector2(280, 244)
	root.add_child(box)
	var bg := ColorRect.new()
	bg.color = Color("788844")
	bg.position = Vector2(8, 8)
	bg.size = Vector2(264, 48)
	box.add_child(bg)
	hero.sprite_frames = get_parent().player.create_frames()
	hero.position = Vector2(65, 36)
	hero.play("idle_rechts")
	box.add_child(hero)
	slime.polygon = PackedVector2Array([Vector2(-13,6), Vector2(-13,-2), Vector2(-9,-7), Vector2(-5,-10), Vector2(5,-10), Vector2(10,-6), Vector2(13,0), Vector2(12,6)])
	slime.color = Color("7ed5a0")
	slime.position = Vector2(210, 41)
	box.add_child(slime)
	for item in [info, timeline_label, message]:
		item.add_theme_font_size_override("font_size", 10)
		item.add_theme_color_override("font_color", Color("fff3cb"))
		item.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(item)
	info.position = Vector2(12, 59)
	timeline_label.position = Vector2(12, 98)
	message.position = Vector2(12, 116)
	message.size = Vector2(255, 27)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for i in 4:
		var b := Button.new()
		b.position = Vector2(12 + (i % 2)*130, 169 + int(i/2)*34)
		b.size = Vector2(126, 30)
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
	var scale_factor := minf(maxf(1.0, sqrt(size.x * size.y / 64000.0)), minf(size.x / 296, size.y / 260))
	box.scale = Vector2.ONE * scale_factor
	box.position = ((size - box.size * scale_factor) / 2).floor()

func begin() -> void:
	active = true
	ended = false
	skill_menu = false
	choice = 0
	rules.setup()
	root.show()
	_update("Schleim: Schwäche Feuer / Stich")

func _input(event: InputEvent) -> void:
	if not active or not event.is_pressed() or event.is_echo():
		return
	if ended:
		if event.is_action_pressed("accept_game"):
			_finish()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("back_game") and skill_menu:
		skill_menu = false
		choice = 1
		_update()
	elif event.is_action_pressed("west") or event.is_action_pressed("east"):
		choice = (choice + 1) % 4
		_update()
	elif event.is_action_pressed("north") or event.is_action_pressed("south"):
		choice = (choice + 2) % 4
		_update()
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
	var action := ""
	var target := 0
	if skill_menu:
		if index == 3:
			skill_menu = false
			choice = 1
			_update()
			return
		action = ["feuer", "heilung", "staerkung"][index]
		target = 1 if index == 0 else 0
	else:
		if index == 1:
			skill_menu = true
			choice = 0
			_update("Wähle einen Skill.")
			return
		action = ["angriff", "", "abwehr", "trank"][index]
		target = 1 if index == 0 else 0
	var result: Dictionary = rules.act(action, target)
	if not result.ok:
		_update(result.text)
		return
	skill_menu = false
	choice = 0
	var messages: Array[String] = [result.text]
	while not rules.finished and rules.units[rules.current].team == 1:
		var enemy_result: Dictionary = rules.act("angriff", 0)
		messages.append(enemy_result.text)
	if rules.finished:
		_end("sieg" if rules.units[1].tp == 0 else "niederlage")
	else:
		_update(messages[-1])

func _end(result: String) -> void:
	ended = true
	outcome = result
	message.text = "Gewonnen! Der Weg ist frei." if result == "sieg" else "Amelie erwacht am Brunnen."
	for i in 4:
		buttons[i].visible = i == 0
	buttons[0].text = "Weiter"

func _finish() -> void:
	active = false
	root.hide()
	for button in buttons:
		button.show()
	finished.emit(outcome)

func _update(notice := "") -> void:
	var a: Dictionary = rules.units[0]
	var e: Dictionary = rules.units[1]
	info.text = "Amelie %d/%d TP   Energie %d/3\nSchleim %d/%d TP   Schwäche: Feuer / Stich" % [a.tp, a.max_tp, a.energie, e.tp, e.max_tp]
	var upcoming: Array[String] = rules.timeline(3)
	for i in upcoming.size():
		upcoming[i] = upcoming[i].replace("Amelie", "A").replace("Schleim", "S")
	timeline_label.text = "Zug: A%s > %s" % [" +" if rules.bonus else "", " > ".join(upcoming)]
	message.text = notice
	var labels := SKILL_ACTIONS if skill_menu else MAIN_ACTIONS
	for i in 4:
		buttons[i].text = ("> " if choice == i else "") + labels[i]
		buttons[i].disabled = false
		if skill_menu and i < 3:
			buttons[i].disabled = a.energie < i + 1 or (i == 1 and a.tp == a.max_tp)
		elif not skill_menu and i == 3:
			buttons[i].disabled = rules.inventory.trank == 0 or a.tp == a.max_tp
