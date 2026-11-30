# Design

## Target

A little garden snake collects berries in a 20x20 grassy garden. Each berry adds one body segment. The snake must avoid walls and its own body.

## Menu choices

| Item | Group | Done when |
|---|---|---|
| Levels in text files | Language | Three levels load from text files. Press N to switch levels. |
| Sound as code | Content | Python generates three WAV sound effects, played when game signals are emitted. |

## Words we use

| Word | Meaning | In code |
|---|---|---|
| cell | One grid square | `Vector2i` |
| session | One game run | `core/session.gd` |
| tick | One movement step | `Session.tick()` |
| tile kind | Floor or wall type | `Board.TILES` |
| piece | A dragon model part | `core/kit.gd` |
| berry | Food that grows the snake | `Session.food` |
| score | Number of berries eaten | `Session.score` |
| signal | An event sent by game rules | `started_game`, `ate`, `crashed` |
| level | A garden layout | `core/level.gd`, `levels/` |
| sound effect | Audio played for a game event | `tools/build_sfx.py`, `sfx/` |

## Where things live

- `core/`: Game rules, board, dragon, session, and level parser.
- `levels/`: Text files containing level layouts.
- `app/`: Input, camera, rendering, audio, and HUD.
- `tools/`: Python scripts that generate art and sound.
- `tests/`: Tests for board, dragon, kit, levels, and sessions.

`core/` does not depend on scene nodes. `app/main.gd` connects game events to visuals and audio.

## Adding a tile kind

To add a non-solid `flower` tile represented by `F`:

1. Add `"flower": {"solid": false}` to `Board.TILES` in `core/board.gd`.
2. Add `"F": "flower"` to `Level.LEGEND` in `core/level.gd`.
3. Create a `build_flower(bm)` function in `tools/build_art.py`.
4. Register `"flower": build_flower` in the `TILES` dictionary.
5. Add `F` to a level text file in `levels/`.
6. Add tests in `tests/board_test.gd` and `tests/level_test.gd`.

The mesh name must match the tile kind. `app/stage.gd` finds and displays registered meshes automatically.

Run:

```powershell
deno task art
deno task test
deno task ci
```

## Patterns and SOLID

- **Data-driven content:** Levels are text files, so new layouts do not require changes to game rules.
- **Separation of concerns:** Core handles rules; App handles presentation.
- **Signals (Observer pattern):** Session emits events, and the App responds with sound and display updates.
- **SRP:** Board, Level, Session, and Stage have separate responsibilities.
- **OCP:** New levels can be added as data. New tile kinds use registries, though they still require updates to definitions and parsing.
- **DIP:** Core does not depend on audio players or scene nodes. App connects those systems through signals.

These choices make the game easier to test, extend, and maintain.

## One idea we carried over

We carried over **data-driven content** from our earlier TypeScript work.

- **Problem:** Hard-coded levels require code changes whenever a layout changes.
- **Practice:** Store levels separately as text files and parse them into game data.
- **Godot mechanism:** `DirAccess` discovers level files, and `core/level.gd` parses them into a Board.
- **What changed:** We kept the same design idea but implemented it using Godot, GDScript, and Godot's file APIs instead of our earlier TypeScript environment.

## Sources

| Source | What we used |
|---|---|
| [Godot DirAccess](https://docs.godotengine.org/en/stable/classes/class_diraccess.html) | Discovering level files |
| [Godot MultiMesh](https://docs.godotengine.org/en/stable/classes/class_multimesh.html) | Rendering repeated tile meshes |
| [Blender BMesh API](https://docs.blender.org/api/current/bmesh.html) | Generating model geometry |
| [Blender glTF documentation](https://docs.blender.org/manual/en/latest/addons/import_export/scene_gltf2.html) | Exporting the model kit |
