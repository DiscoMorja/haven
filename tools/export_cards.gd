extends SceneTree
## Writes printable paper-prototype cards from data/items, so the paper game and the real
## one share numbers:
##
##   godot --headless --path . -s res://tools/export_cards.gd
##
## Output: docs/paper-prototype/cards.html. Open it in a browser and print at 100% on A4.

const OUT := "res://docs/paper-prototype/cards.html"
const COPIES := 2
## Square side by item size, in mm. Same 1 : 1.5 : 2 ratio as ItemTile.SIDE_BY_SIZE in game.
const SIDE_MM := [0, 56, 84, 112]
const TRACKERS := 4

const COLORS := {
	&"burn": "#d9772b",
	&"shields": "#5b86b8",
	&"poison": "#6aa84f",
	&"neutral": "#8c8c8c",
}


func _initialize() -> void:
	var db := ItemDB.load_default()
	if not db.errors.is_empty():
		for e in db.errors:
			printerr(e)
		quit(1)
		return

	var cards := PackedStringArray()
	for item in db.all():
		for i in COPIES:
			cards.append(_card(item))
	var trackers := PackedStringArray()
	for i in TRACKERS:
		trackers.append(_tracker())

	var html := TEMPLATE.replace("{{CARDS}}", "\n".join(cards)).replace("{{TRACKERS}}", "\n".join(trackers))
	var path := ProjectSettings.globalize_path(OUT)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(html)
	f.close()
	print("Wrote %d cards (%d items x %d) and %d trackers to %s" % [cards.size(), db.size(), COPIES, TRACKERS, OUT])
	quit()


func _card(item: ItemDef) -> String:
	var slots := PackedStringArray()
	for s in item.size:
		var acts := s == item.size - 1
		slots.append('<div class="slot%s">%s</div>' % [" acts" if acts else "", "acts" if acts else "charge"])
	var tag := "Hireling" if item.has_flag("hireling") else item.archetype.capitalize()
	return """<div class="card size-%d" style="--side:%dmm; --color:%s">
  <div class="band"><span class="name">%s</span><span class="tag">%s</span></div>
  <div class="text">%s</div>
  <div class="slots">%s</div>
</div>""" % [item.size, SIDE_MM[item.size], COLORS.get(item.archetype, "#888"), item.display_name.xml_escape(), tag, item.describe().xml_escape(), "".join(slots)]


func _tracker() -> String:
	var boxes := PackedStringArray()
	for hp in range(60, 0, -1):
		boxes.append("<span>%d</span>" % hp)
	return """<div class="tracker">
  <div class="tname">Fighter: ______________________  Start HP: ____</div>
  <div class="hp">%s</div>
  <div class="statuses">
    <div>Shield</div><div>Burn</div><div>Poison</div><div>Stun</div><div>Seal</div><div>Haste</div><div>Empower</div>
  </div>
</div>""" % "".join(boxes)


const TEMPLATE := """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>Paper prototype cards</title>
<style>
  @page { size: A4; margin: 8mm; }
  * { box-sizing: border-box; }
  body { font-family: "Segoe UI", system-ui, sans-serif; margin: 0; color: #1d1d1f; }
  .note { font-size: 11pt; margin: 0 0 6mm; }
  @media print { .note { display: none; } }
  .cards { display: flex; flex-wrap: wrap; gap: 2mm; align-items: flex-start; }
  .card {
    width: var(--side); height: var(--side);
    border: 0.5mm solid #222; border-radius: 3mm; overflow: hidden;
    display: flex; flex-direction: column; break-inside: avoid; page-break-inside: avoid;
  }
  .band { background: var(--color); color: #fff; padding: 2mm 2.5mm; display: flex; justify-content: space-between; align-items: baseline; gap: 2mm; }
  .name { font-weight: 700; font-size: 10pt; line-height: 1.15; }
  .tag { font-size: 6.5pt; text-transform: uppercase; letter-spacing: 0.06em; opacity: 0.9; }
  .text { flex: 1; padding: 2.5mm; font-size: 9.5pt; line-height: 1.3; }
  .size-2 .name { font-size: 12pt; } .size-2 .text { font-size: 11.5pt; } .size-2 .tag { font-size: 7.5pt; }
  .size-3 .name { font-size: 14pt; } .size-3 .text { font-size: 13pt; } .size-3 .tag { font-size: 8pt; }
  .slots { display: flex; height: 9mm; border-top: 0.4mm dashed #888; }
  .slot { flex: 1; display: flex; align-items: center; justify-content: center; font-size: 8pt; color: #888; border-left: 0.4mm dashed #bbb; text-transform: uppercase; letter-spacing: 0.05em; }
  .slot:first-child { border-left: none; }
  .slot.acts { color: #fff; background: #222; font-weight: 700; }
  .page-break { break-before: page; page-break-before: always; }
  .tracker { border: 0.5mm solid #222; border-radius: 3mm; padding: 3mm; margin-bottom: 5mm; break-inside: avoid; }
  .tname { font-size: 11pt; margin-bottom: 2mm; }
  .hp { display: grid; grid-template-columns: repeat(20, 1fr); gap: 0.8mm; margin-bottom: 3mm; }
  .hp span { border: 0.3mm solid #999; font-size: 7pt; text-align: center; padding: 1mm 0; color: #666; }
  .statuses { display: grid; grid-template-columns: repeat(7, 1fr); gap: 2mm; }
  .statuses div { border: 0.3mm solid #999; height: 16mm; font-size: 8pt; padding: 1mm; color: #555; }
</style>
</head>
<body>
<p class="note">Generated from data/items by tools/export_cards.gd. Print at 100% scale on A4.
Rules: docs/paper-prototype/README.md. Each card is a square that grows with its slot count; the black slot is where it acts.</p>
<div class="cards">
{{CARDS}}
</div>
<div class="page-break"></div>
{{TRACKERS}}
</body>
</html>
"""
