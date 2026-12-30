# 1 · Vom Projekt zur ersten Bewegung

[Übersicht](README.md) · [Weiter zur Bewegung](02-bewegung.md)

## Was startet mit F5?

Godot liest in [project.godot](../project.godot) den Eintrag `run/main_scene`. Der Wert `res://scenes/main.tscn` führt zur [Startszene](../scenes/main.tscn). Dabei steht `res://` für den Projektordner, in dem auch die Datei project.godot liegt.

Eine **Szene** ist eine gespeicherte Anordnung von Bausteinen. Godot nennt jeden Baustein **Node** oder **Knoten**. Ein **Skript** ist eine Textdatei mit Anweisungen für einen Knoten.

```text
Amelie                        main.gd organisiert Eingaben und Anzeige
├── Screen                    zeigt das vergrößerte Bild
│   └── World                 zeichnet die Welt in kleiner Auflösung
│       ├── Clearing          clearing.gd baut die Lichtung
│       │   └── Player        player.gd bewegt die Figur
│       │       └── Feet      begrenzt die Bewegung an Hindernissen
│       └── Camera            bestimmt den sichtbaren Ausschnitt
└── UI                        enthält beim Spielen Menü und Hinweise
```

Der Pfeil nach unten im Baum entspricht einer Eltern-Kind-Beziehung. In Player liefert `get_parent()` die Lichtung. Von Amelie aus erreicht `$Screen/World` den Knoten World.

**Ausprobieren:** Öffne die Szene im Editor. Starte das Spiel und wechsle im Szenenbaum auf **Remote**. Klappe Clearing auf. Du siehst jetzt die zur Laufzeit erzeugten Objekte. Suche in [clearing.gd](../scripts/clearing.gd) nach `_prop(BLUE`, um das blaue Haus wiederzufinden.

## GDScript in sechs Zeilen lesen

Diese Zeilen stammen aus [player.gd](../scripts/player.gd). Leerzeilen sind weggelassen.

```gdscript
extends CharacterBody2D
const SHEET = preload("res://assets/camelot_ [version 1.0]/guinevere_.png")
var sprite := AnimatedSprite2D.new()
var facing := "right"
var running := false
func _ready() -> void:
```

- `extends` gibt der Figur die Fähigkeiten eines beweglichen 2D-Körpers. Dazu gehören die Geschwindigkeit und die Kollisionserkennung.
- `const` benennt einen festen Wert. `preload` lädt hier ein Bild, das viele Animationsphasen enthält.
- `var` legt eine Variable an. Du kannst dir darunter ein benanntes Fach für einen Wert vorstellen. Mit `:=` erkennt Godot den Typ aus dem Anfangswert.
- `.new()` erzeugt ein Objekt. Hier ist es ein Baustein, der nacheinander Bilder anzeigen kann.
- `"right"` ist Text. `false` ist ein Wahrheitswert. Wenn Amelie rennt, wird `running` zu `true`.
- `func` beginnt eine Funktion. `-> void` bedeutet, dass sie keinen Wert zurückgibt. Der Doppelpunkt eröffnet den eingerückten Funktionskörper. Die letzte Zeile allein ist deshalb unvollständig.

## Wann läuft welcher Code?

| Funktion | Zeitpunkt | Beispiel |
| --- | --- | --- |
| `_ready()` | Wenn der Knoten mit seinen Kindern bereit ist | Animationen anlegen |
| `_input(event)` | Wenn ein Eingabeereignis eintrifft | Zwischen Tastatur- und Joypad-Hinweisen wechseln |
| `_physics_process(delta)` | In regelmäßigen Physikschritten | Figur bewegen und Kollisionen prüfen |
| `_process(delta)` | Für jedes berechnete Bild | Kamera nachführen |

**Erste Übung:** Füge direkt unter `func _ready() -> void:` in player.gd eine Zeile mit derselben Einrückung wie `add_child(marker)` ein.

```gdscript
print("Startpunkt ", position)
```

Drücke F5. Im Reiter **Ausgabe** sollte einmal der Punkt `(320, 252)` erscheinen. Das ist Amelies Position innerhalb der Lichtung. Entferne die Testzeile anschließend wieder.
