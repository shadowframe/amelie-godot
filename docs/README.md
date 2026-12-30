# Amelie verstehen und weiterentwickeln

[Zur Projektseite](../README.md) · [Spiel öffnen](https://shadowframe.github.io/amelie-godot/)

Wenn du zum ersten Mal programmierst, arbeite die Kapitel der Reihe nach durch. Öffne neben der Anleitung die verlinkte Datei im Godot-Skripteditor. Mit der Suche findest du die Funktionsnamen auch dann wieder, wenn sich Zeilennummern ändern.

| Kapitel | Was du danach erklären oder ausprobieren kannst |
| --- | --- |
| [1 · Godot und GDScript](01-einstieg.md) | Was passiert zwischen F5 und dem ersten sichtbaren Bild? |
| [2 · Bewegung](02-bewegung.md) | Wie wird aus D eine Bewegung nach rechts? Wie ändere ich das Tempo? |
| [3 · Maus, Touch und Wege](03-wegfindung.md) | Wie findet Amelie einen Weg um den Brunnen? |
| [4 · Welt und Animation](04-welt.md) | Wie entstehen Bäume, Hindernisse und laufende Figuren? |
| [5 · Kamera und Menü](05-kamera.md) | Wie passen sich Spielfeld und Menü an das Fenster an? |
| [6 · Testen und Fehler suchen](06-tests.md) | Wie prüfe ich eine Änderung, bevor sie online geht? |
| [9 · Kampf](09-kampf.md) | Wie funktionieren Zugleiste, Energie und Break? |
| [8 · Charaktertest](08-charaktertest.md) | Wie prüfe ich die Figuren und ihre Animationen? |
| [7 · GitHub Pages](07-deployment.md) | Wie wird aus meinem Commit ein spielbarer Webexport? |

## Welche Datei ändere ich?

| Vorhaben | Einstieg im Quellcode |
| --- | --- |
| Taste hinzufügen | [main.gd](../scripts/main.gd) → `_ready`, `_bind` |
| Lauftempo oder Animation ändern | [player.gd](../scripts/player.gd) → `_physics_process`, `_ready` |
| Haus verschieben | [clearing.gd](../scripts/clearing.gd) → `_ready`, `_prop` |
| Fußkollision anpassen | [main.tscn](../scenes/main.tscn) → Feet und [clearing.gd](../scripts/clearing.gd) → `_build_grid` |
| Webexport um Assets erweitern | [export_presets.cfg](../export_presets.cfg) → `export_files` |
| Veröffentlichung ändern | [pages.yml](../.github/workflows/pages.yml) → `build`, `deploy` |

Diese Dokumentation gehört zu Version 0.1.1. Der [Plan](../PLAN.md) beschreibt auch zukünftige Funktionen. Die Anleitungen bleiben im Repository. Auf GitHub Pages läuft das Spiel.
