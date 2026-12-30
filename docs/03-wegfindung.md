# 3 · Vom Fingertipp zum Laufweg

[Übersicht](README.md) · [Weiter zur Spielwelt](04-welt.md)

**Experiment:** Klicke beim Start auf den Weg direkt hinter dem Brunnen. Die kleine Raute zeigt Amelies Ziel. Drücke unterwegs A. Die Raute verschwindet und du übernimmst die Steuerung.

## Wie kommt der Klick an?

[main.gd](../scripts/main.gd) legt eine unsichtbare Eingabefläche namens `surface` über das Spiel. `surface.gui_input.connect(_point)` verbindet ein **Signal** mit einer Funktion. Das Signal ist eine Benachrichtigung, die bei einer Eingabe auf der Fläche ankommt. Godot ruft daraufhin `_point` auf. Die Menüknöpfe liegen darüber.

`Input.emulate_mouse_from_touch = true` lässt einen Fingertipp auch als Mausereignis ankommen. Dadurch verwenden Maus und Touch dieselbe Berechnung. Die Funktion ignoriert unter anderem das Loslassen und Eingaben bei geöffnetem Menü.

```gdscript
var local: Vector2 = event.position / $Screen.scale
player.walk_to(world.canvas_transform.affine_inverse() * local, event.double_click)
```

- Die Klickposition ist bereits relativ zur Eingabefläche. Bei dreifacher Skalierung wird aus (480, 300) der Bildpunkt (160, 100).
- Die Kamera zeigt nur einen Teil der Karte. `affine_inverse()` macht die Verschiebung der Ansicht rückgängig. Am Start liegt die Kameramitte bei (320, 218). Dorthin führt also ein Klick in die Bildmitte.
- `walk_to` erhält den Weltpunkt und als zweiten Wert die Information, ob ein Doppelklick erkannt wurde.

## Wie findet die Figur um den Brunnen herum?

[clearing.gd](../scripts/clearing.gd) kennt die Hindernisse. Beim ersten Ziel baut `_build_grid()` ein unsichtbares Raster für die Wegsuche auf.

1. Die Welt misst 640 × 448 Pixel. Alle 4 Pixel liegt ein möglicher Wegpunkt. Daraus entstehen 160 × 112 Rasterpunkte.
2. Ein Hindernis sperrt die Punkte, an denen Amelies Füße hineinragen würden. Bei 10 Pixel Fußbreite müssen links und rechts jeweils 5 Pixel frei bleiben.
3. `_nearest_free` sucht um Start und Ziel in immer größeren Quadraten nach einem freien Punkt. Die Suche endet spätestens nach zwölf Rasterabständen.
4. `route` fragt das Godot-Werkzeug `AStarGrid2D` nach einer Folge von Punkten. Der Algorithmus A* berücksichtigt den bisherigen Weg und die geschätzte Reststrecke. Er darf diagonal gehen, wenn die beiden angrenzenden Seiten frei sind.
5. Das letzte Argument `true` in `get_point_path(a, b, true)` erlaubt einen Teilweg. Bei einem unerreichbaren Ziel endet die Raute deshalb unter Umständen vor dem angeklickten Ort. Findet die Suche keinen freien Start- oder Zielpunkt, bleibt die Liste leer.

## Wie läuft Amelie den Weg ab?

In [player.gd](../scripts/player.gd) ist `path` eine geordnete Liste von Punkten. `path[0]` ist der nächste Punkt, `path[-1]` der letzte. Die Raute liegt am letzten Punkt.

```gdscript
while not path.is_empty() and position.distance_to(path[0]) < 0.1:
	path.remove_at(0)
```

Eine `while`-Schleife wiederholt den eingerückten Teil, solange die Bedingung wahr ist. Hier entfernt sie alle bereits erreichten Punkte. Die Prüfung auf eine leere Liste kommt zuerst, damit der Zugriff auf Element null gültig bleibt.

```gdscript
direction = position.direction_to(path[0])
speed = minf(speed, position.distance_to(path[0]) / delta)
```

Ist der nächste Punkt nur noch 0,5 Pixel entfernt, reichen bei 60 Schritten pro Sekunde bereits 30 Pixel pro Sekunde. `minf` nimmt den kleineren Wert. So schießt Amelie nicht über den Punkt hinaus. Blockiert die Physik den Weg vollständig, bricht der Code die Route ab.

**Beim Erweitern beachten:** Das Raster wird für die statische Lichtung aufgebaut. Bei einem beweglichen Tor musst du die betroffenen Rasterpunkte aktualisieren oder das Raster neu erstellen. Sonst kann die Physik das Tor schon freigeben, während A* noch einen Umweg sucht.
