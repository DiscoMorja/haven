class_name LoopStrip
extends HBoxContainer
## A fighter's loop as a row of item squares in loop order, read left to right. After the
## last square the cursor returns to the first, which the arrow at the end shows.

var _tiles: Array[ItemTile] = []
## Lap position -> index into _tiles.
var _tile_at := PackedInt32Array()
## Lap position -> how many pips are lit when the cursor is there.
var _charge_at := PackedInt32Array()
## Loop entry -> index into _tiles.
var _entry_tile := {}
var _current := -1


func _init() -> void:
	add_theme_constant_override("separation", 12)


func setup(layout: PackedInt32Array, loop: Array[FighterSpec.Entry], facing: float) -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	_tiles.clear()
	_entry_tile.clear()
	_current = -1
	_tile_at.resize(layout.size())
	_charge_at.resize(layout.size())

	var p := 0
	while p < layout.size():
		var entry := layout[p]
		var tile := ItemTile.new()
		# Both rows hug the middle of the screen, facing each other.
		tile.size_flags_vertical = Control.SIZE_SHRINK_END if facing > 0 else Control.SIZE_SHRINK_BEGIN
		if entry < 0:
			tile.setup(null, 0, facing)
			_tile_at[p] = _tiles.size()
			_charge_at[p] = 1
			p += 1
		else:
			tile.setup(loop[entry].item, loop[entry].tier, facing)
			_entry_tile[entry] = _tiles.size()
			var slot := 0
			while p < layout.size() and layout[p] == entry:
				slot += 1
				_tile_at[p] = _tiles.size()
				_charge_at[p] = slot
				p += 1
		_tiles.append(tile)
		add_child(tile)

	var back := LoopBack.new()
	back.custom_minimum_size = Vector2(56, 56)
	back.size_flags_vertical = Control.SIZE_SHRINK_END if facing > 0 else Control.SIZE_SHRINK_BEGIN
	add_child(back)


func set_cursor(pos: int) -> void:
	if _current >= 0:
		_tiles[_current].active = false
		_tiles[_current].charge = 0
	_current = _tile_at[pos]
	_tiles[_current].active = true
	_tiles[_current].charge = _charge_at[pos]


func act(entry: int, color: Color, duration: float) -> void:
	_tiles[_entry_tile[entry]].play(color, duration, true)


func fizzle(entry: int, color: Color, duration: float) -> void:
	_tiles[_entry_tile[entry]].play(color, duration, false)


## A U-turn arrow: "back to the first item".
class LoopBack:
	extends Control

	func _draw() -> void:
		var c := size / 2.0
		var color := Color("6a6a78")
		draw_arc(c, 16.0, -PI * 0.5, PI * 0.5, 16, color, 3.0, true)
		var end := c + Vector2(0, 16)
		draw_line(c + Vector2(0, -16), c + Vector2(-14, -16), color, 3.0)
		draw_colored_polygon(PackedVector2Array([end + Vector2(-10, 0), end + Vector2(-2, -6), end + Vector2(-2, 6)]), color)
		draw_line(end, end + Vector2(-4, 0), color, 3.0)
