class_name FighterPanel
extends HBoxContainer
## One fighter: an info column (name, HP, shield, statuses) beside their loop of item squares.
## Built in code (greybox).

const STATUS_ORDER := ["burn", "poison", "stun", "seal", "haste", "empower"]
## Tallest square plus room to lunge, so both rows keep the same height whatever they hold.
const ROW_HEIGHT := 208 + 26
## Info column width plus the gap after it, so other UI can line up with the item squares.
const INFO_WIDTH := 320
const GAP := 32

var strip: LoopStrip
## -1: bottom row, lunges up. +1: top row, lunges down.
var facing := -1.0

var _info: VBoxContainer
var _name: Label
var _hp_bar: ProgressBar
var _hp_label: Label
var _shield: Label
var _statuses: Label
var _max_hp := 1


func _init(p_facing: float = -1.0) -> void:
	facing = p_facing
	custom_minimum_size = Vector2(0, ROW_HEIGHT)
	add_theme_constant_override("separation", GAP)

	_info = VBoxContainer.new()
	_info.custom_minimum_size = Vector2(INFO_WIDTH, 0)
	_info.alignment = BoxContainer.ALIGNMENT_END if facing > 0 else BoxContainer.ALIGNMENT_BEGIN
	_info.add_theme_constant_override("separation", 8)
	add_child(_info)

	_name = Label.new()
	_name.add_theme_font_size_override("font_size", 30)
	_info.add_child(_name)

	_hp_bar = ProgressBar.new()
	_hp_bar.custom_minimum_size = Vector2(320, 34)
	_hp_bar.show_percentage = false
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("b8433f")
	_hp_bar.add_theme_stylebox_override("fill", fill)
	var track := StyleBoxFlat.new()
	track.bg_color = Color("33333d")
	_hp_bar.add_theme_stylebox_override("background", track)
	_info.add_child(_hp_bar)

	_hp_label = Label.new()
	_hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_label.add_theme_font_size_override("font_size", 20)
	_hp_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hp_bar.add_child(_hp_label)

	_shield = Label.new()
	_shield.add_theme_font_size_override("font_size", 20)
	_shield.add_theme_color_override("font_color", ItemTile.ARCHETYPE_COLORS[&"shields"].lightened(0.3))
	_info.add_child(_shield)

	_statuses = Label.new()
	_statuses.custom_minimum_size = Vector2(0, 28)
	_statuses.autowrap_mode = TextServer.AUTOWRAP_WORD
	_statuses.add_theme_font_size_override("font_size", 20)
	_info.add_child(_statuses)

	strip = LoopStrip.new()
	strip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_child(strip)


func setup(spec: FighterSpec, layout: PackedInt32Array) -> void:
	_name.text = spec.name
	_max_hp = spec.max_hp
	_hp_bar.max_value = spec.max_hp
	strip.setup(layout, spec.loop, facing)
	set_state({"hp": spec.max_hp, "shield": 0})


## Takes a FightLog "state" event (or any dict with the same keys).
func set_state(st: Dictionary) -> void:
	var hp: int = maxi(0, st.get("hp", 0))
	_hp_bar.value = hp
	_hp_label.text = "%d / %d" % [hp, _max_hp]
	var shield: int = st.get("shield", 0)
	_shield.text = "Shield %d" % shield if shield > 0 else ""
	var parts: PackedStringArray = []
	for s in STATUS_ORDER:
		var n: int = st.get(s, 0)
		if n > 0:
			parts.append(("Empower +%d" % n) if s == "empower" else "%s %d" % [s.capitalize(), n])
	_statuses.text = "   ".join(parts)


## Where popups for this fighter appear (over the HP bar), in the coordinates of `relative_to`.
func popup_origin(relative_to: Control) -> Vector2:
	return _hp_bar.get_global_rect().get_center() - relative_to.get_global_rect().position
