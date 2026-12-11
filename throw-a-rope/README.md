# Throw A Rope

Roblox-Projekt (Studio-only, kein Rojo). Live-Stand liegt in Roblox Studio, Place `138465061209578`.

Modelle entstehen in Blender (Stud-Stil, 1 Blender-Einheit = 1 Stud) und werden als Luau-Daten exportiert. Studio baut daraus die Parts. Kein Upload, keine MeshParts.

- `blender/models/rope_lasso_blocks.lua`: Seil als 196 Blöcke (Position, Rotation, Größe, Farbe). Wird im Studio-`ModuleScript` `ReplicatedStorage.RopeData` gespeichert und in `ReplicatedStorage.RopeLasso` gebaut.
- `blender/models/unit_creature_blocks.lua`: Einheit als 11 Blöcke. Studio-Modul `ReplicatedStorage.CreatureData`, Ergebnis `ReplicatedStorage.CreatureTemplate`.
- `blender/models/map_props_blocks.lua`: Biom-Props (BlobTree 6 Blöcke, Cactus 6, SnowPine 5, Rock 4). Studio-Modul `ReplicatedStorage.MapPropData`. Baubefehl: Props an den Positionen der alten Modelle (`Track/Segment_XX`) ersetzt, Ausrichtung und Bodenhöhe aus dem alten Modell übernommen. Das Blender-Skript dafür ist `blender/build_map_props.py`.
- `blender/models/map_buildings_blocks.lua`: Basishaus (41 Teile) und Trainingsstand (11 Teile). Studio-Modul `ReplicatedStorage.MapBuildingData`. Ersetzt die Modelle `Base` und `TrainingStation` in allen sechs `BasePlots`. Skript: `blender/build_map_buildings.py`.
- `blender/models/plaza_blocks.lua`: Plaza-Boden mit Mittelkreis und Randstücken, Wurfpad, Teleporter (Home/Hub) und vier Türme. Studio-Modul `ReplicatedStorage.PlazaData`. Der nördliche Rand hat eine Lücke für das Wurfpad (vorher lag das Pad auf dem Randstück). Dazu eine Terrasse unter dem Wurfpad (`Terrace`: Füllung auf dem Gras, Plinthe mit Oberkante y 2.0, vier Tritte davor als Treppe). Das Wurfpad sitzt mit Pivot y 6.05 darauf, damit der Wurfpunkt höher liegt. Skript: `blender/build_plaza.py`.
- `blender/models/terrain_hills_blocks.lua`: gestufte Hügel (je 2 Größen, abwechselnd) an beiden Seiten jedes Track-Segments, außerhalb der Klippen (|x| ≥ 80), und ein gestuftes Plateau östlich der Plaza (x 110–210). Studio-Modul `ReplicatedStorage.TerrainData`, Modelle unter `ThrowARope_Map.Heights`. Skript: `blender/build_terrain.py`.
- `studio-scripts/`: Kopien der Spielskripte aus Studio (Config, CreatureData, GameServer, CatchSystem, ThrowCutscene, UIController, EconomyClient, HUDLayout, JuicyButtons). Studio ist die Quelle; die Kopien sind ein Stand zum Nachschlagen. Details in `studio-scripts/README.md`.
- `blender/models/*.png`: Vorschauen aus Blender (Workbench).
- `blender/models/*.fbx`: ältere Exporte (glatte Sweep-Version des Seils). Nicht mehr verwendet.

Ausführliche Notiz: Obsidian `02 Projects/Throw A Rope/Throw A Rope.md`.

## Studio-Struktur (Kurzfassung)

- `Workspace.ThrowARope_Map`: Plaza, ThrowPad, Teleports, Towers, Walkway, BasePlots, Track (10 Segmente mit `CatchSpawn`-Markern).
- `StarterGui.HUD`, `StarterGui.Panels`, `StarterGui.CatchMinigame`, `StarterGui.CutsceneBars`.
- `StarterPlayer.StarterPlayerScripts`: `UIController`, `ThrowCutscene`, `CatchSystem` (LocalScripts).
- `ReplicatedStorage`: `Config` (ModuleScript), `RopeLasso`, `CreatureTemplate`, BindableEvents `ThrowRequest`, `CatchRequest`, `CatchTap`.
