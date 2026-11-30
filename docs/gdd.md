# Guild Autobattler — Concept GDD

Nov 30, 2026 · @Daniel · **Rev 2**: refined after [the review](gdd-review.md). Changes tagged **D1–D17** are tracked in the [decision log](#decision-log).

## Overview

An async autobattler where you are an adventurers' guild. Each run trains one recruit, and every finished recruit becomes a guild member who keeps taking contracts against other players while you are offline. Working title and all names in this doc are placeholders (repo codename: *haven*).

- **Session:** a run takes 20–30 minutes. Between runs you check on your guild.
- **Platforms:** open (see [open questions](#open-questions)).

**Pillars**

1. **Ghosts are the protagonists.** Snapshots have names, fame and a life cycle, and they report back to their owner. Every opponent is someone's recruit.
2. **Decisions over dice.** You choose your opponent from keyword hints and prepare for them. Fights are deterministic and fully revealed afterwards.
3. **Two reputations.** Fame on the battlefield (members' Notoriety) and trust at the counter (your guild shop's reputation).
4. **A living meta.** Archetype populations rise and fall each season, and dominance escalates into world threats.
5. **Cheap to make.** 2D, icon-driven, built for a small team. Systems are built in layers, each fun on its own ([scope](#scope)).

**How it differs from The Bazaar and Backpack Battles**

- The opponent is chosen from a contract board, not assigned.
- The opponent's board stays hidden. Keywords hint at what it holds.
- Combat is a loop played in order, one action per beat. It isn't a row of parallel timers.
- Snapshots persist, gain Notoriety and send reports home.
- Players run shops that other players buy from.
- The meta is shown and told as an ecology, not a tier list.

## Setting and fiction

A sprawling fantasy world where guilds compete for contracts. Any fantasy theme fits, because recruits and merchants come from every land.

- **You are the guild.** You recruit, equip and send people out, but you never fight yourself. That is why combat is automatic.
- **Contracts are why fights happen.** The contract's monsters are the NPC fight. A rival guild going after the same contract is the PvP fight.
- **Recruits come from everywhere:** pirate, knight, necromancer, artificer and so on. Picking a recruit sets each run's theme, like hero select.
- **The Guild Council** is the neutral authority. It posts bounties, ranks guilds and runs the seasons.
- **The market** has town vendors (NPC) and other guilds' shops (players).

## Run structure and round loop

A run is one recruit's career: up to **6–8 contracts** (the slice tests 6). It ends early at **3 strikes**. *(D3)*

**Run start:** pick a recruit from 3 offered backgrounds.

**Each round** *(D4)*

1. **Contract board.** Pick 1 of 3 contracts (Safe, Even, Risky), sometimes with a fourth Bounty slot. Each card shows the reward, risk tier, threat rating, the rival's guild banner and keywords, and the **market district** you'll shop in.
2. **Town vendor.** The NPC merchant for that district. Buy, upgrade, sell.
3. **NPC fight.** The contract's monsters, board visible. It can't end the run, and the reward scales with how well you do. *(D5)*
4. **Guild shops.** Pick one of 2–3 player shops, one of which is always a New Arrival. Buy, sell.
5. **Event.** Every other round.
6. **Prep.** Reorder your loop with the rival's keywords on screen, sell what you're done with, and lock in. Locking in snapshots your board.
7. **PvP fight.** The rival claimant shows up. A win pays the contract reward and stars. A loss is a strike.

**Selling** works at every merchant and in Prep. Sold items leave your board and go to your guild shop.

**Stars** are the run score: Safe 1, Even 2, Risky 3, Bounty 4.

**Run end:** after the last contract or the third strike, the recruit **graduates** into your guild as a named member, with starting Notoriety based on their stars. Every recruit graduates, even a 0-star one. You can dismiss a new member straight to the Hall of Fame. *(D3)*

**Pacing budget**

| Step | Target |
| --- | --- |
| Contract board | 20 s |
| Town vendor | 60 s |
| NPC fight | 20 s |
| Guild shops | 60 s |
| Event (every other round) | 20 s |
| Prep | 30 s |
| PvP fight | 25 s |
| **Round / run of 6** | **~4 min / ~24 min** |

If a run still drags, the NPC fight can move to every other round.

## Contracts and scouting

You choose your opponent, but you never see their board until the fight is over. Keywords hint at what you're up against, so a loss traces back to a choice rather than to luck.

**Who you can meet** *(D7)*

Every run is snapshotted at each lock-in, so every opponent is someone's recruit and carries their guild's banner.

- **Unproven recruits** come from runs still in progress. They show 2 keywords and have no Notoriety.
- **Members** are graduated recruits. Their snapshots from every round of their run form a **kit history**, so they can take a contract at any round. Exposure is weighted by Notoriety, so Legends show up often, everywhere.
- Your own guild's recruits never appear on your board.

**Risk tiers** *(D8)*

A board's **power** is its win rate against a fixed gauntlet of reference boards for its round, computed once at lock-in. The pool for round N holds snapshots from rounds N−1 to N+2. The risk tier is the power gap between the rival and your current board.

- **Safe:** a weaker rival, small reward.
- **Even:** a matched rival, normal reward.
- **Risky:** a stronger rival, big reward. Often a named member's later kit.
- **Bounty** (occasional fourth slot): a Notorious or higher member, with a Council bounty on top. Pays in-run gold, a guaranteed item, and Renown.

**Threat rating:** contracts show a coarse 1–5 rating from the power gap, never a win percentage. It is **never** computed by simulating the actual pairing. With deterministic fights, that would leak the result.

**Keywords** are generated by the system, always true and deliberately vague. Players can't bluff with them.

| Kind | Examples | Derived from |
| --- | --- | --- |
| Archetype | Burn, Shields, Poison | Item tags, weighted by slots |
| Shape | Heavy, Lean, One big piece | Lap length and the largest item |
| Tempo | Fast start, Late bloomer | Share of damage dealt in the first lap, measured in the gauntlet |
| Notable | Carries a Relic, Healer | Item flags |
| Provenance | Geared by Velka's Forge | The shop that supplied most of the board |

- **Reveal order** is fixed: Archetype, Shape, Tempo, Notable, Provenance, then a second Archetype.
- **Fame reveals more:** Unproven and Fresh show 2 keywords, Known 3, Notorious 4, Legend 5, Apex 6.
- **Extra keywords** can come from events, items or shop perks. They reveal the next keyword in order.

**Preparing without shop luck** *(D9)*

- **Loop order** is free to change, and it matters (see [Combat](#combat)).
- The contract card shows the **market district**, so you know which vendor you'll get before you commit.
- **Counters are broad.** For example, Cleanse answers any damage-over-time. There are no hard counters to one specific item.

**After the fight** *(D10)*, the rival's board is revealed in full with a breakdown: damage by source, what got disabled and when, and where the fight turned. Famous members' boards will become common knowledge. That's intended: legends are known.

## Combat

Fights are short, deterministic and simulated by the server for PvP.

**Goals**

- **Readable.** After a loss you can see why: what got disabled first, and what outscaled what.
- **No randomness in fights.** Variance lives in shops and events. Hidden boards are what keep fights from being solved in advance.
- **Not a cooldown strip.** It should not play like Bazaar's linear board of timers.
- **No stalemates.** Every fight ends.

**Who goes on a contract** *(D1)*

The recruit alone, with gear. **Hirelings are gear:** a hireling is an item that takes loop slots like any other, with a portrait instead of an object icon. Shops can sell hirelings, and there's no second kind of thing to balance.

| Option considered | Strengths | Costs |
| --- | --- | --- |
| **One adventurer with gear** *(chosen)* | Cheapest art, clearest ghost identity | Closest to how Bazaar plays, so combat has to differ |
| Squad of 2–3 | Formation and synergy stand apart from Bazaar | More art; a ghost becomes a party, not a person |
| Named member plus hirelings | Hirelings bought each run, sold in shops | Two kinds of thing to balance. Folded into option 1 as gear |

**The action loop** *(D2, a hypothesis that the slice validates)*

- Your gear sits in a row that repeats: **the loop**. Items take 1–3 slots, and each one is drawn as a square that grows with its slot count *(D17)*. The loop's capacity grows each round.
- Each **beat**, both fighters' cursors advance one slot at the same time. An item acts when the cursor reaches its last slot.
- Effects on the same beat resolve at the same time, in fixed phases: shields and heals, then damage, then status ticks. Neither side ever acts first.
- A **lap** is as long as the items in it (minimum 4 beats). Every item acts once per lap, so **adding an item slows everything else**. The loop plays like a deck in fixed order, where quality and sequence beat quantity. The Shape keywords fall out of this: Lean loops are fast, Heavy ones are varied.
- **Order matters.** Some items buff the next item, and the first lap decides Tempo.
- **Interference** is how fights turn. *Stun:* the opponent's cursor loses a beat. *Seal:* the opponent's next item fizzles. *Haste:* your cursor skips ahead.
- **Fatigue:** from beat 30, both fighters take rising damage every beat. A double knockout is a draw: no strike, no stars.
- **Presentation** *(D17)*: two rows of item squares facing each other. Each row reads left to right and wraps back to its start. Square sides grow 1 : 1.5 : 2 from 1 to 3 slots. The current item is outlined, pips inside each square show its charge, and an item lunges at the opponent when it acts. One action per side per beat, at about 0.5 s per beat at 1×, so a fight takes 15–25 s. 2×, 4× and skip are available.

The fallback is **rank formation** (position decides who hits whom). It needs a squad and more art, so it's only used if the loop fails the slice's readability test.

**Fight modes**

- **Standard:** fight to knockout, with fatigue as the backstop.
- **World boss:** the rogue member's kit with pooled HP. Each challenger fights for a fixed number of beats and banks their damage.

## Items

- Items are drawn as **squares** whose side grows with size, in the game and on paper *(D17)*.
- Each item has a **size** (1–3 slots), **tags** (archetype and effect), a **tier** (Bronze → Silver → Gold → Diamond), an optional **enchantment**, and **flags** (Relic, Hireling).
- Tiers rise during a run, by upgrading at vendors or combining duplicates (the slice picks one). Enchantments come from events.
- **Run state travels with the item.** When you sell a Gold, Keen-enchanted Ember Ward, that's what your shop lists.
- Items are stored as an **item id plus run state**. Stats resolve from current data, so balance patches apply to listings and snapshots automatically.
- **Backgrounds** *(D6)* share one item pool. A background gives a passive, 2 signature items, and tilts vendor stock toward its theme. There are no exclusive pools, which keeps icon cost down.

## Economy and shops

Each round has two shopping steps: a town vendor and a guild shop. Whatever you sell goes into your own guild's shop for other players to buy.

- **Town vendors** are themed by market district and use normal roguelike shop randomness. They stock more counters to the season's dominant archetype. *(D14)*
- **The NPC fight** pays gold and loot.
- **Guild shops** are stocked with what guilds sold during their runs. Each round you pick one of 2–3, shown with their shop keywords. One slot is always New Arrivals, so new shops get seen. *(D12)*
- **Why visit a guild shop:** its items carry run state (tiers, enchantments) that vendors don't offer yet at your round. A specialist shop also lets you shop for a counter you just scouted.
- **Round cap:** a guild shop only shows a buyer items whose tier fits that buyer's round. *(D12)*
- **Selling is a real sale.** The item leaves your board and you get a fixed base price (by tier) right away. Your in-run economy never waits on other players buying.
- **Price tiers are cut for v1.** Everything sells at Fair. Revisit once the market is live. *(D13)*
- **Listings** sell as unlimited copies, each with a sale cap or lifetime.

## Members and Notoriety

Every finished run turns its recruit into a named member who keeps taking contracts while you're offline. Notoriety rises with wins, falls with losses and decays over time.

```mermaid
flowchart LR
    run([Run ends]) --> fresh[Fresh]
    fresh -->|wins| known[Known]
    known -->|wins| notorious[Notorious]
    notorious -->|wins| legend[Legend]
    legend -->|wins| apex[Apex]
    apex -.->|losses, decay| legend
    legend -.-> notorious
    notorious -.-> known
    known -.-> fresh
    fresh -->|falls below threshold| retired[(Retired: Hall of Fame)]
    apex -->|archetype dominates| rogue{{Goes rogue: world boss}}
```

Five tiers, two exits. Wins move a member up the tiers. Losses and time pull it back down toward retirement. The player can also retire any member, or dismiss a new one. *("Known" is a placeholder: the original tier-2 name was lost in export.)*

- **Members are frozen builds.** You can't re-equip them.
- **Members only defend.** "Cleared a contract" in a dispatch means a challenger lost to them.
- **Notoriety moves by expected outcome** *(D11)*. Beating a stronger challenger gains a lot, and losing to a weaker one costs a lot. Defenders are static and challengers prepare, so a flat +/− would drain every member.
- **Decay counts pool activity**, not wall time, with a floor *(D11)*. A quiet week doesn't retire everyone.
- **It balances itself.** Higher Notoriety means more exposure and more keywords revealed. That brings better-prepared challengers, and Notoriety falls again. Legends burn bright and short.
- **Bounties** pay whoever beats a Notorious or higher member.
- **Active cap:** about 3 members per guild. A new member retires the oldest, or the player picks who goes.
- **Fading:** a member who drops below the threshold retires to the Hall of Fame with their record.
- **Going rogue:** when an archetype crosses the dominance threshold, its highest-Notoriety member goes rogue. The owner earns Renown from damage players deal to it, gets a special Hall of Fame entry, and keeps getting dispatches.

## Guild shop reputation

Your guild shop persists across runs and seasons. Its reputation measures trust, the way Notoriety measures fame.

| Raises reputation | Lowers reputation |
| --- | --- |
| Your items appear in winning boards (provenance) | Stock nobody buys |
| Repeat customers (buyers can favorite your shop) | Time decay |
| A Legend carries your gear (a spike) |  |

- Reputation is weighted by **distinct buyers**.
- **What a seller gets:** exposure, Renown and dispatches. A sale never feeds in-run gold. Dispatches must say why reputation moved.
- **Tiers:** Stall → Shop → Emporium → Trading House. Higher tiers get more exposure and a bigger stock. What the top tier unlocks is TBD.
- **Shop keywords** use the same language as members: Burn specialist, Cheap, Rare finds, Supplied 3 Legends.
- **Closing:** a shop whose reputation drops low enough closes.
- **Across seasons:** shops carry on as ghost shops. A season end does not wipe them.

## Ecology and seasons

The game shows the meta as an ecology. Archetype populations rise and fall during a season, and a dominant archetype turns into a world threat.

- **Structure:** a season has chapters. A chapter ends when its world boss dies, or when a timer runs out. Lengths are TBD.
- **Archetypes** are worked out from item tags, not declared by players.
- **Population** counts active members, weighted by Notoriety. A bestiary screen charts it across the season. Its world view, the **threat map**, shows where each archetype's top members operate.
- **Supply side:** shops' specialties feed the archetypes, e.g. "four Trading Houses are dealing in fire."
- **Escalation.** When an archetype crosses a threshold, a world event fires and its top member **goes rogue**:
  - It leaves its guild and becomes the world boss. The Council posts a bounty on it.
  - It shows up as a Bounty contract for everyone, in world-boss fight mode. Damage dealt to it adds up across all players.
  - Killing it closes the chapter and **culls** that archetype: its items are scarce at vendors for the next chapter. Stats are never nerfed.
  - Its original guild keeps getting credit and reports.
- **Counter-pressure with in-run teeth** *(D14)*: bounties on the dominant archetype pay more in-run gold and items. Vendors stock more counters to it. Rare archetypes pay bonus Renown, and shops gain reputation for selling counters. All of this is visible to players.
- **Thresholds scale with active players**, and so do boss HP and decay.
- **Mid-season fixes** are framed as Council edicts.
- **Season end:** balance patches land as extinction events. Active members retire to the Hall of Fame, while shops carry on as ghost shops.
- **Season start:** in-progress recruits fill the pool within hours. Last season's Hall of Fame returns as flagged **Echoes** to fill Risky and Bounty slots.

## Guild meta

Between runs, the guild is what carries over: reports, rivalries, history and identity. It never gives power in PvP.

- **The guild hall** is the between-runs screen: dispatches, members (retire, dismiss), your shop (see and delist listings), the Hall of Fame and heraldry.
- **Dispatches** on login, written as guild reports:
  - "Ashen Gnorf cleared 7 contracts and is now Notorious."
  - "The shop sold 23 items. Ember Ward was in 4 winning boards."
  - "The Iron Wake is gaining on you."
- **Rivalries:** grudges build between guilds when they keep clashing. You can mark a nemesis guild to see its members on your contract board more often.
- **Hall of Fame:** retired members and their records.
- **Ranking:** the Council ranks guilds by season Renown.
- **Identity:** a heraldry generator makes your banner, and members carry it, e.g. "Ashen Gnorf of the Crimson Ledger."
- **Names** *(D16)*: guild, shop and member names are composed from word lists. There's no free text at launch, so nothing needs moderating.
- **Renown:** a cosmetic account currency, earned from Notoriety and shop reputation.
- **Progression** is cosmetic or widens options (for example, more recruit backgrounds). It never adds stats.

## Onboarding

- The **first run is guided**: a fixed recruit and a scripted contract board against flagged tutorial ghosts, with keywords explained as they appear.
- A new guild starts with an empty shop and no members. Its first dispatch arrives after its first run.

## Art direction

Everything is 2D: icons, portraits, frames and tweens, with the coder handling motion through tweens and shaders. Item icons will be the biggest art cost whatever else is decided. Tiers change an item's frame, not its icon.

| Use | Avoid |
| --- | --- |
| Item icons, card frames, static portraits | Frame-by-frame animation |
| Silhouettes, palette swaps | Many unique characters |
| Tweens (lunge, shake, slide), shader flashes and dissolves | Multiple viewing angles |
| Particles, number popups, text keywords | A bespoke background per location |

- **Recruit portraits** are built from modular parts, so player-made members look varied at scale.
- **A heraldry generator** gives every guild a banner. Banners are cheap, procedural and recognizable on the contract board and the threat map.
- **One unifying style.** Palette, line weight and frames hold the mix of fantasy themes together.
- **Accessibility.** Status effects and keywords use an icon and a shape, never color alone.
- **Audio.** Every effect type gets a distinct sound. Sound carries a lot of combat readability.

## Technical notes

Rewards go to players who are offline, so the simulation has to be authoritative on the server.

- **Commit-then-reveal for PvP.** The real reason for a server-side sim is hidden boards: a client that simulates a PvP fight locally must download the rival's board first, and a modified client could read it during Prep. Instead, the client locks in, the server simulates, and then it sends the event log and the revealed board.
- **One sim, everywhere** *(D15)*. The sim is integer-only, pure GDScript, with no scene tree. The same code runs on the client (NPC fights, replays, offline play), on a headless Godot server, and in bot tools. Integer math gives identical results on every platform, so cross-platform float determinism stops being a concern. Clients only ever play back event logs.
- **Write hotspots.** Popular members and shops get hit by many fights or purchases at once. Store fight records append-only and add up Notoriety and reputation asynchronously.
- **Provenance.** Every bought item carries its shop's id into snapshots and fight results. Calculate reputation in batches, not per fight.
- **Matchmaking.** Contracts draw from a pool bucketed by round (N−1 to N+2) and gauntlet power, with exposure weighted by Notoriety.
- **Abuse.**
  - Cap bounty rewards per guild pair.
  - Weight reputation and Notoriety by distinct buyers and challengers.
  - Ignore purchases and fights between linked accounts.
  - Fight throwing (losing on purpose to boost a friend's member) is limited by expected-outcome Notoriety.
- **Bots.** A bot drafter plays runs headlessly. It seeds the pool at launch and season start (clearly flagged), feeds balance reports, and is the slice's whole opponent pool.
- **Backend:** open until after the slice. The pool sits behind an interface, so local, shared-folder and server pools can swap.
- **Project config.** Forward+ is fine for 2D on PC. Switch to Compatibility if web or low-end mobile becomes a target. Strip the Godot AI runtime autoload from release exports.

## Scope

"Cheap to make" holds for art, not for systems. Build in layers, and make each one fun before starting the next:

1. **Core:** a run plus combat against bot ghosts.
2. **Async:** members, dispatches, a real backend.
3. **Market:** guild shops and reputation.
4. **Ecology:** seasons, archetype populations, world bosses.

The [vertical slice](vertical-slice.md) builds layer 1 for real and fakes thin versions of layers 2 and 3 locally.

## Risks and open questions

The biggest open decision was who goes on a contract. It's now proposed as one recruit with gear on an action loop (D1, D2), pending the slice.

**Risks**

- **"Guild" sounds social.** Most players expect a guild to be a group of friends. Rename it (company, house), or make co-owned guilds a feature.
- **Generic fantasy.** The setting won't set the game apart, so the systems and the art direction have to.
- **Reads as Bazaar.** A row of sized items is what players will assume. Square items instead of wide cards, one action per beat, the visible cursor and the charge pips must make the difference obvious in the first fight.
- **Long rounds.** Seven steps per round could drag. There's a pacing budget now. Measure it.
- **Small player base.** The pool can go stale, which needs seeding. On the upside, seeing the same names again strengthens rivalries. The ecology needs scale to mean anything.
- **Opaque reputation.** Players may not understand why their reputation moved. Dispatches need to say why.
- **Public builds.** Revealed boards make famous members known quantities.
- **Scope.** The backend, live ops, market and ecology are each a real system. See [Scope](#scope).

### Decision log

D1–D16 were *Proposed* by the review. Mark them Accepted or Rejected as you decide.

| ID | Decision | Status |
| --- | --- | --- |
| D1 | One recruit with gear goes on a contract. Hirelings are loop items. | Proposed |
| D2 | Action loop combat (cursor, one action per beat, fatigue). Rank formation is the fallback. Validated in the slice. | Proposed |
| D3 | Up to 6–8 contracts, 3 strikes, stars by tier. Every recruit graduates, with Notoriety from stars. | Proposed |
| D4 | Round: contract → vendor → NPC fight → guild shop → event (every other round) → prep → PvP. Sell at every merchant. 20–30 min run budget. | Proposed |
| D5 | NPC fight: visible board, can't end the run, reward scales. | Proposed |
| D6 | Backgrounds: shared pool, plus a passive, 2 signature items and a vendor tilt. | Proposed |
| D7 | Every run is snapshotted at every lock-in. Opponents are always someone's recruit. Members field kits from their history. | Proposed |
| D8 | Power = gauntlet win rate. Risk tier and threat rating come from the power gap, never from simulating the pairing. | Proposed |
| D9 | Prep levers: free loop order, market district shown on the contract, broad counters. | Proposed |
| D10 | Full board reveal and breakdown after every fight. | Proposed |
| D11 | Notoriety by expected outcome. Decay by pool activity, with a floor. | Proposed |
| D12 | Guild shops: items carry run state, a choice of 2–3 shops, stock capped by the buyer's round. | Proposed |
| D13 | Cut price tiers for v1. | Proposed |
| D14 | Counter-pressure pays in-run: bounty gold and items, vendors stock counters. | Proposed |
| D15 | Integer-only, pure GDScript sim shared by client, server and bots. Commit-then-reveal for PvP. | Proposed |
| D16 | Word-list names for guilds, shops and members. No free text at launch. | Proposed |
| D17 | Items are presented as squares sized by slot count (sides 1 : 1.5 : 2), in a row that loops. No ring. | Accepted (Dec 1) |

### Open questions

- [ ] Target platforms and input: PC, mobile, or both? Drives UI layout, renderer and session length.
- [ ] Business model: free-to-play cosmetics plus a season pass, or premium? Servers cost money from day one.
- [ ] Backend stack (after the slice).
- [ ] Working title, and guild vs. company vs. house?
- [ ] What does a Trading House unlock?
- [ ] Can friends co-own a guild?
- [ ] Season length and chapters per season.
- [ ] The tier-2 Notoriety name ("Known" is a placeholder).
- [ ] Tier-ups: upgrade at vendors, or combine duplicates? (The slice tests this.)
- [x] ~~Who goes on a contract?~~ → D1, pending the slice.
- [x] ~~Combat model?~~ → D2, pending the slice.
- [x] ~~Run length, and lives or trophies per run?~~ → D3 (the slice tests 6 contracts and 3 strikes).
- [x] ~~Does the NPC fight happen every round?~~ → Yes, kept short (D4, D5). Revisit if pacing drags.
- [x] ~~Do old shop listings survive balance patches?~~ → Yes. Listings store item id plus run state, and stats resolve from current data. Removed items are delisted with a dispatch.
