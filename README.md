# Simple FPS (Godot 4)

A minimal first-person shooter arena built with Godot 4 (Forward Plus renderer).

![genre](https://img.shields.io/badge/genre-FPS-blue) ![engine](https://img.shields.io/badge/engine-Godot%204-green)

## How to run

1. Install [Godot 4.x](https://godotengine.org/download) (4.3 or newer recommended).
2. Open Godot, click **Import**, and select this folder's `project.godot`.
3. Press **F5** (Run Project). The main scene is `scenes/main.tscn`.

> Note: This project uses only built-in Godot features — no assets or addons needed.
> All meshes/materials are generated procedurally in the scenes.

## Gameplay

You spawn in a walled arena with several red target cubes floating around.
Shoot them to destroy them — each destroyed target is worth **10 points** and
respawns at a random location after a short animation.

### Controls

| Key / Button   | Action                          |
|----------------|---------------------------------|
| `W A S D`      | Move                            |
| `Shift`        | Sprint                          |
| `Space`        | Jump                            |
| `Mouse`        | Look around                     |
| `Left Mouse`   | Shoot (hitscan, 12-round mag)   |
| `R`            | Reload                          |
| `Esc`          | Release / re-capture the mouse  |

## Project structure

```
project.godot          # Engine config, input map, physics layers
scenes/
  main.tscn            # Arena level + HUD (score, ammo, crosshair, help)
  player.tscn          # CharacterBody3D FPS controller with weapon viewmodel
  target.tscn          # RigidBody3D shootable target cube
scripts/
  main.gd              # Spawns targets, tracks score, updates HUD
  player.gd            # Movement, mouse look, hitscan shooting, ammo/reload, tracers
  target.gd            # Health, hit flash, destruction & respawn logic
```

## Technical notes

- **Movement**: `CharacterBody3D.move_and_slide()` with yaw-relative input and gravity from project settings.
- **Shooting**: hitscan via `PhysicsRayQueryParameters3D` from the camera through the crosshair; targets live on physics layer 3 (`collision_mask = 4`).
- **Feedback**: muzzle-to-impact tracer lines (fading cylinder meshes), weapon recoil tween, camera kick, white hit-flash on targets.
- **Targets**: `RigidBody3D` cubes that pop-in/respawn at random positions when destroyed.
- **HUD**: `CanvasLayer` with score, ammo counter, crosshair, and control hints.

Feel free to tweak exported properties (speed, sensitivity, target count, health) in the Inspector.
