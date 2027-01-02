# SPDX-License-Identifier: GPL-3.0-or-later
class_name RegelBouw
extends Control
## Zelf een regel maken: een leeg bordje met vier vakjes (wie, doet wat, waar, tenzij), en strookjes om erin te leggen. Een strookje past maar in een vakje; je tikt het aan, of sleept het erheen.
## Zijn wie en wat er, dan kan de hamer erop: `hangt` komt, en de regel geldt.
##   b.leg(strookjes)      [["wie", "iedereen"], ...]: wat er nu te kiezen is         b.zin()    de hele regel, als zin
##   b.keus                {"wie": "", "wat": "", "waar": "", "tenzij": "", "tot": ""}
## Met `vast` staat de zin van het oudste bordje er al, en past er alleen iets achter.
signal hangt()
signal eraf()                           ## het kind haalt het bordje weer van de paal
signal past_niet(wat: String)           ## dit woord past nergens
const VAK := ["wie", "wat", "waar", "tenzij", "tot"]
const LABEL := {"wie": "wie", "wat": "doet wat", "waar": "waar", "tenzij": "tenzij", "tot": "tot"}
const KLEUR := {"wie": "b8453c", "wat": "2f7c80", "waar": "c08a2c", "tenzij": "6b57a0", "tot": "4f7d3a", "oud": "6b57a0", "geen": "8a7a6a"}
const TEKST := {"iedereen": "Iedereen", "men": "Men", "sterk": "Wie sterk is", "draagt": "draagt de sluisdeur", "duwt": "duwt tegen de sluisdeur", "kijkt": "kijkt naar de sluisdeur",
	"water": "aan de kant van het water", "kade": "aan de kant van de kade", "bever": "behalve Bever", "sluiswachter": "behalve de sluiswachter",
	"heel": "tot de deur heel is", "klaar": "tot de sluiswachter zegt dat het klaar is", "deurklaar": "tot de sluiswachter zegt dat de deur klaar is", "morgen": "tot morgen",
	"oud_sluiswachter": "behalve de sluiswachter", "oud_duwen": "behalve wie komt duwen", "oud_vraagt": "behalve wie het vraagt", "desalniettemin": "desalniettemin"}
var keus := {"wie": "", "wat": "", "waar": "", "tenzij": "", "tot": ""}
var oud := ""                           ## wat er onder het oudste bordje komt
var vast := false
var strookjes: Array = []
var actief := ""                        ## van dit vakje liggen de strookjes onderaan; "" = het eerste dat nog leeg is
var eraf_knop := -1.0                   ## alleen de knop "Haal eraf", op deze hoogte; -1 = gewoon bouwen
var wijst := Vector2.INF                ## hier tikt een handje
var boven := 400.0                      ## hier begint de onderkant van het scherm, met de strookjes
var _sleept := -1
var _op := Vector2.ZERO
var _neer := Vector2.INF
var _t := 0.0
var _tik := 0.0                         ## het nieuwste strookje veert na

func _init() -> void:
	name = "regelbouw"
	mouse_filter = Control.MOUSE_FILTER_STOP
	hide()

func toon_eraf(y: float) -> void:
	eraf_knop = y
	wijst = Vector2.INF
	show()
func _eraf_vak() -> Rect2: return Rect2(size.x * 0.5 - 75.0, eraf_knop, 150.0, 46.0)

func leg(l: Array, vast_ := false) -> void:
	eraf_knop = -1.0
	wijst = Vector2.INF
	strookjes = l
	actief = ""
	vast = vast_
	_sleept = -1
	show()
	queue_redraw()

func _wijs() -> float: return minf(size.x - 16.0, 480.0)
func _bordvak() -> Rect2: return Rect2((size.x - _wijs()) * 0.5, Hoofd.randen[1] + 8.0, _wijs(), 24.0 + _rijen().size() * 36.0 + (50.0 if vast else 0.0))
func _rijen() -> Array:
	if vast: return ["oud"]
	var l := ["wie", "wat", "waar"]
	for v: String in ["tenzij", "tot"]: if keus[v] != "" or strookjes.any(func(s: Array) -> bool: return s[0] == v): l.append(v)
	if l.size() == 3: l.append("tenzij")
	return l
func _rij(i: int) -> Rect2:
	var b := _bordvak()
	return Rect2(b.position.x + (78.0 if not vast else 14.0), b.position.y + 12.0 + (50.0 if vast else 0.0) + i * 36.0, b.size.x - (92.0 if not vast else 28.0), 31.0)

func _wat_in(v: String) -> String: return oud if v == "oud" else str(keus.get(v, ""))
func kan() -> bool: return oud != "" if vast else keus["wie"] != "" and keus["wat"] != ""
func hamer() -> Rect2:
	var b := _bordvak()
	return Rect2(b.end.x - 138.0, b.end.y + 8.0, 138.0, 46.0)

## Van welk vakje liggen de strookjes er nu?
func nu_rij() -> String:
	var r := _rijen()
	if actief in r: return actief
	for v: String in r: if _wat_in(v) == "" and _heeft(v): return v
	for v: String in r: if _heeft(v): return v
	return r[0]
func _heeft(v: String) -> bool: return strookjes.any(func(s: Array) -> bool: return s[0] == v)
func _hier(i: int) -> bool: return strookjes[i][0] == nu_rij() or strookjes[i][0] == "geen" and nu_rij() == "tenzij"

## Waar elk strookje ligt, onderaan; wat al op het bordje zit laat een lege plek. Alleen die van het vakje dat aan de beurt is.
func plek(i: int) -> Rect2:
	if not _hier(i): return Rect2()
	var l := _plekken(size.x - 10.0)
	var k := terug().grow(4.0)
	if l.values().any(func(v: Rect2) -> bool: return v.intersects(k)): l = _plekken(size.x - 10.0 - k.size.x)      # rechtsonder staat de knop terug: daar ligt geen strookje overheen
	return l.get(i, Rect2())

func _plekken(breed: float) -> Dictionary:
	var x := 12.0
	var rij := 0
	var uit := {}
	for j in strookjes.size():
		if not _hier(j): continue
		var b := Stijl.LEES_VET.get_string_size(TEKST[strookjes[j][1]], HORIZONTAL_ALIGNMENT_LEFT, -1, _maat()).x + 24.0
		if x + b > breed and x > 12.0:
			x = 12.0
			rij += 1
		uit[j] = Rect2(x, rij, minf(b, breed - 14.0), 0)
		x += b + 10.0
	var hoog := minf(43.0, (size.y - Hoofd.randen[3] - boven - 20.0) / (rij + 1))      # vier onder elkaar: dan wat dichter op elkaar
	for j: int in uit: uit[j] = Rect2(uit[j].position.x, boven + 14.0 + uit[j].position.y * hoog, uit[j].size.x, minf(36.0, hoog - 5.0))
	return uit

## De knop terug, rechtsonder: het bord ligt over de zak heen, en vangt elke tik. Zonder deze knop kon je hier niet weg.
func terug() -> Rect2: return Rect2(size.x - 54.0, size.y - Hoofd.randen[3] - 54.0, 48.0, 48.0)
func _maat() -> int: return 18 if size.x < 470.0 else 20

func _gui_input(e: InputEvent) -> void:
	if e.device == InputEvent.DEVICE_ID_EMULATION: return
	if e is InputEventScreenTouch or e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: neer(e.position)
		else: op(e.position)
	elif (e is InputEventScreenDrag or e is InputEventMouseMotion) and _sleept >= 0:
		_op = e.position
		queue_redraw()

func neer(p: Vector2) -> void:
	_neer = p
	_op = p
	wijst = Vector2.INF
	if eraf_knop >= 0.0: return
	for i in strookjes.size(): if plek(i).has_area() and plek(i).grow(3.0).has_point(p) and _wat_in(strookjes[i][0]) != strookjes[i][1]:
		_sleept = i
		Geluid.speel("papier", -6.0)
		queue_redraw()
		return

func op(p: Vector2) -> void:
	var i := _sleept
	_sleept = -1
	queue_redraw()
	if i < 0 and terug().has_point(p) and terug().has_point(_neer):
		Geluid.speel("kies")
		Hoofd.nu.naar_titel()
		return
	if eraf_knop >= 0.0:
		if p.y < _eraf_vak().end.y + 10.0: eraf.emit()                    # een tik op het bord zelf is ook goed
		return
	if i >= 0:
		if p.distance_to(_neer) < 14.0 or _bordvak().grow(20.0).has_point(p): kies(i)      # het schuift vanzelf naar zijn eigen vakje
		return
	if kan() and hamer().grow(4.0).has_point(p):
		hangt.emit()
		return
	var r := _rijen()
	for j in r.size(): if _rij(j).grow_individual(80, 2, 4, 2).has_point(p):          # een tik op een vakje: zijn strookjes liggen eronder. Nog een tik, en het is weer leeg
		if nu_rij() == r[j] and _wat_in(r[j]) != "" and _heeft(r[j]):
			if r[j] == "oud": oud = ""
			else: keus[r[j]] = ""
		actief = r[j]
		Geluid.speel("blad")
		return

func kies(i: int) -> void:
	var s: Array = strookjes[i]
	if s[0] == "geen":
		Geluid.speel("boing")
		past_niet.emit(s[1])
		return
	if s[0] == "oud": oud = s[1]
	else: keus[s[0]] = s[1]
	actief = ""
	_tik = 1.0
	Geluid.speel("plakken")
	queue_redraw()

static func maak_zin(k: Dictionary) -> String:
	var wat := str(TEKST.get(k["wat"], ""))
	var uit := "%s %s" % [TEKST.get(k["wie"], ""), wat.get_slice(" ", 0)]
	if k["waar"] != "": uit += " " + str(TEKST[k["waar"]])
	uit += " " + wat.substr(wat.find(" ") + 1)
	for v: String in ["tenzij", "tot"]: if k[v] != "": uit += ", " + str(TEKST[k[v]])
	return uit + "."
func zin() -> String: return maak_zin(keus)

func _process(delta: float) -> void:
	if not visible: return
	_t += delta
	_tik = maxf(0.0, _tik - delta * 4.0)
	queue_redraw()

func _strook(r: Rect2, s: String, v: String, a := 1.0) -> void:
	var k := Color(KLEUR[v], a)
	draw_rect(Rect2(r.position + Vector2(2, 3), r.size), Color(0.2, 0.1, 0.15, 0.3 * a))
	draw_rect(r, k)
	draw_rect(r.grow(-2.5), Color("fffaf0", a))
	draw_rect(Rect2(r.position, Vector2(6, r.size.y)), k)
	var maat := _maat()
	while maat > 11 and Stijl.LEES_VET.get_string_size(TEKST[s], HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > r.size.x - 15.0: maat -= 1
	draw_string(Stijl.LEES_VET, Vector2(r.position.x + 11.0, r.get_center().y + maat * 0.36), TEKST[s], HORIZONTAL_ALIGNMENT_LEFT, -1, maat, Color(Stijl.INKT, a))

func _vinger() -> void:
	if wijst == Vector2.INF: return
	var p := wijst + Vector2(0, absf(sin(_t * 5.0)) * 9.0)
	draw_circle(p + Vector2(2, 9), 12.0, Color("7a5a48"))
	draw_circle(p + Vector2(2, 9), 10.0, Color("f7cfae"))
	draw_rect(Rect2(p + Vector2(-10, 9), Vector2(24, 28)), Color("7a5a48"))
	draw_rect(Rect2(p + Vector2(-8, 9), Vector2(20, 28)), Color("f7cfae"))
	draw_arc(p + Vector2(2, 7), 6.0, -2.6, -0.5, 8, Color("d9a07a"), 2.0)

func _draw() -> void:
	if eraf_knop >= 0.0:
		var e := _eraf_vak()
		draw_style_box(PixelVak.maak(Stijl.PAARS, Stijl.RAND, Vector2.ZERO), e)
		draw_string(Stijl.KNOP, e.position + Vector2(0, 30), "Haal eraf", HORIZONTAL_ALIGNMENT_CENTER, e.size.x, 19, Stijl.INKT)
		_vinger()
		return
	draw_rect(Rect2(0, boven, size.x, size.y - boven), Color("E9735B"))      # de voering van Puntkomma, vol strookjes
	draw_rect(Rect2(0, boven, size.x, 5.0), Color("7d3329"))
	var k := terug()                                                 # dezelfde knop als in de zak
	draw_style_box(PixelVak.maak(Color("F9D9C8"), Color("7d3329"), Vector2.ZERO), k)
	var kc := k.get_center() - Vector2(0, 2)
	draw_line(kc + Vector2(-9, 0), kc + Vector2(11, 0), Color("7d3329"), 4.0)
	draw_polyline(PackedVector2Array([kc + Vector2(-1, -9), kc + Vector2(-10, 0), kc + Vector2(-1, 9)]), Color("7d3329"), 4.0)
	var b := _bordvak()
	draw_rect(Rect2(b.position + Vector2(5, 7), b.size), Color(0.15, 0.1, 0.2, 0.3))
	draw_rect(b, Color("8a5a32") if not vast else Color("5f5868"))
	draw_rect(b.grow(-3.0), Color("d9a566") if not vast else Color("a79fb2"))
	for y: float in [0.3, 0.62, 0.86]: draw_rect(Rect2(b.position.x + 6.0, b.position.y + b.size.y * y, b.size.x - 12.0, 2.0), Color("c58f50") if not vast else Color("948ba0"))
	if vast:
		var z := Zetsel.zet([["Niemand zet de laatste tien stappen naar de sluisdeur,", false]], b.size.x - 32.0, 18, true)
		z.teken(self, b.position + Vector2(16, 9), Color("2e2838"))
	var r := _rijen()
	var nu := nu_rij()
	for j in r.size():
		var v := _rij(j)
		if r[j] == nu:                                                    # dit vakje is aan de beurt
			var g := 2.0 + sin(_t * 4.0) * 1.2
			draw_rect(v.grow(g + 1.5), Color("fff3c4"))
		if not vast: draw_string(Stijl.KNOP, Vector2(b.position.x + 10.0, v.get_center().y + 5.0), LABEL[r[j]], HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("5a3517"))
		var s := _wat_in(r[j])
		if s != "":
			_strook(Rect2(v.position + Vector2(0, sin(_tik * 9.0) * 2.0), v.size), s, r[j])
			continue
		draw_rect(v, Color("b9813f", 0.55) if not vast else Color("8a8196", 0.7))
		var x := v.position.x
		while x < v.end.x - 4.0:                                        # een leeg vakje: stippeltjes
			for y: float in [v.position.y, v.end.y - 2.0]: draw_rect(Rect2(x, y, 5, 2), Color(KLEUR[r[j]]))
			x += 10.0
	for i in strookjes.size():
		if not _hier(i): continue
		var s: Array = strookjes[i]
		var p := plek(i)
		if _wat_in(s[0]) == s[1] or i == _sleept:
			draw_rect(p, Color("BF4F41", 0.6))
			continue
		_strook(p, s[1], s[0])
	if kan():
		var h := hamer()
		var bons := sin(_t * 5.0) * 2.0
		draw_style_box(PixelVak.maak(Stijl.PAARS, Stijl.RAND, Vector2.ZERO), h)
		draw_string(Stijl.KNOP, h.position + Vector2(46, 29), "Hang op", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Stijl.INKT)
		var q := Platen.plaat("spul", "hamer")
		if q != null: draw_texture_rect(q.tex, Rect2(h.position + Vector2(5, 3 + bons), q.maat() * minf(1.3, 38.0 / maxf(q.maat().x, q.maat().y))), false)
	if _sleept >= 0:
		var p := plek(_sleept)
		_strook(Rect2(_op - Vector2(p.size.x * 0.5, p.size.y + 8.0), p.size), strookjes[_sleept][1], strookjes[_sleept][0])
	_vinger()

func vlakken() -> Dictionary:
	var uit := {}
	if not visible: return uit
	if eraf_knop >= 0.0: return {"eraf": Rect2(global_position + _eraf_vak().position, _eraf_vak().size)}
	for j in _rijen().size(): uit["rij:" + _rijen()[j]] = Rect2(global_position + _rij(j).position, _rij(j).size)
	for i in strookjes.size(): if _hier(i) and _wat_in(strookjes[i][0]) != strookjes[i][1]: uit["strook:" + strookjes[i][1]] = Rect2(global_position + plek(i).position, plek(i).size)
	if kan(): uit["hamer"] = Rect2(global_position + hamer().position, hamer().size)
	return uit
