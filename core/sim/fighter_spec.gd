@tool
class_name FighterSpec
extends RefCounted
## A fighter as the sim sees it: max HP and an ordered loop of items.


class Entry:
	var item: ItemDef
	var tier: int

	func _init(p_item: ItemDef, p_tier: int = ItemDef.Tier.BRONZE) -> void:
		item = p_item
		tier = p_tier


var name: String
var max_hp: int
var loop: Array[Entry] = []


func _init(p_name: String = "", p_max_hp: int = 50) -> void:
	name = p_name
	max_hp = p_max_hp


## Chainable: FighterSpec.new("Brann", 50).add(sword).add(buckler)
func add(item: ItemDef, tier: int = ItemDef.Tier.BRONZE) -> FighterSpec:
	loop.append(Entry.new(item, tier))
	return self


func total_size() -> int:
	var n := 0
	for e in loop:
		n += e.item.size
	return n


## Snapshot form: item ids plus run state, so stats always resolve from current data.
func to_dict() -> Dictionary:
	var entries: Array = []
	for e in loop:
		entries.append({"id": String(e.item.id), "tier": e.tier})
	return {"name": name, "max_hp": max_hp, "loop": entries}


static func from_dict(d: Dictionary, db: ItemDB) -> FighterSpec:
	var spec := FighterSpec.new(d.get("name", ""), int(d.get("max_hp", 50)))
	for e in d.get("loop", []):
		var item := db.get_item(StringName(e["id"]))
		if item == null:
			push_error("FighterSpec.from_dict: unknown item '%s'" % e["id"])
			continue
		spec.add(item, int(e.get("tier", 0)))
	return spec
