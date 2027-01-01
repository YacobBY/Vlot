# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## De hoofdstukjes van een verhaal: een bord met een regel per hoofdstukje.
const NAMEN := [["De vlek", "Niemand mag hier door", "Overig is op", "Op de plank", "Een brief"], ["Achteruit", "Elke nacht een", "Tien stappen", "De deur", "Een goede regel"], ["Het is dinsdag", "Raaf", "Klem", "De streep", "Regel 1"]]
const VERHAAL := ["Niemand", "Artikel 9", "De race"]
var _verhaal := 0
var _knoppen: Array[Button] = []
var _dicht := Button.new()

func begin(g: Dictionary) -> void:
	_verhaal = clampi(int(g.get("verhaal", 1)) - 1, 0, NAMEN.size() - 1)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in NAMEN[_verhaal].size():
		var nr: int = _verhaal * 5 + i + 1
		var b := Button.new()
		b.name = "hoofdstuk%d" % nr
		b.text = "%d   %s" % [i + 1, NAMEN[_verhaal][i]]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.theme_type_variation = "Gekozen" if Staat.is_uit(nr) else "Zacht"
		b.add_theme_font_size_override("font_size", 19)
		b.disabled = not Hoofd.is_er(nr)
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void:
			klaar.emit({})
			Hoofd.nu.speel(nr))
		add_child(b)
		_knoppen.append(b)
	_dicht.name = "dicht"
	_dicht.text = "Terug"
	_dicht.focus_mode = Control.FOCUS_NONE
	_dicht.pressed.connect(func() -> void: klaar.emit({}))
	add_child(_dicht)
	resized.connect(_leg)
	_leg()

func terug() -> bool:
	klaar.emit({})
	return true

func _vak() -> Rect2:
	var b := minf(size.x - 32.0, 400.0)
	return Rect2((size.x - b) * 0.5, (size.y - 440.0) * 0.5, b, 440.0)

func _leg() -> void:
	var v := _vak()
	for i in _knoppen.size():
		_knoppen[i].size = Vector2(v.size.x - 32.0, 52)
		_knoppen[i].position = v.position + Vector2(16, 64 + i * 60)
	_dicht.size = Vector2(150, 48)
	_dicht.position = Vector2(v.get_center().x - 75.0, v.end.y - 62.0)
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.12, 0.1, 0.2, 0.45))
	var v := _vak()
	PixelVak.maak(Stijl.ROOM, Color("2f6e73"), Vector2.ZERO, 3, 5).draw(get_canvas_item(), v)
	draw_string(Stijl.KNOP, v.position + Vector2(20, 44), VERHAAL[_verhaal], HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Stijl.INKT)
