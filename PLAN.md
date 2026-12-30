# Amelie – Entwicklungsplan

Als ersten spielbaren Abschnitt schlage ich ein Wald­dorf in Draufsicht vor. Amelie spricht mit einer Bewohnerin, holt am Waldrand einen verlorenen Schlüssel und öffnet damit ein Tor. So lassen sich Bewegung, Dialog, Gegenstände und dauerhafte Weltänderungen in einer kleinen Karte testen.

## Bestand und Grenzen

| Paket | PNGs | Verwendung |
| --- | ---: | --- |
| fantasy_ 2.0 | 64 | Wald, Sumpf, Wüste, Taiga, Tundra, Höhlen und Übergänge. Animierte Tiles haben vier Frames. Brückenwasser separat unter der Brücke platzieren. |
| forestVillage_ 2.0 | 46 | Häuser, Marktstände, Einrichtung und Dekoration. Animationen mit acht Frames. Tore haben drei Zustände. |
| camelot_ 1.0 | 13 | Zehn Figuren, zwei Waffen und Staub. Figuren haben 32×32 große Frames, rechts in Spalten 0–3, links in 4–7. Laufzyklen belegen zwei Zeilen. |

Die beiden Umgebungspakete nutzen 16×16 Pixel. Den äußeren Rand der Atlanten prüfen, da Objekte hineinragen. Große Objekte als zusammenhängende Regionen anlegen. Für Camelot pro Figur die Animationszeilen laut Readme zuordnen. Guinevere dient vorläufig als Größenvergleich. Für vier Blickrichtungen fehlen Ansichten von vorne und hinten. Eine eigene Amelie, Dialogfenster, Pixelschrift, Audio und ein Schlüsselsymbol sind noch einzuplanen. Vor Veröffentlichung der Assets die Nutzungsrechte prüfen, da die drei Readmes keine ausdrückliche Lizenz enthalten.

## Technische Grundlage

Godot 4.8, 320×192 Pixel, 20×12 sichtbare Kacheln. Das Startfenster zeigt jeden Pixel als 3×3-Block. Ganzzahlige Skalierung mit festen Proportionen lässt bei abweichenden Fenstergrößen Ränder. Nearest-Filter und gerundete Zeichenpositionen halten die Konturen scharf. Bewegungswerte intern mit Nachkommastellen berechnen.

## Reihenfolge und Abnahmekriterien

1. **Bewegung testen.** Die Vorschau durch eine eigene CharacterBody2D-Szene mit AnimatedSprite2D und kleiner Fußkollision ersetzen. WASD und Pfeiltasten einrichten, diagonale Bewegung normalisieren. Zunächst bei vertikaler Bewegung die letzte Seitenansicht behalten. Kamera ohne Glättung testen. Bei 1×, 2× und 3× bleiben Kanten und Abstände beim Gehen stabil.
2. **Dorf bauen.** Das TileSet aus der Startszene als externe Ressource speichern. Boden, Wege, Hindernisse und Baumkronen auf eigene TileMapLayer verteilen. Figuren und Häuser nach Fußpunkt sortieren. Amelie kann hinter dem Haus verschwinden und wird vor der Fassade korrekt dargestellt. Das geschlossene Tor blockiert den Weg.
3. **Interaktion ergänzen.** Mit E oder einer Aktionstaste im Nahbereich ansprechen und aufsammeln. Dialog in einem CanvasLayer anzeigen. Während des Gesprächs ruht die Bewegung. Der Schlüssel kann nur einmal eingesammelt werden.
4. **Aufgabe abschließen.** Die Zustände für Gespräch, Schlüssel und Tor speichern. Beim Öffnen Grafik und Kollision gemeinsam ändern. Nach einem Neustart bleiben Tor und Inventar konsistent. Auch das Einsammeln vor dem ersten Gespräch testen.
5. **Ausbauen.** Nach dem Durchspielen zuerst Amelies Richtungsanimationen und die Bedienoberfläche fertigstellen. Danach Innenraum und zweiten Kartenabschnitt ergänzen. Vor dem Ausbau weiterer Biome das Kampfsystem festlegen.
