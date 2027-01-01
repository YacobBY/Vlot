# SPDX-License-Identifier: GPL-3.0-or-later
extends Control
## De kop op de drukproef. Veeg met het rode potlood door een woord (of tik erop), en het is weg; de rest schuift op. Wat niet in het kader past hangt eronderuit, over de foto heen.
signal gestreept(i: int)
signal losgelaten()                  ## de vinger is van het papier: de woorden zijn opgeschoven
const Krant := preload("res://spelletjes/gemeen/spelletje.gd")
const RUIMTE := 0.30                 ## tussen twee woorden, in lettermaten

var woorden: Array = []              ## {"w": tekst, "weg": bool, "doel": Rect2, "p": Vector2, "a": zichtbaar, "regel": int}
var regels := 2
var px := 34
var open := true                     ## mag er nog gestreept worden?
var _veeg: PackedVector2Array = []
var _veeg_t := 0.0
var _krassen: Array = []             ## [van, naar, tijd]: de streep door een woord dat net weg is
var _vast := false

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP

func zet(tekst: String, regels_: int) -> void:
	woorden.clear()
	for w: String in tekst.split(" "): woorden.append({"w": w, "weg": false, "doel": Rect2(), "p": Vector2.ZERO, "a": 0.0, "regel": 0})
	regels = regels_
	leg(true)

func letter() -> Font: return Krant.letter("vet")
func regelhoog() -> float: return px * 1.22
func hoog() -> float: return regels * regelhoog() + 12.0

## De eerste letter van wat er overblijft wordt vanzelf een hoofdletter.
func toon(i: int) -> String:
	var w: String = woorden[i]["w"]
	for j in woorden.size(): if not woorden[j]["weg"]: return w[0].to_upper() + w.substr(1) if j == i else w
	return w

func leg(meteen := false) -> void:
	if size.x < 20.0: return
	var l := letter()
	var x := 0.0
	var regel := 0
	var rij: Array = [[]]
	var breed := size.x - 20.0
	for i in woorden.size():
		if woorden[i]["weg"]: continue
		var b := l.get_string_size(toon(i), HORIZONTAL_ALIGNMENT_LEFT, -1, px).x
		if x > 0.0 and x + b > breed:
			regel += 1
			rij.append([])
			x = 0.0
		woorden[i]["regel"] = regel
		woorden[i]["doel"] = Rect2(x, regel * regelhoog() + 4.0, b, regelhoog())
		rij[-1].append(i)
		x += b + px * RUIMTE
	for r: Array in rij:                                        # in het midden, zoals op een voorpagina
		if r.is_empty(): continue
		var eind: Rect2 = woorden[r[-1]]["doel"]
		var bij := (size.x - eind.end.x) * 0.5
		for i: int in r: (woorden[i] as Dictionary)["doel"] = Rect2(eind.position.x * 0.0 + (woorden[i]["doel"] as Rect2).position.x + bij, (woorden[i]["doel"] as Rect2).position.y, (woorden[i]["doel"] as Rect2).size.x, regelhoog())
	if meteen: for w: Dictionary in woorden:
		w["p"] = (w["doel"] as Rect2).position
		w["a"] = 0.0 if w["weg"] else 1.0
	queue_redraw()

func aantal_regels() -> int:
	var n := 0
	for w: Dictionary in woorden: if not w["weg"]: n = maxi(n, int(w["regel"]) + 1)
	return n

func past() -> bool: return aantal_regels() <= regels and aantal_regels() > 0
func over() -> Dictionary:
	var uit := {}
	for w: Dictionary in woorden: if not w["weg"]: uit[(w["w"] as String).to_lower()] = true
	return uit
func tekst() -> String:
	var uit := PackedStringArray()
	for i in woorden.size(): if not woorden[i]["weg"]: uit.append(toon(i))
	return " ".join(uit)

func streep(i: int) -> void:
	if woorden[i]["weg"] or not open: return
	var r := Rect2(woorden[i]["p"], (woorden[i]["doel"] as Rect2).size)
	_krassen.append([r.position + Vector2(-5, r.size.y * 0.60), Vector2(r.end.x + 5, r.position.y + r.size.y * 0.46), 0.0, toon(i), r.position])
	woorden[i]["weg"] = true
	woorden[i]["a"] = 0.0
	if not _vast: leg()                                        # met de vinger nog op het papier blijft de rest staan, anders schuift het volgende woord eronder
	gestreept.emit(i)

func terug(i: int) -> void:
	woorden[i]["weg"] = false
	leg()
	woorden[i]["p"] = (woorden[i]["doel"] as Rect2).position + Vector2(0, 30)

func _bij(p: Vector2) -> int:
	for i in woorden.size():
		if woorden[i]["weg"]: continue
		var r := Rect2(woorden[i]["p"], (woorden[i]["doel"] as Rect2).size).grow_individual(3, 2, 3, 2)
		if r.has_point(p): return i
	return -1

func _has_point(p: Vector2) -> bool:          # ook de regels die buiten het kader hangen zijn te strepen
	return Rect2(0, 0, size.x, maxf(size.y, aantal_regels() * regelhoog() + 12.0)).has_point(p)

func _gui_input(e: InputEvent) -> void:
	var v := Krant.vinger(e)
	if v.is_empty() or not open: return
	accept_event()
	var hier: Vector2 = v["p"]
	match v["doet"]:
		"neer":
			_vast = true
			_veeg = PackedVector2Array([hier])
			_veeg_t = 0.0
		"op":
			_vast = false
			if _veeg.is_empty(): return
			leg()
			var ver := 0.0
			for q in _veeg: ver = maxf(ver, q.distance_to(_veeg[0]))
			if ver < 12.0:                                      # een tik telt ook
				var i := _bij(hier)
				if i >= 0: streep(i)
			losgelaten.emit()
		"sleep":
			if not _vast or _veeg.is_empty(): return
			var was := _veeg[-1]
			_veeg.append(hier)
			_veeg_t = 0.0
			for n in range(1, ceili(was.distance_to(hier) / 5.0) + 1):        # op een traag toestel liggen twee punten ver uit elkaar: loop de hele lijn na
				var q := was.move_toward(hier, n * 5.0)
				var i := _bij(q)                                   # het midden van een woord moet geraakt zijn: dan wordt het buurwoord niet per ongeluk mee gestreept
				if i < 0: continue
				var r := Rect2(woorden[i]["p"], (woorden[i]["doel"] as Rect2).size)
				if absf(q.x - r.get_center().x) < maxf(10.0, r.size.x * 0.22) and _veeg[0].distance_to(q) > 12.0: streep(i)

func _process(dt: float) -> void:
	_veeg_t += dt
	if not _vast and _veeg_t > 0.35 and not _veeg.is_empty(): _veeg = PackedVector2Array()
	for k: Array in _krassen: if not _vast: k[2] += dt
	_krassen = _krassen.filter(func(k: Array) -> bool: return k[2] < 0.55)
	for w: Dictionary in woorden:
		if w["weg"]: continue
		w["p"] = (w["p"] as Vector2).lerp((w["doel"] as Rect2).position, 1.0 - exp(-dt * 13.0))
		w["a"] = move_toward(w["a"], 1.0, dt * 5.0)
	queue_redraw()

func _draw() -> void:
	var l := letter()
	var te_lang := not past()
	for i in woorden.size():
		var w: Dictionary = woorden[i]
		if w["weg"]: continue
		var p: Vector2 = w["p"]
		if int(w["regel"]) >= regels:                            # dit valt buiten het kader: op een strookje papier, over de foto
			draw_rect(Rect2(p + Vector2(-6, 1), Vector2((w["doel"] as Rect2).size.x + 12, regelhoog() - 3)), Color(0, 0, 0, 0.18))
			draw_rect(Rect2(p + Vector2(-7, -1), Vector2((w["doel"] as Rect2).size.x + 14, regelhoog() - 3)), Color("fbe4dc"))
		draw_string(l, p + Vector2(0, l.get_ascent(px) - px * 0.08), toon(i), HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(Krant.ROOD if int(w["regel"]) >= regels else Krant.INKT, w["a"]))
	for k: Array in _krassen:
		var u: float = k[2] / 0.55
		var a := 1.0 - maxf(0.0, (u - 0.45) / 0.55)
		draw_string(l, (k[4] as Vector2) + Vector2(0, l.get_ascent(px) - px * 0.08 + u * u * 26.0), k[3], HORIZONTAL_ALIGNMENT_LEFT, -1, px, Color(Krant.GRIJS, a * 0.9))
		_potlood(k[0] + Vector2(0, u * u * 26.0), (k[0] as Vector2).lerp(k[1], minf(1.0, u * 5.0)) + Vector2(0, u * u * 26.0), a)
	if _veeg.size() > 1:
		for i in range(1, _veeg.size()): draw_line(_veeg[i - 1], _veeg[i], Color(Krant.ROOD, 0.75 * clampf(1.0 - _veeg_t / 0.35, 0.0, 1.0)), 4.0)
	if te_lang: pass

func _potlood(a: Vector2, b: Vector2, sterk: float) -> void:
	var n := int(a.distance_to(b) / 7.0) + 1
	var was := a
	for i in range(1, n + 1):
		var q := a.lerp(b, float(i) / n) + Vector2(0, sin(i * 2.3) * 1.4)
		draw_line(was, q, Color(Krant.ROOD, 0.85 * sterk), 4.5)
		draw_line(was + Vector2(0, 2), q + Vector2(0, 2.6), Color(Krant.ROOD, 0.45 * sterk), 2.0)
		was = q
