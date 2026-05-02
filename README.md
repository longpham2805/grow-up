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
- `resources/fish_designs/*.tres` stores one character-design sheet per fish: role, silhouette, colors, pattern, optional texture, and swim animation numbers.
- `scenes/fish_types/*.tscn` wires each fish to its design sheet.
- `scripts/fish_types/*.gd` defines the gameplay behavior that is easier to express in code, such as zigzagging, slithering, bursting, tracking, scoring, and speed multipliers.
- `assets/fish.svg` and `assets/icon.svg` are lightweight placeholder art.

## Fish Design Storage

Fish do not need many images at the prototype stage. Each fish can use procedural tail, fin, pattern, and swim settings from its `FishDesign` resource. When a design has `SpriteFrames`, `FishVisual` switches that fish to `AnimatedSprite2D`; otherwise it uses the procedural fallback.

The angelfish currently has a generated six-frame swim sheet in `assets/sprites/angelfish-swim-sheet.png`, sliced by `assets/sprites/angelfish_sprite_frames.tres`.

Use this split when adding a fish:

1. Create `resources/fish_designs/<fish_id>.tres` with the fish's character sheet and swim-loop values.
2. Optionally add a sprite sheet and `SpriteFrames` resource when the fish needs hand-drawn frame animation.
3. Create a fish scene in `scenes/fish_types/` that instances `scenes/Fish.tscn` and assigns that design resource.
4. Add a small script in `scripts/fish_types/` only if the fish needs special gameplay movement beyond the shared swim animation.
5. Register the scene key in `FISH_TYPE_SCENES` inside `scripts/screens/game_screen.gd`.

## Validation Notes

The project has been loaded with Godot 4.6.2 in headless mode. After opening in the editor, verify:

- The editor imports the SVG assets.
- The project opens on the `Grow Up` main menu.
- Play, Settings, How To Play, Pause, Retry, and Main Menu navigation works.
- Drag movement feels responsive in a `1280x720` window.
- Fish spawn from the edges and do not appear directly on the player.
- Smaller fish are edible, larger fish trigger game over, and restart resets the run.

# grow-up
