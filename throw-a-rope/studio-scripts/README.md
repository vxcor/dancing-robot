# Studio scripts (copies)

Copies of the game scripts that live inside the Roblox Studio place "Throw A Rope!"
(placeId 138465061209578). The Studio place is the source of truth; these files are a
snapshot so the code is not only in Studio. Refresh a copy after changing a script in Studio.

Folder layout mirrors the Studio path:

- `ReplicatedStorage/` — `Config` (ModuleScript), `CreatureData` (ModuleScript, Blender export)
- `ServerScriptService/` — `GameServer` (Script): cash, backpack, base delivery, catch validation
- `StarterPlayer/StarterPlayerScripts/` — `CatchSystem`, `ThrowCutscene`, `UIController`, `EconomyClient` (LocalScripts)
- `StarterGui/HUD/` — `HUDLayout`, `JuicyButtons` (LocalScripts inside the HUD ScreenGui)

The Blender-exported data modules (RopeData, MapPropData, MapBuildingData, PlazaData, TerrainData)
live in `throw-a-rope/blender/models/` and are not copied here.

Not committed yet. The copies were written by hand from the Studio sources and were run
through the project formatter afterwards, so whitespace may differ from Studio.
