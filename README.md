# haven

Codename for an async guild autobattler, built in Godot 4.7. You run an adventurers' guild: each run trains one recruit, and every finished recruit becomes a guild member who keeps taking contracts against other players while you're offline.

## Docs

- [Concept GDD](docs/gdd.md): the design, rev 2, with a decision log
- [GDD review](docs/gdd-review.md): holes found in rev 1 and the proposed fixes
- [Vertical slice plan](docs/vertical-slice.md): what the first playable proves, its scope, and its milestones
- [Combat rules v0](docs/combat-rules.md): the action loop as the sim implements it
- [Paper prototype](docs/paper-prototype/README.md): the week 1 combat gate, with [printable cards](docs/paper-prototype/cards.html)
- [Code conventions](docs/conventions.md)

## Setup

1. Install Godot 4.7.
2. Open `project.godot`.
3. Optional: the bundled [Godot AI](addons/godot_ai/README.md) editor plugin connects MCP clients (such as Claude Code) to the editor. It needs [uv](https://docs.astral.sh/uv/).

## Running

- **Combat sandbox:** press F5 in the editor. Pick a matchup and press Fight (or Enter).
- **Tests:** `godot --headless --path . -s res://tools/run_tests.gd`. CI runs the same command on every push.
- **Paper prototype cards:** `godot --headless --path . -s res://tools/export_cards.gd` regenerates `docs/paper-prototype/cards.html` from `data/items`.
