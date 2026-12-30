# 2 · Wie aus einem Tastendruck Bewegung wird

[Übersicht](README.md) · [Weiter zur Wegfindung](03-wegfindung.md)

Halte beim Start D gedrückt. Die Figur bleibt zunächst ungefähr an derselben Stelle auf dem Bildschirm. Schau auf den Brunnen. Er wandert nach links, weil Amelie sich nach rechts bewegt und die Kamera ihr folgt.

## Schritt 1 · Eine Taste bekommt eine Bedeutung

Suche in [main.gd](../scripts/main.gd) in `_ready()` nach dieser Zeile.

```gdscript
_bind("east", [KEY_D, KEY_RIGHT], JOY_BUTTON_DPAD_RIGHT, 1)
```

`_bind` ist eine selbst geschriebene Funktion. In den runden Klammern stehen die Werte, die sie beim Aufruf bekommt. Die eckigen Klammern bündeln zwei Tasten in einer Liste.

| Übergebener Wert | Was die Funktion damit macht |
| --- | --- |
| `"east"` | Legt die Aktion „nach rechts“ in Godots InputMap an |
| `[KEY_D, KEY_RIGHT]` | Verknüpft D und die rechte Pfeiltaste mit dieser Aktion |
| `JOY_BUTTON_DPAD_RIGHT` | Fügt die rechte Taste des Steuerkreuzes hinzu |
| `1` | Wählt in unserer Hilfsfunktion die positive Richtung der ersten Stickachse |

Diese Aktionen entstehen beim Start. Deshalb findest du die Belegung im Skript. In `_bind` wird aus der 1 mit `absi(axis) - 1` die Achse 0. Godot zählt ab null. `signi(axis)` liefert das Vorzeichen. Bei −1 würde dieselbe Achse nach links reagieren.

## Schritt 2 · Eine Richtung aus zwei Zahlen bilden

In [player.gd](../scripts/player.gd) liest `_physics_process` die vier Aktionen auf einmal.

```gdscript
var direction := Input.get_vector("west", "east", "north", "south")
```

Ein `Vector2` ist ein Zahlenpaar aus x und y. Bei einer **Position** sagt es, wo etwas ist. Bei einer **Richtung** sagt es, wohin es geht. In dieser Szene wächst x nach rechts und y nach unten.

| Eingabe | Richtung | Ergebnis |
| --- | --- | --- |
| Keine | (0, 0) | Stillstand, sofern kein Klickweg aktiv ist |
| D | (1, 0) | Rechts |
| W | (0, −1) | Oben |
| A und D | (0, 0) | Die beiden Richtungen heben sich auf |
| W und D | ungefähr (0,707 / −0,707) | Schräg nach rechts oben |

Warum zweimal 0,707? Ein Schritt von 1 nach rechts und 1 nach oben wäre diagonal etwa 1,414 lang. `get_vector` begrenzt die Länge auf 1. So bleibt die maximale Geschwindigkeit gleich. Ein leicht geneigter Stick kann kürzere Vektoren liefern. Kleine Ausschläge innerhalb der **Totzone** zählen als null. Amelie startet mit 22 Prozent. Im Menü kannst du den Wert anpassen. [Godot-Referenz zu get_vector](https://docs.godotengine.org/en/stable/classes/class_input.html#class-input-method-get-vector)

## Schritt 3 · Wer bestimmt die Richtung?

```gdscript
if direction != Vector2.ZERO:
	path.clear()
```

`if` bedeutet „falls“, `!=` bedeutet „ungleich“. Nur wenn die Richtung von (0, 0) abweicht, wird die eingerückte Zeile ausgeführt. Sie löscht den zuletzt angeklickten Weg. So kannst du jederzeit mit dem Stick übernehmen.

## Schritt 4 · Tempo berechnen und bewegen

Hier sind die entscheidenden Zeilen aus derselben Funktion zusammengezogen. Der zusätzliche Code für ein angeklicktes Ziel folgt im nächsten Kapitel.

```gdscript
running = Input.is_action_pressed("sprint") or (fast and not path.is_empty())
var speed := 112.0 if running else 70.0
velocity = direction * speed
move_and_slide()
```

1. `running` wird wahr, wenn du die Renntaste hältst oder ein schneller Klickweg aktiv ist.
2. Die Kurzform `a if bedingung else b` wählt zwischen zwei Werten. Hier sind es 112 oder 70 Weltpixel pro Sekunde.
3. `velocity` ist eine Eigenschaft von CharacterBody2D. Bei D ergibt (1, 0) mal 70 die Geschwindigkeit (70, 0).
4. `move_and_slide()` bewegt die Figur. Trifft sie schräg auf eine Wand, kann sie am freien Teil der Wand entlanggleiten.

**Rechenbeispiel:** Bei 60 Physikschritten pro Sekunde dauert ein Schritt etwa 1/60 Sekunde. Diese Zeit heißt `delta`. Amelie legt auf freier Strecke ungefähr 70/60 = 1,17 Weltpixel pro Schritt zurück. Nach einer Sekunde wäre sie vom Startpunkt (320, 252) bei (390, 252). Die sichtbare Kamera wird auf ganze Pixel gerundet, die Rechnung darf Nachkommastellen behalten.

`move_and_slide()` berücksichtigt die Zeit bereits. Würdest du `velocity` zusätzlich mit `delta` multiplizieren, würde Amelie viel zu langsam laufen. [Godot-Referenz zu CharacterBody2D](https://docs.godotengine.org/en/stable/classes/class_characterbody2d.html#class-characterbody2d-method-move-and-slide)

## Übung · Gehen schneller machen

1. Beende das Spiel mit F8. Suche in player.gd nach `112.0 if running else 70.0`.
2. Ersetze nur `70.0` durch `90.0`. Speichere und starte mit F5.
3. Gehe auf einem freien Weg nach rechts. Drücke danach zusätzlich Umschalt. Der Unterschied zwischen Gehen und Rennen ist kleiner geworden.
4. Stelle 70.0 wieder her. Prüfe mit W am Brunnen, ob Amelie weiterhin davor stehen bleibt.

**Kontrollfrage:** Wie schnell ist Amelie bei D und Umschalt? Auf freier Strecke 112 Weltpixel pro Sekunde. An einer Wand kann die tatsächlich zurückgelegte Strecke null sein. Genau deshalb schaut die Animation auf die gemessene Bewegung.


## Stabile Blickrichtung bei diagonaler Bewegung

Die Spielfigur besitzt vier Blickrichtungen. In `_update_facing` bleibt die bisherige Achse erhalten, solange die andere Achse nicht mehr als 25 Prozent stärker ist. So verursachen kleine Schwankungen am Stick keinen schnellen Wechsel der Animation. Bei einer klaren Richtungsänderung wechselt die Ansicht weiterhin sofort. Die Bewegung selbst bleibt unverändert.

Bei Klickwegen prüft `test_move`, ob Amelies Fußkollision eine direkte Strecke zu einem weiter entfernten Wegpunkt zurücklegen kann. Nur freie Strecken überspringen Zwischenpunkte. Das glättet die kleinen Treppenstufen des Suchrasters und erhält die Hinderniskollision.
