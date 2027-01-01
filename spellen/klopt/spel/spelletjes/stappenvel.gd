# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Het vel van Bever: genummerde stappen op papier. Elk woord staat los, zodat een klein woordje kan opspringen als het kind het over het hoofd zag.
##   var h := vel.zet(["Zet de trechter op de kist.", ...], 336, 18)      hoe hoog het wordt
##   vel.wijs(2, ["behalve"])     stap 3 licht op, en dat woordje springt         vel.wijs(-1)     niets meer
##   Een tik op een stap zet er een potloodstreepje bij: dan weet je waar je bent. Het spel doet er niets mee.
var stappen: Array = []
var maat := 18
var eerste := 1                         ## het nummer van de bovenste stap
var _rijen: Array = []                  ## [{"y", "h", "woorden": [[woord, x, y]]}]
var _wijst := -1
var _springt: Array = []
var _t := 0.0
var _af := {}

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func zet(stappen_: Array, breed: float, maat_ := 18) -> float:
	if stappen_ != stappen: _af.clear()
	stappen = stappen_
	maat = maat_
	_rijen.clear()
	var f := Stijl.LEES
	var hoog := roundf(maat * 1.24)
	var spatie := f.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
	var y := 9.0
	for z: String in stappen:
		var rij := {"y": y, "woorden": []}
		var x := 40.0
		for w in z.split(" "):
			var b := f.get_string_size(w, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
			if x + b > breed - 11.0 and x > 40.0:
				x = 40.0
				y += hoog
			rij["woorden"].append([w, x, y])
			x += b + spatie
		y += hoog + 5.0
		rij["h"] = y - rij["y"]
		_rijen.append(rij)
	size = Vector2(breed, y + 6.0)
	queue_redraw()
	return size.y

func wijs(nr: int, woorden: Array = []) -> void:
	_wijst = nr
	_springt = woorden
	_t = 0.0
	queue_redraw()

func wijst() -> int: return _wijst

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	for i in _rijen.size(): if e.position.y >= _rijen[i]["y"] - 2.0 and e.position.y < _rijen[i]["y"] + _rijen[i]["h"] - 2.0:
		_af[i] = not _af.get(i, false)
		Geluid.speel("pen", -8.0)
		queue_redraw()

func _process(dt: float) -> void:
	if _wijst < 0: return
	_t += dt
	queue_redraw()

func _draw() -> void:
	draw_style_box(PixelVak.maak(Color("fffaf0"), Stijl.RAND, Vector2.ZERO, 3, 3), Rect2(Vector2.ZERO, size))
	var f := Stijl.LEES
	var stijg := f.get_ascent(maat) * 0.5 + roundf(maat * 1.24) * 0.5 - 2.0
	for i in _rijen.size():
		var r: Dictionary = _rijen[i]
		if i == _wijst: draw_rect(Rect2(5, r["y"] - 2.0, size.x - 10.0, r["h"] - 1.0), Color(Stijl.GEEL, 0.75 + 0.25 * sin(_t * 4.0)))
		var c := Vector2(22, r["y"] + maat * 0.62)
		draw_circle(c, 11.5, Color("5a88bd") if not _af.get(i, false) else Color("9aa7b8"))
		var n := str(eerste + i)
		draw_string(Stijl.KNOP, c + Vector2(-Stijl.KNOP.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x * 0.5, 5.6), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.WHITE)
		for q: Array in r["woorden"]:
			var op := 0.0
			if i == _wijst and q[0].trim_suffix(",").trim_suffix(".") in _springt.map(func(w: String) -> String: return w.trim_suffix(",").trim_suffix(".")):
				op = absf(sin(_t * 5.0 + q[1] * 0.05)) * 5.0
				var b := f.get_string_size(q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x
				draw_rect(Rect2(q[1] - 2.0, q[2] + stijg + 3.0, b + 4.0, 3.0), Color("e8a23a"))            # oranje: een rode streep is op school fout
			draw_string(f, Vector2(q[1], q[2] + stijg - op), q[0], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT if not _af.get(i, false) else Color(Stijl.INKT, 0.62))
		if _af.get(i, false): draw_polyline(PackedVector2Array([c + Vector2(-9, 1), c + Vector2(-2, 8), c + Vector2(11, -11)]), Color("3a2f45"), 2.5)
