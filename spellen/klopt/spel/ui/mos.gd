# SPDX-License-Identifier: GPL-3.0-or-later
class_name Mos
extends Control
## Onder het mos staat iets. Het kind veegt met zijn vinger, en regel voor regel komt de tekst vrij.
##   var m := Mos.maak(["Wie wenst ...", "..."], "mos", boven)      m.vrij.connect(f(nr))      m.klaar.connect(f)        soort: "mos" op een stenen rand, of "bast" over een ijzeren bord
signal vrij(nr: int)
signal klaar()
const CEL := 11.0
var regels: Array = []
var soort := "mos"
var onder := 0.0
var bezig := false
var _weg := {}                           ## cel (Vector2i) -> true: hier is geveegd
var _los: Array = []                     ## plukjes die vallen: [p, v, t, kleur]
var _vrij: Array[int] = []
var _rijen: Array = []                   ## per regel: Rect2
var _maat := 20
var _sleep := false
var _was := Vector2.INF
var _t := 0.0
var _ritsel := 0.0
var _knop := Button.new()
var _hand := Sprite2D.new()
var _doet := -1.0

static func maak(regels_: Array, soort_: String, onder_: float) -> Mos:
	var m := Mos.new()
	m.regels = regels_
	m.soort = soort_
	m.onder = onder_
	return m

func _ready() -> void:
	name = "mos"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_knop.name = "verder"
	_knop.text = "Gelezen"
	_knop.focus_mode = Control.FOCUS_NONE
	_knop.hide()
	_knop.pressed.connect(func() -> void:
		Geluid.speel("blad")
		klaar.emit())
	add_child(_knop)
	_hand.texture = Platen.plaat("gemeen", "klein/hand").tex
	_hand.scale = Vector2(3.2, 3.2)
	_hand.centered = false
	_hand.hide()
	add_child(_hand)
	resized.connect(_leg)
	_leg()
	Vinger.doof()

func _steen() -> Rect2: return Rect2(maxf(6.0, size.x * 0.5 - 290.0), onder + 8.0, minf(size.x - 12.0, 580.0), size.y - onder - Hoofd.randen[3] - 16.0)
func _leg() -> void:
	var s := _steen()
	var b := s.size.x - 30.0
	for m in range(26, 14, -1):
		_maat = m
		_rijen = []
		var y := s.position.y + 16.0
		for t: String in regels:
			var h := Stijl.LEES_VET.get_multiline_string_size(t, HORIZONTAL_ALIGNMENT_CENTER, b, m).y
			_rijen.append(Rect2(s.position.x + 15.0, y, b, h))
			y += h + 13.0
		if y <= s.end.y - 52.0: break
	_knop.size = Vector2(170, 46)
	_knop.position = Vector2((size.x - 170.0) * 0.5, s.end.y - 50.0)
	queue_redraw()

func rij_vlak(nr: int) -> Rect2: return Rect2(global_position + (_rijen[nr] as Rect2).position, (_rijen[nr] as Rect2).size)
func nog() -> Array: return range(regels.size()).filter(func(i: int) -> bool: return not i in _vrij)

func _cellen(nr: int) -> Array:
	var r: Rect2 = (_rijen[nr] as Rect2).grow_individual(8, 6, 8, 6)
	var uit := []
	for y in range(int(r.position.y / CEL), int(r.end.y / CEL) + 1): for x in range(int(r.position.x / CEL), int(r.end.x / CEL) + 1): uit.append(Vector2i(x, y))
	return uit

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	accept_event()
	if e is InputEventScreenTouch or e is InputEventMouseButton:
		_sleep = e.pressed
		_was = e.position if e.pressed else Vector2.INF
		if e.pressed: veeg(e.position, e.position)
	elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and _sleep:
		veeg(_was if _was != Vector2.INF else e.position, e.position)
		_was = e.position

## Een veeg van hier naar daar.
func veeg(a: Vector2, b: Vector2) -> void:
	_doet = -1.0
	var n := 0
	for i in int(a.distance_to(b) / 8.0) + 1:
		var p := a.lerp(b, i / maxf(1.0, int(a.distance_to(b) / 8.0)))
		for y in range(-2, 3): for x in range(-3, 4):
			var c := Vector2i(int(p.x / CEL) + x, int(p.y / CEL) + y)
			if _weg.has(c) or Vector2(x, y * 1.2).length() > 2.9 or Vector2(c) * CEL != (Vector2(c) * CEL).clamp(_steen().position - Vector2(CEL, CEL), _steen().end): continue
			_weg[c] = true
			n += 1
			if n % 3 == 0: _los.append([Vector2(c) * CEL, Vector2(randf_range(-40, 40), randf_range(-60, 10)), 0.0, _kleur(c)])
	_ritsel += a.distance_to(b)
	if n > 0 and _ritsel > 40.0:
		_ritsel = 0.0
		Geluid.speel("ritsel", -10.0)
	for nr: int in nog():
		var l := _cellen(nr)
		if l.filter(func(c: Vector2i) -> bool: return _weg.has(c)).size() > l.size() * 0.62: maak_vrij(nr)

func maak_vrij(nr: int) -> void:
	if nr in _vrij: return
	_vrij.append(nr)
	for c: Vector2i in _cellen(nr):
		if not _weg.has(c) and randf() < 0.5: _los.append([Vector2(c) * CEL, Vector2(randf_range(-20, 20), 0), 0.0, _kleur(c)])
		_weg[c] = true
	Geluid.speel("plof", -6.0)
	vrij.emit(nr)
	if nog().is_empty(): _knop.show()

func doe_voor() -> void: _doet = 0.0

func _kleur(c: Vector2i) -> Color:
	var n := hash(c) % 5
	return [Color("6f9a4c"), Color("5d8743"), Color("83ab58"), Color("4e7540"), Color("94b964")][n] if soort == "mos" else [Color("8a6a4c"), Color("76583f"), Color("9a7856"), Color("664a38"), Color("a58562")][n]

func _process(delta: float) -> void:
	_t += delta
	for q: Array in _los:
		q[2] += delta
		q[1].y += 420.0 * delta
		q[0] += q[1] * delta
	_los = _los.filter(func(q: Array) -> bool: return q[2] < 1.2)
	_hand.visible = _doet >= 0.0 and not nog().is_empty()
	if _doet >= 0.0:
		_doet += delta
		if not nog().is_empty():
			var r: Rect2 = _rijen[nog()[0]]
			_hand.position = Vector2(lerpf(r.position.x + 20.0, r.end.x - 40.0, 0.5 - 0.5 * cos(_doet * 2.4)), r.get_center().y)
		if _doet > 5.0: _doet = -1.0
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, onder, size.x, size.y - onder), Color("3b5148") if soort == "mos" else Color("4a3a33"))
	var s := _steen()
	var steen := Color("cfc9c0") if soort == "mos" else Color("3f5a70")
	draw_rect(Rect2(s.position + Vector2(3, 5), s.size), Color(0.05, 0.05, 0.08, 0.35))
	draw_rect(s, steen.darkened(0.45))
	draw_rect(s.grow(-3.0), steen)
	var toeval := RandomNumberGenerator.new()
	toeval.seed = 11
	for i in 70: draw_rect(Rect2(s.position + Vector2(toeval.randf() * (s.size.x - 12.0), toeval.randf() * (s.size.y - 6.0)), Vector2(toeval.randi_range(3, 10), 2)), Color(steen.darkened(0.12) if i % 2 else steen.lightened(0.14), 0.8))
	for i in regels.size():
		var r: Rect2 = _rijen[i]
		var p := r.position + Vector2(0, Stijl.LEES_VET.get_ascent(_maat))
		if soort == "mos":                                     # uitgehakt: een lichte rand onder, een donkere letter
			draw_multiline_string(Stijl.LEES_VET, p + Vector2(0.8, 1.4), regels[i], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, _maat, -1, Color("f4f0e6"))
			draw_multiline_string(Stijl.LEES_VET, p, regels[i], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, _maat, -1, Color("4c4752"))
		else: draw_multiline_string(Stijl.LEES_VET, p, regels[i], HORIZONTAL_ALIGNMENT_CENTER, r.size.x, _maat, -1, Color("fff4dc"))
	for y in range(int(s.position.y / CEL), int(s.end.y / CEL) + 1): for x in range(int(s.position.x / CEL), int(s.end.x / CEL) + 1):
		var c := Vector2i(x, y)
		if _weg.has(c) or nog().is_empty() and y * CEL > s.end.y - 60.0: continue
		var k := _kleur(c)
		var q := Vector2(c) * CEL
		draw_rect(Rect2(q, Vector2(CEL + 1.0, CEL + 1.0)), k)
		draw_rect(Rect2(q + Vector2(hash(c) % 7, (hash(c) / 7) % 5), Vector2(4, 3)), k.lightened(0.18))
		if _weg.has(Vector2i(x, y + 1)): draw_rect(Rect2(q + Vector2(0, CEL), Vector2(CEL, 3)), Color(0.1, 0.12, 0.1, 0.28))
	for q: Array in _los: draw_rect(Rect2(q[0], Vector2(7, 6)), Color(q[3], 1.0 - q[2] / 1.2))
