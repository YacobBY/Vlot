# SPDX-License-Identifier: GPL-3.0-or-later
class_name Briefje
extends Control
## Zelf iets opschrijven: het kind sleept (of tikt) stroken in zijn eigen handschrift naar een leeg vel. Niet alles mag erop: dan gaat Haak erop zitten, en schuift de strook terug.
##   var b := Briefje.maak({"kop": "", "regels": 3, "stap": true, "knop": "Naar Bever", "stroken": [{"id": "uur", "t": "kom om twaalf uur naar de schuur", "regel": 0}]})
##   b.legt.connect(f(id))  -> daarna  b.neem(id)  of  b.weiger(id)          b.af.connect(f)      b.ligt()  = wat er nu op staat
signal legt(id: String)
signal af()
var o := {}
var bezig := false
var _plek := {}                          ## id -> true: hij ligt op het vel
var _p := {}                             ## id -> waar hij nu is (linksboven)
var _pak := ""
var _greep := Vector2.ZERO
var _van := Vector2.ZERO
var _vinger := Vinger.new()
var _knop := Button.new()
var _haak := ""                          ## op deze strook zit Haak
var _t := 0.0

static func maak(o_: Dictionary) -> Briefje:
	var b := Briefje.new()
	b.o = o_
	return b

func _ready() -> void:
	name = "briefje"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_knop.name = "klaar"
	_knop.text = str(o.get("knop", "Klaar"))
	_knop.focus_mode = Control.FOCUS_NONE
	_knop.visible = false
	_knop.pressed.connect(func() -> void: if not bezig: af.emit())
	add_child(_knop)
	resized.connect(_leg)
	_leg()
	Geluid.speel("papier")
	Vinger.doof()

func _m() -> int: return 20 if size.x < 420.0 else 24
func _sb() -> float: return minf(size.x - 24.0, 460.0)
func _sh(id: String) -> float:
	var s := _strook(id)
	return Stijl.LEES.get_multiline_string_size(str(s["t"]), HORIZONTAL_ALIGNMENT_LEFT, _sb() - 30.0, _m()).y + 16.0
func _strook(id: String) -> Dictionary:
	for s: Dictionary in o["stroken"]: if s["id"] == id: return s
	return {}
func _ids() -> Array: return o["stroken"].map(func(s: Dictionary) -> String: return s["id"])
func vel() -> Rect2:
	var h := 40.0 + (34.0 if o.get("kop", "") != "" else 0.0) + int(o["regels"]) * (_m() * 2.6 + 10.0)
	return Rect2((size.x - _sb()) * 0.5, Hoofd.randen[1] + 62.0, _sb(), h)
func _regel_y(nr: int) -> float: return vel().position.y + 20.0 + (34.0 if o.get("kop", "") != "" else 0.0) + nr * (_m() * 2.6 + 10.0)
func _thuis(id: String) -> Vector2:
	var y := maxf(vel().end.y + 74.0, size.y * 0.52)
	for q: String in _ids():
		if q == id: return Vector2((size.x - _sb()) * 0.5, y)
		y += _sh(q) + 9.0
	return Vector2.ZERO
## Op welke regel van het vel een strook ligt. Bij stappen schuiven ze aan: "Stap 1" staat bovenaan, ook als de regel erboven nog niet gelegd is (er stond "Stap 1: vraag niets" op de tweede regel, met een lege erboven).
func _rij(id: String) -> int:
	var r := int(_strook(id)["regel"])
	return _ids().filter(func(q: String) -> bool: return q != id and _plek.has(q) and int(_strook(q)["regel"]) < r).size() if o.get("stap", false) else r
func _doel(id: String) -> Vector2: return Vector2(vel().position.x, _regel_y(_rij(id))) if _plek.has(id) else _thuis(id)

func _leg() -> void:
	for id: String in _ids(): _p[id] = _doel(id)
	_knop.size = Vector2(190, 50)
	_knop.position = Vector2((size.x - 190.0) * 0.5, vel().end.y + 12.0)

func ligt() -> Array: return _ids().filter(func(id: String) -> bool: return _plek.has(id))
func los() -> Array: return _ids().filter(func(id: String) -> bool: return not _plek.has(id))

func neem(id: String) -> void:
	_plek[id] = true
	bezig = false
	Geluid.speel("past")
	_knop.visible = o.get("knop", "") != "" and ligt().size() > 0
	if Hoofd.rust: _p[id] = _doel(id)

## Haak ging erop zitten: hij mag er niet op.
func weiger(id: String) -> void:
	_haak = ""
	bezig = false
	Geluid.speel("schuif", -6.0)
	if Hoofd.rust: _p[id] = _doel(id)

func haak_op(id: String) -> void:
	_haak = id
	Geluid.speel("vleugels", -6.0)

## Deze strook komt boven het vel te hangen; de regie zegt of hij mag.
func bied(id: String) -> void:
	if bezig or _plek.has(id): return
	bezig = true
	legt.emit(id)

func strook_vlak(id: String) -> Rect2: return Rect2(global_position + _p[id], Vector2(_sb(), _sh(id)))

func _gui_input(e: InputEvent) -> void:
	var w := _vinger.wat(e)
	accept_event()
	if bezig: return
	if w == "neer":
		for id: String in _ids(): if Rect2(_p[id], Vector2(_sb(), _sh(id))).has_point(e.position): _pak = id
		if _pak != "":
			_greep = e.position - _p[_pak]
			_van = e.position
			Geluid.speel("blad")
	elif w == "sleep" and _pak != "": _p[_pak] = e.position - _greep
	elif w == "op" and _pak != "":
		var id := _pak
		_pak = ""
		var getikt: bool = e.position.distance_to(_van) < 9.0
		var op_vel: bool = (_p[id] as Vector2).y < vel().end.y - 6.0
		if _plek.has(id):
			if getikt or not op_vel:                             # van het vel af mag altijd
				_plek.erase(id)
				Geluid.speel("schuif", -6.0)
				_knop.visible = o.get("knop", "") != "" and ligt().size() > 0
		elif getikt or op_vel: bied(id)

func _process(delta: float) -> void:
	_t += delta
	for id: String in _ids(): if id != _pak:
		var naar := _doel(id)
		if bezig and id == _haak or bezig and not _plek.has(id) and _haak == "" and id == _wacht_op: naar = Vector2(vel().position.x, vel().end.y - 30.0)      # hij hangt boven de rand van het vel
		_p[id] = (_p[id] as Vector2).lerp(naar, minf(1.0, delta * 11.0))
	queue_redraw()

var _wacht_op := ""

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.09, 0.2, 0.72))
	var v := vel()
	draw_rect(Rect2(v.position + Vector2(4, 6), v.size), Color(0.05, 0.03, 0.1, 0.35))
	draw_rect(v.grow(1.5), Color("8a6a48"))
	draw_rect(v, Color("fbf3dc"))
	draw_circle(Vector2(v.get_center().x, v.position.y + 7.0), 6.0, Color("b9382e"))
	draw_circle(Vector2(v.get_center().x - 1.5, v.position.y + 5.5), 2.0, Color("f0a090"))
	if o.get("kop", "") != "": draw_string(Stijl.LEES_VET, v.position + Vector2(16.0, 38.0), str(o["kop"]), HORIZONTAL_ALIGNMENT_LEFT, -1, _m() + 3, Color("3d3245"))
	for nr in int(o["regels"]):
		var y := _regel_y(nr)
		if not o.get("stap", false) or _ids().any(func(id: String) -> bool: return _plek.has(id) and _rij(id) == nr): continue
		draw_rect(Rect2(v.position.x + 16.0, y + _m() * 1.5, v.size.x - 32.0, 1.5), Color("d9c79c"))
	for id: String in _ids().filter(func(q: String) -> bool: return q != _pak) + ([_pak] if _pak != "" else []): _teken(id)

func _teken(id: String) -> void:
	var p: Vector2 = _p[id]
	var m := Vector2(_sb(), _sh(id))
	var vast_ := _plek.has(id) and id != _pak
	if not vast_:
		draw_rect(Rect2(p + Vector2(3, 5), m), Color(0.05, 0.03, 0.1, 0.3))
		draw_rect(Rect2(p, m).grow(1.5), Color("7d5c3e"))
		draw_rect(Rect2(p, m), Color("fffaf0"))
	var t := str(_strook(id)["t"])
	if vast_ and o.get("stap", false):                       # op het vel wordt het een stap: genummerd naar wat erboven staat
		var nr := ligt().filter(func(q: String) -> bool: return int(_strook(q)["regel"]) < int(_strook(id)["regel"])).size() + 1
		t = "Stap %d: %s" % [nr, t]
	draw_multiline_string(Stijl.LEES, p + Vector2(15.0, 8.0 + Stijl.LEES.get_ascent(_m())), t, HORIZONTAL_ALIGNMENT_LEFT, m.x - 30.0, _m(), -1, Color("2b62a3"))
	if _haak == id:                                          # Haak zit erop, en gaat er niet af
		var q := Platen.dier("ekster", "rust", 3)
		if q != null: draw_texture_rect(q.tex, Rect2(p + Vector2(m.x * 0.42, 6.0 + sin(_t * 9.0) * 1.0) + q.schuif * 2.0, q.maat() * 2.0), false)
