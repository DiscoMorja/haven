@tool
extends McpTestSuite
## The authored items in data/items load and are valid.


func suite_name() -> String:
	return "items"


func test_all_items_load_and_validate() -> void:
	var db := ItemDB.load_default()
	assert_eq(db.errors, PackedStringArray(), "item errors: %s" % "\n".join(db.errors))
	assert_true(db.size() >= 12, "expected at least 12 items, found %d" % db.size())


func test_every_archetype_is_represented() -> void:
	var seen := {}
	for item in ItemDB.load_default().all():
		seen[item.archetype] = true
	for archetype in [&"burn", &"shields", &"poison", &"neutral"]:
		assert_true(seen.has(archetype), "no %s items" % archetype)


func test_rules_text_comes_from_effects() -> void:
	var flask := ItemDB.load_default().get_item(&"fire_flask")
	assert_eq(flask.describe(), "Deal 3 damage. Apply 2 Burn.")
	assert_eq(flask.describe(ItemDef.Tier.GOLD), "Deal 6 damage. Apply 4 Burn.")
	assert_eq(flask.describe_short(), "3 dmg\n2 burn")


func test_all_returns_items_sorted_by_id() -> void:
	var ids: Array[String] = []
	for item in ItemDB.load_default().all():
		ids.append(String(item.id))
	var sorted := ids.duplicate()
	sorted.sort()
	assert_eq(ids, sorted)
