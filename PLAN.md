# Amelie – Spielplan für Version 0.1

**Ziel** ist ein in fünf bis zehn Minuten spielbares Abenteuer. Amelie erkundet ein Walddorf in Echtzeit. Berührt sie einen sichtbaren Gegner, wechselt das Spiel in einen seitlichen, rundenbasierten Kampf ohne Zeitdruck. Die gesamte Runde soll auf dem Legion Go S ohne Maus oder Tastatur spielbar sein.

**Stand 0.1.1** Die Waldlichtung ist begehbar. Bewegung, Kollision am Brunnen, Pause, Stick-Totzone und Zoom wurden mit simulierten Eingaben in Godot geprüft. Im Webexport wurden Bewegung, Zoom und Mausbedienung geprüft. Simulierte Touch-Eingaben testen Wegfindung, Zoom und Pause. Der Test mit echtem Controller und auf dem Legion Go S steht aus. Die Kampfwerte sind Vorschläge.

**Start** In Godot 4.8 mit F5 starten. Shift oder B zum Rennen, Z oder Y zum Zoomen, Esc oder Start für das Menü. Im Menü mit E oder A bestätigen. Ein Klick oder Tipp setzt ein Laufziel, ein Doppelklick lässt Amelie rennen. Zoom und Menü sind auch per Schaltfläche erreichbar. Für den Webexport die 4.8-Exportvorlagen installieren, den Ordner `build/web` anlegen und das Preset Web verwenden. Lokal mit `python3 -m http.server 8173 --bind 127.0.0.1 --directory build/web` starten.

## Der verlorene Torschlüssel

1. Amelie startet am Dorfbrunnen. Eine Bewohnerin hat beim Beerensammeln den Schlüssel zum Brückentor verloren. Sie erinnert sich an einen umgestürzten Baum.
2. Am Waldrand patrouilliert ein Schleim auf dem direkten Weg. Ein längerer Pfad hinter den Bäumen führt an ihm vorbei. Beide Wege führen zum Schlüssel.
3. Amelie kann den Schleim besiegen, fliehen oder ihm ausweichen. Der Schlüssel liegt unabhängig vom Kampf am Baum. Wer ihn zuerst findet, bekommt beim Gespräch einen passenden Hinweis zum Tor.
4. Amelie schließt das Tor auf. Der Schlüssel verschwindet aus dem Inventar, das Tor bleibt offen. Auf der Brücke endet der Abschnitt mit einem kurzen Ausblick auf die nächste Reise.

## Umsetzung und Abnahme

### 1 · Zuerst Bewegung und Lesbarkeit auf dem Handheld testen

- [x] Die bisherige Vorschau auf eine begehbare Lichtung mit Haus und Kameragrenzen erweitern. Guinevere vorläufig als Amelie einsetzen. CharacterBody2D mit Fußkollision, AnimatedSprite2D und Camera2D verwenden.
- [x] Von 320×192 auf 320×200 wechseln. Bei 1920×1200 ergibt das exakt 6× und 96 Displaypixel pro Kachel. Als größere Ansicht 240×150 bei 8× testen, also 128 Displaypixel pro Kachel. Für den Vergleich dieselbe Szene und denselben Beispieldialog verwenden.
- [x] Nur den Weltausschnitt umschalten. Dialoge und Menüs auf einer eigenen 320×200-Oberfläche halten. Bei anderen Fenstergrößen die größte passende ganzzahlige Skalierung mit zentrierten Rändern verwenden.
- [x] Nearest-Filter beibehalten, Bewegungswerte mit Nachkommastellen berechnen und die sichtbare Kamera auf ganze Weltpixel setzen. Bei vertikaler Bewegung zunächst die letzte Seitenansicht beibehalten.
- [ ] Acht Richtungen, analoge Geschwindigkeit, einstellbare Stick-Totzone und gleiche Höchstgeschwindigkeit auf diagonalen und geraden Wegen umsetzen.

**Bestanden**, wenn man am Haus entlanglaufen kann, ohne dass Kanten flimmern oder der ruhende Stick die Figur bewegt. Auf dem Gerät prüfen, ob Amelie, Dialogtext und der nächste Weg gleichzeitig gut erkennbar sind. Erst danach die Standardgröße festlegen.

| Aktion | Tastatur | Joypad |
| --- | --- | --- |
| Gehen und Menüauswahl | WASD oder Pfeiltasten | Linker Stick oder Steuerkreuz |
| Interagieren und bestätigen | E oder Enter | A |
| Zurück | Esc | B |
| Pause und Optionen | Esc in der Welt | Menü / Start |
| Zoom | In den Optionen | In den Optionen |

Die Aktionen in Godots InputMap bündeln. Beim Wechsel des Eingabegeräts die Tastensymbole aktualisieren. Beim Öffnen eines Menüs den ersten sinnvollen Eintrag fokussieren und die Bewegung sperren. Ein gehaltener Knopf darf keine zweite Aktion auslösen.

### 2 · Einen vollständigen Kampf bauen

- [ ] Einen sichtbaren Gegner mit kurzer Patrouille platzieren. Als Platzhalter eine vorhandene Camelot-Figur verwenden, bis ein eigener Schleim verfügbar ist.
- [ ] Bei Kontakt die Welt anhalten und die seitliche Kampfszene öffnen. Amelie steht links, der Gegner rechts. Lebenspunkte, angekündigte Gegneraktion und vier Befehle bleiben sichtbar.
- [ ] Pro Runde erst die Wahl des Spielers abwarten, dann Amelies Aktion ausführen, auf Sieg prüfen und erst danach den Gegner handeln lassen. Während der Animationen Eingaben sperren. Die Kampflogik unabhängig von den Animationen testen.

| Erste Testwerte | Wirkung |
| --- | --- |
| Amelie | 20 Lebenspunkte, ein Heiltrank |
| Schleim | 16 Lebenspunkte, abwechselnd 3 und 9 Schaden |
| Angriff | 4 Schaden |
| Verteidigen | Der nächste Treffer dieser Runde verursacht höchstens 1 Schaden |
| Trank | Heilt bis zu 8 Punkte, maximal bis 20. Bei voller Gesundheit oder leerem Vorrat gesperrt |
| Fliehen | Gelingt sofort. Amelie kehrt vor den Kontaktpunkt zurück |

**Bestanden**, wenn vier direkte Angriffe mit 5 verbleibenden Lebenspunkten zum Sieg führen und ein besiegter Gegner keinen Gegenschlag ausführt. Nach dem Sieg verschwindet er aus der Welt. Nach der Flucht ist ein neuer Kampf erst nach räumlicher Trennung möglich. Bei Niederlage startet Amelie erholt am Brunnen, behält den Questfortschritt und kann es erneut versuchen.

### 3 · Dorf, Schlüssel und Tor verbinden

- [ ] Eine zusammenhängende Karte mit Brunnen, Häusern, zwei Waldwegen und Brücke bauen. Boden, Wege, Hindernisse und Baumkronen auf TileMapLayer verteilen. Figuren und Häuser nach Fußpunkt sortieren.
- [ ] Kurze deutsche Dialoge, den aufhebbaren Schlüssel und das Tor umsetzen. Ohne Schlüssel gibt das Tor einen Hinweis. Beim Aufschließen Grafik und Kollision gemeinsam ändern.
- [ ] Einen Spielstand unter user:// nach stabilen Weltaktionen sichern. Position, Lebenspunkte, Trank, Gespräch, Schlüssel, Tor und besiegten Gegner speichern. Während eines Kampfes den letzten sicheren Stand behalten.

**Bestanden**, wenn beide Wege zum Abschluss führen, auch bei vorzeitigem Schlüsselfund. Nach dem Laden bleiben Tor, Gegner und Inventar konsistent. Ein erneuter Kontakt mit dem offenen Tor verbraucht nichts.

### 4 · Plattformen prüfen

- [ ] Bereits nach Schritt 1 einen Web-Testexport mit GDScript, Compatibility-Renderer und ohne Threads erstellen. Nach Schritt 3 den vollständigen Durchlauf wiederholen. Die native Version hat Vorrang.
- [ ] Legion Go S im Vollbild bei 1920×1200 mit beiden Zoomstufen testen. Ziel sind stabile 60 Bilder pro Sekunde. Eingabewechsel, Controller-Trennung, Pause und Wiederaufnahme prüfen.
- [ ] Im Browser über HTTPS Tastatur, Gamepad nach erstem Tastendruck, Vollbild, Fensterwechsel und Laden nach Seitenneustart prüfen. Bei nicht verfügbarem persistentem Speicher sichtbar warnen.

**Freigabe für 0.1**, sobald ein kompletter Durchlauf nur mit Joypad und ein zweiter nur mit Tastatur funktionieren. Browser-Ergebnisse und echte Gerätetests getrennt dokumentieren.

## Bestand und Grenzen

| Paket | PNGs | Verwendung |
| --- | ---: | --- |
| fantasy_ 2.0 | 64 | Wald, Sumpf, Wüste, Taiga, Tundra, Höhlen und Übergänge. Animierte Tiles haben vier Frames. Brückenwasser separat unter der Brücke platzieren. |
| forestVillage_ 2.0 | 46 | Häuser, Marktstände, Einrichtung und Dekoration. Animationen mit acht Frames. Tore haben drei Zustände. |
| camelot_ 1.0 | 13 | Zehn Figuren, zwei Waffen und Staub. Figuren haben 32×32 große Frames, rechts in Spalten 0–3, links in 4–7. Laufzyklen belegen zwei Zeilen. |

Die beiden Umgebungspakete nutzen 16×16 Pixel. Den äußeren Rand der Atlanten prüfen, da Objekte hineinragen. Große Objekte als zusammenhängende Regionen anlegen. Für Camelot pro Figur die Animationszeilen laut Readme zuordnen. Guinevere dient vorläufig als Größenvergleich. Für vier Blickrichtungen fehlen Ansichten von vorne und hinten. Eine eigene Amelie, Dialogfenster, Pixelschrift, Audio und ein Schlüsselsymbol sind noch einzuplanen. Vor Veröffentlichung der Assets die Nutzungsrechte prüfen, da die drei Readmes keine ausdrückliche Lizenz enthalten.

## Nach dem ersten Spieltest

Zuerst die Lesbarkeit und das Kampftempo anhand des Tests anpassen. Danach eigene Blickrichtungen für Amelie, Magie, Erfahrung und einen zweiten Gegnertyp ergänzen. Begleiter, Ausrüstung, weitere Gebiete und doppelte Kampfgeschwindigkeit bleiben spätere Erweiterungen.
