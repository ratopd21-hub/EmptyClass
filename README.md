# EMPTY CLASS

Android-first first-person horror prototype built with **Godot 4**.

## Current prototype

- First-person player controller.
- Keyboard and mouse controls for desktop testing.
- Touch drag controls: left side moves, right side looks around.
- Working flashlight with a mobile HUD button and the **F** key.
- Procedurally built abandoned-school corridor with basic collision, doors, ceiling lights, fog and low ambient lighting.
- Mobile-friendly GL Compatibility renderer.

## Open the project

1. Install the Godot 4 editor on a device that supports it.
2. Download this repository or clone the `android-prototype` branch.
3. In Godot, import the folder containing `project.godot`.
4. Open the project and run the main scene.

## Controls

- **Android:** drag on the left half of the screen to move; drag on the right half to look; tap **ФОНАРИК** to toggle the flashlight.
- **Keyboard:** WASD or arrow keys to move; mouse to look; F to toggle the flashlight; Esc to release/capture the mouse.

## Project structure

- `project.godot` — project configuration.
- `scenes/main.tscn` — main scene.
- `scripts/main.gd` — procedural school corridor and mobile HUD.
- `scripts/player.gd` — first-person controller and flashlight.

This is the first playable foundation, not the finished game. Art assets, detailed rooms, interaction systems, puzzles, story documents, sound design and the full school layout will be added in later stages.
