# Grow Up

A small Godot 4 mobile prototype for a fish-eats-fish game.

## Run

1. Install Godot 4.x.
2. Open this folder as a project.
3. Run the main scene: `res://scenes/App.tscn`.

The project is set up for a landscape mobile viewport at `1280x720`. Mouse dragging works in desktop preview, and touch dragging works on mobile.

## Gameplay

- Drag the player fish to swim.
- Eat smaller fish to gain score and grow.
- Avoid bigger fish; touching one ends the run.
- Reach score goals to move through five sample levels.
- Each level changes the water environment, fish type pools, fish size ranges, spawn timing, and hazard pressure.
- Use pause, retry, and main menu screens to move in and out of a run.

## Project Shape

- `scenes/App.tscn` is the app root and owns screen navigation.
- `scenes/screens/MainMenuScreen.tscn` is the launch screen.
- `scenes/screens/GameScreen.tscn` owns the main loop, water background, spawning, and collision checks.
- `scripts/screens/game_screen.gd` contains the sample level catalog and works like a small level manager.
- `scenes/screens/SettingsScreen.tscn` stores simple local settings for hints and drag sensitivity.
- `scenes/screens/PauseMenuScreen.tscn` and `scenes/screens/GameOverScreen.tscn` are gameplay overlays.
- `scenes/ui/GameHud.tscn` displays score, size, touch hint, and pause.
- `scenes/PlayerFish.tscn` is the draggable player.
- `scenes/Fish.tscn` and `scripts/fish.gd` define the base NPC fish.
- `scenes/fish_types/*.tscn` and `scripts/fish_types/*.gd` define 10 fish subclasses with unique colors, scoring, and movement styles.
- `assets/fish.svg` and `assets/icon.svg` are lightweight placeholder art.

## Validation Notes

The project has been loaded with Godot 4.6.2 in headless mode. After opening in the editor, verify:

- The editor imports the SVG assets.
- The project opens on the `Grow Up` main menu.
- Play, Settings, How To Play, Pause, Retry, and Main Menu navigation works.
- Drag movement feels responsive in a `1280x720` window.
- Fish spawn from the edges and do not appear directly on the player.
- Smaller fish are edible, larger fish trigger game over, and restart resets the run.

# grow-up
