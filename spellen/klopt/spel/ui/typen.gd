# SPDX-License-Identifier: GPL-3.0-or-later
class_name Typen
extends Control
## De toetsen van de machine, groot in beeld: wat het kind typt komt op een strook, en die mag het houden. Slaat het er twee tegelijk aan, dan blijven ze haken, precies zoals op het blad van de meeuwen stond.
##   var t := Typen.maak(onder)      t.klaar.connect(f(tekst))      t.haakt.connect(f())
signal klaar(tekst: String)
signal haakt()
const RIJEN: Array[String] = ["qwertyuiop", "asdfghjkl", "zxcvbnm,.?"]
const MEEST := 60
var tekst := ""
var onder := 0.0
var bezig := false
var _vast: Array[String] = []            ## deze twee haken in elkaar
var _vingers := {}                       ## vinger -> toets
var _t := 0.0
var _weg := 0.0
static func maak(onder_: float) -> Typen:
	var t := Typen.new()
	t.onder = onder_
	return t
func _ready() -> void:
	name = "typen"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	Vinger.doof()
	Geluid.speel("papier")

func _breed() -> float: return minf(size.x, 620.0)
func _toets() -> Vector2: return Vector2((_breed() - 12.0) / 10.0, clampf((size.y - Hoofd.randen[3] - _strook().end.y - 20.0) / 4.0, 46.0, 72.0))
func _strook() -> Rect2: return Rect2((size.x - _breed()) * 0.5 + 10.0, onder + 10.0, _breed() - 20.0, clampf(size.y * 0.16, 84.0, 130.0))

## Alle toetsen: naam -> vlak. De rijen verspringen een beetje, zoals op de machine.
func toetsen() -> Dictionary:
	var uit := {}
	var m := _toets()
	var y := size.y - Hoofd.randen[3] - m.y * 4.0 - 6.0
	var x0 := (size.x - _breed()) * 0.5 + 6.0
	for r in 3: for i in RIJEN[r].length(): uit[RIJEN[r][i]] = Rect2(x0 + i * m.x + (m.x * 0.5 if r == 1 else 0.0) + 1.5, y + r * m.y, m.x - 3.0, m.y - 4.0)
	uit["wis"] = Rect2(x0, y + 3.0 * m.y, m.x * 2.0 - 3.0, m.y - 4.0)
	uit[" "] = Rect2(x0 + m.x * 2.0, y + 3.0 * m.y, m.x * 5.0 - 3.0, m.y - 4.0)
	uit["klaar"] = Rect2(x0 + m.x * 7.0, y + 3.0 * m.y, m.x * 3.0 - 3.0, m.y - 4.0)
	return uit

func _op(p: Vector2) -> String:
	var t := toetsen()
	for k: String in t: if (t[k] as Rect2).grow(2.0).has_point(p): return k
	return ""

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or not (e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	accept_event()
	var nr: int = e.index if e is InputEventScreenTouch else -1
	if not e.pressed:
		_vingers.erase(nr)
		return
	if bezig or Time.get_ticks_msec() < Vinger.doof_tot: return
	var k := _op(e.position)
	if k == "": return
	var andere: Array = _vingers.values().filter(func(q: String) -> bool: return q.length() == 1 and q != " ")
	_vingers[nr] = k
	if not andere.is_empty() and k.length() == 1 and k != " ":
		_haak(andere[0], k)
		return
	sla(k)

## Een toets: de letter, een spatie, wissen of klaar.
func sla(k: String) -> void:
	_vast.clear()
	match k:
		"wis":
			Geluid.speel("schuif", -8.0)
			tekst = tekst.left(-1)
		"klaar":
			bezig = true
			Geluid.speel("ting")
			klaar.emit(tekst.strip_edges())
		_:
			if tekst.length() >= MEEST:
				Geluid.speel("ting")
				return
			Geluid.speel("tik")
			tekst += k
	queue_redraw()

func _haak(a: String, b: String) -> void:
	_vast = [a, b]
	Geluid.speel("knars", -2.0)
	haakt.emit()

func _process(delta: float) -> void:
	_t += delta
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, onder, size.x, size.y - onder), Color("2f4470"))
	draw_rect(Rect2(0, onder, size.x, 4.0), Color("e0b060"))
	var s := _strook()
	draw_rect(Rect2(s.position + Vector2(3, 4), s.size), Color(0.05, 0.03, 0.1, 0.35))
	draw_rect(s.grow(1.5), Color("8d8798"))
	draw_rect(s, Color("fdfcf5"))
	var m := 26
	while m > 15 and Stijl.TYP.get_multiline_string_size(tekst + "_", HORIZONTAL_ALIGNMENT_LEFT, s.size.x - 28.0, m).y > s.size.y - 14.0: m -= 1
	draw_multiline_string(Stijl.TYP, s.position + Vector2(14.0, 8.0 + Stijl.TYP.get_ascent(m)), tekst + ("_" if fmod(_t, 0.9) < 0.5 else " "), HORIZONTAL_ALIGNMENT_LEFT, s.size.x - 28.0, m, -1, Color("2b2733"))
	var t := toetsen()
	for k: String in t:
		var r: Rect2 = t[k]
		var in_ := k in _vingers.values() or k in _vast
		var q := r.position + Vector2(0, 3.0 if in_ else 0.0)
		var v := Rect2(q, r.size - Vector2(0, 5.0))
		draw_rect(Rect2(r.position + Vector2(0, 5), r.size - Vector2(0, 5)), Color("1b2745"))
		draw_rect(v, Color("fffaf0") if k.length() == 1 and k != " " else Color("e8dcc4") if k != "klaar" else Color("e0b060"))
		if k in _vast: draw_rect(v, Color("f2b8a0"))
		draw_rect(v, Color("3d3245"), false, 2.0)
		var c := v.get_center()
		if k == "wis": draw_polyline(PackedVector2Array([c + Vector2(10, 0), c + Vector2(-10, 0), c + Vector2(-3, -7), c + Vector2(-10, 0), c + Vector2(-3, 7)]), Color("3d3245"), 3.5)
		elif k == "klaar": draw_polyline(PackedVector2Array([c + Vector2(-10, 0), c + Vector2(-3, 7), c + Vector2(11, -8)]), Color("3d3245"), 4.5)
		elif k != " ":
			var w := Stijl.TYP.get_string_size(k, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x
			draw_string(Stijl.TYP, c + Vector2(-w * 0.5, 7.0), k, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("2b2733"))
