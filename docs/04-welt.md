# 4 · Häuser, Kollisionen und Animationen

[Übersicht](README.md) · [Weiter zur Kamera](05-kamera.md)

## Ein Haus aus drei Bausteinen

Öffne [clearing.gd](../scripts/clearing.gd) und suche in `_ready` nach dem blauen Haus.

```gdscript
_prop(BLUE, Rect2(16, 16, 96, 96), Vector2(223,207), Vector2(76,45))
```

| Argument | Bedeutung |
| --- | --- |
| `BLUE` | Geladenes Bild mit mehreren Animationsphasen |
| `Rect2(16, 16, 96, 96)` | Bildausschnitt ab x=16 und y=16, 96 Pixel breit und hoch |
| `Vector2(223,207)` | Standort der unteren Mitte des Hauses in der Spielwelt |
| `Vector2(76,45)` | Breite und Höhe des festen Hindernisses |

`_prop` lässt von `_obstacle` einen **StaticBody2D** erzeugen. Das ist ein ortsfester Körper. Sein Kind **CollisionShape2D** definiert das unsichtbare Rechteck, das Amelie aufhält. Ein weiteres Kind, **Sprite2D**, zeigt das Bild. Beide Kinder verwenden denselben Bezugspunkt. Verschiebst du den Standort, wandert das Hindernis mit.

**Übung:** Ändere 223 in 239 und starte neu. Das Haus sollte genau eine 16-Pixel-Kachel weiter rechts stehen. Aktiviere im Godot-Debug-Menü die Anzeige der Kollisionsformen. Prüfe, ob das Rechteck noch unter dem Haus liegt. Stelle anschließend 223 wieder her.

## Warum kann Amelie hinter dem Dach verschwinden?

In [main.tscn](../scenes/main.tscn) ist bei Clearing `y_sort_enabled` aktiv. Godot zeichnet Objekte mit größerer y-Position bei gleicher Zeichenebene weiter vorn. Die Positionen beziehen sich deshalb auf die Standfläche. Die Figur hat nur ein 10 × 5 Pixel großes Rechteck an den Füßen. Die sichtbare Figur reicht über dieses Rechteck hinaus.

Die Wiese entsteht in `_meadow` aus einzelnen Farbpixeln. `_path` entscheidet, welche davon zum sichtbaren Erdweg gehören. Die Route für Mausklicks berechnet dagegen `route`. Amelie darf auch über Gras laufen. Der Startwert `rng.seed = 1987` sorgt bei gleichem Ablauf für dieselbe Verteilung der zufälligen Details.

## Wie entstehen bewegte Bilder?

Ein **Spritesheet** enthält mehrere Einzelbilder in einem Raster. [player.gd](../scripts/player.gd) schneidet in `_ready` mit `AtlasTexture` jeweils 32 × 32 Pixel aus. Die Zählung beginnt bei null.

| Animation | Spalten | Zeilen | Einzelbilder pro Sekunde |
| --- | --- | --- | --- |
| idleright | 0–3 | 0 | 4 |
| idleleft | 4–7 | 0 | 4 |
| runright | 0–3 | 1 und 2 | 10 |
| runleft | 4–7 | 1 und 2 | 10 |

Für Laufbild Nummer 5, also das sechste Bild nach Zählung ab null, liefert `5 % 4` den Rest 1. Die ganzzahlige Division `5 / 4` liefert 1. Mit der zusätzlichen Ruhezeile ergibt das rechts Spalte 1 und Zeile 2. Beim Sprint steigt das Abspieltempo um den Faktor 1,45. Beim Gehen nach oben oder unten bleibt die letzte seitliche Blickrichtung erhalten.

**Ein echter Fehler aus Amelie:** Die Häuser sprangen beim Wechsel der Bildzeile. Die obere und linke Randbreite von 16 Pixeln war in den Bildabstand geraten. Heute wird der Rand einmal zum berechneten Versatz addiert. Das blaue Haus beginnt in Zeile zwei bei y=16+96=112, das rote bei y=16+112=128. Der Brunnen verwendet nur vier Bilder in einer Zeile.
