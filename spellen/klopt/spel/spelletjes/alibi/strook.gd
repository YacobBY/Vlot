# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Een strook papier met een zin. Wat tussen [ en ] staat is opgegeten: daar zit een hap in de strook, met tandafdrukken. heel = true: je ziet wat er stond.
var gekozen := false:
	set(w):
		gekozen = w
		queue_redraw()
var heel := true
var kleur := Color("dcebf7")
var _w: Array = []                       ## [woord, x, y, opgegeten]
var _maat := 17

func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE

func zet(zin: String, breed: float, maat := 17, laagst := 0.0) -> float:
	_w.clear()
	_maat = maat
	var f := Stijl.LEES
	var hoog := roundf(maat * 1.22)
	var spatie := f.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
	var x := 12.0
	var y := 6.0
	var op := false
	for w in zin.split(" "):
		if w.begins_with("["): op = true
		var kaal := w.replace("[", "").replace("]", "")
		var b := f.get_string_size(kaal, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
		if x + b > breed - 10.0 and x > 12.0:
			x = 12.0
			y += hoog
		_w.append([kaal, x, y, op])
		x += b + spatie
		if w.contains("]"): op = false
	size = Vector2(breed, maxf(laagst, y + hoog + 8.0))
	var over := (size.y - (y + hoog + 8.0)) * 0.5
	for q: Array in _w: q[2] += over
	queue_redraw()
	return size.y

func _draw() -> void:
	draw_style_box(PixelVak.maak(Color("ffe493") if gekozen else kleur, Stijl.RAND, Vector2.ZERO, 0 if gekozen else 2, 2), Rect2(Vector2.ZERO, size))
	var f := Stijl.LEES
	var hoog := roundf(_maat * 1.22)
	var stijg := f.get_ascent(_maat) * 0.5 + hoog * 0.5 - 2.0
	for q: Array in _w: if not q[3] or heel:
		if q[3]: draw_rect(Rect2(q[1] - 2.0, q[2] + hoog - 3.0, f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x + 5.0, 2.0), Color("9a7fc0", 0.8))
		draw_string(f, Vector2(q[1], q[2] + stijg), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Stijl.INKT)
	if heel: return
	var happen: Array = []
	for q: Array in _w: if q[3]:
		var b := f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x
		if not happen.is_empty() and happen[-1].position.y == q[2]: happen[-1].size.x = q[1] + b - happen[-1].position.x
		else: happen.append(Rect2(q[1], q[2], b, hoog))
	for laag in 2:                                   # eerst de rand, dan het gat: je kijkt op de tafel
		for v: Rect2 in happen:
			var n := maxi(1, roundi((v.size.x - 18.0) / 12.0))
			for i in n + 1:
				var c := Vector2(lerpf(v.position.x + 9.0, maxf(v.position.x + 9.0, v.end.x - 9.0), i / float(n)), v.get_center().y + (2.5 if i % 2 else -2.0))
				draw_circle(c, hoog * 0.52 + (2.0 if laag == 0 else 0.0), Stijl.RAND if laag == 0 else Color("8a5f43"))
