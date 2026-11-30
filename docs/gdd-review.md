# GDD review: holes and fixes

Nov 30, 2026 · review of [gdd.md](gdd.md) rev 1 (the original is the first commit in this repo)

Every finding below has a proposed fix. Fixes that change the design are logged as decisions **D1–D16** in the GDD's decision log, marked *Proposed*. They're recommendations. Flip any of them.

**Severity**

- **Blocker:** the vertical slice can't be built until this is decided.
- **Hole:** the design breaks or contradicts itself as written.
- **Gap:** something a GDD normally covers that's missing.

## The five that matter most

1. **The two foundational decisions are still open** (who goes on a contract, and the combat model). Combat, items, art cost, keywords and what a ghost *is* all hang off them. → D1, D2
2. **Members can't appear mid-run, yet they're the only named opponents.** The GDD says members are "too strong for mid-run rounds", but Risky and Bounty contracts show up mid-run. And because Safe and Even rivals are anonymous, most fights never touch Pillar 1. → D7
3. **Selling only happens at step 6**, after both shops. You can never sell to afford something, and that's the core autobattler economy move. → D4
4. **Player shops have no reason to exist.** A sold item is identical to an NPC item, so a guild shop is just a second random vendor. They also leak late-game items into early rounds. → D12
5. **The threat rating, if computed naively, is a solved oracle.** Fights are deterministic. Simulating your board against the rival to get a "threat" number tells you the result. → D8

---

## A. Run structure

**A1. No win or lose condition for a run.** *Blocker.*
"Lives or trophies per run are TBD." Without it, the risk tiers have no downside, there's no run score, and graduation has nothing to measure.
**Fix:** up to 6–8 contracts (the slice tests 6), the run ends early at 3 strikes (PvP losses). Wins earn stars by tier: Safe 1, Even 2, Risky 3, Bounty 4. Stars are the run score and set the recruit's starting Notoriety. → D3

**A2. Does a bad run still graduate?** *Hole.*
"Every finished run turns its recruit into a named member." A 0-win recruit then bumps a Legend out of the 3-member cap, unless the player intervenes.
**Fix:** everyone graduates (every run makes a ghost, which is Pillar 1), with starting Notoriety from stars. The player can dismiss a new member straight to the Hall of Fame. → D3

**A3. Selling only at step 6 breaks sell-to-buy.** *Hole.*
There's no shop after step 6, so gold from selling can't be spent that round. Players can't sell a weak item to afford a better one in front of them.
**Fix:** sell at every merchant and in Prep. Replace the Sell step with **Prep**: reorder the board with the rival's keywords on screen, then lock in. → D4

**A4. Rounds are long and there's no session target.** *Hole.*
7 steps × 6–8 rounds ≈ 50 steps and 12–16 fights. The GDD already flags this but sets no budget.
**Fix:** target a 20–30 minute run. Events every other round, selling folded into the merchants, a per-step time budget (~4 min per round), 15–25 s fight playback with 2×/4×/skip. → D4

**A5. NPC fight stakes are undefined.** *Hole.*
Can you lose it? Does it cost a strike?
**Fix:** the monster board is visible, an NPC fight can't end the run, and the reward scales with the result. It doubles as practice at reading combat before the hidden-board fight. → D5

**A6. Recruit backgrounds have no mechanical definition.** *Gap.*
"Like hero select" suggests Bazaar-style exclusive item pools, which multiply icon cost by the number of backgrounds. The GDD itself names icons as the biggest art cost.
**Fix:** a shared item pool. A background gives a passive, 2 signature items, and biases vendor stock toward its theme. → D6

## B. Contracts, matchmaking and information

**B1. Members "too strong for mid-run" vs. members on Risky contracts mid-run.** *Hole.*
A round-8 build on a round-2 Risky contract isn't risky, it's hopeless. Bounty has the same problem.
**Fix:** snapshot every run at every lock-in (the GDD already captures rival recruits per round). When a run graduates, its per-round snapshots become the member's **kit history**. A member taking a round-N contract fields a kit from their own history that fits the power gap. → D7

**B2. Pillar 1 is missing from most fights.** *Hole.*
Safe and Even contracts, which will be most picks, are anonymous. The named-ghost pillar only shows up on Risky and Bounty.
**Fix:** this follows from B1. Every opponent is someone's recruit with a guild banner: an *unproven recruit* if their run is still going, a *member* if it graduated. The anonymous class goes away. → D7

**B3. "Power" is undefined.** *Blocker.*
Safe, Even and Risky need a power measure, and so does the threat rating.
**Fix:** power = a board's win rate against a fixed **gauntlet** of ~10 reference boards for its round, computed once at lock-in. It's deterministic and cheap, and it measures build quality, not just gold spent. The same gauntlet run yields the Tempo keyword. → D8

**B4. The threat rating can leak the result.** *Hole.*
With deterministic fights, any rating computed by simulating *this* pairing is a perfect oracle.
**Fix:** the threat rating comes from the power gap only, as 1–5 bands. Never simulate the real pairing before the fight. → D8

**B5. Preparing depends on shop luck.** *Hole.*
Pillar 2 says a loss traces back to a choice. But if you scout Burn and no shop sells a counter, the loss traces back to the shop roll.
**Fix:** give prep levers that don't depend on luck. (a) Loop order is free to change and matters (see D2). (b) The contract card shows which market district, and so which vendor, you'll shop in. (c) Counters are broad (Cleanse answers any damage-over-time), not hard counters. → D9

**B6. Post-fight reveal isn't specified.** *Gap.*
The readability goal needs the full rival board shown after the fight, plus a breakdown.
**Consequence to accept:** famous members' boards become public knowledge, and people will wiki them. That fits the theme: legends are known. → D10

**B7. Keyword rules are unspecified.** *Gap.*
Which 2 keywords does a Fresh member show? How is "Late bloomer" decided?
**Fix:** a fixed reveal order (Archetype, Shape, Tempo, Notable, Provenance, second Archetype) and a derivation rule per kind. Both are now in the GDD keyword table.

**B8. Challengers have a built-in advantage.** *Hole.*
Defenders are static and challengers prepare, so at equal power members lose more than half their fights. A flat +/− Notoriety would drain every member.
**Fix:** Notoriety changes by expected outcome (Elo-like). Losing to a weaker challenger costs a lot, and beating a stronger one gains a lot. → D11

**B9. Stalemates.** *Gap.*
Shield-and-heal against shield-and-heal never ends.
**Fix:** fatigue (rising damage from beat 30). A double knockout is a draw: no strike, no stars. In the GDD combat section.

## C. Combat

**C1. Who goes and which combat model are both open.** *Blocker.*
**Recommendation:**
- **Who goes (D1):** one recruit with gear. Hirelings are *gear*: an item that takes loop slots, with a portrait instead of an object icon. Shops can still sell them, and "member plus hirelings" no longer needs a second balance axis.
- **Model (D2):** the **action loop**, drawn as a ring with a cursor. One action per side per beat. A lap is as long as the items in it, so adding an item slows the rest. It plays like a deck in fixed order, which is a different decision space from parallel cooldowns. The GDD's own Shape and Tempo keywords already describe this model.
- **Validate it:** paper-prototype the loop against rank formation in week 1 of the slice. Rank formation is the fallback.

**C2. The loop could still read as Bazaar.** *Risk.*
A row of sized items is exactly what Bazaar players will pattern-match.
**Fix:** present it as a ring with a single cursor and sequential actions. Interference (Stun, Seal, Haste) works on the *cursor*, which parallel timers can't express. That needs to be obvious in the first fight.
**Update, Dec 1:** the ring was dropped (D17). Items are now squares sized by slot count, in a row that loops. The square shapes, the cursor, the charge pips and one action per beat now have to carry this difference on their own.

**C3. The world boss needs its own fight mode.** *Gap.*
"Damage adds up across all players" can't happen in a to-the-death fight.
**Fix:** a boss mode where the boss has pooled HP, each challenger fights for a fixed number of beats, and damage is banked. In the GDD combat section.

## D. Economy and shops

**D1. A guild-shop item is identical to an NPC item.** *Hole.*
So why visit a player shop?
**Fix:** items carry **run state** (tier, enchantment) and are listed with it. Guild shops sell things vendors don't have at that round. Specialist shops (shown with their keywords) let you shop for a counter you scouted. → D12

**D2. Late-game items leak into early rounds.** *Hole.*
A Diamond item sold at round 8 shouldn't be for sale at round 2.
**Fix:** a guild shop only shows a buyer items whose tier fits the buyer's round. → D12

**D3. One shop or a choice of shops?** *Hole.*
The round loop says "another guild's shop" (one), but the economy section's "shop selection always includes one New Arrivals slot" implies a choice.
**Fix:** a choice of 2–3 shops, one always New Arrivals. It mirrors the contract board. → D12

**D4. Price tiers have a dominant strategy.** *Hole.*
The seller's gold doesn't change with price tier, so Bargain sells more and gets into more winning boards, with no downside. Choosing a price on every mid-run sale is also friction.
**Fix:** cut price tiers from v1. Everything sells at Fair. Revisit once the market is live, for example as a shop-wide pricing policy set in the guild hall. → D13

**D5. What does a seller get from a sale?** *Gap.*
Only reputation and Renown, both cosmetic or exposure. That's fine, but say it, and make dispatches show it, because it's the whole payoff of the shop loop.

**D6. Do old listings survive balance patches?** *Open question, answered.*
Store listings and snapshots as *item id + run state*, and resolve stats from current data at fight time. Patches then apply everywhere automatically. Removed items get delisted with a dispatch.

## E. Members, Notoriety and the guild

**E1. The life-cycle diagram was lost in export.** *Gap.*
The md file has `[embedded content: member life cycle · 5 tiers, 2 exits]`. Only Fresh, Notorious, Legend and Apex are named in the text.
**Fix:** restored as a Mermaid diagram. Tier 2 is **"Known"**, a placeholder until you confirm the original name.

**E2. "Apex" is both a tier and "the" member that goes rogue.** *Hole.*
If several Apex members share the dominant archetype, which one goes?
**Fix:** the highest-Notoriety member of that archetype when the threshold trips.

**E3. Going rogue takes away the owner's best member.** *Hole.*
That should feel like an honor, not a theft.
**Fix:** the owner earns Renown from damage players deal to it, gets a special Hall of Fame entry, and gets dispatches throughout.

**E4. Wall-clock decay plus a small player base retires everyone.** *Hole.*
If the pool is quiet, members fight rarely, and decay wins.
**Fix:** decay counts pool activity (fights in the member's bracket), not wall time, with a floor. → D11

**E5. Guild ranking is referenced but undefined.** *Gap.*
"The Council ranks guilds" and "The Iron Wake is gaining on you" imply a ladder.
**Fix:** rank guilds by season Renown.

**E6. Player-written guild and shop names need moderation.** *Gap.*
Members get generated names, but guild and shop names ("Crimson Ledger", "Velka's Forge") show up on everyone's contract board.
**Fix:** a word-list composer (adjective + noun), the same way members are named. No free text at launch. → D16

**E7. What does the player do between runs?** *Gap.*
The guild hall has dispatches, members (retire, dismiss), shop (see and delist listings), Hall of Fame and heraldry. Now listed in the GDD.

## F. Ecology and seasons

**F1. Counter-pressure is mostly cosmetic.** *Hole.*
Renown bonuses won't move a meta, because players optimize for winning.
**Fix:** give it in-run teeth. Bounties pay in-run gold plus a guaranteed item. NPC vendors stock more counters to the dominant archetype ("the market responds"). That's a visible, in-fiction balancing force that doesn't need a patch. → D14

**F2. "Culls that archetype" is undefined, and could be punitive.**
**Fix:** culling means that archetype's items are scarce at vendors for the next chapter. It never nerfs stats.

**F3. Season and chapter structure is undefined.** *Gap.*
"Closes the season chapter" implies chapters.
**Fix (structure only):** a season has chapters, and a chapter ends when a world boss dies or a timer runs out. Lengths are TBD.

**F4. Season-start cold start.** *Hole.*
All members retire at season end, so Risky and Bounty slots are empty on day 1.
**Fix:** in-progress recruits fill the pool within hours (thanks to D7). Last season's Hall of Fame returns as flagged **Echoes** to seed the high tiers.

**F5. Mid-season hotfixes.** *Gap.*
Balance changes only at season end is too slow for a broken item.
**Fix:** allow emergency changes, framed as Council edicts.

**F6. The "threat map" only appears in Art direction.** *Gap.*
**Fix:** defined as the bestiary's world view (where each archetype's top members operate). Cut it if it doesn't earn its place.

## G. Technical

**G1. The stated reason for a server-side sim is the wrong one.** *Hole.*
Float determinism isn't the real problem. **Hidden boards** are: a client that simulates a PvP fight must download the rival's board first, and a modified client can read it during Prep.
**Fix:** commit-then-reveal. The client locks in, the server simulates, then returns the event log and the revealed board.

**G2. One sim everywhere.** *Recommendation.*
An integer-only, pure-GDScript sim with no scene tree runs the same on the client (NPC fights, replays, the slice), on a headless Godot server, and in bot tools. Integer math is bit-identical across platforms, so the float worry goes away entirely. → D15

**G3. Fight throwing isn't in the abuse list.** *Hole.*
Players can lose on purpose to a friend's member to pump its Notoriety.
**Fix:** expected-outcome Notoriety limits the gain (D11). Also weight by distinct challengers and ignore linked accounts.

**G4. The pool needs a bot drafter.** *Gap.*
Launch seeding, season-start seeding, balance reports and the slice's entire opponent pool all need bots that play runs headlessly. Build one early.

**G5. The backend isn't chosen.** *Open.*
Defer it until after the slice. Hide the pool behind an interface so local, shared-folder and server pools can swap.

**G6. Project config.** *Note.*
`project.godot` uses Forward+ and Jolt 3D physics for a 2D game. That's fine on PC, but switch to Compatibility if web or low-end mobile is a target. The Godot AI runtime autoload (`_mcp_game_helper`) should be stripped from release exports.

## H. Missing entirely

- **Target platforms and input.** PC, mobile, or both? This drives UI layout (landscape or portrait), renderer and session length. *Your call; needed before UI production.*
- **Business model.** Async PvP means servers cost money from day one. Cosmetic Renown and seasons point to free-to-play cosmetics plus a season pass, but that's undecided. *Your call; not needed for the slice.*
- **Onboarding.** A new guild has no shop, no members and no keyword literacy. Added a short section: a guided first run against flagged tutorial ghosts.
- **Item model** (sizes, tiers, tags, upgrades). Added an Items section. Details get validated in the slice.
- **Audio.** Not mentioned. Every effect type needs a distinct sound, because sound carries a lot of combat readability.
- **Accessibility.** Status effects and keywords need icon and shape, not color alone. Speed controls are already planned.

## Scope

"Cheap to make" holds for art, not for the game. The backend, live ops, market, reputation and ecology are each a substantial system, and the ecology only works at scale. Build in layers, each fun on its own before the next:

1. **Core:** a run plus combat against bot ghosts. *(the vertical slice)*
2. **Async:** members, dispatches, a real backend.
3. **Market:** guild shops and reputation.
4. **Ecology:** seasons, archetype populations, world bosses.

The slice fakes thin versions of layers 2 and 3 locally so it can test whether they're worth building. See [vertical-slice.md](vertical-slice.md).
