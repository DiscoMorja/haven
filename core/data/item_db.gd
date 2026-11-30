@tool
class_name ItemDB
extends RefCounted
## All authored items, looked up by stable id.

const ITEMS_DIR := "res://data/items"

var _items: Dictionary = {}  # StringName -> ItemDef
var errors: PackedStringArray = []


static func load_default() -> ItemDB:
	var db := ItemDB.new()
	db.load_dir(ITEMS_DIR)
	return db


func load_dir(path: String) -> void:
	for file in ResourceLoader.list_directory(path):
		if not file.ends_with(".tres"):
			continue
		var full := path.path_join(file)
		var item := load(full) as ItemDef
		if item == null:
			errors.append("%s: not an ItemDef" % full)
			continue
		for e in item.validate():
			errors.append(e)
		if file.get_basename() != String(item.id):
			errors.append("%s: id '%s' doesn't match the file name" % [full, item.id])
		if _items.has(item.id):
			errors.append("%s: duplicate id '%s'" % [full, item.id])
			continue
		_items[item.id] = item


func add(item: ItemDef) -> void:
	_items[item.id] = item


func has(id: StringName) -> bool:
	return _items.has(id)


func get_item(id: StringName) -> ItemDef:
	return _items.get(id)


## Sorted by id, so anything iterating items is deterministic.
func all() -> Array[ItemDef]:
	var ids := _items.keys()
	# StringName's < isn't alphabetical (it compares interned pointers), so compare as Strings.
	ids.sort_custom(func(x: StringName, y: StringName) -> bool: return String(x) < String(y))
	var out: Array[ItemDef] = []
	for id in ids:
		out.append(_items[id])
	return out


func size() -> int:
	return _items.size()
