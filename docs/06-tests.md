# 6 · Änderungen prüfen und Fehler finden

[Übersicht](README.md) · [Weiter zum Deployment](07-deployment.md)

## Ein erster Test von Hand

Starte mit F5 und prüfe jeweils nur eine Sache. Bei einem Fehler kannst du so meist die zuständige Funktion eingrenzen.

| Handlung | Erwartung | Erste Stelle zum Nachsehen |
| --- | --- | --- |
| W bis zum Brunnen halten | Die Füße stoppen vor dem Becken | [Feet](../scenes/main.tscn) und `_obstacle` |
| Hinter den Brunnen klicken | Amelie läuft um ihn herum | [route](../scripts/clearing.gd) |
| Auf dem Weg A drücken | Der Marker verschwindet | [path.clear()](../scripts/player.gd) |
| Menü öffnen und Fenster verkleinern | Die Welt pausiert, Menü bleibt sichtbar | [\_layout und \_refresh](../scripts/main.gd) |

## Was automatisieren die Tests?

Ein Test führt eine festgelegte Handlung aus und vergleicht das Ergebnis mit einer Erwartung. [movement.gd](../tests/movement.gd) simuliert unter anderem W und Stickbewegungen. [pointer.gd](../tests/pointer.gd) tippt auf das Ziel (320, 132) hinter dem Brunnen.

```gdscript
for i in 200:
	await physics_frame
assert(game.player.position.distance_to(target)<1, "Brunnen umgehen")
```

`for` wiederholt den eingerückten Teil 200-mal. `await` wartet jeweils auf den nächsten Physikschritt. Danach prüft `assert`, ob die Figur weniger als einen Pixel vom Ziel entfernt ist. Scheitert die Prüfung, findest du den Text „Brunnen umgehen“ in der Ausgabe. Das kann auch passieren, wenn eine Änderung am Tempo die Reise länger als 200 Schritte macht.

[layout.gd](../tests/layout.gd) prüft acht Fenstergrößen in beidie Vergrößerungstufen. Der Test kontrolliert Bildschirmabdeckung, Menüposition, Skalierung und Zielkoordinaten nach einer Größenänderung.

## Im Terminal ausführen

Öffne den Projektordner im Terminal. Die Beispiele setzen voraus, dass `godot --version` Godot 4.8 anzeigt. Falls das Programm nicht im Suchpfad liegt, ersetze `godot` durch den vollständigen Pfad. Auf dem bisherigen Entwicklungs-Mac ist das `"/Applications/Godot 2.app/Contents/MacOS/Godot"`.

```sh
godot --headless --import
godot --headless --script tests/layout.gd --fixed-fps 60 --quit-after 300
godot --headless --script tests/movement.gd --fixed-fps 60 --quit-after 300
godot --headless --script tests/pointer.gd --fixed-fps 60 --quit-after 300
```

`--headless` startet ohne Grafikfenster. `--fixed-fps 60` gibt den Zeitschritt vor. `--quit-after 300` beendet auch einen hängenden Test nach 300 Bildern. Prüfe bei **allen drei** Tests, ob eine Zeile mit `PASS:` erscheint. Das bloße Ende des Programms genügt nicht.

Bei einem Fehler lies zuerst die erste Meldung mit Dateiname und Zeilennummer. Setze im Godot-Editor durch einen Klick links neben die betreffende Codezeile einen Haltepunkt. Starte das Spiel regulär mit F5, wiederhole die Eingabe und prüfe im Debugger etwa die Werte von `direction` und `velocity`. Entferne den Haltepunkt danach.

**Grenze der Tests:** Echte Stickabweichungen, Touchgesten auf einem Telefon und die Lesbarkeit auf dem Legion Go S brauchen weiterhin einen Gerätetest.
