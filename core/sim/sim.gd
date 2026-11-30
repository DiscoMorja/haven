@tool
class_name Sim
extends RefCounted
## Deterministic combat. A pure function: integers only, no RNG, no clock, no scene tree.
## Same specs and rules in, same FightLog out, on every platform. Rules: docs/combat-rules.md


class Fighter:
	var spec: FighterSpec
	var hp: int
	var shield := 0
	var burn := 0
	var poison := 0
	var stun := 0
	var seal := 0
	var haste := 0
	var empower := 0
	var cursor := -1
	var wrapped := false
	## Lap position -> loop entry index, or -1 for an idle beat.
	var layout: PackedInt32Array
	## Lap position -> the entry that acts there (its last slot), or -1.
	var ends: PackedInt32Array


## Each item takes `size` consecutive positions. Short loops are padded with idle beats.
static func layout_for(spec: FighterSpec, min_lap: int) -> PackedInt32Array:
	var layout := PackedInt32Array()
	for i in spec.loop.size():
		for _slot in spec.loop[i].item.size:
			layout.append(i)
	while layout.size() < min_lap:
		layout.append(-1)
	return layout


static func simulate(a: FighterSpec, b: FighterSpec, rules: SimRules = null) -> FightLog:
	if rules == null:
		rules = SimRules.new()
	var out := FightLog.new()
	var f: Array[Fighter] = [_make(a, rules), _make(b, rules)]
	out.layouts = [f[0].layout, f[1].layout]
	var rec := rules.record_log

	for beat in range(1, rules.max_beats + 1):
		out.beats = beat
		# 1. Cursors advance.
		var acting := PackedInt32Array([_advance(f[0], 0, beat, out, rec), _advance(f[1], 1, beat, out, rec)])
		# 2. Items act. Their effects resolve in the phases below, so neither side ever acts first.
		var intents: Array = [[], []]
		for s in 2:
			if acting[s] >= 0:
				intents[s] = _act(f[s], s, acting[s], beat, out, rec)
		# 3. Shield, heal and cleanse.
		for s in 2:
			_apply_self(f[s], s, intents[s], beat, out, rec)
		# 4. Damage, into Shield first.
		for s in 2:
			_apply_damage(f[s], f[1 - s], s, intents[s], beat, out, rec)
		# 5. Statuses.
		for s in 2:
			_apply_statuses(f[s], f[1 - s], s, intents[s], beat, out, rec)
		# 6. Burn ticks every beat. Poison ticks when the poisoned fighter's lap restarts.
		for s in 2:
			_tick(f[s], s, beat, out, rec)
		# 7. Fatigue, which ignores Shield.
		if beat >= rules.fatigue_start:
			var amount := beat - rules.fatigue_start + 1
			for s in 2:
				f[s].hp -= amount
				if rec:
					out.events.append({"beat": beat, "type": "fatigue", "side": s, "amount": amount, "hp": f[s].hp})
		if rec:
			for s in 2:
				_record_state(f[s], s, beat, out)
		# 8. Death check. Both down on the same beat is a draw.
		var a_down := f[0].hp <= 0
		var b_down := f[1].hp <= 0
		if a_down or b_down:
			if a_down and b_down:
				out.winner = FightLog.DRAW
			else:
				out.winner = 1 if a_down else 0
			break

	out.final_hp = PackedInt32Array([f[0].hp, f[1].hp])
	if rec:
		out.events.append({"beat": out.beats, "type": "end", "winner": out.winner})
	return out


static func _make(spec: FighterSpec, rules: SimRules) -> Fighter:
	var f := Fighter.new()
	f.spec = spec
	f.hp = spec.max_hp
	f.layout = layout_for(spec, rules.min_lap)
	f.ends = PackedInt32Array()
	f.ends.resize(f.layout.size())
	for p in f.layout.size():
		var entry := f.layout[p]
		var is_last := entry >= 0 and (p + 1 == f.layout.size() or f.layout[p + 1] != entry)
		f.ends[p] = entry if is_last else -1
	return f


## Returns the entry that acts this beat, or -1.
static func _advance(f: Fighter, s: int, beat: int, out: FightLog, rec: bool) -> int:
	f.wrapped = false
	if f.stun > 0:
		f.stun -= 1
		if rec:
			out.events.append({"beat": beat, "type": "stunned", "side": s})
		return -1
	# Haste lets the cursor take a second step, but it always stops on an item that acts,
	# so Haste skips charging slots and idle beats, never an action.
	var steps := 2 if f.haste > 0 else 1
	var moved := 0
	var acting := -1
	while moved < steps:
		f.cursor += 1
		if f.cursor >= f.layout.size():
			f.cursor = 0
			f.wrapped = true
		moved += 1
		acting = f.ends[f.cursor]
		if acting >= 0:
			break
	var hasted := moved == 2
	if hasted:
		f.haste -= 1
	if rec:
		out.events.append({"beat": beat, "type": "advance", "side": s, "pos": f.cursor, "wrapped": f.wrapped, "hasted": hasted})
	return acting


## Returns intents: [kind, amount, entry] for each effect.
static func _act(f: Fighter, s: int, entry_index: int, beat: int, out: FightLog, rec: bool) -> Array:
	var entry := f.spec.loop[entry_index]
	var item := entry.item
	if f.seal > 0:
		f.seal -= 1
		if rec:
			out.events.append({"beat": beat, "type": "fizzle", "side": s, "entry": entry_index, "item": String(item.id)})
		return []
	if rec:
		out.events.append({"beat": beat, "type": "act", "side": s, "entry": entry_index, "item": String(item.id)})
	var bonus := f.empower
	f.empower = 0
	var intents: Array = []
	for e in item.effects:
		var amount := item.amount_at(e, entry.tier)
		if e.kind in EffectDef.EMPOWERABLE:
			amount += bonus
		intents.append([e.kind, amount, entry_index])
	return intents


static func _apply_self(f: Fighter, s: int, intents: Array, beat: int, out: FightLog, rec: bool) -> void:
	for it in intents:
		var amount: int = it[1]
		var entry: int = it[2]
		match it[0]:
			EffectDef.Kind.SHIELD:
				f.shield += amount
				if rec:
					out.events.append({"beat": beat, "type": "shield", "side": s, "entry": entry, "item": _item_id(f, entry), "amount": amount, "shield": f.shield})
			EffectDef.Kind.HEAL:
				var healed := clampi(amount, 0, maxi(0, f.spec.max_hp - f.hp))
				f.hp += healed
				if rec:
					out.events.append({"beat": beat, "type": "heal", "side": s, "entry": entry, "item": _item_id(f, entry), "amount": healed, "hp": f.hp})
			EffectDef.Kind.CLEANSE:
				f.burn = maxi(0, f.burn - amount)
				f.poison = maxi(0, f.poison - amount)
				if rec:
					out.events.append({"beat": beat, "type": "cleanse", "side": s, "entry": entry, "item": _item_id(f, entry), "burn": f.burn, "poison": f.poison})


static func _apply_damage(f: Fighter, target: Fighter, s: int, intents: Array, beat: int, out: FightLog, rec: bool) -> void:
	for it in intents:
		if it[0] != EffectDef.Kind.DAMAGE:
			continue
		var amount: int = it[1]
		var absorbed := mini(target.shield, amount)
		target.shield -= absorbed
		target.hp -= amount - absorbed
		if rec:
			out.events.append({"beat": beat, "type": "damage", "side": 1 - s, "src": s, "entry": it[2], "item": _item_id(f, it[2]), "amount": amount, "absorbed": absorbed, "hp": target.hp, "shield": target.shield})


static func _apply_statuses(f: Fighter, target: Fighter, s: int, intents: Array, beat: int, out: FightLog, rec: bool) -> void:
	for it in intents:
		var amount: int = it[1]
		var on := target
		var status := ""
		match it[0]:
			EffectDef.Kind.BURN:
				target.burn += amount
				status = "burn"
			EffectDef.Kind.POISON:
				target.poison += amount
				status = "poison"
			EffectDef.Kind.STUN:
				target.stun += amount
				status = "stun"
			EffectDef.Kind.SEAL:
				target.seal += amount
				status = "seal"
			EffectDef.Kind.HASTE:
				f.haste += amount
				on = f
				status = "haste"
			EffectDef.Kind.EMPOWER:
				f.empower += amount
				on = f
				status = "empower"
			_:
				continue
		if rec:
			var side := s if on == f else 1 - s
			out.events.append({"beat": beat, "type": "status", "side": side, "src": s, "entry": it[2], "item": _item_id(f, it[2]), "status": status, "amount": amount, "stacks": _stacks(on, status)})


static func _tick(f: Fighter, s: int, beat: int, out: FightLog, rec: bool) -> void:
	if f.burn > 0:
		var amount := f.burn
		var absorbed := mini(f.shield, amount)
		f.shield -= absorbed
		f.hp -= amount - absorbed
		f.burn -= 1
		if rec:
			out.events.append({"beat": beat, "type": "tick", "side": s, "status": "burn", "amount": amount, "absorbed": absorbed, "hp": f.hp, "shield": f.shield})
	if f.wrapped and f.poison > 0:
		f.hp -= f.poison
		if rec:
			out.events.append({"beat": beat, "type": "tick", "side": s, "status": "poison", "amount": f.poison, "absorbed": 0, "hp": f.hp, "shield": f.shield})


static func _record_state(f: Fighter, s: int, beat: int, out: FightLog) -> void:
	out.events.append({
		"beat": beat, "type": "state", "side": s, "hp": f.hp, "shield": f.shield,
		"burn": f.burn, "poison": f.poison, "stun": f.stun, "seal": f.seal,
		"haste": f.haste, "empower": f.empower,
	})


static func _stacks(f: Fighter, status: String) -> int:
	match status:
		"burn": return f.burn
		"poison": return f.poison
		"stun": return f.stun
		"seal": return f.seal
		"haste": return f.haste
		"empower": return f.empower
	return 0


static func _item_id(f: Fighter, entry: int) -> String:
	return String(f.spec.loop[entry].item.id)
