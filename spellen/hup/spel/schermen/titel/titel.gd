# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het beginscherm, zonder woorden: het weggetje met vijf huisjes (een per hoofdstukje; het dak is het ding waar het over gaat), en Krul, die zelf de speelknop is. Achter hem ligt zijn spoor tot waar het kind al is.
## Is er nog een verhaal, dan staan zijn vijf huisjes verderop langs hetzelfde weggetje: de pijl rechts gaat erheen, die links terug.
## Alleen "Voor grote mensen" staat er klein in letters. Rechts de spelletjes (schermen/spelletjes/), links los spelen met de bollen.
const HUIZEN := "hup_titel"              ## het vel: huis<verhaal>_<nr>#open, #licht (uit: er brandt licht) en #slaapt (nog niet gemaakt)
const SPELLETJES := "res://schermen/spelletjes/spelletjes.gd"
var _huizen: Array[Button] = []
var _krul := Button.new()
var _ouder := Button.new()
var _spel := Button.new()
var _bollen := Button.new()
var _t := 0.0
var _bezig := false
var _stand := "rust"
var _spoor := 0.0                        ## zo ver loopt het zilver nu, in huisjes
var _donker := 0                         ## in dit huisje moet het licht nog aan
var _moe := false                        ## twee hoofdstukjes gehad: hij zit in zijn huisje. Een tik, en hij komt er weer uit
var _stand_t := 1.5
var _f := 4.0 / 3.0
var _boven := 0.0                        ## zoveel kunstpixels lucht staat er boven het beeld
var _verhaal := 0                        ## deze vijf huisjes staan er nu: 0 = verhaal 1
var _verder := Button.new()
var _terug := Button.new()

var _grond := Control.new()              ## het zandpaadje en het gras ervoor: dat hoeft maar een keer getekend
var _zilver := Control.new()
func begin(_g: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	for c: Control in [_grond, _zilver]:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(c)
	_grond.draw.connect(_paadje)
	_zilver.draw.connect(_teken_zilver)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	Geluid.sfeer("water")
	_verhaal = (_waar() - 1) / 5 if Hoofd.net_uit == 0 else (Hoofd.net_uit - 1) / 5
	for i in 5:
		var b := _knop("huisje%d" % i, _teken_huis.bind(i))
		b.pressed.connect(func() -> void: _begin_met(_nr(i)))
		_huizen.append(b)
	for q: Array in [[_verder, "verder", 1], [_terug, "terug", -1]]:
		_knop_van(q[0], q[1], _teken_pijl.bind(q[0], q[2]))
		(q[0] as Button).pressed.connect(func() -> void: _naar_verhaal(_verhaal + int(q[2])))
	_knop_van(_krul, "speel", _teken_krul)
	_moe = Hoofd.gespeeld >= 2
	_krul.pressed.connect(_op_krul)
	_knop_van(_spel, "spelletjes", _teken_spel)
	_spel.visible = ResourceLoader.exists(SPELLETJES)
	_spel.pressed.connect(func() -> void:
		Geluid.speel("kies")
		Hoofd.nu.ga("spelletjes"))
	_knop_van(_bollen, "bollen", _teken_bollen)
	_bollen.pressed.connect(func() -> void:
		if _bezig: return
		_bezig = true
		Geluid.speel("plop")
		Hoofd.nu.speel(0))
	_ouder.name = "ouder"
	_ouder.text = "Voor grote mensen"
	_ouder.theme_type_variation = "Zacht"
	_ouder.add_theme_font_size_override("font_size", 12)
	_ouder.focus_mode = Control.FOCUS_NONE
	_ouder.pressed.connect(func() -> void: Hoofd.nu.vraag("ouder"))
	add_child(_ouder)
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	_leg()
	_zet_huisjes()
	if Hoofd.net_uit > 0 and not Hoofd.rust: _licht_aan(Hoofd.net_uit)
	Hoofd.net_uit = 0

func _nr(i: int) -> int: return _verhaal * 5 + i + 1
func _zet_huisjes() -> void:
	_spoor = 0.0
	for i in 5:
		_huizen[i].name = "hoofdstuk%d" % _nr(i)
		_huizen[i].disabled = not Hoofd.is_er(_nr(i))
		if Staat.is_uit(_nr(i)): _spoor = i + 1
	_verder.visible = Hoofd.is_er(_verhaal * 5 + 6)
	_terug.visible = _verhaal > 0
	_zilver.queue_redraw()

## Verderop langs het weggetje: de huisjes van een ander verhaal.
func _naar_verhaal(v: int) -> void:
	if _bezig: return
	Geluid.speel("kies")
	_verhaal = v
	_zet_huisjes()
	if Hoofd.rust: return
	for i in 5:                                              # ze ploppen een voor een op
		_hoog[i] = -0.12 * (i if v > 0 else 4 - i) - 0.05
var _hoog := [1.0, 1.0, 1.0, 1.0, 1.0]

## Net gespeeld: het licht gaat aan, en het spoor kruipt verder.
func _licht_aan(welke: int) -> void:
	var nr := welke - _verhaal * 5
	_donker = nr
	if _spoor <= nr: _spoor = nr - 1
	await get_tree().create_timer(0.9).timeout
	if not is_inside_tree(): return
	_donker = 0
	Geluid.speel("klik")
	Geluid.speel("lichtjes", -6.0)
	_hop = nr
	_hop_t = 0.0
	await get_tree().create_timer(0.5).timeout
	if not is_inside_tree() or _spoor >= nr: return
	Geluid.speel("slijm")
	create_tween().tween_property(self, "_spoor", float(nr), 1.6).set_trans(Tween.TRANS_SINE)
var _hop := 0
var _hop_t := 9.0

func _knop(naam: String, teken: Callable) -> Button:
	var b := Button.new()
	_knop_van(b, naam, teken)
	return b
func _knop_van(b: Button, naam: String, teken: Callable) -> void:
	b.name = naam
	b.focus_mode = Control.FOCUS_NONE
	b.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for w: String in ["normal", "hover", "pressed", "disabled", "focus"]: b.add_theme_stylebox_override(w, StyleBoxEmpty.new())
	b.draw.connect(teken)
	add_child(b)

## Het eerste hoofdstukje dat nog niet uit is.
func _waar() -> int:
	for nr in range(1, Hoofd.LAATSTE + 1): if Hoofd.is_er(nr) and not Staat.is_uit(nr): return nr
	return 1

func _px(x: float, rij: float) -> Vector2: return Vector2(x * _f, size.y - (360.0 - rij) * _f)      ## een punt van het beeld op het scherm; het beeld staat onderaan

func _leg() -> void:
	_f = size.x / 270.0
	_boven = maxf(0.0, size.y / _f - 360.0)
	var v := veilig()
	for i in 5:                                              # een boogje over de wei, tussen de bomen en het huis van Das
		_huizen[i].size = Vector2(52, 62) * _f
		_huizen[i].position = _px(_plek(i).x, _plek(i).y) - Vector2(26, 54) * _f
	for q: Array in [[_terug, 4.0], [_verder, 230.0]]:
		(q[0] as Button).size = Vector2(36, 36) * _f
		(q[0] as Button).position = _px(q[1], 192.0)
	_krul.size = Vector2(150, 128) * _f
	_krul.position = _px(132, 306) - Vector2(75, 112) * _f
	_ouder.reset_size()
	_ouder.position = Vector2(v.position.x + 8.0, v.end.y - _ouder.size.y - 8.0)
	_spel.size = Vector2(52, 52) * _f
	_spel.position = Vector2(size.x - 58.0 * _f, v.end.y - 62.0 * _f)
	_bollen.size = Vector2(52, 52) * _f
	_bollen.position = Vector2(6.0 * _f, v.end.y - 96.0 * _f)
	_bollen.queue_redraw()
	queue_redraw()
	_grond.queue_redraw()

func _plek(i: int) -> Vector2: return Vector2(29.0 + i * 53.0, 179.0 - sin(i / 4.0 * PI) * 20.0 + (5.0 if i % 2 else -4.0))      ## om en om iets hoger en lager: de daken zijn breed

func _process(dt: float) -> void:
	_t += dt
	_hop_t += dt
	for i in 5: _hoog[i] = minf(1.0, _hoog[i] + dt * 3.2)
	_stand_t -= dt
	if _moe:
		_stand = "binnenM" if fmod(_t, 6.0) < 5.2 else "binnen_knipper"
		_stand_t = 0.5
	elif _stand_t < 0.0 and not _bezig:
		var n: Array = [["knipper", 0.13], ["rust", 2.2], ["wuifA", 0.3], ["wuifB", 0.3], ["wuifA", 0.3], ["wuifB", 0.3], ["rust", 1.6], ["knipper", 0.13], ["rust", 1.4], ["loopA", 0.5], ["rust", 1.8]][int(_t * 3.7) % 11]
		_stand = n[0]
		_stand_t = n[1]
	if _spoor > 0.0: _zilver.queue_redraw()
	_krul.queue_redraw()
	for b: Button in _huizen + [_verder, _terug]: if b.visible: b.queue_redraw()
	if _spel.visible: _spel.queue_redraw()

func _draw() -> void:
	var a := Platen.beeld("beekweg")
	if a == null: return
	var b := Platen.beeld("beekweg", "boven")
	if b != null and _boven > 0.0:
		draw_rect(Rect2(0, 0, size.x, size.y - 359.0 * _f), Color("83afe3"))
		draw_texture_rect(b, Rect2(0, size.y - (360.0 + b.get_height()) * _f, size.x, b.get_height() * _f), false)
	draw_texture_rect(a, Rect2(0, size.y - 360.0 * _f, size.x, 360.0 * _f), false)

## Van huisje naar huisje: een zandpaadje, en daaroverheen het zilver tot waar het kind is.
func _pad(g: float) -> Vector2: return Vector2(27.0 + g * 54.0, 183.0 - sin(g / 4.0 * PI) * 22.0 + sin(g * PI * 2.0) * 2.5)
func _paadje() -> void:
	for q: Array in [[9, 5, Color("e6c68e")], [7, 3, Color("f5dfae")]]: for i in 109: _stip(_grond, _pad(i / 27.0), q[0], q[1], q[2])
	var v := Platen.beeld("beekweg", "voor")
	if v != null: _grond.draw_texture_rect(v, Rect2(0, size.y - 360.0 * _f, size.x, 360.0 * _f), false)
func _teken_zilver() -> void:
	for i in 109:
		if i / 27.0 >= _spoor - 0.02: return
		var p := _pad(i / 27.0)
		_stip(_zilver, p, 5, 3, Color("a9b9d6"))
		_stip(_zilver, p, 4, 2, Color("f2f8ff") if (i + int(_t * 9.0)) % 14 else Color.WHITE)
func _stip(c: Control, p: Vector2, b: int, h: int, k: Color) -> void: c.draw_rect(Rect2(_px(roundf(p.x) - b * 0.5, roundf(p.y) - h * 0.5), Vector2(b, h) * _f), k)

## Een huisje (getekend door de tekenaar, kast/beeld/hup_titel). Uit = er brandt licht en het rookt. Nog niet gemaakt = het slaapt, en het is wat lichter.
func _teken_huis(i: int) -> void:
	var b := _huizen[i]
	var nr := _nr(i)
	var er := Hoofd.is_er(nr)
	var uit := Staat.is_uit(nr) and i + 1 != _donker
	var q := Platen.plaat(HUIZEN, "huis%d_%d#%s" % [_verhaal + 1, i + 1, "licht" if uit else "open" if er else "slaapt"])
	if q == null or _hoog[i] <= 0.0: return
	var nu := er and nr == _waar() and not _bezig
	var op := roundf(absf(sin(_t * 3.0)) * 3.0) if nu and not Hoofd.rust else 0.0
	if i + 1 == _hop and _hop_t < 0.6: op = roundf(sin(_hop_t / 0.6 * PI) * 8.0)
	var g0 := ease(_hoog[i], 0.4) if _hoog[i] < 1.0 else 1.0
	var voet := Vector2(26, 54.0 - op + (2.0 if b.button_pressed else 0.0)) * _f
	b.draw_texture_rect(q.tex, Rect2(voet + q.schuif * g0 * _f, q.maat() * g0 * _f), false, Color.WHITE if er else Color(0.95, 0.97, 1.0, 0.72))
	if uit: for n in 3:
		var g := fposmod(_t * 0.35 + n / 3.0, 1.0)
		var r := 1.5 + g * 3.0
		b.draw_rect(Rect2((Vector2(42.0 + sin(g * 5.0) * 2.0, 10.0 - g * 16.0) - Vector2(r, r)) * _f, Vector2(r, r) * 2.0 * _f), Color(1, 1, 1, 0.85 * (1.0 - g)))

## De pijl naar de huisjes verderop: een bordje langs het pad.
func _teken_pijl(b: Button, kant: int) -> void:
	var v := PixelVak.maak(Color("f0d3a2"), Stijl.RAND, Vector2.ZERO, 3, 4)
	var in_ := Vector2(0, 2.0 * _f) if b.button_pressed else Vector2.ZERO
	b.draw_rect(Rect2(Vector2(16, 24) * _f, Vector2(4, 12) * _f), Stijl.RAND)
	v.draw(b.get_canvas_item(), Rect2(Vector2(2, 2) * _f + in_, Vector2(32, 24) * _f))
	var m := Vector2(18 + kant * sin(_t * 4.0) * 1.5, 14) * _f + in_
	b.draw_colored_polygon(PackedVector2Array([m + Vector2(-5 * kant, -7) * _f, m + Vector2(7 * kant, 0) * _f, m + Vector2(-5 * kant, 7) * _f]), Stijl.RAND)

## Krul, drie keer zo groot: een tik op hem en het begint.
func _teken_krul() -> void:
	var c := Vector2(75, 112) * _f
	var adem := 1.0 + sin(_t * 2.2) * 0.02 if not Hoofd.rust else 1.0
	var in_ := 0.94 if _krul.button_pressed else 1.0
	for i in (3 if not _moe else 0):                         # een zacht rondje licht onder hem: hier tik je
		var g := fposmod(_t * 0.45 + i / 3.0, 1.0)
		_krul.draw_set_transform(c - Vector2(0, 8) * _f, 0.0, Vector2(1.0, 0.42))
		_krul.draw_arc(Vector2.ZERO, (40.0 + g * 34.0) * _f, 0.0, TAU, 48, Color(1.0, 0.98, 0.82, (1.0 - g) * 0.8), 4.0 * _f)
	_krul.draw_set_transform(c - Vector2(0, 8) * _f, 0.0, Vector2(1.0, 0.36))
	_krul.draw_circle(Vector2.ZERO, 52.0 * _f, Color(0.25, 0.33, 0.25, 0.22))
	_krul.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var q := Platen.dier("krul", _stand, 0)
	if q == null: return
	var k := Vector2(3.0 / adem, 3.0 * adem) * in_ * _f
	_krul.draw_texture_rect(q.tex, Rect2((c + q.schuif * k).round(), q.maat() * k), false)
	if _moe:                                                 # hij slaapt: belletjes in plaats van het pijltje
		for i in 3:
			var g := fposmod(_t * 0.3 + i / 3.0, 1.0)
			_krul.draw_arc(c + Vector2(26.0 + g * 22.0 + sin(g * 9.0) * 4.0, -46.0 - g * 44.0) * _f, (2.0 + g * 5.0) * _f, 0.0, TAU, 20, Color(1, 1, 1, 0.9 * (1.0 - g)), 1.5 * _f)
		return
	# een pijltje op zijn huisje, zoals op elke speelknop
	var h := c + Vector2(-22, -50) * _f * in_
	_krul.draw_circle(h, 15.0 * _f, Stijl.RAND)
	_krul.draw_circle(h, 13.0 * _f, Stijl.GEEL if fmod(_t, 1.4) < 1.15 else Color.WHITE)
	_krul.draw_colored_polygon(PackedVector2Array([h + Vector2(-4, -7) * _f, h + Vector2(8, 0) * _f, h + Vector2(-4, 7) * _f]), Stijl.RAND)

## Drie bollen: los spelen met de klanken (verhaal/hoofdstuk0.gd).
func _teken_bollen() -> void:
	var v := PixelVak.maak(Color("bfe3f7"), Stijl.RAND, Vector2.ZERO, 3, 4)
	v.draw(_bollen.get_canvas_item(), Rect2(Vector2(4, 4) * _f, Vector2(44, 44) * _f))
	for q: Array in [["s", 15, 30], ["p", 37, 30], ["oe", 26, 19]]:
		var c := Vector2(q[1], q[2]) * _f
		_bollen.draw_circle(c, 9.5 * _f, Stijl.RAND)
		_bollen.draw_circle(c, 8.4 * _f, Mondje.kleur(q[0]))
		_bollen.draw_rect(Rect2(c - Vector2(5, 5) * _f, Vector2(3, 2) * _f), Color.WHITE)
		var m := Vector2(Mondje.B, Mondje.H) * 0.42 * _f
		_bollen.draw_texture_rect(Mondje.plaat(q[0], 1), Rect2(c - m * 0.5 + Vector2(0, 1.5) * _f, m), false)

## De spelletjes: een sok aan de lijn en een bal, want aan een dobbelsteen zag een kind niet wat het was.
func _teken_spel() -> void:
	var v := PixelVak.maak(Color("ffd3dc"), Stijl.RAND, Vector2.ZERO, 3, 4)
	v.draw(_spel.get_canvas_item(), Rect2(Vector2(4, 4) * _f, Vector2(44, 44) * _f))
	_spel.draw_rect(Rect2(Vector2(8, 13) * _f, Vector2(36, 1.4) * _f), Stijl.RAND)
	var zwaai := sin(_t * 2.4) * 0.16 if not Hoofd.rust else 0.0
	for q: Array in [["sok", Vector2(18, 13), 0.5, zwaai], ["bal", Vector2(35, 27 - absf(sin(_t * 3.2)) * 7.0), 0.42, 0.0]]:
		var t := Plaatje.tex(q[0])
		_spel.draw_set_transform((q[1] as Vector2) * _f, q[3], Vector2(_f, _f) * float(q[2]))
		_spel.draw_texture_rect(t, Rect2(Vector2(-t.get_width() * 0.5, 0), t.get_size()), false)
	_spel.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _op_krul() -> void:
	if not _moe:
		_begin_met(_waar())
		return
	_moe = false
	Hoofd.gespeeld = 0
	_stand = "binnenB"                                       # eerst een oog
	_stand_t = 1.1
	Geluid.speel("plop", -8.0)
	Geluid.speel("gaap", -10.0)

func _begin_met(nr: int) -> void:
	if _bezig: return
	_bezig = true
	Geluid.speel("kies")
	_stand = "blijA"
	var t := create_tween()
	if not Hoofd.rust:
		t.tween_interval(0.22)
		t.tween_callback(func() -> void:
			_stand = "loopA"
			Geluid.speel("slijm"))
		t.tween_property(_krul, "position:x", _krul.position.x + 26.0 * _f, 0.4).set_trans(Tween.TRANS_SINE)
		await t.finished
	Hoofd.nu.speel(nr)
