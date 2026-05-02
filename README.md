# Grow Up

A small Godot 4 mobile prototype for a fish-eats-fish game.

## Run

1. Install Godot 4.x.
2. Open this folder as a project.
3. Run the main scene: `res://scenes/Main.tscn`.

The project is set up for a landscape mobile viewport at `1280x720`. Mouse dragging works in desktop preview, and touch dragging works on mobile.

## Gameplay

- Drag the player fish to swim.
- Eat smaller fish to gain score and grow.
- Avoid bigger fish; touching one ends the run.
- As score and time increase, fish spawn faster and hazards arrive more often.
- Press `Restart` on the game-over screen to play again.

## Project Shape

- `scenes/Main.tscn` owns the main loop, water background, spawning, collision checks, and HUD.
- `scenes/PlayerFish.tscn` is the draggable player.
- `scenes/Fish.tscn` is reused for edible fish and larger hazards.
- `scenes/HUD.tscn` displays score, size, touch hint, and restart state.
- `assets/fish.svg` and `assets/icon.svg` are lightweight placeholder art.

## Validation Notes

Godot is not currently installed on this machine's shell path, so the project has been statically checked but not launched here. After opening in Godot, verify:

- The editor imports the SVG assets.
- Drag movement feels responsive in a `1280x720` window.
- Fish spawn from the edges and do not appear directly on the player.
- Smaller fish are edible, larger fish trigger game over, and restart resets the run.

# grow-up
