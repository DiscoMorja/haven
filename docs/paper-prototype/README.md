# Paper prototype: action loop vs. rank formation

This is gate **G0** from the [slice plan](../vertical-slice.md#m0--foundations-and-combat-gate-week-1). Play both combat models by hand and decide D1 and D2 before building more on the loop. It takes about 2 hours with 3–4 people: two players and a facilitator who calls the beats.

## What you need

- [cards.html](cards.html), printed at 100% on A4: 2 copies of each of the 14 items, plus fighter trackers. To regenerate it after changing items, run `godot --headless --path . -s res://tools/export_cards.gd`.
- Two coins as cursors, a pencil, and tokens or dice to count stacks. Dice are counters only, never rolled.

## Setup (both models)

1. Lay every card face up. That's the market.
2. Players take turns picking one card until each has **8 slots** of items. A card's size counts against the 8.
3. Each player tells the other two keywords about their build:
   - **Archetype:** the archetype with the most slots.
   - **Shape:** *One big piece* if the build has a 3-slot card, otherwise *Lean* with 3 or fewer cards, *Heavy* with 5 or more, or *Mixed*.
4. Both players arrange their cards in secret, then reveal together.
5. Each fighter starts at **50 HP**.

## Model A: action loop

Lay the cards in a row, left to right, in the order you chose. Put the coin just before the first card. After the last card, the coin goes back to the first. The full rules are in [combat-rules.md](../combat-rules.md). In short, the facilitator calls each beat, and both players:

1. Move their coin one slot. A stunned coin stays put. A hasted coin may move a second slot, but stops on any black "acts" slot.
2. If the coin landed on a black slot, that card acts. If you're Sealed, it fizzles instead.
3. Resolve in this order: Shield, Heal and Cleanse; then Damage; then statuses; then Burn ticks (stacks, then −1). Poison ticks when your coin starts a new lap.
4. From beat 30, both lose 1, then 2, then 3 HP… (fatigue).
5. Anyone at 0 HP loses. Both at 0 HP is a draw.

## Model B: rank formation

Use the same cards and the same 8 slots, but split them into three **ranks**: Front, Middle and Back. Each rank gets its own row and its own coin.

- **HP is split** across the ranks: Front 20, Middle 15, Back 15.
- **One rank takes a turn each beat**, cycling Front → Middle → Back. On its turn, that rank's coin moves one slot along its own row (wrapping at the end), and the card acts on its black slot as in model A. The total action rate matches the loop, so the HP numbers still work.
- **Position decides who gets hit.** Damage, Burn, Poison, Stun and Seal hit the enemy's front-most standing rank. Your Shield and Heal go to your front-most standing rank.
- A rank at 0 HP is out, and its turns are skipped. You lose when all three are out.
- Stun skips the enemy's next rank turn. Haste gives your next rank turn a second step. Poison ticks when the poisoned rank's row wraps.

## Running the session

Play 3 fights per model with the same players, swapping who goes first. After each fight, **before anyone discusses it**, the facilitator writes down:

| Fight | Model | Beats | Winner | Loser's one-line "why I lost" | Would the loser change order or ranks? | Minutes |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | | | | | | |

After all six fights, ask:

1. In which model did your arrangement feel like a real decision?
2. Did the two keywords change how you arranged? How?
3. Which model felt more like The Bazaar or Backpack Battles, and why?
4. Which one would you rather watch play out on screen?

## Deciding

Choose the model where losers' "why" answers are more **specific** ("your Seal hit my Inferno Staff twice") and where players spent longer **arranging**. If they're close, keep the action loop: it needs less art, and one ghost stays one person. Record the result in the GDD [decision log](../gdd.md#decision-log) as D1 and D2 Accepted or Rejected.
