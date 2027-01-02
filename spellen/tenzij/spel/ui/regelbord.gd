# SPDX-License-Identifier: GPL-3.0-or-later
class_name RegelBord
extends Control
## De regel voor je neus, groot, op een bord met schroeven. Een tik op een woord met een stippellijn klapt de omschrijving eronder open; daar kan weer zo'n woord in zitten.
##   b.toon("paraplu")      een regel uit Regels       b.toon_zin("Niemand mag hier door.")   een bord met alleen een zin
##   b.tik(punt)            true = er was een woord    b.plak()   het nieuwste strookje komt erop
signal woord_open(id: String)
const RUIMTE := Vector2(16, 12)

var regel := ""
var zin := ""
var extra := ""                         ## een tweede zin die er los onder hangt
var open: Array[String] = []
var gelezen := {}                       ## woorden waar het kind al eens op tikte
var licht := {}
var verder := false                     ## hier hoef je alleen te lezen: rechtsonder knippert waar het verder gaat
var breed := 340.0
var _zin: Zetsel
var _onder := []                        ## [id, Zetsel] van elk open woord
var _t := 0.0
var _strook := 1.0
var _hoogte := 0.0
var _kleur := Color("8B4A3A")
var thuis := 8.0                        ## hier hangt het, op het scherm (de regie zegt het)
var klap := false                       ## het mag omhoog: eronder staan dingen waar je bij moet kunnen (de borden in de straat). Onderaan hangt dan een lipje
var klein := false                      ## het is omhoog geschoven: alleen het lipje hangt er nog
const LIP := Vector2(72, 24)
var _gaat: Tween

func _init() -> void:
	name = "regelbord"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func toon(id: String) -> void:
	var was := regel
	regel = id
	zin = Regels.regel(id)["tekst"]
	extra = ""
	_kleur = Color(Regels.regel(id)["kleur"])
	if was != id or not visible: open.clear()
	klein = false
	_verschijn(was != id or not visible)

func toon_zin(tekst: String, kleur := Color("8B4A3A"), erbij := "") -> void:
	var nieuw := tekst != zin or not visible
	regel = ""
	zin = tekst
	extra = erbij
	_kleur = kleur
	if nieuw: open.clear()
	klap = false
	klein = false
	_verschijn(nieuw)

func _verschijn(nieuw: bool) -> void:
	show()
	leg()
	if not nieuw: return
	Geluid.speel("regel_hangt", -4.0)
	if _gaat != null: _gaat.kill()                                   # het ging misschien net weg
	position.y = thuis
	if Hoofd.rust: return
	position.y = -size.y - 20.0
	_gaat = create_tween()
	_gaat.tween_property(self, "position:y", thuis, 0.38).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func weg() -> void:
	if not visible: return
	regel = ""
	zin = ""
	klap = false
	klein = false
	if Hoofd.rust: return hide()
	if _gaat != null: _gaat.kill()
	var t := create_tween()
	_gaat = t
	t.tween_property(self, "position:y", -size.y - 20.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: if zin == "": hide())

func leg() -> void:
	if zin == "": return
	var ruim := size.x >= 1.0 and breed > 400.0
	var maat := 21 if not ruim else 25
	var b := breed - RUIMTE.x * 2.0
	_zin = Zetsel.zet([[zin, false]], b, maat, true)
	_onder.clear()
	var y := RUIMTE.y + _zin.hoog
	if extra != "": y += Zetsel.zet([[extra, true]], b, maat - 1).hoog + 4.0
	for id in open:
		var z := Zetsel.zet(Regels.stukjes(id), b - 10.0, maat - 2)
		_onder.append([id, z, y + 12.0])
		y += z.hoog + 16.0
	_hoogte = y + RUIMTE.y + 2.0
	size = Vector2(breed, _hoogte)
	queue_redraw()

## Waar het hangt als het stil hangt: thuis, of omhoog geschoven tot alleen het lipje nog te zien is.
func rust_y() -> float: return thuis if not klein else thuis + 4.0 - size.y

## Het lipje onder het bord, in zijn eigen punten.
func lip() -> Rect2: return Rect2(roundf((size.x - LIP.x) * 0.5), size.y - 3.0, LIP.x, LIP.y) if klap else Rect2()

## Ligt dit punt van het scherm op het bord (of op zijn lipje)?
func raakt(p: Vector2) -> bool: return visible and (get_global_rect().has_point(p) or lip().grow(8.0).has_point(p - global_position))

## Omhoog of weer omlaag. Omhoog: je ziet weer wat erachter staat, en de regel blijft gelden.
func klap_om(wil := not klein) -> void:
	if not klap or wil == klein: return
	klein = wil
	Geluid.speel("blad" if klein else "papier")
	if _gaat != null: _gaat.kill()
	if Hoofd.rust:
		position.y = rust_y()
		return
	_gaat = create_tween()
	_gaat.tween_property(self, "position:y", rust_y(), 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

## Een tik op het bord, in zijn eigen punten. Geeft het woord, of "".
func tik(p: Vector2) -> String:
	if klap and (klein or lip().grow(8.0).has_point(p)):
		klap_om()
		return ""
	var id := _zin.woord_op(p - RUIMTE) if _zin != null else ""
	for q: Array in _onder: if id == "": id = q[1].woord_op(p - Vector2(RUIMTE.x + 6.0, q[2]))
	if id == "" or not Regels.alles()["woorden"].has(id): return ""
	gelezen[id] = true
	if id in open: _dicht(id)
	else:
		open.append(id)
		Geluid.speel("papier")
	leg()
	if id in open:
		woord_open.emit(id)
		licht_op(id)
	return id

func _dicht(id: String) -> void:
	open.erase(id)
	Geluid.speel("blad")

func open_woord(id: String) -> void:
	if not id in open: open.append(id)
	gelezen[id] = true
	leg()
	klap_om(false)                                                   # er staat iets nieuws op: dan wil je het zien

func licht_op(id: String, s := 0.9) -> void:
	licht[id] = 1.0
	if Hoofd.rust: return
	create_tween().tween_method(func(q: float) -> void: licht[id] = q, 1.0, 0.0, s)

## Het nieuwste strookje plakt erop: het knippert een keer, en het bord veert.
func plak() -> void:
	leg()
	Geluid.speel("plakken")
	Geluid.speel("regel_langer", -5.0)
	if Hoofd.rust: return
	_strook = 0.0
	var t := create_tween()
	t.tween_property(self, "_strook", 1.0, 0.3)
	if _gaat != null and _gaat.is_running(): return                  # het schuift net omlaag
	var was := position.y
	var v := create_tween()
	v.tween_property(self, "position:y", was + 7.0, 0.07)
	v.tween_property(self, "position:y", was, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

## Waar een woord staat, op het scherm; leeg als het er niet is.
func woord_vlak(id: String) -> Rect2:
	if _zin == null or not visible: return Rect2()
	var r := _zin.vlak_van(id)
	if r.has_area(): return Rect2(global_position + RUIMTE + r.position, r.size)
	for q: Array in _onder:
		r = q[1].vlak_van(id)
		if r.has_area(): return Rect2(global_position + Vector2(RUIMTE.x + 6.0, q[2]) + r.position, r.size)
	return Rect2()

## Het eerste woord met een stippellijn waar nog niet op getikt is; "" = alles gelezen.
func ongelezen() -> String:
	if _zin == null: return ""
	for id: String in _zin.ids(): if not gelezen.has(id): return id
	return ""

func _process(delta: float) -> void:
	_t += delta
	if visible: queue_redraw()

func _draw() -> void:
	if _zin == null: return
	var p := PixelVak.PX
	draw_rect(Rect2(6, 8, size.x - 6, size.y), Color(0.15, 0.1, 0.2, 0.22))
	if klap:                                                         # het lipje: hieraan schuif je het bord omhoog en weer omlaag
		var l := lip()
		draw_rect(Rect2(l.position + Vector2(3, 4), l.size), Color(0.15, 0.1, 0.2, 0.22))
		var lv := PixelVak.maak(Stijl.PAPIER, _kleur, Vector2.ZERO, 2, 5)
		lv.dik = 4
		lv.draw(get_canvas_item(), l)
		var m := l.get_center() + Vector2(0, 1.0 + (sin(_t * 3.0) * 1.5 if klein else 0.0))
		var h := 5.0 if klein else -5.0
		draw_colored_polygon(PackedVector2Array([m + Vector2(-9, -h), m + Vector2(9, -h), m + Vector2(0, h)]), _kleur.lerp(Color.BLACK, 0.15))
	var vak := PixelVak.maak(Stijl.PAPIER, _kleur, Vector2.ZERO, 2, 5)
	vak.dik = 4
	vak.draw(get_canvas_item(), Rect2(Vector2.ZERO, size))
	PixelVak._vorm(get_canvas_item(), Rect2(p * 2.0, p, size.x - p * 4.0, p), _kleur.lerp(Color.WHITE, 0.4), 0)
	for q: Vector2 in [Vector2(9, 9), Vector2(size.x - 13, 9), Vector2(9, size.y - 14), Vector2(size.x - 13, size.y - 14)]:
		draw_rect(Rect2(q, Vector2(4, 4)), _kleur.lerp(Color.BLACK, 0.25))
		draw_rect(Rect2(q, Vector2(2, 2)), _kleur.lerp(Color.WHITE, 0.7))
	var nieuw := {}
	for id: String in _zin.ids(): if not gelezen.has(id) and Regels.alles()["woorden"].has(id): nieuw[id] = true
	if verder and fmod(_t, 0.9) < 0.55: draw_colored_polygon(PackedVector2Array([size + Vector2(-32, -22), size + Vector2(-18, -22), size + Vector2(-25, -12)]), Color("c05a2a"))
	_zin.teken(self, RUIMTE, Stijl.INKT, licht, nieuw, _t)
	var y := RUIMTE.y + _zin.hoog
	if extra != "": Zetsel.zet([[extra, true]], breed - RUIMTE.x * 2.0, _zin.maat - 1).teken(self, Vector2(RUIMTE.x, y + 2.0), Stijl.INKT, {}, {}, 0.0, _strook)
	for q: Array in _onder:
		var z: Zetsel = q[1]
		var r := Rect2(RUIMTE.x - 6.0, q[2] - 5.0, size.x - RUIMTE.x * 2.0 + 12.0, z.hoog + 11.0)
		draw_rect(r, _kleur.lerp(Stijl.PAPIER, 0.84))
		draw_rect(Rect2(r.position, Vector2(4, r.size.y)), _kleur.lerp(Stijl.PAPIER, 0.2))
		var w := _zin.vlak_van(q[0])
		if w.has_area():                                          # een puntje naar het woord waar het bij hoort
			var x := RUIMTE.x + w.get_center().x
			draw_colored_polygon(PackedVector2Array([Vector2(x - 8, r.position.y + 1), Vector2(x + 8, r.position.y + 1), Vector2(x, r.position.y - 7)]), _kleur.lerp(Stijl.PAPIER, 0.84))
		var nog := {}
		for id: String in z.ids(): if not gelezen.has(id): nog[id] = true
		z.teken(self, Vector2(RUIMTE.x + 6.0, q[2]), Stijl.INKT, licht, nog, _t, _strook)
