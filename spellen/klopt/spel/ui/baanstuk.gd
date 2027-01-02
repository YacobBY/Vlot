# SPDX-License-Identifier: GPL-3.0-or-later
class_name Baanstuk
extends Control
## De vijf witte stukken straat. Ze zijn van elkaar afgescheurd: elke rand past maar op een andere. Het kind schuift ze op volgorde; passen er twee, dan klikken ze in elkaar.
##   var b := Baanstuk.maak(["wolf", "hamster", "geit", "reiger", "meeuw"])      b.heel.connect(f)
signal heel()
const GOED: Array[String] = ["geit", "reiger", "hamster", "meeuw", "wolf"]
const WIE := {"geit": "geit@cafe", "reiger": "reiger@kettingsok", "hamster": "hamster", "meeuw": "meeuw", "wolf": "wolf"}
var volgorde: Array = []
var bezig := false
var onder := 0.0
var _x := {}                             ## stuk -> waar het nu ligt (het midden)
var _pak := ""
var _vinger := Vinger.new()
var _van := Vector2.ZERO
var _past := 0
var _t := 0.0
var _gloed := 0.0
var _hoog := {}                          ## stuk -> zoveel opgetild
var _wenk: Array = []                    ## deze twee horen naast elkaar: hun rand licht even op
var _wenk_t := 0.0

static func maak(rij: Array, onder_: float) -> Baanstuk:
	var b := Baanstuk.new()
	b.volgorde = rij.duplicate()
	b.onder = onder_
	return b

func _ready() -> void:
	name = "baanstuk"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in volgorde.size(): _x[volgorde[i]] = _plek(i)
	resized.connect(func() -> void: for i in volgorde.size(): _x[volgorde[i]] = _plek(i))
	_past = _passend()
	Geluid.speel("papier")
	Vinger.doof()

func _b() -> float: return minf((size.x - 24.0) / 5.0, 116.0)
func _h() -> float: return minf(_b() * 1.15, 120.0)
func _y() -> float: return onder + (size.y - Hoofd.randen[3] - onder) * 0.44
func _plek(i: int) -> float: return size.x * 0.5 + (i - 2) * _b() + (0.0 if _gloed > 0.0 else 0.0)

## De rand tussen stuk `nr - 1` en stuk `nr`: hoe ver hij op hoogte v (0 boven, 1 onder) naar rechts uitsteekt.
static func rand(nr: int, v: float) -> float:
	match nr:
		1: return 1.0 - absf(v * 2.0 - 1.0) * 2.0                  # een grote punt
		2: return sin(v * TAU * 1.5)                              # golven
		3: return -0.9 if v < 0.34 else 0.9 if v < 0.67 else -0.2      # een trapje
		4: return absf(fposmod(v * 4.0, 1.0) * 2.0 - 1.0) * 2.0 - 1.0      # vier tandjes
	return 0.0

func _vorm(id: String, c: Vector2) -> PackedVector2Array:
	var nr := GOED.find(id)
	var uit := PackedVector2Array()
	var b := _b() * 0.5
	var h := _h()
	var a := _b() * 0.13
	for i in 25: uit.append(c + Vector2(b + a * rand(nr + 1, i / 24.0), h * (i / 24.0 - 0.5)))
	for i in range(24, -1, -1): uit.append(c + Vector2(-b + a * rand(nr, i / 24.0), h * (i / 24.0 - 0.5)))
	return uit

func _passend() -> int:
	var n := 0
	for i in range(1, 5): if GOED.find(volgorde[i]) == GOED.find(volgorde[i - 1]) + 1: n += 1
	return n

func stuk_vlak(id: String) -> Rect2: return Rect2(global_position + Vector2(_x[id] - _b() * 0.5, _y() - _h() * 0.5), Vector2(_b(), _h()))

func _gui_input(e: InputEvent) -> void:
	var w := _vinger.wat(e)
	accept_event()
	if bezig: return
	if w == "neer":
		for id: String in volgorde: if Rect2(_x[id] - _b() * 0.5, _y() - _h() * 0.7, _b(), _h() * 1.4).has_point(e.position): _pak = id
		_van = e.position
		if _pak != "": Geluid.speel("blad")
	elif w == "sleep" and _pak != "":
		_x[_pak] = clampf(_x[_pak] + e.position.x - _van.x, _b() * 0.4, size.x - _b() * 0.4)
		_van = e.position
		var nr := clampi(roundi((_x[_pak] - size.x * 0.5) / _b()) + 2, 0, 4)
		if nr != volgorde.find(_pak):
			volgorde.erase(_pak)
			volgorde.insert(nr, _pak)
			Geluid.speel("schuif", -8.0)
	elif w == "op" and _pak != "":
		_pak = ""
		kijk()

## Wie er niet uitkomt: twee stukken die aan elkaar horen en nog niet naast elkaar liggen lichten een paar tellen op, aan de rand waar ze passen.
func wenk() -> void:
	for i in 4:
		var l := volgorde.find(GOED[i])
		if l == 4 or volgorde[l + 1] != GOED[i + 1]:
			_wenk = [GOED[i], GOED[i + 1]]
			_wenk_t = 4.0
			return

## Past er iets? Dan klikt het.
func kijk() -> void:
	var n := _passend()
	if n > _past: Geluid.speel("past")
	else: Geluid.speel("plof", -12.0)
	_past = n
	if n == 4 and volgorde == Array(GOED) and not bezig:
		bezig = true
		_gloed = 1.0
		if not Hoofd.rust: await get_tree().create_timer(0.8).timeout
		heel.emit()

func _process(delta: float) -> void:
	_t += delta
	_wenk_t = maxf(0.0, _wenk_t - delta)
	for i in volgorde.size():
		var id: String = volgorde[i]
		_hoog[id] = move_toward(_hoog.get(id, 0.0), 1.0 if id == _pak else 0.0, delta * 6.0)
		if id != _pak: _x[id] = lerpf(_x[id], _plek(i), minf(1.0, delta * 13.0))
	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, onder, size.x, size.y - onder), Color("8d8296"))
	var toeval := RandomNumberGenerator.new()
	toeval.seed = 5
	for y in int((size.y - onder) / 23.0) + 1: for x in int(size.x / 40.0) + 2:
		draw_rect(Rect2(x * 40.0 - (20.0 if y % 2 else 0.0) + 2.0, onder + y * 23.0 + 2.0, 36.0, 19.0), Color("9a8fa3") if toeval.randf() < 0.5 else Color("85798f"))
	draw_rect(Rect2(0, onder, size.x, 3.0), Color("4f4560"))
	for id: String in volgorde.filter(func(q: String) -> bool: return q != _pak) + ([_pak] if _pak != "" else []):
		var i := volgorde.find(id)
		var nr := GOED.find(id)
		var los_r := i < 4 and GOED.find(volgorde[i + 1]) != nr + 1
		var c := Vector2(_x[id], _y() - 9.0 * float(_hoog.get(id, 0.0)) + (sin(_t * 1.7 + nr) * 1.2 if los_r and _pak == "" else 0.0))
		var v := _vorm(id, c)
		var s := PackedVector2Array()
		for q in v: s.append(q + Vector2(3, 5 + 6.0 * float(_hoog.get(id, 0.0))))
		draw_colored_polygon(s, Color(0.16, 0.10, 0.2, 0.35))
		draw_colored_polygon(v, Color("fffefa"))
		var om := v.duplicate()
		om.append(v[0])
		draw_polyline(om, Color("c9b48a") if _gloed <= 0.0 else Color("e0b060"), 2.5)
		if _wenk_t > 0.0 and id in _wenk and _gloed <= 0.0:       # de rand die past: rechts van het ene stuk, links van het andere
			var k := v.slice(0, 25) if id == _wenk[0] else v.slice(25, 50)
			draw_polyline(k, Color("f2a93b", clampf(_wenk_t, 0.0, 1.0) * (0.65 + 0.35 * sin(_t * 7.0))), 6.0)
		var h := Platen.portret(str(WIE[id]).get_slice("@", 0), "neutraal", 0, str(WIE[id]).get_slice("@", 1) if str(WIE[id]).contains("@") else "")
		if h != null: draw_texture_rect(h.tex, Rect2(c - h.maat() * 0.22 * _b() / 68.0, h.maat() * 0.44 * _b() / 68.0), false, Color(1, 1, 1, 0.9))
