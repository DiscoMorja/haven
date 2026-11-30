# Vertical slice plan

Nov 30, 2026 · builds on [gdd.md](gdd.md) rev 2 and [gdd-review.md](gdd-review.md)

## What the slice is for

The slice should answer one question: **is the core loop fun, and do the differentiators land, before we pay for a backend?** It builds layer 1 of the [scope](gdd.md#scope) (a run plus combat) at target quality. It fakes thin versions of layers 2 and 3 (members, dispatches, guild shops) locally, so we can test whether they're worth building.

**Assumptions**

- One programmer full-time and one artist part-time, about 12 weeks. Scale the dates if the team differs.
- Godot 4.7, GDScript, PC, landscape 1920×1080, mouse. (Platform is still open in the GDD. Keep UI anchored so it can move later.)
- No server. Everything runs locally against a bot-generated ghost pool.

## Hypotheses and pass bars

Each one is tested in the playtests in M5. Logs are local JSONL telemetry plus a short survey.

| # | Hypothesis | Pass bar | If it fails |
| --- | --- | --- | --- |
| H1 | **Combat is readable.** Players can say why they lost. | ≥ 70% of testers name the main cause of a loss, matching an answer key generated from the event log | Iterate the breakdown screen once. If it still fails, test rank formation (D2 fallback) |
| H2 | **It doesn't play like Bazaar.** | ≥ 60% of testers who know Bazaar or Backpack Battles call it different unprompted, and mention order or sequence as a decision | Push the cursor, charge pips and interference (Stun, Seal, Haste) harder |
| H3 | **Scouting is a decision.** Keywords change what players do. | Keyword-informed prep (a reorder or targeted buy after seeing keywords) in ≥ 50% of PvP rounds. Survey: "my losses were avoidable" ≥ 3.5/5 and "losses felt random" ≤ 2/5 | Revisit keyword clarity, the prep levers (D9) and the risk-tier rewards |
| H4 | **Ghosts create attachment.** | After the time skip, ≥ 60% open a member or read dispatches unprompted. ≥ 70% want another run | Pillar 1 isn't the hook. Rethink before investing in a backend |
| H5 | **Guild shops have a reason to exist.** | ≥ 30% of purchases come from guild shops, and testers can say why they picked a shop | Rethink what player-sold items offer (D12) |
| H6 | **Pacing fits.** | Median run 20–30 min. No step's median over 90 s | Cut events, or move NPC fights to every other round |
| T1 | **The sim is deterministic and cheap.** | 10,000 bot fights hash identically across runs and on Windows and Linux CI. Median under 1 ms per fight headless | Blocker. Fix before M2 |

## Scope

| Area | Built for real | Faked locally | Out |
| --- | --- | --- | --- |
| Combat | Action loop sim, playback, breakdown, fatigue | | World-boss mode |
| Run | All round steps, stars and strikes, graduation | | Bounty slot, except seeded |
| Contracts | Board, risk tiers, threat rating, keywords, power gauntlet | The pool is bot ghosts, not players | Nemesis marking |
| Members | Notoriety, 5 tiers, cap of 3, Hall of Fame, dispatches | Offline fights run by a local world simulator | Rogue, world boss |
| Market | Vendors, selling into your shop, choosing a guild shop | Guild shops are bot shops, plus bot buyers for yours | Price tiers (cut, D13), reputation tiers |
| Meta | Guild hall, heraldry v0, word-list names | | Seasons, ecology, Renown, cosmetics |
| Tech | Pure sim, data pipeline, pool interface, headless tools, CI | Local pool file | Backend, accounts, anti-cheat |

## A slice session

This is what a playtester does in about 60 minutes. Every system in the slice exists to make this script work.

1. **Guild hall.** Pick a banner and compose a guild name. The hall is empty.
2. **Run 1.** Pick a Knight or a Pyromancer. Six rounds: pick contracts from keyword cards, shop the district vendor, fight visible monsters, pick a guild shop, prep the loop, fight a rival. One rival is a named Notorious member.
3. **Loss review.** After a loss, the breakdown shows what happened and the full rival board.
4. **Graduation.** The recruit becomes "*Name* of *Guild*", Fresh or Known depending on stars.
5. **Time passes** (a facilitator button). The world simulator runs a few days of bot challengers against the new member and bot buyers through the tester's shop.
6. **Dispatches.** "Brann cleared 5 contracts and is now Known. Your shop sold 9 items. Ember Ward was in 2 winning boards."
7. **Run 2.** The tester may meet bot members they now recognize, and may find their own sold item in someone's revealed board.

## Content list

| Content | Count | Notes |
| --- | --- | --- |
| Backgrounds | 2 | Knight (Shields), Pyromancer (Burn). Each has a passive and 2 signature items |
| Archetypes | 3 | Burn, Shields, Poison. Poison appears only through items and rivals, so scouting covers more than your own theme |
| Items | 30 | 8 per archetype plus 6 neutral, including 2 hirelings and the 4 signature items. Sizes 1–3. Tiers Bronze to Gold (tier changes the frame, not the icon) |
| Enchantments | 3 | Granted by events |
| Status effects | 7 | Burn, Poison, Shield, Stun, Seal, Haste, Cleanse |
| Vendors | 4 | Forge (Shields), Pyre (Burn), Apothecary (Poison), General Store |
| Monster encounters | 6 | Visible boards built from existing items, plus 6 monster portraits |
| Events | 6 | Enchant an item, reveal an extra keyword, trade up, and similar. No pure gambling |
| Keywords | ~15 | Across the 5 kinds, with fixed reveal order |
| Rounds per run | 6 | 3 strikes. Loop capacity grows from 6 slots at round 1 to 11 at round 6 |
| Bot pool | ~600 snapshots | About 100 per round from about 30 bot guilds. Includes ~10 hand-tuned members at Notorious or above, flagged as dev-made |
| Bot shops | 20 | Generated from bot runs' sales |

**Art at target quality:** a UI kit (frames, buttons, panels, keyword chips), 30 item icons, 2 portrait part-sets (about 4 variants per part), 6 monster portraits, heraldry v0 (5 shields × 8 charges × palette), combat VFX shaders (hit flash, dissolve, burn and poison overlays), tweens, one font pair.

**Audio:** about 25 SFX (one per effect type, plus UI) and 1–2 music loops.

## Combat v0 rules

These are the starting numbers for D2. Expect them to change in week 2.

- **HP:** the background's base HP plus a per-round bonus. All values are integers.
- **Loop:** capacity 6 at round 1, +1 per round (capped at 12 for 8-round runs). Lap length is the sum of item sizes, padded with idle beats to at least 4.
- **Beat resolution order:** (1) cursors advance, with Stun and Haste applied; (2) items whose last slot was reached act, and Sealed items fizzle instead; (3) shields and heals apply; (4) damage applies, hitting shields first; (5) Burn and Poison tick; (6) fatigue, from beat 30; (7) death check. A double KO is a draw.
- **Item budget:** about 3 power per slot at Bronze, +50% per tier. "Next item +X" effects pay a power premium.
- **Event log:** one record per change: `{beat, side, slot, item_id, kind, amount, target, hp_after}`. Playback and the breakdown read only the log.

## Architecture

```
res://
  core/                 pure GDScript: RefCounted only, no Nodes, no floats in sim
    sim/                loop stepping, effects, Sim.simulate(a, b, rules) -> FightLog
    run/                RunState, round flow, economy, contracts, seeded RNG
    meta/               keywords, power gauntlet, Notoriety, dispatch text
    pool/               PoolService (interface), LocalPoolService
    world/              WorldSimulator: offline fights, bot buyers
    bots/               BotDrafter: plays whole runs headlessly
  data/                 .tres resources: items, backgrounds, vendors, monsters, events, gauntlets
  game/                 scenes and UI: screens, combat view, widgets
  art/  audio/
  tests/                test suites (sim, determinism, run flow, keywords)
  tools/                headless CLI scripts: seed_pool, balance_report, run_tests
```

**Rules that keep the future server option open**

- **`core/` never touches the scene tree.** The same code can run inside a headless Godot server later.
- **The sim is a pure function.** The same two specs and rules always give the same log. No RNG, no floats, no wall-clock time.
- **The combat view only plays back a `FightLog`.** It never runs the sim. Later, server logs drop straight in.
- **RNG lives only in the run layer**, seeded per run, with sub-seeds from our own integer mixing function per round and step (not `hash()`). Any run can be replayed from its seed plus the player's choices, which makes bug reports trivial.
- **Snapshots, listings and saves are JSON dictionaries** holding item ids plus run state, with a `ruleset_version`. Stats always resolve from current data.
- **`PoolService` is the only way to read or write ghosts and listings.** `LocalPoolService` keeps a JSON pool in `user://`. A `FilePoolService` (stretch goal) points at a shared folder. A server pool comes after the slice.

**Data:** typed custom Resources (`ItemDef`, `BackgroundDef`, `VendorDef`, and so on) with stable string ids, edited in the Godot inspector. Anything that crosses a save or the wire refers to them by id.

**Testing:** the Godot AI addon already provides `McpTestSuite` (suites live in `res://tests/` and run from the editor over MCP). Use it while developing. In M0, decide between a thin headless wrapper over the same suites and GdUnit4, so that GitHub Actions can run the tests headless on Linux.

**Project settings to change in M0:** set the base resolution and stretch for 1920×1080 landscape, and exclude the `_mcp_game_helper` autoload from export presets.

## Milestones

Weeks are cumulative. Art (M4) runs in parallel with M2 and M3.

### M0 — Foundations and combat gate (week 1)

- Folder structure, a short conventions doc, `ItemDef` and the first 12 items as resources.
- A headless test runner and GitHub Actions CI.
- **Paper prototype (2 days):** print item cards, play the action loop against rank formation by hand with 3–4 people, and use a beat counter instead of dice.
- **Gate G0:** pick the combat model. Write the call into the GDD decision log (D1, D2).

### M1 — Combat core (weeks 1–3)

- The sim: loop stepping, the 7 status effects, fatigue, `FightLog`.
- Determinism test (hash 10,000 fights) and a performance benchmark.
- **Greybox combat view:** two rows of item squares sized by slot count, with a cursor and charge pips, HP and shield bars, number popups, 1×/2×/4×/skip.
- **Breakdown v0:** damage by source, a disable timeline, "the turning beat".
- A headless bot-vs-bot harness that prints win-rate matrices for the 12 items.
- **Gate G1:** T1 passes, and 5 people watch 10 greybox fights each and can explain the outcome (an early H1 check).

### M2 — Run loop in greybox (weeks 3–6)

- `RunState` with a seeded RNG. The steps: contract board, vendor (buy, sell, upgrade), NPC fight, guild shop step (reading bot shops), event, prep (reorder, lock in), PvP.
- Stars and strikes, run end, graduation.
- **Power gauntlet:** pick ~10 reference boards per round, compute power and Tempo at lock-in. Risk tiers and the threat rating use these.
- **Keyword generator** with fixed reveal order and per-tier reveal counts.
- **BotDrafter:** a simple heuristic drafter (follows its archetype, buys upgrades, orders by a rule), then a `seed_pool` tool that writes ~600 snapshots and 20 shops.
- Grow content to 30 items, 4 vendors, 6 monsters and 6 events. Tune with `balance_report`.
- **Exit:** a full 6-round run is playable from start to finish in greybox, against the seeded pool, with no debug help.

### M3 — Guild layer (weeks 6–8)

- **Members:** graduation, kit history, Notoriety (expected-outcome, 5 tiers, activity decay), cap of 3, retire and dismiss, Hall of Fame.
- **WorldSimulator:** on "time passes", bot challengers pick contracts against your members (offline fights), and bot buyers buy from your shop, preferring items that showed up in winning boards.
- **Dispatches:** templated text from fight and sale records, which always say *why* something moved.
- **Your shop:** listings from in-run sales, with a delist option.
- Word-list names and heraldry v0.
- **Exit:** the slice session above runs end to end, including the time skip and run 2.

### M4 — Art, feel and audio (weeks 5–10, in parallel)

- **Week 5:** a style frame (one finished screen: contract board) and a style guide covering palette, line weight and frames.
- **Weeks 6–9:** UI kit, icons, portraits, heraldry art, VFX shaders, tween pass on combat and shops, SFX.
- **Week 10:** a polish pass on the first 5 minutes (guild hall, first contract, first fight), since that's where the hypotheses are judged.

### M5 — Playtest and decide (weeks 9–12)

- **PT1 (week 9):** 5–8 moderated testers, 60 minutes each following the session script, with telemetry and a survey. Fix the worst three findings.
- **PT2 (week 11):** 8–12 testers, half of whom know Bazaar or Backpack Battles (for H2). Unmoderated if possible.
- **Week 12:** a slice report. Each hypothesis gets pass or fail with data, and the recommendation is one of: go to layer 2 (backend), iterate the core, or pivot the combat model.
- **Stretch:** `FilePoolService` on a shared folder, so a group of about 10 can exchange real ghosts and shop listings for a week with no backend. Each client writes only its own files (snapshots, listings, append-only fight records) and reads everyone's, and Notoriety is rebuilt by summing fight records. That's the GDD's append-only design in miniature, and a cheap real test of H4.

## Telemetry

The game logs locally to `user://telemetry/*.jsonl`, with a facilitator button to export.

- `run_start`, `run_end` (stars, strikes, duration, background)
- `step_enter`, `step_exit` (step, round, seconds)
- `contract_offered` (tiers, keywords, threat), `contract_picked`
- `purchase` (source: vendor or guild shop, item, tier, price), `sell`
- `prep` (reorders, items moved, keywords visible)
- `fight_result` (mode, beats, winner, top damage source, first disable, draw)
- `dispatch_opened`, `member_opened`, `hall_of_fame_opened`

**Survey** (1–5 scales plus one open question each): avoidable losses, random losses, understanding why you lost, wanting another run, how it compares to games you know, why you picked that guild shop.

## Risks

| Risk | Likelihood | Mitigation |
| --- | --- | --- |
| The action loop isn't fun, or reads as Bazaar anyway | Medium | The G0 paper prototype is cheap, and rank formation is the fallback. H2 checks it explicitly |
| Bot ghosts feel dumb, so the pool feels fake | High | Hand-tune the ~10 named members, filter bot snapshots by power, and give bots personalities (archetype loyalty, risk appetite) |
| Keywords are too vague to act on, or so precise they solve the fight | Medium | Tune the derivation thresholds with bot data. H3 measures it |
| The time skip reads as fake, so H4 under-measures | Medium | Frame it honestly in the test ("imagine a few days pass"). The shared-folder stretch gives real data |
| Scope creep from the full GDD | High | The Scope table above is the contract. Anything not on it waits for the slice report |
| Art throughput (30 icons plus UI) | Medium | Lock the style in week 5, use silhouette-first icons, and let tiers change frames rather than icons |

## Decisions needed from you

- **Before M0 ends:** confirm or reject D1–D3 (combat and run shape) after the paper prototype.
- **Before M4 starts (week 5):** a platform answer, even a provisional one, because it sets UI layout.
- **Any time before M2:** the tier-up rule (upgrade at vendors, or combine duplicates).
- **Can wait until after the slice:** business model, backend, working title.

## Week 1 checklist

- [ ] Run the paper prototype of the loop against rank formation (G0). The kit is ready: [rules](paper-prototype/README.md) and [printable cards](paper-prototype/cards.html). This needs 3–4 people.
- [x] Set up folders and conventions ([conventions.md](conventions.md)), and fix the project settings listed under Architecture. The export strip was already handled by the Godot AI plugin.
- [x] Add `ItemDef` and 14 items as `.tres` resources (12 planned, plus a hireling and Swift Boots so every effect appears).
- [x] Sim v0: the full v0 rule set (all 7 statuses, Empower, fatigue) and `FightLog`. Rules: [combat-rules.md](combat-rules.md).
- [x] Determinism and performance tests, runnable headless and from the editor. Median 0.17 ms per fight without the log, 0.35 ms with it.
- [x] GitHub Actions workflow that runs the headless tests on push. It passed a local fresh-checkout run; its first GitHub run happens on the next push.
- [x] Greybox combat view: two facing rows of item squares (sized by slots) with a cursor, charge pips and an act lunge, plus HP bars, popups, beat log, damage summary and 1×/2×/4×/skip. A ring layout was tried first and replaced (D17).
