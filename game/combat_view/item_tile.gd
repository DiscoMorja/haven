class_name ItemTile
extends Control
## One item in a fighter's loop, drawn as a square whose side grows with the item's size.
## Pips along the bottom show charge: one per slot, lit as the cursor passes through. The
## gold-ringed pip is the slot where the item acts. An idle beat is a dim empty square.

## Side length in pixels by item size (index 1-3). 1 : 1.5 : 2 keeps sizes readable at a
## glance without a 3-slot item dwarfing the row. Change it here to try other ratios.
const SIDE_BY_SIZE := [0, 104, 156, 208]
const NAME_FONT := [0, 15, 18, 21]
const BODY_FONT := [0, 14, 16, 18]
const LUNGE_PX := 18.0
const PAD := 8.0

const ARCHETYPE_COLORS := {
	&"burn": Color("d9772b"),
	&"shields": Color("5b86b8"),
	&"poison": Color("6aa84f"),
	&"neutral": Color("8c8c8c"),
}
const IDLE_COLOR := Color("23232b")
const ACT_PIP_COLOR := Color("ffd27a")

## Null for an idle beat.
var item: ItemDef
var tier := 0
## -1 lunges up (bottom row), +1 lunges down (top row).
var facing := -1.0

var charge := 0:
	set(v):
		charge = v
		queue_redraw()
var active := false:
	set(v):
		active = v
		queue_redraw()
var flash := 0.0:
	set(v):
		flash = v
		queue_redraw()
var lunge := 0.0:
	set(v):
		lunge = v
		queue_redraw()

var _flash_color := Color.WHITE
var _tween: Tween
var _box := StyleBoxFlat.new()


func setup(p_item: ItemDef, p_tier: int, p_facing: float) -> void:
	item = p_item
	tier = p_tier
	facing = p_facing
	var side: int = SIDE_BY_SIZE[item.size if item else 1]
	custom_minimum_size = Vector2(side, side)
	_box.set_corner_radius_all(8)
	queue_redraw()


## Flash the square, and lunge toward the opponent unless the item fizzled.
func play(color: Color, duration: float, with_lunge: bool) -> void:
	if _tween:
		_tween.kill()
	_flash_color = color
	flash = 1.0
	lunge = 0.0
	_tween = create_tween().set_parallel()
	_tween.tween_property(self, "flash", 0.0, duration)
	if with_lunge:
		_tween.tween_property(self, "lunge", 1.0, duration * 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_tween.chain().tween_property(self, "lunge", 0.0, duration * 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func _draw() -> void:
	var offset := Vector2(0, facing * lunge * LUNGE_PX)
	var rect := Rect2(offset, size)
	var font := get_theme_default_font()

	if item == null:
		_box.bg_color = IDLE_COLOR
		_box.border_color = Color.WHITE if active else Color("3a3a46")
		_box.set_border_width_all(3 if active else 1)
		draw_style_box(_box, rect)
		draw_string(font, offset + Vector2(0, size.y / 2 + 5), "idle", HORIZONTAL_ALIGNMENT_CENTER, size.x, 13, Color("6a6a78"))
		return

	var base: Color = ARCHETYPE_COLORS.get(item.archetype, Color.GRAY)
	_box.bg_color = base.darkened(0.2).lerp(_flash_color, flash * 0.7)
	_box.border_color = Color.WHITE if active else base.darkened(0.55)
	_box.set_border_width_all(4 if active else 2)
	draw_style_box(_box, rect)

	var width := size.x - PAD * 2
	var name_size: int = NAME_FONT[item.size]
	var body_size: int = BODY_FONT[item.size]
	var name_height := font.get_multiline_string_size(item.display_name, HORIZONTAL_ALIGNMENT_LEFT, width, name_size, 2).y
	draw_multiline_string(font, offset + Vector2(PAD, PAD + name_size), item.display_name, HORIZONTAL_ALIGNMENT_LEFT, width, name_size, 2, Color.WHITE)
	draw_multiline_string(font, offset + Vector2(PAD, PAD + name_height + 4 + body_size), item.describe_short(tier), HORIZONTAL_ALIGNMENT_LEFT, width, body_size, -1, Color(1, 1, 1, 0.85))
	if tier > ItemDef.Tier.BRONZE:
		draw_string(font, offset + Vector2(0, PAD + 10), ItemDef.tier_name(tier), HORIZONTAL_ALIGNMENT_RIGHT, size.x - PAD, 10, Color.WHITE)

	# Charge pips: one per slot. The last one, ringed in gold, is where the item acts.
	var pip := 10.0 + item.size * 2.0
	var y := size.y - PAD - pip
	for i in item.size:
		var r := Rect2(offset + Vector2(PAD + i * (pip + 5), y), Vector2(pip, pip))
		draw_rect(r, Color.WHITE if i < charge else base.darkened(0.6))
		if i == item.size - 1:
			draw_rect(r.grow(1.5), ACT_PIP_COLOR, false, 2.0)
