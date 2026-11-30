@tool
class_name ItemDef
extends Resource
## An item as authored. Run state (tier, enchantment) lives on the loop entry, not here.

enum Tier { BRONZE, SILVER, GOLD, DIAMOND }

const ARCHETYPES: Array[StringName] = [&"burn", &"shields", &"poison", &"neutral"]

## Stable id. Saves, snapshots and listings refer to items by this, never by path.
@export var id: StringName
@export var display_name: String
@export_range(1, 3) var size: int = 1
@export var archetype: StringName = &"neutral"
@export var effects: Array[EffectDef] = []
## "hireling", "relic"
@export var flags: PackedStringArray = []


## +50% per tier above Bronze, rounded down. Integer math only.
static func scale_for_tier(amount: int, tier: int) -> int:
	@warning_ignore("integer_division")
	return amount * (2 + tier) / 2


static func tier_name(tier: int) -> String:
	return String(Tier.keys()[tier]).capitalize()


func amount_at(effect: EffectDef, tier: int) -> int:
	if effect.kind in EffectDef.TIER_SCALED:
		return scale_for_tier(effect.amount, tier)
	return effect.amount


## Rules text generated from effects, so cards and tooltips can't drift from data.
func describe(tier: int = Tier.BRONZE) -> String:
	var parts: PackedStringArray = []
	for e in effects:
		parts.append(e.describe(amount_at(e, tier)))
	return " ".join(parts)


## One short line per effect, for item squares.
func describe_short(tier: int = Tier.BRONZE) -> String:
	var lines: PackedStringArray = []
	for e in effects:
		lines.append(e.describe_short(amount_at(e, tier)))
	return "\n".join(lines)


func has_flag(flag: String) -> bool:
	return flag in flags


func validate() -> PackedStringArray:
	var errors: PackedStringArray = []
	if String(id).is_empty():
		errors.append("missing id")
	if display_name.is_empty():
		errors.append("%s: missing display_name" % id)
	if size < 1 or size > 3:
		errors.append("%s: size %d outside 1-3" % [id, size])
	if not archetype in ARCHETYPES:
		errors.append("%s: unknown archetype '%s'" % [id, archetype])
	if effects.is_empty():
		errors.append("%s: no effects" % id)
	for e in effects:
		if e == null:
			errors.append("%s: null effect" % id)
		elif e.amount <= 0:
			errors.append("%s: effect %s has amount %d" % [id, EffectDef.kind_name(e.kind), e.amount])
	return errors
