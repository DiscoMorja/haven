@tool
class_name FightLog
extends RefCounted
## The outcome of one fight, as a list of events. Playback and breakdowns read only this.
##
## Every event is a Dictionary with "beat" and "type", plus:
##   advance  side, pos, wrapped, hasted   the cursor moved
##   stunned  side                        the cursor lost this beat
##   act      side, entry, item           an item acted
##   fizzle   side, entry, item           an item was Sealed and did nothing
##   shield   side, entry, amount, shield
##   heal     side, entry, amount, hp
##   cleanse  side, entry, burn, poison   stacks left afterwards
##   damage   side (target), src, entry, amount, absorbed, hp, shield
##   status   side (target), src, entry, status, amount, stacks
##   tick     side, status, amount, absorbed, hp, shield
##   fatigue  side, amount, hp
##   state    side, hp, shield, burn, poison, stun, seal, haste, empower   (end of every beat)
##   end      winner

const DRAW := -1

## 0 = side A won, 1 = side B won, -1 = draw.
var winner: int = DRAW
var beats: int = 0
var final_hp: PackedInt32Array = [0, 0]
## Per side: lap position -> loop entry index, or -1 for an idle beat.
var layouts: Array[PackedInt32Array] = []
var events: Array[Dictionary] = []


## Identical fights give identical digests on every platform. Used by the determinism tests.
func digest() -> String:
	var payload := {"winner": winner, "beats": beats, "final_hp": Array(final_hp), "events": events}
	return JSON.stringify(payload, "", true).sha256_text()


## Events grouped by beat: result[b] holds the events of beat b (index 0 is empty).
func by_beat() -> Array:
	var out: Array = []
	out.resize(beats + 1)
	for i in out.size():
		out[i] = []
	for ev in events:
		out[ev["beat"]].append(ev)
	return out


## Damage each side dealt, keyed by source: an item id, "burn", "poison" or "fatigue".
func damage_by_source() -> Array[Dictionary]:
	var out: Array[Dictionary] = [{}, {}]
	for ev in events:
		match ev["type"]:
			"damage":
				_add(out[ev["src"]], String(ev["item"]), ev["amount"])
			"tick":
				# Status damage is credited to the side that suffers the status's opponent.
				_add(out[1 - ev["side"]], ev["status"], ev["amount"])
			"fatigue":
				_add(out[1 - ev["side"]], "fatigue", ev["amount"])
	return out


static func _add(d: Dictionary, key: String, amount: int) -> void:
	d[key] = d.get(key, 0) + amount
