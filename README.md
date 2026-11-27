# Horde Driver

Ein Android-Spiel: Fahre dein aufgerüstetes Kampfauto durch die Endzeit-Wüste,
überlebe die Zombie-Wellen und rüste dein Auto mit dem gesammelten Geld auf.

## Testversion auf dem Handy installieren

1. Rechts auf dieser Seite unter **Releases** die neueste „Testversion“ öffnen.
2. Auf **horde-driver.apk** tippen und herunterladen.
3. Die Datei öffnen und installieren. Beim ersten Mal fragt Android, ob Installationen
   aus dieser Quelle erlaubt sind: einmal erlauben.

Jeder neue Stand im Projekt baut automatisch eine neue Testversion (Reiter **Actions**).

## Technik

- Engine: Godot 4.5 (GDScript), Renderer „Compatibility“ für möglichst viele Handys
- Alle Grafiken werden per Code gezeichnet (`scripts/paint.gd`)
- `android/debug.keystore` ist nur ein Test-Schlüssel. Für den Play Store kommt später ein eigener, geheimer Schlüssel.
