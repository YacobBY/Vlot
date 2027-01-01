# SPDX-License-Identifier: GPL-3.0-or-later
class_name Keuze
extends Control
## Wat jij zegt (verhaal 3): onder in beeld staan een paar zinnen, of het begin van een zin met een paar woorden eronder, en het kind kiest er een. Die lees je; er is geen stem bij.
##   var nr := await r.kies(["Ja, lekker!", "Graag.", "Straks."])            var nr := await r.kies(["pet", "raket", "hoed"], "Ik ben het maar, met mijn")
signal gekozen(nr: int)
signal terug()
var opties: Array = []
var begin := ""
var nr := -1
var wijst := -1                         ## hier wijst het handje naar
var gesprek: Control                    ## praat er iemand, dan gaan de zinnen even opzij
var _vakken: Array[Rect2] = []
var _maat := 20
var _druk := -2
var _t := 0.0

func _init() -> void:
	name = "keuze"
	mouse_filter = Control.MOUSE_FILTER_STOP

## Over de tas heen, en met veel zinnen een stukje hoger: elke zin is groot genoeg voor een vinger.
func leg(r: Rect2) -> void:
	var nodig := 12.0 + (34.0 if begin != "" else 0.0) + ceili(opties.size() / (2.0 if begin != "" else 1.0)) * 50.0 + 8.0 + Hoofd.randen[3]
	var hoog := clampf(nodig, r.size.y, r.size.y + 46.0)
	position = Vector2(r.position.x, r.end.y - hoog)
	size = Vector2(r.size.x, hoog)
	_vakken.clear()
	var b := size.x - 20.0
	var top := 12.0 + (34.0 if begin != "" else 0.0)
	var h := size.y - Hoofd.randen[3] - top - 8.0
	_maat = 21 if size.x < 470.0 else 25
	var breed := func(m: int) -> float: return opties.reduce(func(w: float, q: String) -> float: return maxf(w, Stijl.LEES_VET.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x), 0.0)
	var kol := 2 if opties.size() > 2 and breed.call(_maat) < b * 0.5 - 34.0 else 1
	if opties.size() == 2 and breed.call(_maat) < b * 0.5 - 34.0: kol = 2
	var rijen := ceili(float(opties.size()) / kol)
	while _maat > 13 and (breed.call(_maat) > b / kol - 30.0 or _maat * 1.5 > h / rijen - 6.0): _maat -= 1
	var rij := minf(h / rijen, 62.0)
	for i in opties.size(): _vakken.append(Rect2(10.0 + (i % kol) * (b / kol) + 2.0, top + (h - rij * rijen) * 0.5 + (i / kol) * rij + 2.0, b / kol - 4.0, rij - 6.0))
	queue_redraw()

func _terug_vak() -> Rect2: return Rect2(size.x - 50, -54, 46, 46)
func _has_point(p: Vector2) -> bool: return Rect2(Vector2.ZERO, size).has_point(p) or _terug_vak().has_point(p)
func vlakken() -> Dictionary:
	var uit := {}
	if visible: for i in _vakken.size(): uit["keus:%d" % i] = Rect2(global_position + _vakken[i].position, _vakken[i].size)
	return uit

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or nr >= 0: return
	if not (e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT): return
	accept_event()
	var op := _op(e.position)
	if e.pressed: _druk = op
	else:
		if op == _druk and op >= 0: kies(op)
		elif op == _druk and op == -1: terug.emit()
		_druk = -2
	queue_redraw()
func _op(p: Vector2) -> int:
	if _terug_vak().has_point(p): return -1
	for i in _vakken.size(): if _vakken[i].grow(3.0).has_point(p): return i
	return -2

func kies(i: int) -> void:
	nr = i
	Geluid.speel("kies")
	gekozen.emit(i)

func _process(delta: float) -> void:
	_t += delta
	visible = gesprek == null or not is_instance_valid(gesprek) or not gesprek.visible
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Stijl.ROOM)
	draw_rect(Rect2(0, 0, size.x, PixelVak.PX * 2.0), Stijl.RAND)
	if begin != "":
		var m := 20
		while m > 13 and Stijl.LEES.get_string_size(begin + " ...", HORIZONTAL_ALIGNMENT_LEFT, -1, m).x > size.x - 30.0: m -= 1
		draw_string(Stijl.LEES, Vector2(16, 33), begin + " ...", HORIZONTAL_ALIGNMENT_LEFT, -1, m, Stijl.INKT)
	for i in _vakken.size():
		var v := _vakken[i]
		var aan := i == nr or i == _druk or i == wijst and fmod(_t, 0.9) < 0.5
		draw_style_box(PixelVak.maak(Color("ffe9a8") if aan else Stijl.PAPIER, Stijl.RAND, Vector2.ZERO, 2 if i != _druk else 0), v)
		draw_string(Stijl.LEES_VET, v.get_center() + Vector2(-Stijl.LEES_VET.get_string_size(opties[i], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat).x * 0.5, _maat * 0.36), opties[i], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat, Stijl.INKT)
	var k := _terug_vak()
	draw_style_box(PixelVak.maak(Color("F9D9C8"), Color("7d3329"), Vector2.ZERO), k)
	var c := k.get_center() - Vector2(0, 2)
	draw_line(c + Vector2(-9, 0), c + Vector2(11, 0), Color("7d3329"), 4.0)
	draw_polyline(PackedVector2Array([c + Vector2(-1, -9), c + Vector2(-10, 0), c + Vector2(-1, 9)]), Color("7d3329"), 4.0)
