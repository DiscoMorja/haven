class_name DemoFights
extends RefCounted
## Preset matchups for the greybox combat view. Each one shows off a different mechanic.


## Returns [[label, FighterSpec a, FighterSpec b], ...]
static func matchups(db: ItemDB) -> Array:
	var i := func(id: String) -> ItemDef: return db.get_item(StringName(id))
	var pyromancer := func() -> FighterSpec:
		return FighterSpec.new("Pyromancer", 50) \
			.add(i.call("ember_dart")).add(i.call("bellows")).add(i.call("inferno_staff")).add(i.call("fire_flask"))
	var knight := func() -> FighterSpec:
		return FighterSpec.new("Knight", 50) \
			.add(i.call("buckler")).add(i.call("shield_bash")).add(i.call("tower_shield")).add(i.call("iron_sword"))
	var plague := func() -> FighterSpec:
		return FighterSpec.new("Plague Doctor", 50) \
			.add(i.call("venom_vial")).add(i.call("plague_blade")).add(i.call("healing_salve")).add(i.call("venom_vial"))
	var captain := func() -> FighterSpec:
		return FighterSpec.new("Captain", 50) \
			.add(i.call("swift_boots")).add(i.call("crossbow_hireling")).add(i.call("ward_sigil")).add(i.call("buckler"))
	return [
		["Burn vs Shields", pyromancer.call(), knight.call()],
		["Poison vs Shields", plague.call(), knight.call()],
		["Burn vs Poison", pyromancer.call(), plague.call()],
		["Haste + Seal vs Burn", captain.call(), pyromancer.call()],
	]


## Two random loadouts at a given loop capacity. Same seed, same fight.
static func random(db: ItemDB, seed_value: int, capacity: int = 8) -> Array:
	var rng := DetRng.new(seed_value)
	var pool := db.all()
	return [
		"Random #%d" % seed_value,
		RandomLoadout.make(rng, pool, capacity, "Recruit A", 50),
		RandomLoadout.make(rng, pool, capacity, "Recruit B", 50),
	]
