# 5 · Kamera und Pausenmenü

[Übersicht](README.md) · [Weiter zu den Tests](06-tests.md)

## Wie groß ist ein Pixel?

In [main.gd](../scripts/main.gd) berechnet `_layout()` beim Start und bei einer Größenänderung den Platz für die Welt.

Die Fensterfläche bestimmt die Vergrößerung. Das Seitenverhältnis bestimmt, wie weit du in jede Richtung sehen kannst. Drehst du das Handy, siehst du im Querformat mehr vom Weg nach links und rechts. Im Hochformat siehst du weiter nach oben und unten. Die Häuser behalten ihre Proportionen.

```gdscript
var reference := sqrt(window.x * window.y / (320.0 * 200.0))
```

Die Referenzfläche hat 64.000 Pixel. Bei 960 × 600 Pixeln passt sie neunmal in das Fenster. Die Quadratwurzel aus neun ist drei. Ein Weltpixel nimmt damit 3 × 3 Bildschirmpixel ein. Die Funktion rundet auf einen ganzen Faktor und prüft, dass der Ausschnitt in die Karte passt.

```gdscript
var base := (window / (2 * factor)).ceil() * 2
```

Die Weltfläche wird auf die nächste gerade Breite und Höhe aufgerundet. Dadurch liegt ihre Mitte auf einem ganzen Weltpixel. Überstehende Pixel werden an den Rändern abgeschnitten. `surface` folgt der gleichen Position und Größe, damit Klicks auch nach dem Drehen stimmen.

| Godot-Fenster in Pixeln | Feste Ansicht |
| --- | --- |
| 390 × 844 | 2×, 196 × 422 Weltpixel |
| 844 × 390 | 2×, 422 × 196 Weltpixel |
| 960 × 600 | 3×, 320 × 200 Weltpixel |
| 1280 × 720 | 4×, 320 × 180 Weltpixel |
| 1920 × 1200 | 6×, 320 × 200 Weltpixel |

Im Browser zählt die verfügbare Zeichenfläche. Browserleisten und die Pixeldichte des Geräts können die gemeldete Größe beeinflussen. Die Filter in [project.godot](../project.godot) und [main.tscn](../scenes/main.tscn) halten benachbarte Pixel getrennt.

## Wo blickt die Kamera hin?

`_follow()` rundet die Position der Figur für die Anzeige und zieht bis zu 34 Pixel von y ab. So siehst du mehr von der Welt oberhalb der Figur. `clamp` begrenzt den Mittelpunkt auf den verfügbaren Bereich. Bei 640 Pixel Weltbreite und 320 Pixel Bildbreite darf die Kameramitte zwischen x=160 und x=480 liegen.

**Übung:** Ersetze in `_follow` vorübergehend den Wert rechts von `var offset :=` durch `Vector2.ZERO`. Amelie steht nun mit ihren Füßen in der Bildmitte, solange die Kamera keinen Rand erreicht. Stelle den ursprünglichen Wert wieder her.

## Wie passt sich das Menü an?

World zeichnet die Spielwelt in eine eigene Bildfläche, den **SubViewport**. UI liegt außerhalb davon. `_layout_ui` begrenzt das Menü auf die verfügbare Breite und Höhe, zentriert es und vergrößert bei ausreichend Platz die Berührungsflächen. Die Menütaste bleibt oben rechts erreichbar.

- `_open_menu` setzt `menu` auf wahr und wählt den ersten Eintrag.
- `_refresh` deaktiviert die Verarbeitung in Clearing und seinen Kindern. Dadurch pausieren Bewegung und Umgebungsanimationen. Der übergeordnete Knoten Amelie verarbeitet weiterhin die Menüeingaben.
- `_activate` ordnet den Nummern 0 bis 3 die Aktionen Weiter, Totzone, Vollbild und Steuerung zu. Maus und Joypad rufen dieselbe Funktion auf.
- Beim Fortsetzen verarbeitet Clearing wieder Eingaben. Ein zuvor angeklickter Weg bleibt gespeichert, bis er endet oder du selbst lenkst.

Die Totzone gilt für die laufende Sitzung. Nach einem Neustart gilt wieder der Anfangswert.

## Wie erkenne ich die aktuelle Auswahl?

Mit **M** öffnest und schließt du das Menü. Die Variable `selected` enthält die Nummer der aktiven Zeile. Die Zählung beginnt bei 0. Bei der Auswahl von „Steuerung“ ist der Wert deshalb 3. `_layout_ui` positioniert ein gezeichnetes Dreieck in der aktiven Zeile und `_highlight` färbt den Hintergrund orange. Bei der Totzone gehören die Tasten − und + zur selben Zeile.

Die Variable `help_page` ist beim Spielen −1. In der Übersicht stehen 0, 1 und 2 für Tastatur, Joypad sowie Maus und Touch. `_page` wechselt die Seite. `_back` schließt mit Esc oder B zuerst die Übersicht und lässt „Steuerung“ ausgewählt. Die Welt bleibt dabei pausiert.
