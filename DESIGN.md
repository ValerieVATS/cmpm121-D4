# Design

## Target

A stretchy dachshund fetches bones in a 20x20 grassy garden. Each bone adds one segment to its long spotted body; avoid walls and your own tail. Playing should feel playful and a little silly.

## Menu choices

| Item | Group | Done when |
|---|---|---|
| Levels in text files | Language | Three levels are stored in text files. The parser loads every level, tests check that the start is clear and every bone spot is reachable, and pressing N switches between levels. |
| Sound as code | Content | Python generates at least three WAV sound effects. The start, bone collection, and crash events trigger their sounds through game signals. |

## Menu Item 1: Levels in Text Files

We implemented three playable levels stored in text files.
The `Level` parser converts each text layout into a `Board`.
Players can press N to switch between levels.
Tests discover every text level, verify its start and reachable floor, and exercise N across all three boards.

**Try it:** Start the game and press N to switch between the three levels. Each level has a different layout.

## Menu Item 2: Sound as Code

We generate sound effects using Python.
The game uses signals to trigger sounds when the player
starts, collects a bone, or crashes. A scene test checks that each player starts on its signal.

**Try it:** Start a game to hear the start sound, collect a bone to hear the fetching sound, and hit a wall or your own body to hear the crash sound.

## Words we use

| Word | Meaning | In code |
|---|---|---|
| cell | One grid square | `Vector2i` |
| session | One game run | `core/session.gd` |
| tick | One movement step | `Session.tick()` |
| tile kind | Floor or wall type | `Board.TILES` |
| piece | One scripted dachshund mesh: head, straight, turn, or tail | `core/kit.gd`, `tools/build_art.py` |
| bone | Food on a free garden cell; fetching one lengthens the dachshund | `Session.food`, `build_bone()` |
| score | Number of bones fetched | `Session.score` |
| signal | An event sent by game rules | `started_game`, `ate`, `crashed` |
| level | A garden layout | `core/level.gd`, `levels/` |
| sound effect | Audio played for a game event | `tools/build_sfx.py`, `sfx/` |

## Where things live

- `core/`: Grid movement, board, session, and level parser (the starter's `Dragon` class still holds the body positions).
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

## Scripted kit and glTF export

`tools/build_art.py` builds the dachshund's long muzzle, floppy ears, collar,
spotted body, bending turn, tapered tail, and ivory bone entirely in Python.
Each piece spans its cell's connector in `Kit.OPENINGS`: the head joins behind,
straight joins front/back, turn joins behind/right, and tail joins ahead.
`tools/check_art.py` checks those exported boundaries. `deno task art`
regenerates the GLB; none of its geometry was edited by hand.

The coat's Principled BSDF **Roughness** is `0.68` in `pbr_material()`.
`tools/check_art.py` reads the built glTF binary and confirms the exported
`pbrMetallicRoughness.roughnessFactor` is also `0.68`; Godot then imports this
material from the GLB. The Blender glTF exporter manual documents the mapping.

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
| [Blender glTF exporter: Materials](https://docs.blender.org/manual/en/latest/addons/import_export/scene_gltf2.html#materials) | Principled BSDF Roughness is exported to glTF; checked against the GLB with `tools/check_art.py` |
