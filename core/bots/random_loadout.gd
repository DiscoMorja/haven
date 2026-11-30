@tool
class_name RandomLoadout
extends RefCounted
## Fills a loop with random items up to a slot capacity. A stand-in until the real bot drafter.


static func make(rng: DetRng, pool: Array[ItemDef], capacity: int, p_name: String = "", max_hp: int = 50) -> FighterSpec:
	var spec := FighterSpec.new(p_name, max_hp)
	var free := capacity
	var tries := 0
	while free > 0 and tries < 32:
		tries += 1
		var item: ItemDef = pool[rng.below(pool.size())]
		if item.size <= free:
			spec.add(item)
			free -= item.size
	return spec
