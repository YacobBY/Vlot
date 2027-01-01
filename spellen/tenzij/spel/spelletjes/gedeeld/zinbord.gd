# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## Een bord met een regel erop, groot en rustig. In de regel kan een gat zitten (daar hoort een woordje in), en sommige stukken kun je aantikken.
##   bord.zet([{"t": "Iedereen danst,"}, {"gat": "tenzij"}, {"t": "de muziek speelt."}])
##   {"t": ..., "id": "hoofd"}      dit stuk kun je aantikken; het krijgt een stippellijn
##   {"t": ..., "nieuw": true}      dit stuk is er net bij geplakt: het krijgt een gele strook
signal getikt(id: String)               ## "gat", of de id van een stuk

var lijn := 36.0
var maat := 23
var delen: Array = []
var rand := Color("47828d")
var wenk := 0.0                         ## laat het gat even kloppen
var boven := false                      ## er hangt een tegel boven het gat
var _woorden: Array = []                ## [tekst, Rect2, id, soort]
var _t := 0.0

func _init() -> void: mouse_filter = Control.MOUSE_FILTER_STOP

func zet(d: Array) -> void:
	delen = d
	_leg()

func _ready() -> void: resized.connect(_leg)

## Hoe hoog het bord moet zijn voor deze zin.
func hoogte(breed: float) -> float:
	return _reken(breed) * lijn + 26.0

func gat() -> Rect2:
	for w: Array in _woorden: if w[3] == "gat": return w[1]
	return Rect2()

func stuk(id: String) -> Rect2:
	var r := Rect2()
	for w: Array in _woorden: if w[2] == id: r = w[1] if r.size.x <= 0.0 else r.merge(w[1])
	return r

func _breed(t: String) -> float: return Stijl.LEES.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x

## Legt de woorden op regels; geeft het aantal regels.
func _reken(breed: float) -> int:
	_woorden.clear()
	var binnen := breed - 36.0
	var spatie := _breed(" ") + 1.0
	var regels: Array = [[]]
	var x := 0.0
	for d: Dictionary in delen:
		var stukken: Array = [[str(d["gat"]), "gat"]] if d.has("gat") else Array(str(d["t"]).split(" ", false)).map(func(w: String) -> Array: return [w, "tekst"])
		for s: Array in stukken:
			var b := maxf(96.0, _breed(s[0]) + 26.0) if s[1] == "gat" else _breed(s[0])
			if x > 0.0 and x + b > binnen:
				regels.append([])
				x = 0.0
			regels[-1].append([s[0], Rect2(x, (regels.size() - 1) * lijn, b, lijn), "gat" if s[1] == "gat" else str(d.get("id", "")), s[1], d.get("nieuw", false)])
			x += b + spatie
	for r: Array in regels:
		if r.is_empty(): continue
		var over: float = binnen - (r[-1][1].position.x + r[-1][1].size.x)
		for w: Array in r:
			w[1].position.x += 18.0 + over * 0.5
			_woorden.append(w)
	return regels.size()

func _leg() -> void:
	if size.x < 40.0: return
	var n := _reken(size.x)
	var op := (size.y - n * lijn) * 0.5
	for w: Array in _woorden: w[1].position.y += op
	queue_redraw()

func _gui_input(e: InputEvent) -> void:
	if not Scherm.is_tik(e): return
	for w: Array in _woorden:
		if w[2] != "" and w[1].grow(6.0).has_point(e.position):
			getikt.emit(w[2])
			accept_event()
			return

func _process(delta: float) -> void:
	_t += delta
	if wenk > 0.0 or boven:
		wenk = maxf(0.0, wenk - delta)
		queue_redraw()

func _draw() -> void:
	var px := PixelVak.PX
	PixelVak._vorm(get_canvas_item(), Rect2(Vector2(0, 3), size), Color(0.24, 0.2, 0.36, 0.25), 5)
	PixelVak._vorm(get_canvas_item(), Rect2(Vector2.ZERO, size), Stijl.INKT, 5)
	PixelVak._vorm(get_canvas_item(), Rect2(Vector2.ZERO, size).grow(-px), rand, 5)
	PixelVak._vorm(get_canvas_item(), Rect2(Vector2.ZERO, size).grow(-px * 4.0), rand.darkened(0.25), 4)
	PixelVak._vorm(get_canvas_item(), Rect2(Vector2.ZERO, size).grow(-px * 5.0), Color("fffdf2"), 4)
	for q: Vector2 in [Vector2(9, 9), Vector2(size.x - 12, 9), Vector2(9, size.y - 12), Vector2(size.x - 12, size.y - 12)]: draw_rect(Rect2(q, Vector2(3, 3)), Color("b9a58f"))
	for w: Array in _woorden: if w[4]: draw_rect(Rect2(w[1].position + Vector2(-4, 2), w[1].size + Vector2(8, -4)), Color("ffe9a0"))
	for w: Array in _woorden:
		var r: Rect2 = w[1]
		if w[3] == "gat": _teken_gat(r, w[0])
		else:
			draw_string(Stijl.LEES, Vector2(r.position.x, r.position.y + lijn * 0.5 + maat * 0.36), w[0], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Stijl.INKT)
			if w[2] != "": for i in int(r.size.x / 6.0) + 1: draw_rect(Rect2(r.position.x + i * 6.0, r.end.y - 5.0, 3, 2), rand)

func _teken_gat(r: Rect2, woord: String) -> void:
	var g := r.grow_individual(0, -2, 0, -2)
	var op := 1.0 + (sin(_t * 9.0) * 0.5 + 0.5) * 2.5 if wenk > 0.0 else 0.0
	if woord == "":
		PixelVak._vorm(get_canvas_item(), g.grow(op), Stijl.GEEL if boven or wenk > 0.0 else Color("efe6d6"), 3)
		var n := int(g.size.x / 8.0)
		for i in n: for y: float in [g.position.y, g.end.y - 2.0]: draw_rect(Rect2(g.position.x + 2.0 + i * 8.0, y, 5, 2), Stijl.RAND)
		for i in int(g.size.y / 8.0): for x: float in [g.position.x, g.end.x - 2.0]: draw_rect(Rect2(x, g.position.y + 2.0 + i * 8.0, 2, 5), Stijl.RAND)
		return
	PixelVak._vorm(get_canvas_item(), g, Stijl.RAND, 3)
	PixelVak._vorm(get_canvas_item(), g.grow(-px2()), Stijl.PAARS if not boven else Stijl.GEEL, 3)
	draw_string(Stijl.KNOP, Vector2(g.position.x, g.get_center().y + maat * 0.35), woord, HORIZONTAL_ALIGNMENT_CENTER, g.size.x, maat - 1, Stijl.INKT)
func px2() -> float: return PixelVak.PX * 1.5
