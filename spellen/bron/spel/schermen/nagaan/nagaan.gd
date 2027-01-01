# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Nagaan (verhaal 3, hoofdstuk 2): de valse krant, in losse zinnen geknipt. Tik een zin aan, en je ziet de plek waar hij over gaat. Dan leg je hem in een bakje: waar, niet waar, of waar geworden.
## Er is geen goed of fout: de zin blijft liggen waar het kind hem legt, en door het raampje van het bakje blijf je de plek zien. Een tik op een bakje haalt de bovenste er weer uit.
##   var u := await Hoofd.nu.vraag("nagaan")       u = {"bakken": [[0, 5], [2], [3, 4]]}
const HOUT := preload("res://beeld/krant/bureau.png")
const ZINNEN := [["De pont naar de overkant vaart sinds vanochtend weer.", "pont"], ["Reiger bleef vier dagen aan wal.", "reiger"], ["Gisteren haalde hij zelf de burgemeester uit de gracht.", "gracht"], ["„Ik was bang,” zegt hij, „en nu niet meer.”", "bang"], ["Zeehond stond al klaar met brood.", "brood"],
	["Wie wil oversteken, kan dat de hele dag, tot het licht uitgaat.", "vol"], ["Weer blijft wisselvallig.", "weer0"], ["Vergadering verplaatst naar dinsdag.", "zaal"], ["Lantaarn op de brug gemaakt.", "lantaarn"]]
const BAK := [["bakje_groen", "waar"], ["bakje_rood", "niet waar"], ["bakje_geel", "waar geworden"]]
var bakken: Array = [[], [], []]
var _stapel: Array = range(9)
var _gezien := false                     ## de bovenste zin is al aangetikt
var _kijk := ""                          ## welke plek je nu ziet
var _was := ""
var _wissel := 1.0
var _beeld := {}
var _sleept := false
var _vinger := Vector2.ZERO
var _begin := Vector2.ZERO
var _vlucht := {}                        ## een zin die naar zijn bakje vliegt
var _t := 0.0
var _stil := 0.0
var _hint := 0
var _enzo := EnzoZegt.new()
var _weg := Button.new()
var _klaar := false
var _sluit := false

func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for q: Array in ZINNEN: _beeld[q[1]] = load("res://beeld/kijk/%s.png" % q[1])
	_beeld["weer1"] = load("res://beeld/kijk/weer1.png")
	_weg.name = "weg"
	_weg.text = "verder"
	_weg.focus_mode = Control.FOCUS_NONE
	_weg.pressed.connect(_leg_weg)
	_weg.hide()
	add_child(_weg)
	add_child(_enzo)
	resized.connect(_leg)
	_leg()

func _raam() -> Rect2:
	var v := veilig()
	var b := minf(size.x - 36.0, (v.size.y - 330.0) / 0.7)
	return Rect2((size.x - b) * 0.5, v.position.y + 14.0, b, b * 0.7)
func _bak(i: int) -> Rect2:
	var v := veilig()
	var s := minf((size.x - 20.0) / 3.0 / 84.0, 1.7)
	var m := Vector2(82, 80) * s
	return Rect2(size.x * 0.5 + (i - 1) * 84.0 * s - m.x * 0.5, v.end.y - m.y - 8.0, m.x, m.y)
func _zin_plek() -> Rect2:
	var r := _raam()
	var b := minf(size.x - 28.0, 500.0)
	return Rect2((size.x - b) * 0.5, r.end.y + 16.0, b, _bak(0).position.y - r.end.y - 40.0)

func _leg() -> void:
	var v := veilig()
	_weg.size = Vector2(150, 50)
	_weg.position = Vector2((size.x - 150.0) * 0.5, _zin_plek().get_center().y - 25.0)
	_enzo.leg(Vector2(size.x - 34.0, _raam().end.y - 4.0), Rect2(10.0, _raam().position.y + 6.0, size.x - 80.0, 96.0))

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION or _klaar: return
	if e is InputEventScreenTouch and e.index == 0 or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		_enzo.verder()
		_stil = 0.0
		if e.pressed:
			_begin = e.position
			_vinger = e.position
			if not _stapel.is_empty() and _zin_plek().grow(6.0).has_point(e.position): _sleept = true
			return
		var tik := e.position.distance_to(_begin) < 10.0 as bool
		var was := _sleept
		_sleept = false
		var i := _bak_op(e.position)
		if was and tik: _toon()
		elif was and i >= 0: _leg_in(i)
		elif tik and i >= 0:
			if not _stapel.is_empty() and _gezien: _leg_in(i)
			elif not (bakken[i] as Array).is_empty(): _haal_uit(i)
	elif (e is InputEventScreenDrag and e.index == 0 or e is InputEventMouseMotion) and _sleept: _vinger = e.position

func _bak_op(p: Vector2) -> int:
	for i in 3: if _bak(i).grow_individual(4, 26, 4, 10).has_point(p): return i
	return -1

## Het beeld draait naar de plek waar je het kunt zien.
func _toon() -> void:
	if _stapel.is_empty(): return
	_gezien = true
	_ga(ZINNEN[_stapel[0]][1])
func _ga(naam: String) -> void:
	if naam == _kijk: return
	_was = _kijk
	_kijk = naam
	Geluid.speel("zwiep", -8.0)
	_wissel = 0.0
	if Hoofd.rust: _wissel = 1.0
	else: create_tween().tween_property(self, "_wissel", 1.0, 0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

func _leg_in(i: int) -> void:
	var n: int = _stapel.pop_front()
	bakken[i].append(n)
	_gezien = false
	_ga(ZINNEN[n][1])
	_vlucht = {"n": n, "van": _vinger if _begin.distance_to(_vinger) > 12.0 else _zin_plek().get_center(), "naar": _bak(i).position + Vector2(_bak(i).size.x * 0.5, _bak(i).size.y * 0.55), "t": 0.0}
	Geluid.speel("plak", -4.0)
	if _stapel.is_empty(): _af()
func _haal_uit(i: int) -> void:
	_stapel.push_front(bakken[i].pop_back())
	_gezien = true
	_ga(ZINNEN[_stapel[0]][1])
	Geluid.speel("los", -6.0)

func _af() -> void:
	_klaar = true
	await get_tree().create_timer(0.9 if not Hoofd.rust else 0.01).timeout
	if not is_inside_tree(): return
	await _enzo.zeg("helft")
	if is_inside_tree(): _weg.show()

func _process(delta: float) -> void:
	_t += delta
	_stil += delta
	if not _vlucht.is_empty():
		_vlucht["t"] += delta * 3.4
		if _vlucht["t"] >= 1.0: _vlucht = {}
	if not _klaar and _stil > 7.0 and _hint == 0:
		_hint = 1
		_enzo.zeg("in_een_bakje")
	queue_redraw()

# ------------------------------------------------------------------ tekenen

func _plaatje(naam: String, r: Rect2) -> void:
	if naam == "":
		draw_rect(r, Color("39313f"))
		return
	var n := naam if naam != "weer0" else "weer%d" % (1 if fmod(_t, 4.2) > 2.4 else 0)      # zon, dan een bui, dan zon
	var wieg := roundf(sin(_t * 1.6)) if naam in ["pont", "vol"] else 0.0
	draw_texture_rect_region(_beeld[n], r, Rect2(0, 1.0 + wieg, 160, 110))
	if naam == "lantaarn": draw_circle(r.position + r.size * Vector2(0.5, 0.3), r.size.x * (0.07 + 0.004 * sin(_t * 5.0)), Color(1.0, 0.9, 0.6, 0.18))

func _regels(t: String, b: float, fs: float) -> Array: return Voorpagina.breek(t, Papier.letter("vals"), Papier.maat("vals", fs), b)
func _strookje(n: int, midden: Vector2, b: float, hoek := 0.0, schaal := 1.0) -> void:
	var fs := 20.0 if size.x < 470.0 else 24.0
	var l := _regels(ZINNEN[n][0], b - 24.0, fs)
	var m := Vector2(0, l.size() * fs * 1.25 + 16.0)
	for q: String in l: m.x = maxf(m.x, Papier.breed("vals", q, fs) + 24.0)
	draw_set_transform(midden, hoek, Vector2(schaal, schaal))
	draw_rect(Rect2(-m * 0.5 + Vector2(3, 5), m), Color(0.08, 0.05, 0.1, 0.4))
	draw_colored_polygon(Papier.schuif(Papier.rand(m, n * 13 + 5, 1, 22.0), -m * 0.5), Papier.van("vals")["papier"])
	var y := -m.y * 0.5 + 8.0 + fs * 0.95
	for q: String in l:
		draw_string(Papier.letter("vals"), Vector2(-Papier.breed("vals", q, fs) * 0.5, y), q, HORIZONTAL_ALIGNMENT_LEFT, -1, Papier.maat("vals", fs), Papier.van("vals")["inkt"])
		y += fs * 1.25
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	draw_texture_rect(HOUT, Rect2(Vector2.ZERO, Vector2(size.x, maxf(size.y, size.x * 2.25))), false, Color(0.9, 0.86, 0.95))
	var r := _raam()
	draw_rect(r.grow(8.0), Color("2a1f2b"))
	draw_rect(r.grow(6.0), Color("b98a5a"))
	draw_rect(r.grow(2.0), Color("2a1f2b"))
	if _wissel < 1.0:                                             # het ene beeld schuift weg, het andere komt erachteraan
		var d := roundf(r.size.x * _wissel)
		_deel(_was, r, -d)
		_deel(_kijk, r, r.size.x - d)
	else: _plaatje(_kijk, r)
	if _kijk == "" and _stapel.size() == 9:
		var t := "Tik op de zin."
		draw_string(Stijl.LEES_VET, r.get_center() + Vector2(-Stijl.LEES_VET.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x * 0.5, 6), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 19, Color("cdbfcf"))
	for i in 3:
		var b := _bak(i)
		var s := b.size.x / 82.0
		var q := Platen.plaat("bron_papier", BAK[i][0])
		var l: Array = bakken[i]
		if not l.is_empty(): _plaatje(ZINNEN[l[-1]][1], Rect2(b.position + Vector2(10, 5) * s, Vector2(62, 35) * s))
		else: draw_rect(Rect2(b.position + Vector2(9, 4) * s, Vector2(64, 37) * s), Color(0.12, 0.08, 0.13, 0.55))
		for k in mini(l.size(), 5): draw_rect(Rect2(b.position + Vector2(14 + k * 10, 37 - (k % 2) * 3) * s, Vector2(13, 10) * s), Papier.van("vals")["papier"].darkened(0.04 * k))      # zoveel zinnen liggen erin
		draw_texture_rect_region(q.tex.atlas, b, q.tex.region)
		_etiket(BAK[i][1], b.position + Vector2(41, 67) * s, Vector2(54, 15) * s)
		if _sleept and _bak_op(_vinger) == i or _gezien and not _sleept and _stil > 3.0 and int(_stil) % 3 == i: draw_rect(b.grow(3.0), Color("ffd668"), false, 3.0)
	if not _stapel.is_empty():
		var z := _zin_plek()
		for k in range(mini(2, _stapel.size() - 1), 0, -1): draw_rect(Rect2(z.get_center() - Vector2(z.size.x * 0.36, 16) + Vector2(k * 5, k * 6), Vector2(z.size.x * 0.72, 34)), Papier.van("vals")["papier"].darkened(0.1 * k))
		var w := sin(_stil * 9.0) * 0.03 if _stil > 4.0 and fmod(_stil, 3.0) < 0.6 else 0.0      # de bovenste zin waait een stukje op
		_strookje(_stapel[0], z.get_center() if not _sleept or _vinger.distance_to(_begin) < 8.0 else _vinger - Vector2(0, 26), z.size.x, w)
	if not _vlucht.is_empty():
		var g: float = _vlucht["t"]
		_strookje(_vlucht["n"], (_vlucht["van"] as Vector2).lerp(_vlucht["naar"], g * g), _zin_plek().size.x, g * 0.4, 1.0 - 0.72 * g)

## Het woord op een bakje, zo groot als het past: twee woorden komen onder elkaar als dat groter kan.
func _etiket(t: String, m: Vector2, maat: Vector2) -> void:
	var beste := [0, [t]]
	for l: Array in [[t], Array(t.split(" "))]:
		var fs := 15
		while fs > 8 and (fs * 0.92 * l.size() > maat.y + 3.0 or l.any(func(q: String) -> bool: return Stijl.KNOP.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > maat.x)): fs -= 1
		if fs > beste[0]: beste = [fs, l]
	var fs: int = beste[0]
	for i in (beste[1] as Array).size():
		var q: String = beste[1][i]
		draw_string(Stijl.KNOP, m + Vector2(-Stijl.KNOP.get_string_size(q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x * 0.5, fs * 0.36 + (i - (beste[1].size() - 1) * 0.5) * fs * 0.92), q, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("33262b"))

## Het stuk van een plaatje dat binnen de lijst valt, `x` opzij geschoven.
func _deel(naam: String, r: Rect2, x: float) -> void:
	var links := maxf(r.position.x, r.position.x + x)
	var rechts := minf(r.end.x, r.end.x + x)
	if rechts <= links: return
	var s := r.size.x / 160.0
	if naam == "": draw_rect(Rect2(links, r.position.y, rechts - links, r.size.y), Color("39313f"))
	else: draw_texture_rect_region(_beeld[naam], Rect2(links, r.position.y, rechts - links, r.size.y), Rect2((links - r.position.x - x) / s, 1, (rechts - links) / s, 110))

func _leg_weg() -> void:
	if _sluit: return
	_sluit = true
	while not _stapel.is_empty(): bakken[2].append(_stapel.pop_front())
	klaar.emit({"bakken": bakken})
func terug() -> bool:
	_leg_weg()
	return true
func stand() -> Dictionary: return {"nagaan": 9 - _stapel.size(), "gezien": _gezien, "af": _klaar}
func vlakken() -> Dictionary:
	var uit := {"zin": Rect2(_zin_plek().get_center() - Vector2(10, 8), Vector2(20, 16))}
	for i in 3: uit["bak%d" % i] = Rect2(_bak(i).get_center() - Vector2(12, 12), Vector2(24, 24))
	return uit
