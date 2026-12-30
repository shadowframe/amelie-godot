# Amelie · 0.1.1

[Im Browser spielen](https://shadowframe.github.io/amelie-godot/) · [Dokumentation](docs/README.md) · [Entwicklungsplan](PLAN.md) · [Letzte Builds](https://github.com/shadowframe/amelie-godot/actions/workflows/pages.yml)

Amelie ist ein 2D-Pixel-RPG in Godot 4.8. In der ersten spielbaren Version erkundest du eine Waldlichtung. Klicke einmal auf den Weg hinter dem Brunnen und beobachte, wie Amelie ihn umrundet. Im [Kapitel zur Wegfindung](docs/03-wegfindung.md) kannst du diesen Weg im Code nachvollziehen.

Kämpfe, Quests und Spielstände sind geplant. Die aktuelle Version konzentriert sich auf Bewegung und Lesbarkeit.

## Lokal starten

1. Lade das Repository über **Code → Download ZIP** herunter und entpacke es. Alternativ nutze Git im Terminal.
   ```sh
   git clone https://github.com/shadowframe/amelie-godot.git
   cd amelie-godot
   ```
2. Öffne [Godot 4.8](https://godotengine.org/download/archive/) in der Standardausgabe. Wähle im Projektmanager **Importieren** und öffne [project.godot](project.godot).
3. Warte den ersten Import ab. Starte das Spiel mit **F5** und beende den Test mit **F8**. Die Häuser entstehen erst beim Start durch Code.

## Bildschirmgröße

Die Spielwelt füllt das Browserfenster auch im Hochformat. Beim Drehen ändert sich der sichtbare Kartenausschnitt. [So funktioniert die Skalierung](docs/05-kamera.md)

## Steuerung

| Aktion | Tastatur | Joypad | Maus oder Touch |
| --- | --- | --- | --- |
| Gehen | WASD oder Pfeile | Linker Stick oder Steuerkreuz | Ziel anklicken oder antippen |
| Rennen | Umschalt halten | B halten | Doppelklick mit der Maus |
| Pause | M | Start | Menü |
| Auswählen | Pfeile und E oder Eingabe | Steuerkreuz und A | Schaltfläche auswählen |
| Fortsetzen | Esc | B | Weiter |
| Vollbild | F11 | Back / Select | Menü → Vollbild umschalten |

Im Browser zuerst ins Spiel klicken. Das orange-rote **M** in **Menü** zeigt die Taste zum Öffnen und Schließen. Die orange markierte Zeile mit Pfeil ist aktiv.

Unter **Menü → Steuerung** wechselst du mit den Richtungstasten, dem Stick oder den Pfeilschaltflächen zwischen Tastatur, Joypad sowie Maus und Touch. Esc oder B führt zurück zur Auswahl.

## Selbst etwas ändern

Für die erste Änderung brauchst du nur [player.gd](scripts/player.gd). Die [Anleitung zur Bewegung](docs/02-bewegung.md) zeigt, wie du die Geschwindigkeit änderst und das Ergebnis prüfst.

**Jeder Push auf `main` startet die Veröffentlichung**, auch bei reinen Textänderungen. Für Experimente kannst du lokal arbeiten oder einen eigenen Branch verwenden. [So funktioniert das Deployment auf GitHub Pages](docs/07-deployment.md).
