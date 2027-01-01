# SPDX-License-Identifier: GPL-3.0-or-later
class_name LaanBallon
extends Control
## In de Laan vol a, i, o, u zeg je iets, en elke e valt eruit: hij wiebelt, valt uit je tekstballon, tikt op de straat en blijft daar liggen. Wat overblijft schuift aaneen, en dat hoort Uil.
##   await LaanBallon.zeg(r, straat, "Ik zoek de vlaggenmaker.")       straat = een StraatLetters, waar ze op vallen
const S := 21
var r: Regie
var straat: StraatLetters
var tekst := ""
var over := ""                          ## zonder e's
var _l: Array = []                      ## [letter, plek nu, plek straks (INF = valt eruit), t dat hij valt]
var _vak := Rect2()
var _vak2 := Rect2()
var _t := 0.0
var _vallen: Array = []                 ## [plek, snelheid, hoek, draai, grond, keer]
var _klaar := false
var _maat := S

static func zonder(t: String) -> String: return t.replace("e", "").replace("E", "").replace("é", "").replace("è", "")

static func zeg(regie: Regie, straat_: StraatLetters, tekst_: String) -> void:
	if not regie.op_plek(): return
	var b := LaanBallon.new()
	b.r = regie
	b.straat = straat_
	b.tekst = tekst_
	b.over = zonder(tekst_)
	regie.wereld.hang_op(b)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b._leg()
	Geluid.speel("plop", -4.0)
	regie.doe("speler", "blij", 400)
	if Hoofd.rust:
		for q: Array in b._l: if q[2] == Vector2.INF: straat_.erbij(regie.wereld.van_scherm(q[1]))
		b.queue_free()
		return
	var valt: int = b._l.filter(func(q: Array) -> bool: return q[2] == Vector2.INF).size()
	await regie.pauze(0.9 + tekst_.length() * 0.03)
	if regie.gestopt or not is_instance_valid(b): return
	if valt > 0:
		b._laat_vallen()
		await regie.tot(func() -> bool: return not is_instance_valid(b) or b._vallen.is_empty() and b._klaar, 4.0)
	if is_instance_valid(b) and not regie.gestopt:
		regie._getikt = ""
		await regie.pauze(1.0 + b.over.length() * 0.035 if valt > 0 else 0.5)
	if is_instance_valid(b): b.queue_free()

## De letters op hun plaats, in regels; `zonder_e`: alleen wat overblijft.
func _zet(zonder_e: bool, breed: float) -> Array:
	var regels: Array = [[]]
	var x := 0.0
	var i := 0
	for w in tekst.split(" "):
		var toon := zonder(w) if zonder_e else w
		var b := Stijl.LEES_VET.get_string_size(toon, HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x
		if x > 0.0 and x + b > breed:
			regels.append([])
			x = 0.0
		var voor := ""
		for c in w:
			var weg := zonder_e and zonder(c) == ""
			regels[-1].append([i, INF if weg else x + Stijl.LEES_VET.get_string_size(voor, HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x])
			if not weg: voor += c
			i += 1
		i += 1
		x += b + Stijl.LEES_VET.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x
	return regels

func _leg() -> void:
	_maat = S if size.x < 470.0 else S + 5
	var breed := minf(size.x - 56.0, 420.0)
	var kop: Vector2 = r.wereld.op_scherm(r.figuur.vlak().position + Vector2(r.figuur.vlak().size.x * 0.5, 0))
	var uit := []
	for zo: bool in [false, true]:
		var l := _zet(zo, breed)
		var b := 0.0
		for rij: Array in l: for q: Array in rij: if q[1] != INF: b = maxf(b, q[1] + _maat * 0.6)
		var v := Rect2(0, 0, b + 30.0, l.size() * _maat * 1.3 + 22.0)
		v.position = Vector2(clampf(kop.x - v.size.x * 0.5, 8.0, size.x - v.size.x - 8.0), maxf(Hoofd.randen[1] + 8.0, kop.y - v.size.y - 26.0))
		uit.append([l, v])
	_vak = uit[0][1]
	_vak2 = uit[1][1]
	var straks := {}
	for y in uit[1][0].size(): for q: Array in uit[1][0][y]: straks[q[0]] = Vector2.INF if q[1] == INF else _vak2.position + Vector2(15.0 + q[1], 11.0 + y * _maat * 1.3 + _maat)
	for y in uit[0][0].size(): for q: Array in uit[0][0][y]: _l.append([tekst[q[0]], _vak.position + Vector2(15.0 + q[1], 11.0 + y * _maat * 1.3 + _maat), straks[q[0]], 0.0])

func _laat_vallen() -> void:
	var n := 0
	for q: Array in _l: if q[2] == Vector2.INF:
		q[3] = _t + 0.25 + n * 0.16
		n += 1
	_t_schuif = _t + 0.25 + n * 0.16 + 0.25
var _t_schuif := INF

func _process(delta: float) -> void:
	_t += delta
	for q: Array in _l: if q[2] == Vector2.INF and q[3] > 0.0 and _t > q[3]:
		q[3] = -1.0
		_vallen.append([q[1], Vector2(randf_range(-36, 36), -40.0), 0.0, randf_range(-5, 5), r.wereld.op_scherm(Vector2(0, randf_range(300, 346))).y, 0])
		Geluid.speel("plop", -12.0)
	for q: Array in _vallen.duplicate():
		q[1].y += 900.0 * delta
		q[0] += q[1] * delta
		q[2] += q[3] * delta
		if q[0].y > q[4]:
			q[0].y = q[4]
			q[1] = Vector2(q[1].x * 0.5, -q[1].y * 0.35)
			q[5] += 1
			Geluid.speel("tik", -6.0 - q[5] * 5.0)
			if q[5] > 1:
				if is_instance_valid(straat): straat.erbij(r.wereld.van_scherm(q[0]), q[2])
				_vallen.erase(q)
	_klaar = _t > _t_schuif + 0.35
	queue_redraw()

func _draw() -> void:
	var g := clampf((_t - _t_schuif) / 0.35, 0.0, 1.0) if _t_schuif < INF else 0.0
	g = g * g * (3.0 - 2.0 * g)
	var op := clampf(_t * 7.0, 0.0, 1.0)
	var v := Rect2(_vak.position.lerp(_vak2.position, g), _vak.size.lerp(_vak2.size, g))
	draw_style_box(PixelVak.maak(Color(Stijl.PAPIER, op), Color(Stijl.RAND, op), Vector2.ZERO, 2), v)
	var k: Vector2 = r.wereld.op_scherm(r.figuur.vlak().position + Vector2(r.figuur.vlak().size.x * 0.5, 4)) if r.op_plek() else v.get_center()
	var x := clampf(k.x, v.position.x + 24.0, v.end.x - 24.0)
	draw_colored_polygon(PackedVector2Array([Vector2(x - 10, v.end.y - 2), Vector2(x + 10, v.end.y - 2), Vector2(lerpf(x, k.x, 0.5), v.end.y + 17)]), Color(Stijl.RAND, op))
	draw_colored_polygon(PackedVector2Array([Vector2(x - 6, v.end.y - 3), Vector2(x + 6, v.end.y - 3), Vector2(lerpf(x, k.x, 0.5), v.end.y + 11)]), Color(Stijl.PAPIER, op))
	for q: Array in _l:
		if q[3] < 0.0: continue
		var weg: bool = q[2] == Vector2.INF
		var p: Vector2 = (q[1] as Vector2).lerp(q[2], g) if not weg else q[1] + Vector2(sin(_t * 34.0 + q[1].x) * 1.6, 0.0) if q[3] > 0.0 else q[1]
		draw_string(Stijl.LEES_VET, p, q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Color(Stijl.INKT if not weg or q[3] == 0.0 else Color("c05a2a"), op))
	for q: Array in _vallen:
		draw_set_transform(q[0], q[2])
		draw_string(Stijl.LEES_VET, Vector2(-_maat * 0.3, _maat * 0.25), "e", HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Color("c05a2a"))
	draw_set_transform(Vector2.ZERO)
