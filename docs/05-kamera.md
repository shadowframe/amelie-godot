# 5 · Kamera, Zoom und Pausenmenü

[Übersicht](README.md) · [Weiter zu den Tests](06-tests.md)

## Wie groß ist ein Pixel?

In [main.gd](../scripts/main.gd) berechnet `_layout()` beim Start, beim Zoomen und bei einer Größenänderung den Platz für die Welt.

Die Fensterfläche bestimmt den Zoom. Das Seitenverhältnis bestimmt, wie weit du in jede Richtung sehen kannst. Drehst du das Handy, siehst du im Querformat mehr vom Weg nach links und rechts. Im Hochformat siehst du weiter nach oben und unten. Die Häuser behalten ihre Proportionen.

```gdscript
var reference := sqrt(window.x * window.y / (320.0 * 200.0))
```

Die Referenzfläche hat 64.000 Pixel. Bei 960 × 600 Pixeln passt sie neunmal in das Fenster. Die Quadratwurzel aus neun ist drei. Ein Weltpixel nimmt damit 3 × 3 Bildschirmpixel ein. Die Funktion rundet auf einen ganzen Faktor und prüft, dass der Ausschnitt in die Karte passt. Die Nahansicht erhöht den Faktor um etwa ein Drittel, mindestens um eins.

```gdscript
var base := (window / (2 * factor)).ceil() * 2
```

Die Weltfläche wird auf die nächste gerade Breite und Höhe aufgerundet. Dadurch liegt ihre Mitte auf einem ganzen Weltpixel. Überstehende Pixel werden an den Rändern abgeschnitten. `surface` folgt der gleichen Position und Größe, damit Klicks auch nach dem Drehen stimmen.

| Godot-Fenster in Pixeln | Weit | Nah |
| --- | --- | --- |
| 390 × 844 | 2×, 196 × 422 Weltpixel | 3×, 130 × 282 Weltpixel |
| 844 × 390 | 2×, 422 × 196 Weltpixel | 3×, 282 × 130 Weltpixel |
| 960 × 600 | 3×, 320 × 200 Weltpixel | 4×, 240 × 150 Weltpixel |
| 1280 × 720 | 4×, 320 × 180 Weltpixel | 5×, 256 × 144 Weltpixel |
| 1920 × 1200 | 6×, 320 × 200 Weltpixel | 8×, 240 × 150 Weltpixel |

Im Browser zählt die verfügbare Zeichenfläche. Browserleisten und die Pixeldichte des Geräts können die gemeldete Größe beeinflussen. Die Filter in [project.godot](../project.godot) und [main.tscn](../scenes/main.tscn) halten benachbarte Pixel getrennt.

## Wo blickt die Kamera hin?

`_follow()` rundet die Position der Figur für die Anzeige und zieht bis zu 34 Pixel von y ab. So siehst du mehr von der Welt oberhalb der Figur. `clamp` begrenzt den Mittelpunkt auf den verfügbaren Bereich. Bei 640 Pixel Weltbreite und 320 Pixel Bildbreite darf die Kameramitte zwischen x=160 und x=480 liegen.

**Übung:** Ersetze in `_follow` vorübergehend den Wert rechts von `var offset :=` durch `Vector2.ZERO`. Amelie steht nun mit ihren Füßen in der Bildmitte, solange die Kamera keinen Rand erreicht. Stelle den ursprünglichen Wert wieder her.

## Warum bleibt das Menü gleich groß?

World zeichnet die Spielwelt in eine eigene Bildfläche, den **SubViewport**. UI liegt außerhalb davon. `_layout_ui` begrenzt das Menü auf die verfügbare Breite und Höhe, zentriert es und vergrößert bei ausreichend Platz die Berührungsflächen. Zoom und Menü bleiben oben rechts erreichbar. Wechsle im Menü die Ansicht. Nur die Welt hinter dem Menü sollte ihre Größe ändern.

- `_open_menu` setzt `menu` auf wahr und wählt den ersten Eintrag.
- `_refresh` deaktiviert die Verarbeitung in Clearing und seinen Kindern. Dadurch pausieren Bewegung und Umgebungsanimationen. Der übergeordnete Knoten Amelie verarbeitet weiterhin die Menüeingaben.
- `_activate` ordnet den Nummern 0 bis 3 die Aktionen Weiter, Zoom, Totzone und Vollbild zu. Maus und Joypad rufen dieselbe Funktion auf.
- Beim Fortsetzen verarbeitet Clearing wieder Eingaben. Ein zuvor angeklickter Weg bleibt gespeichert, bis er endet oder du selbst lenkst.

Zoom und Totzone gelten für die laufende Sitzung. Nach einem Neustart gelten wieder die Anfangswerte.
