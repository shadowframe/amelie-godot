# Erster rundenbasierter Kampf

Auf dem rechten Weg patrouilliert ein Schleim. Bei Berührung wird die Welt angehalten und der Kampf beginnt. Die Auswahl erfolgt mit WASD, Pfeiltasten oder Steuerkreuz und E, Enter oder A. Alle Aktionen sind auch anklickbar.

Amelie beginnt mit 20 Lebenspunkten und einem Heiltrank. Der Schleim hat 16 Lebenspunkte und greift abwechselnd mit 3 und 9 Schaden an. Ein Angriff verursacht 4 Schaden. Verteidigen begrenzt den nächsten Treffer auf 1 Schaden. Der Heiltrank heilt bis zu 8 Punkte und verbraucht eine Runde. Flucht gelingt sofort.

Nach einem Sieg verschwindet der Schleim für die laufende Sitzung. Nach einer Niederlage startet Amelie erholt am Brunnen. Nach einer Flucht muss sie sich zunächst entfernen, bevor eine neue Begegnung ausgelöst wird. Ein dauerhafter Spielstand ist noch nicht implementiert.

Die Kampfregeln stehen in scripts/combat.gd. tests/combat.gd prüft Sieg, Verteidigung, Heilung, Flucht und Niederlage. Die Gegnergrafik und Kampfansicht sind erste Platzhalter.
