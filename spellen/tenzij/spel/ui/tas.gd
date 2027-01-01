# SPDX-License-Identifier: GPL-3.0-or-later
class_name Tas
extends Control
## De zak van je trui, met alles erin. Elk ding heeft zijn eigen vakje; is het op pad, dan zie je daar zijn omtrek. Het slepen zelf doet Handen.
##   tas.vul(["koekenpan", "vis"])     tas.weg["vis"] = true     tas.op(punt) -> "vis"     tas.vak("vis") -> Rect2
var spullen: Array = []
var weg := {}
var hangt: Array = []                   ## [[zin, kleur], ...]: is je zak leeg, dan staat hier wat er nu allemaal hangt en geldt
var labels := {}                        ## id -> wat erop staat (de twee stempels)
var schud := {}                         ## id -> 1 tot 0: dit vakje wiebelt
var druk := ""                          ## hier ligt een vinger op
var _t := 0.0

func _init() -> void:
	name = "tas"
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func vul(l: Array) -> void:
	spullen = l.duplicate()
	for id: String in weg.keys(): if not id in spullen: weg.erase(id)
	queue_redraw()

func erbij(id: String) -> void:
	if not id in spullen: spullen.append(id)
	weg.erase(id)
	schud[id] = 1.0
	queue_redraw()

## De maat van een vakje: zo groot als past, en nooit kleiner dan een vinger. Het laatste vakje blijft vrij voor de knop terug.
func _maat() -> Array:
	var b := size.x - 16.0
	var h := size.y - Hoofd.randen[3] - 14.0
	var n := spullen.size() + 1
	var beste := 0.0
	var kol := 1
	var hoogst := 72.0 if spullen.size() > 4 else 96.0            # met weinig in je zak mag alles groter
	for k in range(mini(4, n), maxi(4, int(b / 42.0)) + 1):
		var m := minf(minf(b / k, h / ceili(float(n) / k)), hoogst)
		if m > beste:
			beste = m
			kol = k
	return [beste, kol, (b - beste * mini(kol, maxi(1, spullen.size()))) * 0.5 + 8.0, maxf(8.0, (h - beste * ceili(float(n) / kol)) * 0.5 + 8.0)]

func vak(id: String) -> Rect2:
	var i := spullen.find(id)
	return _vak(i) if i >= 0 else Rect2()
func _vak(i: int) -> Rect2:
	var m := _maat()
	return Rect2(m[2] + (i % int(m[1])) * m[0], m[3] + (i / int(m[1])) * m[0], m[0], m[0])
func terug() -> Rect2:
	var m := _maat()
	return Rect2(size.x - 54.0, size.y - Hoofd.randen[3] - 54.0, 48.0, 48.0) if int(m[1]) * ceili(float(spullen.size() + 1) / m[1]) > spullen.size() else Rect2(size.x - 50.0, -54.0, 46.0, 46.0)

func op(p: Vector2) -> String:
	for i in spullen.size(): if _vak(i).has_point(p) and not weg.has(spullen[i]): return spullen[i]
	return ""

func _process(delta: float) -> void:
	_t += delta
	if not schud.is_empty():
		for id: String in schud.keys():
			schud[id] -= delta * 1.4
			if schud[id] <= 0.0: schud.erase(id)
		queue_redraw()

func _draw() -> void:
	var p := PixelVak.PX
	draw_rect(Rect2(Vector2.ZERO, size), Color("E9735B"))
	draw_rect(Rect2(0, 0, size.x, p * 2), Color("7d3329"))
	draw_rect(Rect2(0, p * 2, size.x, p * 2), Color("F6A488"))
	for y: float in [p * 6.0]:                                     # een stiksel langs de rand
		var x := 4.0
		while x < size.x:
			draw_rect(Rect2(x, y, 9, p), Color("BF4F41"))
			x += 15.0
	for i in spullen.size():
		var id: String = spullen[i]
		var v := _vak(i)
		var r := v.grow(-2.5)
		draw_rect(r, Color("BF4F41", 0.55))
		draw_rect(Rect2(r.position + Vector2(0, p), r.size - Vector2(0, p)), Color("F2886F") if druk != id else Color("F9B79E"))
		var q := Spullen.plaat(id)
		if q == null: continue
		var g := q.maat()
		var s := minf(4.0 / 3.0 if v.size.x < 60.0 else 5.0 / 3.0 if v.size.x < 80.0 else 7.0 / 3.0, (r.size.x - 3.0) / maxf(g.x, g.y))
		var wip := sin(_t * 30.0) * 3.0 * float(schud.get(id, 0.0))
		var waar := (r.get_center() - g * s * 0.5 + Vector2(wip, -absf(wip))).round()
		draw_texture_rect(q.tex, Rect2(waar, g * s), false, Color.WHITE if not weg.has(id) else Color(0.35, 0.1, 0.1, 0.22))
		if labels.has(id):
			var b := Stijl.KNOP.get_string_size(labels[id], HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x
			var o := Rect2(r.get_center().x - b * 0.5 - 4.0, r.end.y - 15.0, b + 8.0, 15.0)
			draw_rect(o, Stijl.PAPIER)
			draw_string(Stijl.KNOP, o.position + Vector2(4, 11.5), labels[id], HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color("a33226"))
	if spullen.is_empty():
		var rij := minf(33.0, (size.y - Hoofd.randen[3] - 24.0) / maxf(1.0, hangt.size()))
		for i in hangt.size():
			var b := Rect2(14, 16 + i * rij, size.x - 28.0 - (54.0 if i >= hangt.size() - 2 and hangt.size() > 2 else 0.0), rij - 5.0)
			draw_rect(Rect2(b.position + Vector2(3, 3), b.size), Color("BF4F41"))
			draw_rect(b, Color(hangt[i][1]))
			draw_rect(b.grow(-3.0), Stijl.PAPIER)
			var maat := 17
			while maat > 11 and Stijl.LEES_VET.get_string_size(hangt[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > b.size.x - 18.0: maat -= 1
			draw_string(Stijl.LEES_VET, Vector2(b.position.x + 10.0, b.get_center().y + maat * 0.36), hangt[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT)
	var k := terug()
	draw_style_box(PixelVak.maak(Color("F9D9C8"), Color("7d3329"), Vector2.ZERO), k)
	var c := k.get_center() - Vector2(0, 2)
	draw_line(c + Vector2(-9, 0), c + Vector2(11, 0), Color("7d3329"), 4.0)
	draw_polyline(PackedVector2Array([c + Vector2(-1, -9), c + Vector2(-10, 0), c + Vector2(-1, 9)]), Color("7d3329"), 4.0)
