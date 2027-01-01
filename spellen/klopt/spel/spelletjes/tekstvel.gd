# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Een vel papier met een verhaaltje van losse zinnen. Linksboven kan een portret staan; de eerste regels lopen eromheen.
##   var h := vel.zet(["Ik zag hem.", "Hij was ..."], 336, 18, "geit@cafe")       vel.wijs(2)   een streep met de stift door die zin       vel.wijs(-1)
var zinnen: Array = []
var portret := ""
var praat := false
var kleur := Color("fffaf0")
var verder := false:                       ## een pijltje onderaan: een tik gaat sneller, of brengt de volgende zin
	set(w):
		verder = w
		queue_redraw()
var _w: Array = []                         ## [woord, x, y, zin]
var _maat := 18
var _wijst := -1
var _t := 0.0
const PB := 76.0
const PH := 74.0

func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE

func zet(zinnen_: Array, breed: float, maat := 18, portret_ := "") -> float:
	zinnen = zinnen_
	portret = portret_
	_maat = maat
	_w.clear()
	var f := Stijl.LEES
	var hoog := roundf(maat * 1.25)
	var spatie := f.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
	var y := 9.0
	var x := PB + 6.0 if portret != "" else 13.0
	for i in zinnen.size():
		for w in str(zinnen[i]).split(" ", false):
			var b := f.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
			if x + b > breed - 11.0:
				y += hoog
				x = PB + 6.0 if portret != "" and y < PH + 1.0 else 13.0
			_w.append([w, x, y, i])
			x += b + spatie
	size = Vector2(breed, maxf(y + hoog + 9.0, PH + 8.0 if portret != "" else 0.0))
	queue_redraw()
	return size.y

func wijs(i: int) -> void:
	_wijst = i
	_t = 0.0
	queue_redraw()

func _process(dt: float) -> void:
	_t += dt
	if portret != "" or _wijst >= 0 or verder: queue_redraw()

func _draw() -> void:
	draw_style_box(PixelVak.maak(kleur, Stijl.RAND, Vector2.ZERO, 3, 3), Rect2(Vector2.ZERO, size))
	var f := Stijl.LEES
	var hoog := roundf(_maat * 1.25)
	var stijg := f.get_ascent(_maat) * 0.5 + hoog * 0.5 - 2.0
	if portret != "":
		var mond: Variant = [0, 1, 2, 1][int(_t * 9.0) % 4] if praat else "dicht" if fmod(_t, 3.7) < 0.13 else 0
		var q := Platen.portret(portret.get_slice("@", 0), "neutraal", mond, portret.get_slice("@", 1) if portret.contains("@") else "")
		if q == null: q = Platen.portret(portret.get_slice("@", 0), "neutraal", 0)
		if q != null:
			var m := minf((PB - 8.0) / q.maat().x, (PH - 4.0) / q.maat().y)
			draw_rect(Rect2(6, 6, PB - 6.0, PH - 4.0), Color("dfeaf0"))
			draw_texture_rect(q.tex, Rect2(Vector2(6.0 + (PB - 6.0 - q.maat().x * m) * 0.5, PH + 2.0 - q.maat().y * m), q.maat() * m), false)
	for i in _w.size():
		var q: Array = _w[i]
		if q[3] == _wijst:
			var b := f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x
			if i + 1 < _w.size() and _w[i + 1][3] == _wijst and _w[i + 1][2] == q[2]: b = _w[i + 1][1] - q[1]
			draw_rect(Rect2(q[1] - 2.0, q[2] + 1.0, b + 3.0, hoog - 1.0), Color("ffe08a", 0.75 + 0.25 * sin(_t * 4.0)))
		draw_string(f, Vector2(q[1], q[2] + stijg), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Stijl.INKT)
	if verder:                                 # hetzelfde pijltje als in de verhalen (ui/praat.gd)
		var c := Vector2(size.x - 15.0, size.y - 11.0 + sin(_t * 5.0) * 2.0)
		draw_colored_polygon(PackedVector2Array([c + Vector2(-6, -4), c + Vector2(6, -4), c + Vector2(0, 4)]), Stijl.RAND)
