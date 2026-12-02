# Garden Dachshund

**Play the game:** [Garden Dachshund](https://valerievats.github.io/cmpm121-D4/)

![Garden Dachshund gameplay](screenshots/screenshot.png)

A playful, stretchy 3D dachshund built with Godot and Blender. Fetch bones in a garden, grow one body segment per bone, and avoid walls and your own long body.

## How to Play

- Use the arrow keys to move.
- Collect bones to grow and increase your score.
- Avoid walls and your own body.
- Press `N` to switch between levels.
- After a crash, press `R` or `Space` to restart.

## Features

- Three playable levels loaded from text files.
- Procedurally generated 3D models using Blender Python.
- Sound effects generated with Python.
- Game events handled through signals.
- Automated tests and web build.

## Getting Started

Requirements: [Deno](https://deno.com/) and [uv](https://docs.astral.sh/uv/).

Run these commands in the project folder:

```powershell
deno task setup
deno task dev
```

## Useful Commands

| Command | Purpose |
|---|---|
| `deno task dev` | Run the game |
| `deno task art` | Generate 3D models |
| `deno task kit` | View the model kit |
| `deno task test` | Run tests |
| `deno task ci` | Run all checks and build |
| `deno task preview` | Preview the web build |

## Project Structure

- `core/` — Game rules and logic
- `app/` — Game scenes, controls, visuals, and audio
- `levels/` — Level layout text files
- `tools/` — Art and sound generation scripts
- `tests/` — Automated tests
- `DESIGN.md` — Design decisions and project terminology

## Adding a Tile Kind

To add a new tile, define it in `core/board.gd`,
map a character to it in `core/level.gd`,
create and register its model in `tools/build_art.py`,
and add tests. See [DESIGN.md](DESIGN.md) for an example.
