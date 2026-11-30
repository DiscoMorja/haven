# Combat rules v0 (action loop)

The rules the sim implements (`core/sim/sim.gd`) and the paper prototype uses. This is decision D2 in the [GDD](gdd.md#combat), still a hypothesis. Numbers are starting points for tuning, not balance.

## The loop

- A fighter has **HP** and a **loop**: an ordered row of items that repeats. Items take 1–3 slots and are drawn as squares that grow with their slot count.
- The **lap** is as long as the items in it. A lap shorter than **4** is padded with idle beats.
- Each item **acts on its last slot**. Its earlier slots are charge time.
- Every item acts once per lap, so adding an item slows everything else.

## A beat

Both fighters go through these phases together. Within a phase, neither side goes first.

1. **Advance.** Each cursor moves one slot. A stunned cursor stays put instead, and that uses up 1 Stun. A cursor with Haste may move a second slot (see Haste).
2. **Act.** An item whose last slot the cursor just reached acts. If its owner is Sealed, it fizzles instead, and that uses up 1 Seal.
3. **Shield, Heal, Cleanse** land on the acting fighter.
4. **Damage** lands on the opponent, into Shield first.
5. **Statuses** land: Burn, Poison, Stun and Seal on the opponent; Haste and Empower on the acting fighter.
6. **Ticks.** Burn deals its stacks as damage (Shield absorbs it), then drops by 1. Poison deals its stacks as damage when the poisoned fighter's cursor starts a new lap. Poison ignores Shield and doesn't decay.
7. **Fatigue.** From beat 30, both fighters lose 1 HP, then 2, then 3, and so on, ignoring Shield.
8. **Knockout check.** A fighter at 0 HP or below loses. If both are down on the same beat, it's a draw.

## Effects

| Effect | What it does |
| --- | --- |
| Damage N | Deal N to the opponent, into Shield first |
| Shield N | Gain N Shield. Shield lasts until used |
| Heal N | Restore up to N HP, never above max |
| Burn N | Add N Burn stacks to the opponent |
| Poison N | Add N Poison stacks to the opponent |
| Stun N | The opponent's cursor stays put on its next N advances |
| Seal N | The opponent's next N items fizzle |
| Haste N | For N beats, your cursor may take a second step. It always stops on a slot where an item acts, so Haste skips charge slots and idle beats, never an action. A Haste stack is spent only when the second step happens |
| Cleanse N | Remove N Burn and N Poison from yourself |
| Empower N | Add N to the Damage, Shield, Heal, Burn and Poison of your next item that acts. The next item uses it up even if it has none of those effects |

## Tiers

Bronze ×1, Silver ×1.5, Gold ×2, Diamond ×2.5, rounded down. Tiers scale Damage, Shield, Heal, Burn, Poison, Cleanse and Empower. Stun, Seal and Haste are counts and don't scale.

## Determinism

The sim uses integers only, with no randomness, no clock and no scene tree. The same two fighters always produce the same `FightLog`, on every platform. `tests/test_determinism.gd` checks this against a golden digest, and CI re-checks that digest on Linux.

## First balance read (v0 numbers, Dec 1 2026)

These come from the four preset matchups in the combat sandbox, all fighters at 50 HP and Bronze tier:

| Matchup | Winner | Beats | Note |
| --- | --- | --- | --- |
| Burn vs Shields | Burn | 17 | Burn dealt 77 of its 83 damage |
| Poison vs Shields | Poison | 29 | |
| Burn vs Poison | Burn | 14 | |
| Haste + Seal vs Burn | Burn | 23 | |

Burn is far too strong. Bellows before Inferno Staff makes a 6-stack Burn worth 21 damage. Shields lose to both other archetypes, though the intended triangle has Shields beating Burn. Fights also run shorter than the 30+ beats the playback is paced for. Week 2's balance harness should tune toward the triangle Shields > Burn > Poison > Shields.
