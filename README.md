# EMPTY CLASS — Architecture Blockout

Android-first Godot 4 project for the EMPTY CLASS first-person horror game.

## This build contains
- A two-storey school shell with a central corridor.
- Eight empty room shells per floor (16 room bays total).
- Main entrance opening and exterior canopy.
- Large empty window apertures in the outer walls.
- Upper-floor stairwell opening and a basic walkable staircase.
- First-person movement, touch camera look, keyboard/mouse fallback.
- Flashlight and action buttons.
- Bright neutral daylight and a light background.

## Deliberately not included yet
No furniture, props, decals, textures, monster, story objects, dark post-processing, or atmospheric fog. The current materials are plain neutral blockout colors so the architecture remains visible.

## Open
Import this repository in Godot 4.3 or later and run `scenes/main.tscn`.

## Controls
Android: drag the left side to move; drag the right side to look; use the on-screen flashlight/action buttons.
Desktop testing: WASD, mouse look, F, E.

## Validation status
The files were reviewed for consistency, but this environment does not provide a Godot runtime/editor to launch the project or export an APK. Test in Godot before treating the build as runtime-verified.
