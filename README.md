# Garden Snake

**Play the game:** [Garden Snake](https://valerievats.github.io/cmpm121-D4/)

![Garden Snake gameplay](screenshots/screenshot.png)

A small 3D snake game built with Godot and Blender. Move around a garden, collect berries, grow longer, and avoid walls and your own body.

## How to Play

- Use the arrow keys to move.
- Collect berries to grow and increase your score.
- Avoid walls and your own body.
- Press `N` to switch between levels.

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
