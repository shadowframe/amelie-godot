# Rundenkampf

Bei Kontakt mit dem Schleim beginnt ein Kampf. Mit WASD, Pfeiltasten oder Steuerkreuz wählst du einen Befehl, mit E, Enter oder A bestätigst du. Maus und Touch bedienen die Schaltflächen direkt.

Amelie startet mit 60 TP, Tempo 12, Kraft 12, Schutz 2 und 0 von maximal 3 Energie. Der Schleim hat 48 TP, Tempo 10, Kraft 10, Schutz 2 und die Schwächen Feuer und Stich. Die Zugleiste zeigt die aktuelle und die nächsten Einheiten. A steht für Amelie, S für den Schleim.

Angriff verursacht Kraft minus Schutz Schaden und gibt 1 Energie. Abwehr halbiert nach dem Schutzabzug den Schaden bis zum nächsten eigenen Zug und gibt 1 Energie. Ein Heiltrank heilt Kraft TP. Unter Skill gibt es Feuer für 1 Energie, Heilung für 2 und Stärkung für 3. Ein Feuertreffer auf die Schwäche setzt den nächsten Schleimzug aus und gewährt sofort eine Zusatzaktion. Pro eigenem Zug gibt es höchstens eine Zusatzaktion.

Die Regeln, Rundungen und Startwerte stehen im [Kampfsystemplan](10-kampfsystem-plan.md). Die erste Begegnung enthält je eine Einheit. Nach Sieg oder Niederlage führt Weiter zurück in die Welt. Die Testfälle für Zeitlinie, Schaden, Ressourcen und Break stehen in tests/combat.gd.
