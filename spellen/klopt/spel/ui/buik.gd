# SPDX-License-Identifier: GPL-3.0-or-later
class_name Buik
extends Control
## De buik van Luiaard: de inkt was nog nat, dus de laatste regel staat er in spiegelschrift op. Een tik op de spiegel draait hem om; een tik ernaast, en het is weer weg.
##   var b := Buik.maak("Zet hem nooit uit, want dan")      zaak.boven.add_child(b)      await b.dicht
signal dicht()
var tekst := ""
var _om := 0.0                           ## 0 = spiegelschrift, 1 = gewoon
var _naar := 0.0
static func maak(t: String) -> Buik:
	var b := Buik.new()
	b.tekst = t
	return b
func _ready() -> void:
	name = "buik"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	Geluid.speel("plop")
	gui_input.connect(func(e: InputEvent) -> void:
		if not Scherm.is_tik(e): return
		if _vak().has_point(e.position) and _naar < 1.0:
			_naar = 1.0
			Geluid.speel("glinster")
		else:
			dicht.emit()
			queue_free())
func _vak() -> Rect2: return Rect2(Vector2(size.x * 0.5 - 150.0, size.y * 0.16), Vector2(300, 250))
func _process(delta: float) -> void:
	_om = move_toward(_om, _naar, delta * 2.2)
	queue_redraw()
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(size.x, size.y)), Color(0.10, 0.09, 0.2, 0.55))
	var v := _vak()
	var c := v.get_center()
	for i in 40:                                             # een grote vacht, met plukjes langs de rand
		var h := i / 40.0 * TAU
		var p := c + Vector2(cos(h) * 148.0, sin(h) * 122.0)
		draw_colored_polygon(PackedVector2Array([p + Vector2(cos(h), sin(h)) * 15.0, p + Vector2(-sin(h), cos(h)) * 15.0, p - Vector2(-sin(h), cos(h)) * 15.0]), Color("8d8678"))
	draw_set_transform(c, 0.0, Vector2(1.0, 0.83))
	draw_circle(Vector2.ZERO, 148.0, Color("8d8678"))
	draw_circle(Vector2(0, 4), 128.0, Color("c9bfae"))
	draw_set_transform(Vector2.ZERO)
	for i in 30: draw_line(c + Vector2(sin(i * 7.3) * 118.0, cos(i * 4.1) * 92.0), c + Vector2(sin(i * 7.3) * 118.0 + 3.0, cos(i * 4.1) * 92.0 + 8.0), Color("b3a894"), 2.0)
	var s := lerpf(-1.0, 1.0, smoothstep(0.0, 1.0, _om))
	draw_set_transform(c, -0.05, Vector2(s if absf(s) > 0.02 else 0.02, 1.0))
	draw_multiline_string(Stijl.TYP, Vector2(-112, -22), tekst, HORIZONTAL_ALIGNMENT_CENTER, 224, 24, -1, Color("3a3550", 0.82))
	draw_set_transform(Vector2.ZERO)
