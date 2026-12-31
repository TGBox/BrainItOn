# BrainItOn

![Version](https://img.shields.io/badge/version-1.2.0-blue?style=flat)

A Godot adaptation of the mobile game Brain it on!

---

## 🎮 Projektübersicht

- **Engine:** Godot 4.8 (`config_version=5`)
- **Skriptsprache:** GDScript (statisch typisiert)
- **Dimension:** 2D
- **Renderer:** Compatibility (OpenGL)
- **Physik:** Eingebaute 2D-Physik mit 120 Schritten pro Sekunde
- **Tests:** Headless-Tests für Logik (`tests/run_tests.gd`) und Physik (`tests/run_physics_tests.gd`)

---

## 🚀 Schnellstart

### Im Godot Editor öffnen

```bash
godot --editor --path .
```

Oder im Godot Project Manager auf **Importieren** klicken und die Datei `project.godot` auswählen.

### Direkt starten

```bash
godot --path .
```

---

## 🖥️ Steuerung & Fenster-/Vollbildmodus

- **Malen:** linke Maustaste gedrückt halten; beim Loslassen wird die Linie zum Physikobjekt
- **Ausfüllen:** über oder in eine gemalte Form malen; der Strich gehört dann dazu und macht sie schwerer
- **Neustart:** `R`
- **Nächstes Level:** `N`, sobald es freigeschaltet ist
- **Pause:** `Esc`
- **Vollbild ↔ Fenstermodus:** `F11` oder `Alt + Enter`

Der `ScreenModeController` merkt sich beim Wechsel in den Vollbildmodus automatisch die vorherige Fenstergröße (Standard: `1280x720`) und Position und stellt diese beim Zurückwechseln sauber wieder her.

---

## 🏗️ Projektstruktur

```text
BrainItOn/
├── assets/
│   ├── audio/                    # Soundeffekte & Musik (.gitkeep)
│   ├── fonts/                    # Schriftarten (.gitkeep)
│   ├── materials/                # Materialien & Shader (.gitkeep)
│   └── sprites/                  # 2D-Texturen & Sprites (.gitkeep)
├── scenes/
│   ├── main.tscn                 # Hauptszene: Menüs und Spiel
│   ├── game_view.tscn            # Level mit HUD, Pause und Ergebnistafel
│   ├── ui/                       # Hauptmenü, Levelauswahl und Theme
│   ├── levels/                   # Ein Level pro Szene
│   └── objects/                  # Ball, Kiste, Behälter, Ziel, Wippe, bewegliche Plattform
├── scripts/
│   ├── main.gd                   # Wechsel zwischen den Bildschirmen, Speichern
│   ├── game_view.gd              # Level laden, HUD, Pause, Ergebnis
│   ├── ui/                       # Hauptmenü, Levelauswahl, Sterne
│   ├── core/
│   │   ├── game_state.gd         # Entkoppelte Spiellogik (RefCounted)
│   │   ├── game_manager.gd       # Zentrales Autoload (Pause, Punkte)
│   │   ├── ink_grid.gd           # Bemalte Fläche für das Gewicht
│   │   ├── level_result.gd       # Sternregeln
│   │   ├── progress.gd           # Beste Sterne und Freischaltung
│   │   ├── save_game.gd          # Spielstand lesen und schreiben
│   │   ├── stroke_processor.gd   # Linien glätten und vereinfachen
│   │   └── screen_mode_controller.gd # F11 / Alt+Enter Vollbild-Toggle
│   └── gameplay/
│       ├── draw_controller.gd    # Malen mit der Maus
│       ├── drawn_shape.gd        # Linie als Physikkörper
│       ├── goal_zone.gd          # Ziel: Objekt innerhalb oder außerhalb eines Bereichs
│       ├── level.gd              # Ablauf eines Levels
│       ├── no_draw_zone.gd       # Verbotszone
│       ├── ball.gd               # Ball
│       ├── crate.gd              # Kiste
│       ├── seesaw.gd             # Wippe
│       ├── moving_platform.gd    # Bewegliche Plattform
│       └── block.gd              # Fester Baustein für Level
├── tests/
│   ├── run_tests.gd              # Headless-SceneTree-Testrunner
│   ├── run_physics_tests.gd      # Physiktests mit simulierten Frames
│   ├── run_flow_tests.gd         # Ablauf durch Menüs, Spiel und Spielstand
│   ├── test_progress.gd          # Unit-Tests für Fortschritt und Spielstand
│   ├── test_level_result.gd      # Unit-Tests für die Sternregeln
│   ├── test_ink_grid.gd          # Unit-Tests für die bemalte Fläche
│   ├── test_game_state.gd        # Unit-Tests für GameState
│   └── test_stroke_processor.gd  # Unit-Tests für die Linienaufbereitung
├── .editorconfig                 # Einrückungs- und Zeilenendungs-Standards
├── .gitattributes                # LF-Zeilenenden & Git-LFS-Regeln
├── .gitignore                    # Godot-Ignores (.godot/, builds/, etc.)
├── icon.svg                      # Projekt-Icon
└── project.godot                 # Godot-4-Projektkonfiguration
```

---

## 🧩 Neues Level bauen

1. Eine Szene aus `scenes/levels/` kopieren und Bausteine im Editor verschieben oder ergänzen.
2. Am Wurzelknoten Aufgabentext, Zeitgrenze und Formengrenze einstellen.
3. Die Szene in `scenes/main.tscn` am Knoten `Main` in die Liste `levels` eintragen.

Jedes Level braucht die Knoten `Shapes` und `DrawController` sowie mindestens eine `GoalZone`.

---

## 💾 Spielstand

Die besten Sterne pro Level liegen in `user://progress.cfg`, unter Windows also in `%APPDATA%\Godot\app_userdata\BrainItOn\`. Zum Zurücksetzen die Datei löschen. Die Einträge heißen wie die Szenendateien der Level, umbenannte Level verlieren daher ihre Sterne.

Es sind immer zwei ungelöste Level offen.

---

## 🧪 Tests ausführen

```bash
godot --headless --path . --script res://tests/run_tests.gd
godot --headless --path . --fixed-fps 120 --script res://tests/run_physics_tests.gd
godot --headless --path . --fixed-fps 120 --script res://tests/run_flow_tests.gd
```

---

## 📦 Git LFS & Git Hooks

- **Git LFS:** Für Binär-Assets (`.png`, `.jpg`, `.webp`, `.ogg`, `.wav`, `.mp3`, `.glb`, `.gltf`, `.blend`, `.fbx`, `.psd`) vorkonfiguriert.
- **Post-Commit Hook:** Synchronisiert SemVer-Versionsbumps automatisch in `project.godot` (`config/version="X.Y.Z"`).
- **Pre-Push Hook:** Führt bei aktivem Test-Gate automatisch den Godot Headless-Testrunner aus.
