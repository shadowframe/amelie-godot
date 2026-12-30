# 7 · Wie Amelie auf GitHub Pages landet

[Übersicht](README.md) · [Spiel öffnen](https://shadowframe.github.io/amelie-godot/) · [Workflow ansehen](../.github/workflows/pages.yml) · [Läufe prüfen](https://github.com/shadowframe/amelie-godot/actions/workflows/pages.yml)

**Deployment** bedeutet hier, die spielbare Browserfassung auf GitHub Pages zu veröffentlichen. Das Repository speichert den Quellcode. GitHub Actions führt auf einem temporären Linux-Rechner die Anweisungen aus der Datei `.github/workflows/pages.yml` aus. Pages liefert danach die erzeugten Dateien an den Browser aus.

```text
Lokal speichern → Commit erstellen → Push auf main
                                        ↓
                       Godot installieren und Assets importieren
                                        ↓
                              Alle Tests bestehen
                                        ↓
                           Webexport in build/web
                                        ↓
                           Dateien an Pages übergeben
                                        ↓
                       shadowframe.github.io/amelie-godot/
```

## Eine Änderung veröffentlichen

Die Einrichtung ist für Amelie bereits erledigt. Dieses Beispiel setzt Schreibzugriff auf das Repository voraus. Du hast in [player.gd](../scripts/player.gd) die Gehgeschwindigkeit geändert und die [Tests](06-tests.md) ausgeführt.

1. Prüfe den aktuellen Branch und die Änderungen.
   ```sh
   git status -sb
   git diff -- scripts/player.gd
   ```
2. Wenn du auf `main` bist und genau diese Datei veröffentlichen möchtest, nimm sie in den nächsten Commit auf. Prüfe die gesamte Auswahl.
   ```sh
   git add -- scripts/player.gd
   git diff --cached
   ```
3. Ein **Commit** speichert den ausgewählten Stand lokal. Ein **Push** überträgt ihn an GitHub und startet die Veröffentlichung.
   ```sh
   git commit -m "Adjust Amelie's walking speed"
   git push origin main
   ```
4. Öffne [Amelie Web](https://github.com/shadowframe/amelie-godot/actions/workflows/pages.yml). Wähle den Lauf mit deiner Commit-Nachricht. Prüfe zuerst **build**, dann **deploy**.
5. Öffne die Spieladresse aus dem Deployment. Prüfe im Browser Bewegung, Zoom und einen Klick hinter den Brunnen.

Wenn du auf einem anderen Branch arbeitest, pushe diesen Branch und führe die Änderungen über einen Pull Request nach `main` zusammen. Erst die Aktualisierung von `main` startet den automatischen Lauf. Auch reine Dokumentationsänderungen auf `main` lösen ihn aus.

## Was macht der Workflow genau?

### Auslöser

```yaml
on:
  push:
    branches: [main]
  workflow_dispatch:
```

Der erste Eintrag reagiert auf einen Push. Der zweite erlaubt einen manuellen Start. Dafür unter **Actions → Amelie Web → Run workflow** den Branch **main** wählen und den Lauf starten. Das ist zum Beispiel sinnvoll, wenn der Download von Godot vorübergehend fehlgeschlagen ist.

### Auftrag 1 · build

| Schritt in Actions | Was passiert? |
| --- | --- |
| Checkout | Eine frische Kopie des Commits wird auf dem Linux-Rechner bereitgestellt. Lokale Dateien auf deinem Computer fehlen dort. |
| Install Godot | Der Workflow lädt den Godot-4.8-Editor und die Exportvorlagen. Er vergleicht die SHA-256-Prüfsummen mit den hinterlegten Werten. Aus den Vorlagen entpackt er nur `web_nothreads_release.zip`. |
| Import and test | Godot importiert die Projektdateien. Jedes Skript unter `tests/*.gd` wird einzeln gestartet. Der Prozess muss erfolgreich enden und eine Zeile mit `PASS:` ausgeben. |
| Export web release | Godot liest das Preset **Web** und schreibt die Browserfassung nach `build/web`. Der Workflow prüft, ob die vier Hauptdateien vorhanden und größer als null Byte sind. |
| Upload Pages artifact | Die Action verpackt den Inhalt von `build/web` als **Artefakt**. Damit kann der nächste Auftrag das fertige Spiel übernehmen. |

Das Zeitlimit für den Build beträgt 15 Minuten. Bei einem Godot-Update müssen Editor, Vorlagen, Installationspfad und beide Prüfsummen zusammenpassen.

### Auftrag 2 · deploy

`needs: build` lässt den zweiten Auftrag erst nach erfolgreichem Build beginnen. Nur der Deployment-Auftrag erhält `pages: write` und `id-token: write`. Damit kann GitHub den Lauf identifizieren und das Artefakt über das Environment `github-pages` veröffentlichen. Scheitert der Build, wird die bisherige Website durch diesen Lauf nicht ersetzt. [GitHub-Dokumentation zu Pages-Workflows](https://docs.github.com/en/pages/getting-started-with-github-pages/using-custom-workflows-with-github-pages)

## Was lädt der Browser?

| Datei | Aufgabe |
| --- | --- |
| `index.html` | Startseite mit der Zeichenfläche für das Spiel |
| `index.js` | Startet Godot im Browser und koordiniert das Laden |
| `index.wasm` | Die für den Browser übersetzte Godot-Engine |
| `index.pck` | Die exportierten Spielinhalte wie Szenen, Skripte und Texturen |

Zum Export gehören weitere Hilfsdateien. Veröffentliche den ganzen Ausgabeordner. Die [.gitignore](../.gitignore) schließt `build/` aus, weil Actions die Dateien selbst erzeugt. Hochgeladen wird nur die fertige Browserfassung. Das Verzeichnis `docs/` enthält die Anleitung auf GitHub.

## Webexport lokal nachstellen

Installiere im Godot-Editor über die Verwaltung der Exportvorlagen die zur Version 4.8 passende Vorlage. Für die folgenden Befehle brauchst du Godot und Python 3 im Suchpfad. Öffne ein Terminal im Projektordner. Das Beispiel verwendet eine macOS- oder Linux-Shell.

```sh
mkdir -p build/web
godot --headless --import
godot --headless --export-release Web build/web/index.html
python3 -m http.server 8173 --bind 127.0.0.1 --directory build/web
```

Öffne [die lokale Vorschau](http://127.0.0.1:8173/) und beende den Server anschließend mit **Strg+C**. Die Vorschau läuft nur auf deinem Rechner. Über HTTP kann der Browser die zusammengehörigen Dateien laden. Ein Doppelklick auf index.html kann an den Browserregeln für lokale Dateien scheitern. [Godot-Webexport](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)

**Neue Grafik hinzugefügt?** Das [Web-Preset](../export_presets.cfg) verwendet `export_filter="resources"` mit einer Auswahlliste. Prüfe im Exportdialog unter **Web → Ressourcen**, ob die neue Datei im Export enthalten ist. Besonders bei dynamisch geladenen Dateien kann eine explizite Auswahl nötig sein. Speichere das Preset und prüfe die Änderungen an export_presets.cfg mit Git.

## Pages in einem eigenen Fork einrichten

Ein Fork ist eine eigene Kopie des Repositorys auf GitHub. Öffne dort **Settings → Pages → Build and deployment** und wähle unter **Source** die Option **GitHub Actions**. Prüfe unter **Actions**, ob Workflows für deine Kopie aktiviert sind. Starte anschließend **Amelie Web** auf main. Verwende die URL, die der Deployment-Auftrag deiner Kopie ausgibt. [Anleitung zur Veröffentlichungsquelle](https://docs.github.com/en/pages/getting-started-with-github-pages/configuring-a-publishing-source-for-your-github-pages-site)

## Wenn etwas schiefgeht

| Beobachtung | Nächster Schritt |
| --- | --- |
| Kein neuer Lauf | Prüfe mit `git status -sb`, auf welchem Branch du bist. Vergleiche `git log -1 --oneline` mit dem jüngsten Commit auf GitHub. |
| Push der Workflow-Datei abgelehnt | Bei einer Meldung über fehlenden `workflow`-Zugriff prüfe die GitHub-Anmeldung. Beim Einrichten dieses Projekts funktionierte der bereits autorisierte SSH-Zugang. |
| Import and test ist rot | Öffne den fehlgeschlagenen Schritt, suche die erste Skriptfehlermeldung und starte den betroffenen Test nach [Kapitel 6](06-tests.md) lokal. |
| Build grün, Deploy rot | Prüfe die Pages-Quelle und im Lauf die Meldungen zu Berechtigungen oder Freigaben für das Environment. |
| Seite zeigt alten Stand | Vergleiche den Commit des letzten erfolgreichen Deployments mit deinem Commit und lade die Seite ohne Cache neu. |
| Leere Spielfläche | Öffne die Browser-Entwicklerwerkzeuge. Prüfe unter Netzwerk, ob JS, WASM und PCK erfolgreich geladen wurden. Suche danach in der Konsole nach fehlenden Ressourcen. |

**Eine fehlerhafte Veröffentlichung rückgängig machen:** Falls genau ein gewöhnlicher Commit die Ursache ist, prüfe zuerst mit `git status` und `git log --oneline -5` den Stand. Mit `git revert COMMIT_ID` auf main erzeugst du einen neuen Commit, der die Änderung zurücknimmt. Ersetze COMMIT_ID durch die geprüfte Kennung. Teste den Stand lokal und pushe ihn anschließend. Damit durchläuft auch die Korrektur wieder beide Aufträge.
