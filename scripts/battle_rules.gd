extends RefCounted

const MAX_ENERGY := 3
const THRESHOLD := 100
var units: Array[Dictionary] = []
var progress: Array[int] = []
var current := -1
var bonus := false
var finished := false
var inventory := {"trank": 1}

func setup() -> void:
	units = [
		{"name": "Amelie", "team": 0, "tp": 60, "max_tp": 60, "tempo": 12, "kraft": 12, "schutz": 2, "energie": 0, "abwehr": false, "break": false, "buff": 0, "schwaechen": []},
		{"name": "Schleim", "team": 1, "tp": 48, "max_tp": 48, "tempo": 10, "kraft": 10, "schutz": 2, "energie": 0, "abwehr": false, "break": false, "buff": 0, "schwaechen": ["Feuer", "Stich"]}
	]
	progress = [0, 0]
	current = -1
	bonus = false
	finished = false
	inventory = {"trank": 1}
	advance()

func advance() -> Array[String]:
	var events: Array[String] = []
	while not finished:
		var actor := -1
		for i in units.size():
			if units[i].tp > 0 and progress[i] >= THRESHOLD:
				if actor < 0 or progress[i] > progress[actor]:
					actor = i
		if actor < 0:
			for i in units.size():
				if units[i].tp > 0:
					progress[i] += units[i].tempo
			continue
		progress[actor] -= THRESHOLD
		units[actor].abwehr = false
		if units[actor].break:
			units[actor].break = false
			events.append(units[actor].name + " verliert den Zug (Break).")
			continue
		current = actor
		bonus = false
		return events
	return events

func timeline(count: int) -> Array[String]:
	var output: Array[String] = []
	var simulated := progress.duplicate()
	var skips: Array[bool] = []
	for unit in units:
		skips.append(unit.break)
	while output.size() < count:
		var next := -1
		for i in units.size():
			if units[i].tp > 0 and simulated[i] >= THRESHOLD and (next < 0 or simulated[i] > simulated[next]):
				next = i
		if next < 0:
			for i in units.size():
				if units[i].tp > 0:
					simulated[i] += units[i].tempo
			continue
		simulated[next] -= THRESHOLD
		output.append(units[next].name + (" (Break)" if skips[next] else ""))
		skips[next] = false
	return output

func act(action: String, target: int) -> Dictionary:
	if finished or current < 0:
		return {"ok": false, "text": "Kein Zug aktiv."}
	var actor := units[current]
	if target < 0 or target >= units.size() or units[target].tp <= 0:
		return {"ok": false, "text": "Ungültiges Ziel."}
	var victim := units[target]
	var costs := {"feuer": 1, "heilung": 2, "staerkung": 3}
	if costs.has(action) and actor.energie < costs[action]:
		return {"ok": false, "text": "Nicht genug Energie."}
	if action in ["angriff", "feuer"] and victim.team == actor.team:
		return {"ok": false, "text": "Wähle einen Gegner."}
	if action in ["heilung", "trank", "staerkung", "abwehr"] and target != current:
		return {"ok": false, "text": "Diese Aktion gilt für die eigene Einheit."}
	if action in ["heilung", "trank"] and actor.tp >= actor.max_tp:
		return {"ok": false, "text": "TP bereits voll."}
	if action == "trank" and inventory.trank <= 0:
		return {"ok": false, "text": "Kein Heiltrank verfügbar."}
	if action not in ["angriff", "feuer", "heilung", "staerkung", "abwehr", "trank"]:
		return {"ok": false, "text": "Unbekannte Aktion."}
	var text := ""
	var weakness := false
	if costs.has(action):
		actor.energie -= costs[action]
	match action:
		"angriff", "feuer":
			var power: int = actor.kraft + actor.buff
			actor.buff = 0
			var raw := floori(power * (1.5 if action == "feuer" else 1.0))
			var damage := maxi(1, raw - int(victim.schutz))
			if victim.abwehr:
				damage = maxi(1, ceili(damage / 2.0))
			victim.tp = maxi(0, victim.tp - damage)
			if action == "angriff":
				actor.energie = mini(MAX_ENERGY, int(actor.energie) + 1)
			weakness = action == "feuer" and "Feuer" in victim.schwaechen and victim.tp > 0
			text = "%s trifft %s für %d." % [actor.name, victim.name, damage]
		"abwehr":
			actor.abwehr = true
			actor.energie = mini(MAX_ENERGY, int(actor.energie) + 1)
			text = actor.name + " verteidigt sich."
		"heilung", "trank":
			var amount := floori(actor.kraft * (1.5 if action == "heilung" else 1.0))
			if action == "trank":
				inventory.trank -= 1
			var before: int = actor.tp
			actor.tp = mini(actor.max_tp, actor.tp + amount)
			text = "%s heilt %d TP." % [actor.name, actor.tp - before]
		"staerkung":
			actor.buff = 4
			text = actor.name + " stärkt den nächsten Treffer."
	if victim.tp == 0:
		finished = true
		text += " Sieg!" if actor.team == 0 else " Niederlage."
	elif weakness:
		victim.break = true
		text += " Break!"
		if not bonus:
			bonus = true
			return {"ok": true, "text": text + " Zusatzaktion!", "bonus": true}
	if not finished:
		var events := advance()
		if not events.is_empty():
			text += " " + " ".join(events)
	return {"ok": true, "text": text, "bonus": false}
