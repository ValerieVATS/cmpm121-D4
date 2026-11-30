# Design

## Target

A little garden snake collects berries in a grassy field. Each berry adds one body
segment; moving through the 20x20 garden should feel cozy until the growing snake
has to navigate around itself and the walls.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
| Levels in text files | Language | The game loads at least three playable levels from text files. Pressing N switches between levels. Adding another level does not require changing game code. |
| Sound as code | Content | A Python script generates three sound effects as WAV files. The game plays them when the Core emits started_game, ate, and crashed signals. |

## Words we use

Each word your project uses, what it means, and where it lives in code.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| berry | food on a free garden cell; eating it adds one segment and one point | `Session.food`, `build_berry()` in `tools/build_art.py` |
| score | number of berries eaten in this run | `Session.score`, shown by `app/main.gd` |
| started | the first arrow key has been pressed; ticks now advance the snake | `Session.started` |
| crash | the head would enter a wall or an occupied body cell | `Session.tick()`, reported by `crashed` |
| signal | an event from the rules that the adapter listens to | `Session.started_game`, `Session.ate`, `Session.crashed` |
| sound effect | a generated audio clip played in response to a game event | `tools/build_sfx.py`, files in `sfx/` |
| audio player | a Godot node that plays a generated sound effect | `eat_player`, `crash_player`, `start_player` in `app/main.gd` |
| level | a playable garden layout loaded from a text file | `Level` in `core/level.gd`, files in `levels/` |

## Where things live

`core/` owns grid movement, food placement, growth, collisions, score, and level
parsing without depending on scene nodes. `levels/` contains the text files that
define playable garden layouts. `app/` owns input, the clock, the camera, meshes,
and HUD: arrow keys call `Session.turn()`, N switches levels, each clock tick calls
`Session.tick()`, and its `ate` / `crashed` signals update the display.

The `tools/build_sfx.py` script generates three WAV sound effects in `sfx/`.
The import task runs this script before Godot imports the project, so the sounds
are available during development and builds. `app/main.gd` connects the Core
signals `started_game`, `ate`, and `crashed` to audio players that play the
start, eat, and crash sounds respectively.

## Adding a tile kind

To add a new tile kind, first define the new kind in the board's tile definitions.
Then update the level parser in `core/level.gd` so the level text format can recognize
the new character. Add the corresponding tile mesh to the art kit in
`tools/build_art.py`, and update the stage rendering code if needed. Finally, add
tests to verify that the new tile kind is parsed and displayed correctly.

## Patterns, and what they bought us

The level parser separates level data from game logic. The text files in `levels/`
describe the garden layout, while `core/level.gd` converts that text into a Board.
This makes it possible to add or change levels without editing the game code.

The Session keeps game rules separate from the Godot scene and rendering code.
This makes the rules easier to test independently and keeps the app layer focused
on input, visuals, and presentation.

The sound system also follows the separation between game rules and presentation.
The Session emits signals when important events happen, while `app/main.gd`
responds by playing the matching audio. This keeps audio playback out of the
core game rules.

## One idea we carried over

We carried over the idea of data-driven content from our earlier TypeScript work.

- **The problem:** Hard-coding every level in the game makes adding or changing
  levels require code changes. This also makes level design harder to maintain.
- **The practice:** We keep level layouts as separate text files and use a parser
  to turn them into game data. The game discovers the available level files and
  loads them without needing a new code change for each level.
- **The mechanism:** Godot uses `DirAccess` to discover files in `levels/`, and
  `core/level.gd` parses their characters into a `Board`. Compared with TypeScript,
  the same data-driven idea is used, but the implementation uses Godot's file
  access and GDScript instead of the browser or Deno file APIs.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for
the versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
| Godot can discover files in a directory at runtime | [DirAccess documentation](https://docs.godotengine.org/en/stable/classes/class_diraccess.html) | Used `DirAccess.get_files_at()` to discover level text files |
