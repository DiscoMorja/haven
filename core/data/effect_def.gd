@tool
class_name EffectDef
extends Resource
## One thing an item does when it acts. Amounts are integers at Bronze tier.

enum Kind { DAMAGE, SHIELD, HEAL, BURN, POISON, STUN, SEAL, HASTE, CLEANSE, EMPOWER }

## Kinds whose amount grows with item tier. Stun, Seal and Haste are counts and don't.
const TIER_SCALED: Array[Kind] = [
	Kind.DAMAGE, Kind.SHIELD, Kind.HEAL, Kind.BURN, Kind.POISON, Kind.CLEANSE, Kind.EMPOWER,
]
## Kinds that Empower adds to.
const EMPOWERABLE: Array[Kind] = [Kind.DAMAGE, Kind.SHIELD, Kind.HEAL, Kind.BURN, Kind.POISON]
## Kinds that land on the acting fighter. Everything else lands on the opponent.
const TARGETS_SELF: Array[Kind] = [Kind.SHIELD, Kind.HEAL, Kind.HASTE, Kind.CLEANSE, Kind.EMPOWER]

@export var kind: Kind = Kind.DAMAGE
@export var amount: int = 1


static func make(p_kind: Kind, p_amount: int) -> EffectDef:
	var e := EffectDef.new()
	e.kind = p_kind
	e.amount = p_amount
	return e


static func kind_name(k: Kind) -> String:
	return String(Kind.keys()[k]).to_lower()


func describe(amount_at_tier: int) -> String:
	var n := amount_at_tier
	match kind:
		Kind.DAMAGE: return "Deal %d damage." % n
		Kind.SHIELD: return "Gain %d Shield." % n
		Kind.HEAL: return "Heal %d." % n
		Kind.BURN: return "Apply %d Burn." % n
		Kind.POISON: return "Apply %d Poison." % n
		Kind.STUN: return "Stun %d." % n
		Kind.SEAL: return "Seal %d." % n if n > 1 else "Seal."
		Kind.HASTE: return "Gain %d Haste." % n
		Kind.CLEANSE: return "Cleanse %d." % n
		Kind.EMPOWER: return "Your next item gets +%d." % n
	return "?"


## Compact form for small item squares, e.g. "3 dmg" or "next +2".
func describe_short(amount_at_tier: int) -> String:
	var n := amount_at_tier
	match kind:
		Kind.DAMAGE: return "%d dmg" % n
		Kind.SHIELD: return "+%d shield" % n
		Kind.HEAL: return "+%d hp" % n
		Kind.BURN: return "%d burn" % n
		Kind.POISON: return "%d poison" % n
		Kind.STUN: return "stun %d" % n
		Kind.SEAL: return "seal %d" % n if n > 1 else "seal"
		Kind.HASTE: return "+%d haste" % n
		Kind.CLEANSE: return "cleanse %d" % n
		Kind.EMPOWER: return "next +%d" % n
	return "?"
