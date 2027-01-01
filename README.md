# EMPTY CLASS

Android-first first-person psychological horror prototype made with Godot 4.

## Current foundation

- First-person controller with touch movement and touch camera look.
- Flashlight with a mobile button and keyboard shortcut.
- Interaction ray and interact button.
- Door interaction with locked/unlocked state and key requirement.
- Inventory data for keys and collected documents.
- Pickup interaction script for keys and readable documents.
- Procedural abandoned-school corridor, basic furniture, lighting and fog.
- Mobile-friendly GL Compatibility renderer.

## Open

Import this repository's `android-prototype` branch in Godot 4.3 or later and run `scenes/main.tscn`.

## Controls

Android: drag left side to move, drag right side to look, use the on-screen buttons.
Keyboard: WASD to move, mouse to look, F for flashlight, E to interact.

## Structure

- `project.godot`: project settings.
- `scenes/main.tscn`: entry scene.
- `scripts/main.gd`: corridor and HUD assembly.
- `scripts/player.gd`: player, camera, flashlight, interaction ray.
- `scripts/door.gd`: lock and door behavior.
- `scripts/inventory.gd`: key and document inventory.
- `scripts/pickup.gd`: collectible keys and documents.

This is a foundation build, not a finished 60-minute game. It still needs full environment art, authored room layouts, textures, animations, sound, story content, puzzle logic, the non-Euclidean school transition system, monster AI and in-engine testing. No APK is included yet.
