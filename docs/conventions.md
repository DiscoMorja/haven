# Code conventions

## Folders

| Folder | What goes there |
| --- | --- |
| `core/` | Game rules as pure GDScript: `RefCounted` and `Resource` only, never `Node`. This is the code that could run on a headless server later |
| `core/sim/` | The combat sim. Integers only, no randomness, no clock |
| `core/data/` | Resource types for authored content (`ItemDef`, `EffectDef`) and their lookups (`ItemDB`) |
| `core/rng/` | `DetRng`, the only source of randomness outside the sim |
| `core/bots/` | Bot loadouts and, later, the bot drafter |
| `data/` | Authored content as `.tres` files. The file name is the item's `id` |
| `game/` | Scenes and UI. Presentation only: it reads `FightLog`s and calls into `core/` |
| `tests/` | `test_*.gd` suites (`McpTestSuite`). Flat folder: the runners only look here |
| `tools/` | Headless scripts run with `-s` (tests, exports) |
| `docs/` | Design docs. `docs/paper-prototype/cards.html` is generated, so don't edit it by hand |

## Rules for `core/`

- **`@tool` on every script.** In the editor, a script without `@tool` gets a placeholder instance that does nothing, which breaks running tests from the editor.
- **No floats in the sim.** Use integers. If you need a percentage, use per-mille.
- **No `randi()`/`randf()`/`RandomNumberGenerator`, and no `hash()` for seeds.** Use `DetRng`, and derive sub-seeds with `DetRng.mix(a, b)`.
- **Never sort `StringName`s directly.** Their `<` compares interned pointers, not letters, so the order changes between runs. Convert to `String` first (see `ItemDB.all()`).
- **Refer to content by `id`** in anything saved or sent: snapshots, listings, logs. Stats always resolve from current data.
- **The view never runs combat rules.** It plays back a `FightLog`. If the view needs something the log doesn't have, add it to the log.

## Tests

Tests live in `tests/test_*.gd` and extend `McpTestSuite`. You can run them in three ways:

- From an MCP client connected to the editor (the `test_run` tool).
- Headless, which is also what CI does:

  ```powershell
  & C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://tools/run_tests.gd
  ```

  Add `-- --suite=sim --test=burn` to filter. On a fresh clone, run `--headless --path . --import` once first so the `class_name` scripts get registered.
- By pushing: GitHub Actions runs the same headless command on Linux (`.github/workflows/tests.yml`).

**Golden digests** (`tests/test_determinism.gd`) pin the sim's exact output. If you change sim rules on purpose, the test failure prints the new digest. Paste it in and say why in the commit message. A golden that changes when nobody meant to change the rules is a determinism bug.

## Files to commit

Commit Godot's `.uid` files next to scripts and resources. Never commit `.godot/`.
