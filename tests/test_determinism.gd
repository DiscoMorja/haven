@tool
extends McpTestSuite
## T1 from the slice plan: the sim is deterministic across runs and platforms, and cheap.
##
## The golden digests below were produced on Windows. CI checks them on Linux, which is the
## cross-platform half of the test. They only change when sim rules or DetRng change on
## purpose: if so, update them from the failure message and say why in the commit.

const K := EffectDef.Kind

const GOLDEN_FIGHTS := 10000
const GOLDEN_SEED := 20261201
const GOLDEN_DIGEST := "448de0ec10ff211e9f70e18415febcbd7af0903be9d3a3477181716c6c10f0b4"
## First five values of DetRng.new(42).
const GOLDEN_RNG: Array[int] = [393943494, 4232027911, 4096812520, 3912117358, 3101474271]

const PERF_FIGHTS := 2000
const PERF_BUDGET_USEC := 1000


func suite_name() -> String:
	return "determinism"


## A fixed item set, independent of data/items, covering every effect kind.
static func _fixture_pool() -> Array[ItemDef]:
	var defs := [
		["jab", 1, [[K.DAMAGE, 3]]],
		["cleaver", 2, [[K.DAMAGE, 6]]],
		["maul", 3, [[K.DAMAGE, 8], [K.STUN, 1]]],
		["ember", 1, [[K.BURN, 2]]],
		["pyre", 3, [[K.BURN, 4]]],
		["buckler", 1, [[K.SHIELD, 4]]],
		["wall", 2, [[K.SHIELD, 9]]],
		["venom", 1, [[K.POISON, 1]]],
		["fang", 2, [[K.DAMAGE, 2], [K.POISON, 2]]],
		["salve", 1, [[K.HEAL, 3], [K.CLEANSE, 2]]],
		["sigil", 1, [[K.SEAL, 1]]],
		["boots", 1, [[K.HASTE, 2]]],
		["bellows", 1, [[K.EMPOWER, 2]]],
	]
	var pool: Array[ItemDef] = []
	for d in defs:
		var item := ItemDef.new()
		item.id = StringName(d[0])
		item.display_name = d[0]
		item.size = d[1]
		var fx: Array[EffectDef] = []
		for e in d[2]:
			fx.append(EffectDef.make(e[0], e[1]))
		item.effects = fx
		pool.append(item)
	return pool


static func _random_pair(rng: DetRng, pool: Array[ItemDef]) -> Array[FighterSpec]:
	var capacity := rng.range_int(4, 12)
	var a := RandomLoadout.make(rng, pool, capacity, "a", rng.range_int(30, 80))
	var b := RandomLoadout.make(rng, pool, capacity, "b", rng.range_int(30, 80))
	for spec in [a, b]:
		for e in spec.loop:
			e.tier = rng.below(4)
	return [a, b]


static func _golden_digest() -> String:
	var rng := DetRng.new(GOLDEN_SEED)
	var pool := _fixture_pool()
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	for i in GOLDEN_FIGHTS:
		var pair := _random_pair(rng, pool)
		ctx.update(Sim.simulate(pair[0], pair[1]).digest().to_utf8_buffer())
	return ctx.finish().hex_encode()


func test_same_fight_same_log() -> void:
	var rng := DetRng.new(5)
	var pool := _fixture_pool()
	for i in 50:
		var pair := _random_pair(rng, pool)
		assert_eq(Sim.simulate(pair[0], pair[1]).digest(), Sim.simulate(pair[0], pair[1]).digest())


func test_det_rng_matches_golden() -> void:
	var rng := DetRng.new(42)
	var values: Array[int] = []
	for i in 5:
		values.append(rng.next_u32())
	assert_eq(values, GOLDEN_RNG, "DetRng changed. New golden: %s" % str(values))


func test_golden_digest_over_many_fights() -> void:
	var digest := _golden_digest()
	assert_eq(digest, GOLDEN_DIGEST, "Sim output changed. If intended, set GOLDEN_DIGEST = \"%s\"" % digest)


func test_sim_is_fast_enough() -> void:
	var rng := DetRng.new(11)
	var pool := _fixture_pool()
	var quiet := SimRules.new()
	quiet.record_log = false
	var times := PackedInt64Array()
	var logged := PackedInt64Array()
	var total_beats := 0
	for i in PERF_FIGHTS:
		var pair := _random_pair(rng, pool)
		var t0 := Time.get_ticks_usec()
		var fight := Sim.simulate(pair[0], pair[1], quiet)
		var t1 := Time.get_ticks_usec()
		Sim.simulate(pair[0], pair[1])
		var t2 := Time.get_ticks_usec()
		times.append(t1 - t0)
		logged.append(t2 - t1)
		total_beats += fight.beats
	times.sort()
	logged.sort()
	var median := times[times.size() / 2]
	print("sim perf: median %d us (no log), %d us (with log), p95 %d us, avg %.1f beats" % [
		median, logged[logged.size() / 2], times[int(times.size() * 0.95)], float(total_beats) / PERF_FIGHTS])
	assert_true(median < PERF_BUDGET_USEC, "median %d us is over the %d us budget" % [median, PERF_BUDGET_USEC])
