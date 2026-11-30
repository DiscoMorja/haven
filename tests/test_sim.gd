@tool
extends McpTestSuite
## Rules of the action loop, one mechanic per test. Items are built in code so content
## tweaks in data/items never break these.

const K := EffectDef.Kind


func suite_name() -> String:
	return "sim"


# ----- helpers -----

static func _item(id: String, size: int, effects: Array) -> ItemDef:
	var item := ItemDef.new()
	item.id = StringName(id)
	item.display_name = id
	item.size = size
	var typed: Array[EffectDef] = []
	for e in effects:
		typed.append(e)
	item.effects = typed
	return item


static func _fx(kind: EffectDef.Kind, amount: int) -> EffectDef:
	return EffectDef.make(kind, amount)


## A rules set with fatigue pushed out of the way, for testing one mechanic.
static func _rules(max_beats: int) -> SimRules:
	var r := SimRules.new()
	r.fatigue_start = 1000
	r.max_beats = max_beats
	return r


static func _beats_of(fight: FightLog, type: String, side: int, extra: Dictionary = {}) -> Array:
	var out := []
	for ev in fight.events:
		if ev["type"] != type or ev.get("side") != side:
			continue
		var ok := true
		for key in extra:
			if ev.get(key) != extra[key]:
				ok = false
		if ok:
			out.append(ev["beat"])
	return out


static func _dummy(hp: int = 100) -> FighterSpec:
	return FighterSpec.new("dummy", hp)


# ----- loop shape -----

func test_layout_pads_short_loops_with_idle_beats() -> void:
	var spec := FighterSpec.new().add(_item("a", 1, [_fx(K.DAMAGE, 1)]))
	assert_eq(Sim.layout_for(spec, 4), PackedInt32Array([0, -1, -1, -1]))
	spec.add(_item("b", 3, [_fx(K.DAMAGE, 1)]))
	spec.add(_item("c", 2, [_fx(K.DAMAGE, 1)]))
	assert_eq(Sim.layout_for(spec, 4), PackedInt32Array([0, 1, 1, 1, 2, 2]))


func test_item_acts_on_its_last_slot_once_per_lap() -> void:
	var a := FighterSpec.new("a").add(_item("big", 3, [_fx(K.DAMAGE, 1)]))
	var fight := Sim.simulate(a, _dummy(), _rules(8))
	# Lap is 4 (3 slots + 1 idle): acts at beats 3 and 7.
	assert_eq(_beats_of(fight, "act", 0), [3, 7])


func test_at_most_one_action_per_side_per_beat() -> void:
	var rng := DetRng.new(7)
	var pool: Array[ItemDef] = [
		_item("a", 1, [_fx(K.DAMAGE, 2)]), _item("b", 2, [_fx(K.SHIELD, 3)]),
		_item("c", 1, [_fx(K.HASTE, 2)]), _item("d", 3, [_fx(K.BURN, 3)]),
	]
	for i in 50:
		var fight := Sim.simulate(RandomLoadout.make(rng, pool, 8), RandomLoadout.make(rng, pool, 8))
		var seen := {}
		for ev in fight.events:
			if ev["type"] == "act" or ev["type"] == "fizzle":
				var key := "%d:%d" % [ev["beat"], ev["side"]]
				assert_false(seen.has(key), "two actions on one beat: " + key)
				seen[key] = true


# ----- simultaneity -----

func test_simultaneous_knockout_is_a_draw() -> void:
	var hit := _item("hit", 1, [_fx(K.DAMAGE, 10)])
	var fight := Sim.simulate(FighterSpec.new("a", 10).add(hit), FighterSpec.new("b", 10).add(hit))
	assert_eq(fight.winner, FightLog.DRAW)
	assert_eq(fight.beats, 1)


func test_shield_lands_before_damage_on_the_same_beat() -> void:
	var a := FighterSpec.new("a", 10).add(_item("shield", 1, [_fx(K.SHIELD, 5)]))
	var b := FighterSpec.new("b", 10).add(_item("hit", 1, [_fx(K.DAMAGE, 5)]))
	var fight := Sim.simulate(a, b, _rules(1))
	assert_eq(fight.final_hp[0], 10)


# ----- statuses -----

func test_burn_ticks_every_beat_and_decays() -> void:
	var a := FighterSpec.new("a").add(_item("burn", 1, [_fx(K.BURN, 3)]))
	var fight := Sim.simulate(a, _dummy(100), _rules(4))
	# 3 + 2 + 1, then nothing until the next application at beat 5.
	assert_eq(fight.final_hp[1], 94)
	assert_eq(_beats_of(fight, "tick", 1), [1, 2, 3])


func test_shield_absorbs_burn() -> void:
	var a := FighterSpec.new("a").add(_item("burn", 1, [_fx(K.BURN, 3)]))
	var b := FighterSpec.new("b", 100).add(_item("shield", 1, [_fx(K.SHIELD, 4)]))
	var fight := Sim.simulate(a, b, _rules(4))
	# Shield 4 soaks 3 then 1 of the 2; one more point lands, then 1.
	assert_eq(fight.final_hp[1], 98)


func test_poison_ticks_when_the_victims_lap_restarts() -> void:
	var a := FighterSpec.new("a").add(_item("poison", 1, [_fx(K.POISON, 2)]))
	var fight := Sim.simulate(a, _dummy(100), _rules(9))
	var wraps := _beats_of(fight, "advance", 1, {"wrapped": true})
	assert_eq(wraps, [5, 9])
	assert_eq(_beats_of(fight, "tick", 1, {"status": "poison"}), wraps)
	# Beat 5: 2 + 2 stacks. Beat 9: 6 stacks.
	assert_eq(fight.final_hp[1], 100 - 4 - 6)


func test_poison_ignores_shield() -> void:
	var a := FighterSpec.new("a").add(_item("poison", 1, [_fx(K.POISON, 3)]))
	var b := FighterSpec.new("b", 100).add(_item("shield", 1, [_fx(K.SHIELD, 50)]))
	var fight := Sim.simulate(a, b, _rules(5))
	assert_eq(fight.final_hp[1], 94)


func test_stun_costs_the_victim_a_beat() -> void:
	var a := FighterSpec.new("a").add(_item("hit", 1, [_fx(K.DAMAGE, 1)]))
	var b := FighterSpec.new("b").add(_item("stun", 1, [_fx(K.STUN, 1)]))
	var fight := Sim.simulate(a, b, _rules(8))
	assert_eq(_beats_of(fight, "stunned", 0), [2, 6])
	# Unstunned it would act at 1 and 5.
	assert_eq(_beats_of(fight, "act", 0), [1, 7])


func test_seal_makes_the_next_item_fizzle() -> void:
	var a := FighterSpec.new("a").add(_item("hit", 2, [_fx(K.DAMAGE, 5)]))
	var b := FighterSpec.new("b", 100).add(_item("seal", 1, [_fx(K.SEAL, 1)]))
	var fight := Sim.simulate(a, b, _rules(8))
	assert_eq(_beats_of(fight, "fizzle", 0), [2, 6])
	assert_eq(_beats_of(fight, "damage", 1), [])


func test_haste_skips_charging_slots_but_never_an_action() -> void:
	var a := FighterSpec.new("a") \
		.add(_item("haste", 1, [_fx(K.HASTE, 2)])) \
		.add(_item("big", 3, [_fx(K.DAMAGE, 1)]))
	var fight := Sim.simulate(a, _dummy(), _rules(6))
	# Without haste the big item acts at 4 and 8.
	assert_eq(_beats_of(fight, "act", 0, {"item": "big"}), [3, 6])
	assert_eq(_beats_of(fight, "act", 0, {"item": "haste"}), [1, 4])


func test_empower_adds_to_the_next_item_only() -> void:
	var a := FighterSpec.new("a") \
		.add(_item("bellows", 1, [_fx(K.EMPOWER, 3)])) \
		.add(_item("hit1", 1, [_fx(K.DAMAGE, 2)])) \
		.add(_item("hit2", 1, [_fx(K.DAMAGE, 2)]))
	var fight := Sim.simulate(a, _dummy(), _rules(3))
	var amounts := []
	for ev in fight.events:
		if ev["type"] == "damage":
			amounts.append(ev["amount"])
	assert_eq(amounts, [5, 2])


func test_cleanse_removes_burn() -> void:
	var a := FighterSpec.new("a", 100) \
		.add(_item("hit", 1, [_fx(K.DAMAGE, 1)])) \
		.add(_item("cleanse", 1, [_fx(K.CLEANSE, 10)]))
	var b := FighterSpec.new("b").add(_item("burn", 1, [_fx(K.BURN, 5)]))
	var fight := Sim.simulate(a, b, _rules(4))
	# Burn lands and ticks on beat 1, then the cleanse on beat 2 clears it.
	assert_eq(_beats_of(fight, "tick", 0), [1])


func test_heal_is_capped_at_max_hp() -> void:
	var a := FighterSpec.new("a", 20).add(_item("heal", 1, [_fx(K.HEAL, 10)]))
	var b := FighterSpec.new("b").add(_item("hit", 1, [_fx(K.DAMAGE, 3)]))
	var fight := Sim.simulate(a, b, _rules(5))
	var healed := []
	for ev in fight.events:
		if ev["type"] == "heal":
			healed.append(ev["amount"])
	assert_eq(healed, [0, 3])
	assert_eq(fight.final_hp[0], 17)


# ----- ending -----

func test_fatigue_ends_stalemates() -> void:
	var wall := _item("wall", 1, [_fx(K.SHIELD, 5)])
	var fight := Sim.simulate(FighterSpec.new("a", 30).add(wall), FighterSpec.new("b", 30).add(wall))
	assert_true(fight.beats < SimRules.new().max_beats, "fight should end by fatigue")
	assert_eq(fight.winner, FightLog.DRAW, "mirror match should draw")
	assert_eq(_beats_of(fight, "fatigue", 0)[0], 30)


func test_recording_off_gives_the_same_result() -> void:
	var rng := DetRng.new(99)
	var pool: Array[ItemDef] = [
		_item("a", 1, [_fx(K.DAMAGE, 2)]), _item("b", 2, [_fx(K.SHIELD, 5), _fx(K.STUN, 1)]),
		_item("c", 1, [_fx(K.POISON, 1)]), _item("d", 3, [_fx(K.BURN, 4)]),
	]
	var quiet := SimRules.new()
	quiet.record_log = false
	for i in 30:
		var x := RandomLoadout.make(rng, pool, 9)
		var y := RandomLoadout.make(rng, pool, 9)
		var loud := Sim.simulate(x, y)
		var silent := Sim.simulate(x, y, quiet)
		assert_eq(silent.winner, loud.winner)
		assert_eq(silent.beats, loud.beats)
		assert_eq(silent.final_hp, loud.final_hp)
		assert_true(silent.events.is_empty())


# ----- data plumbing -----

func test_tier_scaling_is_integer_and_skips_counts() -> void:
	assert_eq([ItemDef.scale_for_tier(4, 0), ItemDef.scale_for_tier(4, 1), ItemDef.scale_for_tier(4, 2), ItemDef.scale_for_tier(4, 3)], [4, 6, 8, 10])
	assert_eq(ItemDef.scale_for_tier(1, 1), 1)
	var bash := _item("bash", 2, [_fx(K.DAMAGE, 4), _fx(K.STUN, 1)])
	assert_eq(bash.amount_at(bash.effects[0], ItemDef.Tier.GOLD), 8)
	assert_eq(bash.amount_at(bash.effects[1], ItemDef.Tier.GOLD), 1)


func test_fighter_spec_round_trips_through_a_dict() -> void:
	var db := ItemDB.new()
	db.add(_item("sword", 2, [_fx(K.DAMAGE, 6)]))
	db.add(_item("buckler", 1, [_fx(K.SHIELD, 4)]))
	var spec := FighterSpec.new("Brann", 55).add(db.get_item(&"sword"), ItemDef.Tier.SILVER).add(db.get_item(&"buckler"))
	var copy := FighterSpec.from_dict(spec.to_dict(), db)
	assert_eq(copy.to_dict(), spec.to_dict())


func test_damage_by_source_credits_the_attacker() -> void:
	var a := FighterSpec.new("a").add(_item("sword", 1, [_fx(K.DAMAGE, 4)])).add(_item("brand", 1, [_fx(K.BURN, 2)]))
	var fight := Sim.simulate(a, _dummy(), _rules(3))
	var dealt := fight.damage_by_source()
	assert_eq(dealt[0], {"sword": 4, "burn": 3})
	assert_eq(dealt[1], {})
