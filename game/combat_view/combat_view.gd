extends Control
## Greybox combat sandbox: pick a matchup and watch its FightLog play back on two rows of
## item squares.
## The view never runs combat rules itself. It only plays back the log, so server-made
## logs will drop straight in later.

const BEAT_SECONDS := 0.5
const POPUP_COLORS := {
	"damage": Color("ff6b5e"),
	"shield": Color("8fb8ea"),
	"heal": Color("7fd67a"),
	"burn": Color("ff9d45"),
	"poison": Color("9bdc6c"),
	"stun": Color("f2d45c"),
	"seal": Color("c49bff"),
	"haste": Color("6fe0e0"),
	"empower": Color("ffd27a"),
	"fatigue": Color("b0b0b0"),
}

var _db: ItemDB
var _matchups: Array = []
var _random_seed := 1
var _specs: Array[FighterSpec] = []
var _panels: Array[FighterPanel] = []
var _speed := 1.0
var _skipping := false
var _play_id := 0

var _picker: OptionButton
var _beat_label: Label
var _result_label: Label
var _log: RichTextLabel
var _summary: Label
var _popups: Control


func _ready() -> void:
	_db = ItemDB.load_default()
	for e in _db.errors:
		push_error(e)
	_matchups = DemoFights.matchups(_db)
	_build_ui()
	_on_fight_pressed()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_on_fight_pressed()


# ----- playback -----

func _play(matchup: Array) -> void:
	_play_id += 1
	var id := _play_id
	_skipping = false
	_specs = [matchup[1], matchup[2]]
	var fight := Sim.simulate(_specs[0], _specs[1])
	for s in 2:
		_panels[s].setup(_specs[s], fight.layouts[s])
	for c in _popups.get_children():
		c.queue_free()
	_log.clear()
	_summary.text = ""
	_result_label.text = ""
	for s in 2:
		_log.append_text("[b]%s[/b]  %s   (lap %d)\n" % [_specs[s].name, _loop_text(_specs[s]), fight.layouts[s].size()])

	var beats := fight.by_beat()
	for beat in range(1, beats.size()):
		if id != _play_id:
			return
		_beat_label.text = "Beat %d" % beat
		_show_beat(beats[beat], beat, not _skipping)
		if not _skipping:
			await get_tree().create_timer(BEAT_SECONDS / _speed).timeout
	if id == _play_id:
		_show_result(fight)


func _show_beat(events: Array, beat: int, animate: bool) -> void:
	var stack := [0, 0]
	for ev: Dictionary in events:
		var s: int = ev.get("side", 0)
		match ev["type"]:
			"advance":
				_panels[s].strip.set_cursor(ev["pos"])
			"stunned":
				_popup(s, "Stunned", "stun", stack, animate)
				_line(beat, "%s is stunned and loses the beat." % _specs[s].name)
			"act":
				var entry := _specs[s].loop[ev["entry"]]
				if animate:
					_panels[s].strip.act(ev["entry"], Color.WHITE, 0.45 / _speed)
				_line(beat, "%s · [b]%s[/b]: %s" % [_specs[s].name, entry.item.display_name, entry.item.describe(entry.tier)])
			"fizzle":
				if animate:
					_panels[s].strip.fizzle(ev["entry"], POPUP_COLORS["seal"], 0.5 / _speed)
				_popup(s, "Sealed!", "seal", stack, animate)
				_line(beat, "%s · %s [color=#c49bff]fizzles (Sealed)[/color]." % [_specs[s].name, _specs[s].loop[ev["entry"]].item.display_name])
			"damage":
				_popup(s, _hit_text(ev["amount"], ev["absorbed"], ""), "damage", stack, animate)
			"shield":
				_popup(s, "+%d Shield" % ev["amount"], "shield", stack, animate)
			"heal":
				if ev["amount"] > 0:
					_popup(s, "+%d HP" % ev["amount"], "heal", stack, animate)
			"cleanse":
				_popup(s, "Cleansed", "heal", stack, animate)
			"status":
				var label: String = ev["status"].capitalize()
				_popup(s, "+%d %s" % [ev["amount"], label], ev["status"], stack, animate)
			"tick":
				_popup(s, _hit_text(ev["amount"], ev["absorbed"], ev["status"].capitalize()), ev["status"], stack, animate)
			"fatigue":
				_popup(s, "-%d Fatigue" % ev["amount"], "fatigue", stack, animate)
				if s == 0 and ev["amount"] == 1:
					_line(beat, "[color=#b0b0b0]Fatigue sets in. Both fighters take rising damage.[/color]")
			"state":
				_panels[s].set_state(ev)


func _show_result(fight: FightLog) -> void:
	_beat_label.text = "Beat %d" % fight.beats
	if fight.winner == FightLog.DRAW:
		_result_label.text = "Draw"
	else:
		_result_label.text = "%s wins" % _specs[fight.winner].name
	var dealt := fight.damage_by_source()
	var lines: PackedStringArray = []
	for s in 2:
		var sources: Dictionary = dealt[s]
		var keys := sources.keys()
		keys.sort_custom(func(x: String, y: String) -> bool: return sources[x] > sources[y])
		var parts: PackedStringArray = []
		for k in keys:
			parts.append("%s %d" % [_source_name(k), sources[k]])
		lines.append("%s dealt:  %s" % [_specs[s].name, "  ·  ".join(parts) if not parts.is_empty() else "nothing"])
	_summary.text = "\n".join(lines)


# ----- helpers -----

func _popup(side: int, text: String, color_key: String, stack: Array, animate: bool) -> void:
	if not animate:
		return
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 24)
	label.add_theme_color_override("font_color", POPUP_COLORS.get(color_key, Color.WHITE))
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 6)
	# A dark pill keeps popups readable where they cross the name or each other.
	var pill := StyleBoxFlat.new()
	pill.bg_color = Color(0.06, 0.06, 0.08, 0.85)
	pill.set_corner_radius_all(14)
	pill.content_margin_top = 2
	pill.content_margin_bottom = 2
	label.add_theme_stylebox_override("normal", pill)
	_popups.add_child(label)
	# Popups start just under the HP bar, clear of the name, three abreast, and drift down.
	var origin := _panels[side].popup_origin(_popups)
	@warning_ignore("integer_division")
	var row: int = stack[side] / 3
	label.position = origin + Vector2(-160 + (stack[side] % 3) * 108, 22 + row * 34)
	stack[side] += 1
	var dur := 0.7 / _speed
	var tween := label.create_tween().set_parallel()
	tween.tween_property(label, "position:y", label.position.y + 26.0, dur)
	tween.tween_property(label, "modulate:a", 0.0, dur * 0.6).set_delay(dur * 0.4)
	tween.chain().tween_callback(label.queue_free)


## "-6", "-2 (4 blocked)" or "Blocked", with an optional label such as "Burn".
static func _hit_text(amount: int, absorbed: int, label: String) -> String:
	var suffix := (" " + label) if not label.is_empty() else ""
	var landed := amount - absorbed
	if landed <= 0:
		return (label + " blocked") if not label.is_empty() else "Blocked"
	if absorbed > 0:
		return "-%d%s (%d blocked)" % [landed, suffix, absorbed]
	return "-%d%s" % [landed, suffix]


func _line(beat: int, text: String) -> void:
	_log.append_text("[color=#888]%2d[/color]  %s\n" % [beat, text])


func _loop_text(spec: FighterSpec) -> String:
	var names: PackedStringArray = []
	for e in spec.loop:
		names.append("%s (%d)" % [e.item.display_name, e.item.size])
	return " → ".join(names)


func _source_name(key: String) -> String:
	var item := _db.get_item(StringName(key))
	return item.display_name if item else key.capitalize()


# ----- UI -----

func _on_fight_pressed() -> void:
	var index := _picker.selected
	if index < _matchups.size():
		_play(_matchups[index])
	else:
		_play(DemoFights.random(_db, _random_seed))
		_random_seed += 1


func _on_skip_pressed() -> void:
	_skipping = true


func _build_ui() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)

	var bg := ColorRect.new()
	bg.color = Color("16161c")
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 28)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 16)
	margin.add_child(root)

	# Top bar
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 12)
	root.add_child(bar)
	var title := Label.new()
	title.text = "Combat sandbox"
	title.add_theme_font_size_override("font_size", 26)
	bar.add_child(title)
	_picker = OptionButton.new()
	for m in _matchups:
		_picker.add_item(m[0])
	_picker.add_item("Random")
	_picker.add_theme_font_size_override("font_size", 20)
	bar.add_child(_picker)
	bar.add_child(_button("Fight", _on_fight_pressed))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)
	var group := ButtonGroup.new()
	for speed in [1.0, 2.0, 4.0]:
		var b := _button("%d×" % int(speed), func() -> void: _speed = speed)
		b.toggle_mode = true
		b.button_group = group
		b.button_pressed = speed == 1.0
		bar.add_child(b)
	bar.add_child(_button("Skip", _on_skip_pressed))

	# Fighters: side 1 on top, side 0 (you, in the real game) at the bottom, rows facing each other.
	var arena := VBoxContainer.new()
	arena.size_flags_vertical = Control.SIZE_EXPAND_FILL
	arena.alignment = BoxContainer.ALIGNMENT_CENTER
	arena.add_theme_constant_override("separation", 14)
	root.add_child(arena)
	_panels = [FighterPanel.new(-1.0), FighterPanel.new(1.0)]
	arena.add_child(_panels[1])
	# The beat counter lines up with the start of the item rows.
	var middle := HBoxContainer.new()
	middle.custom_minimum_size = Vector2(0, 64)
	middle.add_theme_constant_override("separation", 40)
	arena.add_child(middle)
	var indent := Control.new()
	indent.custom_minimum_size = Vector2(FighterPanel.INFO_WIDTH + FighterPanel.GAP - 40, 0)
	middle.add_child(indent)
	arena.add_child(_panels[0])
	_beat_label = Label.new()
	_beat_label.add_theme_font_size_override("font_size", 36)
	middle.add_child(_beat_label)
	_result_label = Label.new()
	_result_label.add_theme_font_size_override("font_size", 32)
	_result_label.add_theme_color_override("font_color", Color("ffd27a"))
	middle.add_child(_result_label)

	# Log and summary
	var bottom := HBoxContainer.new()
	bottom.custom_minimum_size = Vector2(0, 200)
	bottom.add_theme_constant_override("separation", 24)
	root.add_child(bottom)
	_log = RichTextLabel.new()
	_log.bbcode_enabled = true
	_log.scroll_following = true
	_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_log.add_theme_font_size_override("normal_font_size", 17)
	_log.add_theme_font_size_override("bold_font_size", 17)
	bottom.add_child(_log)
	_summary = Label.new()
	_summary.custom_minimum_size = Vector2(620, 0)
	_summary.autowrap_mode = TextServer.AUTOWRAP_WORD
	_summary.add_theme_font_size_override("font_size", 18)
	bottom.add_child(_summary)

	_popups = Control.new()
	_popups.set_anchors_preset(Control.PRESET_FULL_RECT)
	_popups.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_popups)


func _button(text: String, on_pressed: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", 20)
	b.pressed.connect(on_pressed)
	return b
