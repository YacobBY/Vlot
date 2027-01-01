# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/basis.gd"
## De machine van Bever. Bever praat alleen in stappen; het kind sleept onderdelen aan de kist, legt er dingen in, draait aan het wiel, en haalt dan de hendel over.
## Wat er dan gebeurt rekent rekenaar.gd uit: goed gebouwd doet hij waar hij voor is, en anders doet hij ook iets. Daarna springt het kleine woordje op waar het om ging.
## Op de lege werkbank bouw je wat je wilt, en schrijft Bever op wat je deed. Dat vel kun je aan een ander geven.
const R := preload("res://spelletjes/machine/rekenaar.gd")
const V := preload("res://spelletjes/machine/recepten.gd")
const Stappenvel := preload("res://spelletjes/stappenvel.gd")
const VEL := "machine/beeld"
const X := 135.0                          ## het midden van de kist, in kunstpixels; BANK = het blad van de werkbank, VOET = waar de dieren staan
const BANK := 262.0
const VOET := 347.0
const SPOT := {"op": Vector2(135, 193), "links": Vector2(80, 228), "rechts": Vector2(190, 228), "in": Vector2(110, 227)}
const VAK := {"op": Rect2(111, 158, 48, 36), "links": Rect2(42, 206, 38, 44), "rechts": Rect2(190, 206, 38, 44), "in": Rect2(90, 203, 40, 48)}
const WIEL := Vector2(162, 227)
const LAMP := Vector2(93, 193)
const KOPPEN: Array[String] = ["naalden", "pers"]
const BEVER := Vector2(44, VOET)
const KLANT := Vector2(233, VOET)
const DIKTE := {"lap": [0, 5, 7, 10, 15], "mat": [0, 5, 7, 10, 15], "struif": [0, 5, 7, 10, 15]}      ## zoveel hoger wordt de stapel op een hoofd
const ZEGT := {
	"reiger@ketting": ["Niets. En dat was ik ook niet.", "Op mijn hoofd: %s. Ik ontken alles.", "Dat daar op de vloer is niet van mij."],
	"geit@cafe": ["Geen hap? Dan eet ik straks de kist op.", "Hap. Zo. Dat was %s. Niet slecht.", "Mag ik van de vloer eten?"],
	"meeuw": ["Hee! Waar blijft het?", "%s! Van mij!", "Dat daar! Ook van mij!"],
	"ekster": ["(Niets. Precies wat ik dacht.)", "(Op mijn kop: %s. Zeg er niets van.)", "(Knap. Ik weet alleen niet wat het is.)"],
	"kip": ["Ik hoor niets piepen.", "Tok. Dat is %s. Daar ga ik even op zitten.", "Er ligt iets op de vloer. Zal ik het uitbroeden?"]}
const KLANTNAAM := {"reiger@ketting": "de burgemeester", "geit@cafe": "Geit", "meeuw": "Meeuw", "ekster": "Haak", "kip": "Kip"}

var r: Dictionary = {}
var s := R.leeg()
var regent := false
var slots: Array = []                     ## wat er in de bak ligt: {"soort": "deel" of "ding", "naam", "weg", "vak"}
var hand := {}                            ## wat de vinger vasthoudt
var uitkomst := {}
var klaar_ := ""                          ## "" = aan het bouwen, "loopt" = de machine draait, "na" = er ligt iets
var bever: Node2D
var klant: Node2D
var papier := Stappenvel.new()
var _achter := Sprite2D.new()
var _werk := Node2D.new()
var _lucht := Node2D.new()
var _bak := Control.new()
var _handvlak := Control.new()
var _keuze: Control
var _nog := knop("nog_eens", "Nog eens", "Zacht", 18)
var _verder := knop("volgende", "Volgende", "", 20)
var _geef := knop("geef_door", "Laat nabouwen", "", 18)
var _hoek := 0.0
var _draait := false
var _vorig := 0.0
var _gedraaid := 0.0
var _hendel := 0.0
var _trekt := -1.0
var _schud := 0.0
var _gloei := 0.0
var _vliegt: Array = []
var _stapel := {"links": [], "rechts": [], "vloer": []}
var _damp: Array = []
var _bibber := {}                          ## "deel:3" -> tot wanneer: een hint
var _reis: Array = []                     ## een onderdeel dat na een tik naar zijn plek vliegt, of terug naar de bak: zo zie je waar het blijft
var _rammelt := {}                        ## plek -> wanneer er op dat onderdeel getikt is: de eerste tik rammelt, de tweede trekt het los
var _log: Array = []
var _doel := {}
var _bakvak := Rect2()
var _hendelvak := Rect2()
var _beurt := 0

func opzet(g: Dictionary) -> void:
	_achter.texture = load("res://spelletjes/machine/muur.png")
	_achter.centered = false
	_achter.position = Vector2(X - 240.0, -220)
	for n: Node2D in [_achter, _werk, _lucht]: toneel.add_child(n)
	_werk.z_index = 10
	_lucht.z_index = 3990
	_werk.draw.connect(_teken_werk)
	_lucht.draw.connect(_teken_lucht)
	_bak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bak.draw.connect(_teken_bak)
	add_child(_bak)
	add_child(papier)
	_handvlak.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_handvlak.z_index = 90
	_handvlak.draw.connect(_teken_hand)
	add_child(_handvlak)
	for b: Button in [_nog, _verder, _geef]:
		b.z_index = 70
		b.hide()
		add_child(b)
	_nog.pressed.connect(func() -> void: _ruim_op())
	_verder.pressed.connect(_volgende)
	_geef.pressed.connect(_geef_door)
	var nr := int(g.get("nr", -1))
	if nr >= 0: begin_recept(V.ALLE[nr] if nr < V.ALLE.size() else V.WERKBANK)
	else: _toon_keuze()

func terug() -> bool:
	if _keuze == null:
		_toon_keuze()
		return true
	klaar.emit({})
	return true

# ------------------------------------------------------------------ welke machine?

func _toon_keuze() -> void:
	_beurt += 1
	klaar_ = ""
	zwijg()
	hand = {}
	_trekt = -1.0
	_draait = false
	for b: Button in [_nog, _verder, _geef]: b.hide()                    # wie vlug teruggaat neemt ze anders mee naar het menu
	if _keuze != null: _keuze.queue_free()
	_keuze = Control.new()
	_keuze.mouse_filter = Control.MOUSE_FILTER_STOP
	_keuze.z_index = 40
	add_child(_keuze)
	_keuze.draw.connect(func() -> void:
		_keuze.draw_rect(Rect2(Vector2.ZERO, _keuze.size), Color("b9a58e"))
		for x in range(0, int(_keuze.size.x), 64): _keuze.draw_rect(Rect2(x, 0, 2, _keuze.size.y), Color("a8927a"))
		var f := Stijl.KNOP
		var b := f.get_string_size("De machines van Bever", HORIZONTAL_ALIGNMENT_LEFT, -1, 22).x
		_keuze.draw_string(f, Vector2((_keuze.size.x - b) * 0.5 + 16.0, veilig().position.y + 36.0), "De machines van Bever", HORIZONTAL_ALIGNMENT_LEFT, -1, 22, Stijl.INKT))
	var gedaan: Array = bewaard("machines", [])
	var alle := V.ALLE + [V.WERKBANK]
	for i in alle.size():
		var q: Dictionary = alle[i]
		var b := Button.new()
		b.name = "machine_" + str(q["id"])
		b.focus_mode = Control.FOCUS_NONE
		for w: String in ["normal", "hover", "pressed", "focus"]: b.add_theme_stylebox_override(w, StyleBoxEmpty.new())
		b.draw.connect(_teken_kaart.bind(b, q, q["id"] in gedaan, i))
		b.button_down.connect(b.queue_redraw)
		b.button_up.connect(b.queue_redraw)
		b.pressed.connect(func() -> void:
			Geluid.speel("papier", -4.0)
			knop_in(b)
			begin_recept(q))
		_keuze.add_child(b)
	terugknop.move_to_front()
	_leg()

func _leg_keuze() -> void:
	var v := veilig()
	_keuze.position = Vector2.ZERO
	_keuze.size = size
	var n := _keuze.get_child_count()
	var breed := minf(v.size.x - 20.0, 560.0)
	var kol := 2
	var hoog := minf((v.size.y - 66.0) / ceilf(n / float(kol)) - 8.0, 176.0)
	var w := (breed - 10.0 * (kol - 1)) / kol
	for i in n:
		var b: Control = _keuze.get_child(i)
		b.size = Vector2(w, hoog)
		b.position = Vector2(v.position.x + (v.size.x - breed) * 0.5 + (i % kol) * (w + 10.0), v.position.y + 58.0 + (i / kol) * (hoog + 8.0))
	_keuze.queue_redraw()

func _teken_kaart(b: Button, q: Dictionary, af: bool, i: int) -> void:
	var v := Rect2(Vector2.ZERO, b.size)
	if b.is_pressed(): v = v.grow(-2.0)
	var vrij: bool = q.get("vrij", false)
	var blauw := Color("4f7fb4") if not vrij else Color("f3dfb4")
	b.draw_rect(Rect2(v.position + Vector2(2, 4), v.size), Color(0.25, 0.16, 0.25, 0.3))
	b.draw_rect(v, blauw.darkened(0.35))
	b.draw_rect(v.grow(-2.0), blauw)
	var l := Color(1, 1, 1, 0.13) if not vrij else Color(0.5, 0.3, 0.2, 0.13)
	for x in range(1, int(v.size.x / 16.0) + 1): b.draw_rect(Rect2(v.position.x + x * 16.0, v.position.y + 2.0, 1, v.size.y - 4.0), l)
	for y in range(1, int(v.size.y / 16.0) + 1): b.draw_rect(Rect2(v.position.x + 2.0, v.position.y + y * 16.0, v.size.x - 4.0, 1), l)
	var naam := str(q["plaat"])
	var p := Vel.plaat(VEL, naam)
	if p != null:
		var m := heel_px(minf(2.0, (v.size.y - 52.0) / p.maat().y))
		var c := Vector2(v.get_center().x, v.position.y + (v.size.y - 32.0) * 0.5 + 2.0) - p.maat() * m * 0.5
		b.draw_texture_rect(p.tex, Rect2(c, p.maat() * m), false, Color.WHITE if af or vrij else Color(0.84, 0.93, 1.0, 0.72))
	var f := Stijl.KNOP
	var tekst := str(q["naam"])
	var mt := 17
	while f.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x > v.size.x - 14.0: mt -= 1
	b.draw_string(f, Vector2(v.get_center().x - f.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, mt).x * 0.5, v.end.y - 13.0), tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, mt, Color.WHITE if not vrij else Stijl.INKT)
	Vel.teken(b, VEL, "ster", Vector2(v.end.x - 16.0, v.position.y + 15.0), Vector2(1.0, 1.0), Color(1, 1, 1, 1.0 if af else 0.0))
	b.draw_circle(Vector2(v.get_center().x, v.position.y + 3.0), 4.5, Color("d9625c"))

func begin_recept(q: Dictionary) -> void:
	_beurt += 1
	zwijg()                                                               # wat er bij de vorige machine gezegd werd
	if _keuze != null:
		_keuze.queue_free()
		_keuze = null
	r = q
	regent = q.get("weer", false) and randf() < 0.5
	_bouw_leeg()
	for d: Node2D in [bever, klant]: if d != null: d.queue_free()
	bever = zet_dier("bever", BEVER, 0)
	klant = zet_dier(str(q["klant"]), KLANT, 3)
	_doel = q["doel"] if q.has("doel") else R.reken(V.bedoeld(q, regent))
	_log.clear()
	papier.visible = true
	_leg()
	hintnr = 0
	var nr := _beurt
	zeg("klant", op_scherm(kop(klant)), str(q["wens"]), 176.0)
	klant.doe("praat", 1800)
	if not await wacht(leestijd(str(q["wens"])) + 1.5) or nr != _beurt or klaar_ != "": return
	zwijg("klant")

func _bouw_leeg() -> void:
	s = R.leeg()
	klaar_ = ""
	uitkomst = {}
	_hoek = 0.0
	_hendel = 0.0
	_vliegt.clear()
	for k: String in _stapel: _stapel[k].clear()
	slots.clear()
	for d: String in r["delen"]: slots.append({"soort": "deel", "naam": d, "weg": false, "vak": Rect2()})
	for d: String in r["dingen"]: slots.append({"soort": "ding", "naam": d, "weg": false, "vak": Rect2()})
	for k: String in r["begin"]:
		if k == "lamp": s["lamp"] = r["begin"][k]
		else:
			s["plek"][k] = r["begin"][k]
			slots.append({"soort": "deel", "naam": r["begin"][k], "weg": true, "vak": Rect2()})
	for b: Button in [_nog, _verder, _geef]: b.hide()
	papier.wijs(-1)

func _volgende() -> void:
	var i := V.ALLE.find(r)
	begin_recept(V.ALLE[i + 1] if i >= 0 and i + 1 < V.ALLE.size() else V.WERKBANK)

# ------------------------------------------------------------------ waar alles staat

func leg() -> void:
	if _keuze != null:
		_leg_keuze()
		return
	if r.is_empty(): return
	var v := veilig()
	var groot := ruim()
	var hb := 126.0 if size.y < 760.0 else 138.0
	_bakvak = Rect2(0, v.end.y - hb, size.x, hb + Hoofd.randen[3])
	_bak.position = Vector2.ZERO
	_bak.size = size
	_handvlak.size = size
	var breed := minf(v.size.x - 16.0, 560.0)
	var y := v.position.y + 8.0
	papier.position = Vector2((size.x - breed) * 0.5, y)
	var letter := 18 if not groot else 21
	var hoog := _zet_vel(breed, letter)
	while hoog > (v.size.y - hb) * 0.42 and letter > 16:
		letter -= 1
		hoog = _zet_vel(breed, letter)
	terugknop.position = Vector2(v.position.x + 6.0, papier.position.y + hoog + 6.0)
	var onder := _bakvak.position.y
	var ruimte := onder - (papier.position.y + hoog) - 2.0
	var wens := minf(size.x / 270.0, ruimte / 216.0)
	schaal = heel_px(wens)
	if schaal < wens * 0.84: schaal = wens
	toneel.scale = Vector2(schaal, schaal)
	toneel.position = Vector2(size.x * 0.5 - X * schaal, onder - 358.0 * schaal)
	_raam.y = maxf(138.0, op_toneel(Vector2(0, papier.position.y + papier.size.y)).y + 34.0)      # op een tablet hing het raam achter het vel, en "Kijk uit het raam" is een stap
	_leg_bak()
	var mid := onder - 60.0
	_nog.reset_size()
	_verder.reset_size()
	_geef.reset_size()
	_leg_knoppen(mid)
	_bak.queue_redraw()

func _zet_vel(breed: float, letter: int) -> float:
	if r.get("vrij", false):
		var z := _meegeschreven()
		papier.eerste = maxi(1, z.size() - 4)
		return papier.zet(z.slice(-5) if not z.is_empty() else ["Bouw wat je wilt. Ik schrijf het op."], breed, letter)
	papier.eerste = 1
	return papier.zet(r["stappen"].map(func(q: Array) -> String: return q[0]), breed, letter)

func _leg_knoppen(_y: float) -> void:
	var rij: Array = [_nog, _verder, _geef].filter(func(b: Button) -> bool: return b.visible)
	var som := 0.0
	for b: Button in rij: som += b.size.x + 10.0
	var x := (size.x - 84.0 - som + 10.0) * 0.5
	for b: Button in rij:
		b.position = Vector2(x, _bakvak.position.y + (_bakvak.size.y - Hoofd.randen[3] - b.size.y) * 0.5)
		x += b.size.x + 10.0

func _leg_bak() -> void:
	var rechts := 84.0
	_hendelvak = Rect2(size.x - rechts, _bakvak.position.y - 8.0, rechts, 130.0)
	var zichtbaar: Array = slots.filter(func(q: Dictionary) -> bool: return true)
	var n := zichtbaar.size()
	var breed := size.x - rechts - 10.0
	var per := maxi(4, ceili(n / 2.0))
	if ruim(): per = maxi(per, mini(n, 8))
	var rijen := ceili(n / float(per))
	var b := minf(breed / per, 70.0)
	var h := (_bakvak.size.y - Hoofd.randen[3] - 12.0) / maxi(rijen, 1)
	var x0 := 6.0 + (breed - b * mini(per, n)) * 0.5
	for i in n: zichtbaar[i]["vak"] = Rect2(x0 + (i % per) * b, _bakvak.position.y + 8.0 + (i / per) * h, b, h)

# ------------------------------------------------------------------ pakken, slepen, draaien

func _plaatnaam(q: Dictionary) -> String:
	if q["soort"] == "deel": return str(q["naam"]) + "/los"
	return {"deeg": "deeg/0/2", "ei": "ei/0/2", "blauw": "vogel/slaapt/2"}.get(q["naam"], "bol/%s/2" % q["naam"])

func _neer(p: Vector2) -> void:
	if _keuze != null or klaar_ == "loopt": return
	if klaar_ == "na":
		if not _pakt_iets(p):                                             # hij tikt om verder te lezen, of zomaar: dan blijft alles liggen
			_tik_rond(p)
			return
		_ruim_op()
	zwijg("klant")
	zwijg("bever")
	if _hendelvak.has_point(p):
		_trekt = p.y
		return
	for i in slots.size():
		var q: Dictionary = slots[i]
		if q["weg"] and not r.get("vrij", false) or not q["vak"].has_point(p): continue
		if q["weg"] and q["soort"] == "deel": continue
		hand = {"slot": i, "van": "bak", "p": p, "begin": p}
		if q["soort"] == "deel" or not r.get("vrij", false): q["weg"] = true
		Geluid.speel("plop_los", -8.0)
		_bak.queue_redraw()
		return
	var q2 := op_toneel(p)
	if q2.distance_to(WIEL) < 31.0:
		_draait = true
		_gedraaid = 0.0
		_vorig = (q2 - WIEL).angle()
		return
	if r["lamp"] and Rect2(LAMP + Vector2(-17, -34), Vector2(34, 38)).has_point(q2):
		s["lamp"] = not s["lamp"]
		Geluid.speel("klik")
		_schrijf(["lamp", s["lamp"]])
		return
	for k: String in VAK:
		if s["plek"][k] == "" or not VAK[k].grow(4.0).has_point(q2): continue
		if k == "in" and not s["erin"].is_empty():                       # door het raampje: het laatste komt er weer uit
			_haal_laatste()
			return
		for i in slots.size(): if slots[i]["soort"] == "deel" and slots[i]["weg"] and slots[i]["naam"] == s["plek"][k]:
			hand = {"slot": i, "van": k, "p": p, "begin": p}
			s["plek"][k] = ""
			Geluid.speel("plop_los", -6.0)
			return
	if VAK["in"].has_point(q2) and not s["erin"].is_empty():
		_haal_laatste()
		return
	_tik_rond(p)

## Pakt deze vinger iets vast waarmee je bouwt? Staan de knoppen er, dan is de bak dicht en telt alleen de knop.
func _pakt_iets(p: Vector2) -> bool:
	if _nog.visible or _geef.visible or _verder.visible: return false
	if _hendelvak.has_point(p) or slots.any(func(q: Dictionary) -> bool: return not q["weg"] and q["vak"].has_point(p)): return true
	var q2 := op_toneel(p)
	return q2.distance_to(WIEL) < 31.0 or VAK.keys().any(func(k: String) -> bool: return s["plek"][k] != "" and VAK[k].has_point(q2)) or r["lamp"] and Rect2(LAMP + Vector2(-17, -34), Vector2(34, 38)).has_point(q2)

## Alles in de werkplaats doet iets als je erop tikt.
var _raam := Vector2(230, 138)
const METER := Rect2(40, 110, 34, 48)
const PLAATJES := Rect2(2, 168, 72, 42)
func _tik_rond(p: Vector2) -> void:
	var q2 := op_toneel(p)
	var d := schrik_op(p, [bever, klant])
	if d != null:
		if klaar_ != "": return
		if d == klant:                                                    # hij zegt nog eens wat hij wil
			zeg("klant", op_scherm(kop(klant)), str(r["wens"]), 176.0)
			return
		_bevertik += 1
		_zeg_bever(BEVERTIK[(_bevertik - 1) % BEVERTIK.size()])
		return
	if _hendelvak.has_point(p):                                            # er zit nu niets in: hij wiebelt alleen
		_hendel = 0.5
		Geluid.speel("klonk", -10.0)
	elif Rect2(_raam - Vector2(32, 30), Vector2(64, 60)).has_point(q2):
		Geluid.speel("regen" if regent else "vleugels", -8.0)
		if not regent: _vogel = 0.0
	elif METER.has_point(q2):
		_meter = 1.0
		Geluid.toon("ting", randi() % 5, -8.0)
	elif PLAATJES.has_point(q2): Geluid.speel("papier", -6.0)
	elif Rect2(X - 52.0, 196.0, 104.0, 66.0).has_point(q2):                # op de kist: er rammelt iets
		_schud = 2.4
		Geluid.speel("stap_hout", -4.0)
	elif q2.y > BANK: Geluid.speel("stap_hout", -12.0)
const BEVERTIK := ["Stap 1: lees. Stap 2: doe.", "Stap 1: kijk naar mij. Stap 2: kijk naar de kist.", "Stap 1: adem in. Stap 2: adem uit.", "Stap 1: niet kietelen. Stap 2: nog steeds niet.", "Stap 1: tik. Stap 2: tik. Stap 3: dat ben jij."]
var _bevertik := 0
var _meter := 0.0                         ## de wijzer van de meter slaat uit
var _vogel := 9.0                         ## er vliegt iets langs het raam

func _haal_laatste() -> void:
	var e: Dictionary = s["erin"].pop_back()
	if e["slot"] >= 0: slots[e["slot"]]["weg"] = false
	Geluid.speel("plop_los")
	_schrijf(["eruit", e["ding"]])
	_bak.queue_redraw()

func _sleep(p: Vector2) -> void:
	if not hand.is_empty():
		hand["p"] = p
		_handvlak.queue_redraw()
	elif _draait:
		var a := (op_toneel(p) - WIEL).angle()
		var d := rad_to_deg(wrapf(a - _vorig, -PI, PI))
		_vorig = a
		_gedraaid += absf(d)
		var was := floori(_hoek / 30.0)
		_hoek = clampf(_hoek + d, -720.0, 720.0)
		if floori(_hoek / 30.0) != was: Geluid.toon("klik", 5, -16.0)
		_zet_wiel(roundi(_hoek / 180.0))
	elif _trekt >= 0.0:
		_hendel = clampf((p.y - _trekt) / 46.0, 0.0, 1.0)
		if _hendel > 0.92:
			_trekt = -1.0
			_haal_over()

func _los(p: Vector2) -> void:
	if not hand.is_empty():
		_laat_vallen(p)
		return
	if _draait:
		_draait = false
		if _gedraaid < 9.0:                                              # een tik: een halve slag, naar de kant waar je tikt
			_zet_wiel(clampi(s["wiel"] + (1 if op_toneel(p).x >= WIEL.x else -1), -4, 4))
			Geluid.speel("klik", -6.0)
		_schrijf(["wiel", s["wiel"]])
		var tw := create_tween()
		tw.tween_property(self, "_hoek", s["wiel"] * 180.0, 0.22 if not Hoofd.rust else 0.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		return
	if _trekt >= 0.0:
		_trekt = -1.0
		if _hendel < 0.25:
			_haal_over()
			return
		_hendel = 0.0

func _zet_wiel(n: int) -> void:
	if s["wiel"] == n and zegt("wiel") != "": return
	s["wiel"] = n
	zeg("wiel", op_scherm(WIEL + Vector2(0, -27)), R.wiel_tekst(n), 260.0, 17)
	var nr := _beurt
	var was := zegt("wiel")
	get_tree().create_timer(2.4).timeout.connect(func() -> void: if nr == _beurt and is_inside_tree() and zegt("wiel") == was and not _draait: zwijg("wiel"))

func _laat_vallen(p: Vector2) -> void:
	var i: int = hand["slot"]
	var q: Dictionary = slots[i]
	var waar := op_toneel(p)
	var tik: bool = hand["begin"].distance_to(p) < 10.0
	var van: String = hand["van"]
	hand = {}
	_handvlak.queue_redraw()
	_bak.queue_redraw()
	if q["soort"] == "ding":
		if not (tik or Rect2(X - 74.0, 20.0, 148.0, 246.0).has_point(waar)):
			if not r.get("vrij", false): q["weg"] = false
			Geluid.speel("boing", -12.0)
			return
		if s["erin"].size() >= 9:
			q["weg"] = false
			Geluid.speel("boing", -8.0)
			return
		_leg_erin(i, waar if not tik else op_toneel(q["vak"].get_center()))
		return
	var spot := ""
	var best := 52.0
	for k: String in VAK:
		if (q["naam"] in KOPPEN) != (k == "in"): continue
		var af: float = VAK[k].get_center().distance_to(waar + Vector2(0, -8))
		if af < best:
			best = af
			spot = k
	if tik and van == "bak": spot = _vrije_plek(q["naam"])
	elif tik: spot = ""
	if tik and van != "bak" and t - float(_rammelt.get(van, -9.0)) > 2.0:      # eerst tikte hij op de trechter, en nu op de kist, om hem daar te zetten: hij staat er al
		_rammelt[van] = t
		s["plek"][van] = q["naam"]
		_schud = 1.6
		Geluid.speel("stap_hout", -4.0)
		return
	if spot == "":
		q["weg"] = false
		Geluid.speel("tik", -6.0)
		if van != "bak":
			_reist(q, op_scherm(VAK[van].get_center()) if tik else p, q["vak"].get_center(), "")
			_schrijf(["weg", q["naam"], van])
		return
	if s["plek"][spot] != "": for o: Dictionary in slots: if o["soort"] == "deel" and o["weg"] and o["naam"] == s["plek"][spot] and o != q:
		o["weg"] = false
		_reist(o, op_scherm(VAK[spot].get_center()), o["vak"].get_center(), "")
		_schrijf(["weg", o["naam"], spot])
		break
	if tik: _reist(q, q["vak"].get_center(), op_scherm(VAK[spot].get_center()), spot)
	_rammelt.erase(spot)
	s["plek"][spot] = q["naam"]
	q["weg"] = true
	_schud = 1.2
	Geluid.speel("klonk", -5.0)
	_schrijf(["plek", q["naam"], spot])
	if spot == "op": _deksel_valt()

func _reist(q: Dictionary, van: Vector2, naar: Vector2, plek: String) -> void:
	if not Hoofd.rust: _reis.append({"q": q, "van": van, "naar": naar, "plek": plek, "t": 0.0})
func _komt_eraan(plek: String) -> bool: return _reis.any(func(o: Dictionary) -> bool: return o["plek"] == plek)

func _vrije_plek(naam: String) -> String:
	if naam in KOPPEN: return "in"
	for k: String in ["op", "rechts", "links"]: if s["plek"][k] == "" and (k != "op" or naam in ["trechter", "toeter"]): return k
	return "rechts"

func _open() -> bool: return s["plek"]["op"] in ["trechter", "toeter"]

func _leg_erin(i: int, van: Vector2) -> void:
	var q: Dictionary = slots[i]
	if not r.get("vrij", false): q["weg"] = true
	var e := {"ding": q["naam"], "lamp": s["lamp"], "slot": i if not r.get("vrij", false) else -1, "in": _open(), "val": 0.0, "van": van}
	s["erin"].append(e)
	_schrijf(["ding", q["naam"]])
	Geluid.speel("zwiep", -14.0)
	var tw := create_tween()
	tw.tween_property(self, "_niets", 0.0, 0.30 if not Hoofd.rust else 0.0)
	e["t0"] = t
	tw.tween_callback(func() -> void:
		Geluid.speel("plop" if e["in"] else "tik", -4.0)
		if e["in"] and s["plek"]["op"] == "toeter": Geluid.toon("toeter", 7, -14.0)
		_schud = 0.8)
var _niets := 0.0

## Er kwam een trechter op de kist: wat op het deksel lag valt er alsnog in, en daarbij telt of de lamp nu brandt.
func _deksel_valt() -> void:
	if not _open(): return
	for e: Dictionary in s["erin"]: if not e["in"]:
		e["in"] = true
		e["lamp"] = s["lamp"]
		Geluid.speel("plop", -6.0)

# ------------------------------------------------------------------ de hendel

func _haal_over() -> void:
	if klaar_ != "": return
	klaar_ = "loopt"
	_beurt += 1
	var nr := _beurt
	zwijg()
	papier.wijs(-1)
	stil = 0.0
	var tw := create_tween()
	tw.tween_property(self, "_hendel", 1.0, 0.12)
	Geluid.speel("hendel")
	uitkomst = R.reken(s)
	var goed: bool = not r.get("vrij", false) and R.gelijk(uitkomst, _doel)
	if not await wacht(0.3) or nr != _beurt: return
	var zingt: bool = uitkomst["komt"].any(func(k: Dictionary) -> bool: return k["toon"] != 99)      # dan moet je het liedje horen, en niet de kist
	Geluid.speel("pruttel" if r.get("vrij", false) or zingt or s["erin"].is_empty() else "machine_goed" if goed else "machine_fout", -2.0)
	_gloei = 1.0 if s["lamp"] else 0.0
	var duur := 1.0 + 0.35 * absi(s["wiel"])
	create_tween().tween_property(self, "_hoek", 0.0, duur if not Hoofd.rust else 0.0)                # het wiel loopt terug, zoals bij iets wat je opwindt
	_aan = true
	bever.doe("kijk", 1400)
	if not await wacht(1.15) or nr != _beurt: return
	for k: Dictionary in uitkomst["eraf"]:
		_vlieg(k, SPOT["op"] + Vector2(0, -12), str(k["doel"]), 70.0 if k["weg"] == "veer" else 14.0, 0.7)
		Geluid.speel("boing" if k["weg"] == "veer" else "tik", -4.0)
		if not await wacht(0.3) or nr != _beurt: return
	for k: Dictionary in uitkomst["komt"]:
		_schud = 2.2
		_spuug(k)
		if not await wacht(0.5 if k["toon"] == 99 else 0.42) or nr != _beurt: return
	if uitkomst["komt"].size() > 2 and uitkomst["komt"][0]["toon"] != 99:            # een liedje speelt hij nog een keer
		if not await wacht(0.5) or nr != _beurt: return
		for k: Dictionary in uitkomst["komt"]:
			_noot(k)
			if not await wacht(0.38) or nr != _beurt: return
	if not uitkomst["blijft"].is_empty():
		_schud = 3.0
		if not await wacht(0.5) or nr != _beurt: return
		Geluid.toon("kwak_1", -9, 0.0)
		for i in 4: _damp.append({"p": SPOT["op"] + Vector2(randf_range(-5, 5), -18), "v": Vector2(randf_range(-6, 6), -22), "t": -i * 0.1, "s": "stoom"})
	if not await wacht(0.95) or nr != _beurt: return
	_aan = false
	_gloei = 0.0
	s["erin"].clear()
	await _na(goed, nr)
var _aan := false

func _spuug(k: Dictionary) -> void:
	var kant: String = k.get("kant", "")
	var z := 1.0 if kant == "rechts" else -1.0
	var van: Vector2 = {"val": Vector2(X, BANK - 2.0), "boven": SPOT["op"] + Vector2(0, -28)}.get(k["weg"], Vector2.ZERO)
	var hoog := 12.0
	var duur := 0.5
	match str(k["weg"]):
		"boven":
			hoog = 64.0
			duur = 0.9
			Geluid.speel("zwiep", -4.0)
		"val": Geluid.speel("plof", -8.0)
		"pijp":
			van = SPOT[kant] + Vector2(28.0 * z, 18)
			Geluid.speel("plop", -3.0)
		"toeter":
			van = SPOT[kant] + Vector2(36.0 * z, 0)
			hoog = 52.0
			duur = 0.8
		"veer":
			van = SPOT[kant] + Vector2(32.0 * z, 0)
			hoog = 118.0
			duur = 1.15
			Geluid.speel("boing", -2.0)
		"trechter":
			van = SPOT[kant] + Vector2(32.0 * z, 0)
			hoog = 44.0
			duur = 0.75
			Geluid.speel("zwiep", -3.0)
	if k["toon"] != 99: _noot(k)
	for i in 2 if k["hitte"] < 2 else 4: _damp.append({"p": van, "v": Vector2(randf_range(-8, 8) + 10.0 * z, -14), "t": -i * 0.05, "s": "stoom" if k["hitte"] < 2 else "rook"})
	_vlieg(k, van, str(k["doel"]), hoog, duur)

func _noot(k: Dictionary) -> void:
	Geluid.toon("toeter", int(k["toon"]), -5.0)
	var bij: Vector2 = SPOT[k["kant"]] + Vector2(40.0 if k["kant"] == "rechts" else -40.0, -8) if k.has("kant") else SPOT["op"] + Vector2(0, -36)
	var kl: String = k["kleur"] if k["kleur"] in R.KLEUREN else "grijs"
	_damp.append({"p": bij, "v": Vector2(randf_range(-10, 10), -34), "t": 0.0, "s": "noot/" + kl, "duur": 1.5})
	_schud = 1.6

func _vlieg(k: Dictionary, van: Vector2, doel: String, hoog: float, duur: float) -> void:
	_vliegt.append({"k": k, "van": van, "doel": doel, "hoog": hoog, "duur": duur if not Hoofd.rust else 0.01, "t": 0.0})

func _dik(k: Dictionary) -> float: return DIKTE.get(str(k["vorm"]).get_slice("/", 0), [0, 9, 14, 21, 31])[k["maat"]]

## Waar het volgende op de stapel komt; i = hoeveelste (-1 = bovenop).
func _stapelplek(doel: String, i := -1) -> Vector2:
	var rij: Array = _stapel[doel]
	if i < 0: i = rij.size()
	if doel == "vloer": return Vector2(X + [0, 26, -26, 50, -50, 12, -14, 38, -38][i % 9], VOET - 2.0 - (6.0 if i > 4 else 0.0))
	var d := bever if doel == "links" else klant
	var q := kop(d)
	for j in i: q.y -= _dik(rij[j])
	if i < rij.size(): q.y -= _dik(rij[i]) * 0.5
	else: q.y -= 6.0
	return q + Vector2(sin(t * 2.3 + i) * minf(i * 0.7, 3.0), 0)

func _tel(dt: float) -> void:
	if _keuze != null or r.is_empty(): return
	_schud = move_toward(_schud, 0.9 if _aan else 0.0, dt * 6.0)
	if not _reis.is_empty():
		for o: Dictionary in _reis: o["t"] += dt / 0.24
		_reis = _reis.filter(func(o: Dictionary) -> bool: return o["t"] < 1.0)
		_handvlak.queue_redraw()
	_meter = maxf(move_toward(_meter, 0.0, dt * 0.7), 0.8 + 0.2 * sin(t * 17.0) if _aan else 0.0)
	_vogel += dt
	for q: Dictionary in _vliegt: q["t"] += dt / q["duur"]
	for q: Dictionary in _vliegt: if q["t"] >= 1.0:
		_stapel[q["doel"]].append(q["k"])
		if q["doel"] != "vloer": (bever if q["doel"] == "links" else klant).doe("schrik", 330)
		Geluid.speel("plof", -9.0)
	_vliegt = _vliegt.filter(func(q: Dictionary) -> bool: return q["t"] < 1.0)
	for q: Dictionary in _damp:
		q["t"] += dt / q.get("duur", 0.8)
		if q["t"] > 0.0: q["p"] += q["v"] * dt
	_damp = _damp.filter(func(q: Dictionary) -> bool: return q["t"] < 1.0)
	if _aan and randf() < dt * 7.0: _damp.append({"p": Vector2(X + randf_range(-50, 50), 190), "v": Vector2(0, -16), "t": 0.0, "s": "stoom"})
	if klaar_ != "loopt" and _trekt < 0.0: _hendel = move_toward(_hendel, 0.0, dt * 4.0)
	_werk.queue_redraw()
	_lucht.queue_redraw()
	_bak.queue_redraw()

# ------------------------------------------------------------------ en dan?

func _na(goed: bool, nr: int) -> void:
	klaar_ = "na"
	for q: Dictionary in slots: if q["soort"] == "ding": q["weg"] = false            # de bak is weer vol: je kunt meteen verder
	var bij_klant: Array = _stapel["rechts"]
	var bij_bever: Array = _stapel["links"]
	var vloer: Array = _stapel["vloer"]
	var wie := str(r["klant"])
	if goed:
		for k: Button in [_nog, _verder]:
			k.show()
			k.reset_size()
		_leg_knoppen(0.0)
	if wie == "geit@cafe": await _geit_eet(nr)
	if nr != _beurt or not is_inside_tree(): return
	var regel: String = ZEGT[wie][1].replace("%s", R.samen(uitkomst["komt"].filter(func(k: Dictionary) -> bool: return k["doel"] == "rechts"))) if uitkomst["komt"].any(func(k: Dictionary) -> bool: return k["doel"] == "rechts") else ZEGT[wie][2] if not vloer.is_empty() else ZEGT[wie][0]
	if not bij_klant.is_empty() and wie == "geit@cafe" and bij_klant.all(func(k: Dictionary) -> bool: return R.leeft(k)): regel = "Die eet ik niet op. Die kijkt terug."
	if goed: regel = str(r["dank_regen"]) if regent and r.has("dank_regen") else str(r["dank"])
	if goed:
		Geluid.speel("gelukt")
		klant.doe("blij", 1100)
		bever.doe("juich", 1100)
		for i in 7: _damp.append({"p": Vector2(X + randf_range(-60, 60), 170 + randf_range(-20, 30)), "v": Vector2(randf_range(-16, 16), -24), "t": -i * 0.07, "s": "ster", "duur": 1.2})
		var g: Array = bewaard("machines", []).duplicate()
		if not r["id"] in g: g.append(r["id"])
		bewaar("machines", g)
	var kb := zeg("klant", op_scherm(_boven(klant, "rechts")), hoofdletter(regel), 190.0)
	kb.position.y = maxf(kb.position.y, papier.position.y + papier.size.y + 5.0)      # bij een hoge stapel niet over het vel
	klant.doe("praat", 1400)
	if not await lees(leestijd(regel)) or nr != _beurt: return
	zwijg("klant")
	var n: int = r["stappen"].size() if not r.get("vrij", false) else _meegeschreven().size()
	var b := ""
	if r.get("vrij", false): b = "Dit is %s. Die was er nog niet." % R.machine_naam(uitkomst)
	elif goed: b = "Stap %d: klaar. Stap %d: trots zijn." % [n + 1, n + 2]
	elif uitkomst["komt"].is_empty() and uitkomst["blijft"].is_empty() and uitkomst["eraf"].is_empty(): b = "Niets erin. Dus ook niets eruit. Dat klopt wel."
	elif not uitkomst["blijft"].is_empty(): b = "Hij houdt alles binnen. Het wiel stond ook stil."
	elif not uitkomst["eraf"].is_empty(): b = "Alles rolt van het deksel. Er zit daar geen gat."
	elif not bij_bever.is_empty() and not _doel["komt"].any(func(k: Dictionary) -> bool: return k["doel"] == "links"): b = "Stap %d: haal %s van mijn hoofd." % [n + 1, _de(bij_bever)]
	else: b = "%s. Dat is ook iets." % hoofdletter(R.samen(uitkomst["komt"]))
	_zeg_bever(b)
	bever.doe("praat", 1400)
	if r.get("vrij", false):
		_geef.visible = not uitkomst["komt"].is_empty()
		_nog.show()
	elif not goed:
		var i := V.waar_niet(r, _was, regent)
		if i >= 0: papier.wijs(i, r["stappen"][i][1])
	for k: Button in [_nog, _verder, _geef]: k.reset_size()
	_leg_knoppen(0.0)

var _was := {}

func _de(rij: Array) -> String:
	var z := R.samen(rij)
	return z if rij.size() > 1 or not z.begins_with("een ") else ("het " if R.naam_van(rij[0]) in R.HET else "de ") + z.trim_prefix("een ")

## De ballon van Bever hangt naast zijn kop: erboven ligt vaak van alles.
func _zeg_bever(z: String) -> void:
	var b := zeg("bever", op_scherm(bever.position), z, 172.0)
	b.links = true
	b.punt = 0.5
	var p := op_scherm(bever.position + Vector2(33, -31)) - Vector2(-6.0, b.size.y * 0.5)
	b.position = Vector2(minf(p.x, size.x - b.size.x - 6.0), minf(p.y, _bakvak.position.y - b.size.y - 4.0))
	b.pivot_offset = Vector2(0, b.size.y * 0.5)

func _boven(d: Node2D, kant: String) -> Vector2:
	var q := kop(d)
	for k: Dictionary in _stapel[kant]: q.y -= _dik(k)
	return q

## Geit eet op wat er op haar hoofd ligt, van boven af. Behalve wat terugkijkt.
func _geit_eet(nr: int) -> void:
	var rij: Array = _stapel["rechts"]
	for i in range(rij.size() - 1, -1, -1):
		if R.leeft(rij[i]): continue
		klant.doe("hap", 400)
		Geluid.speel("hap")
		rij.remove_at(i)
		if not await wacht(0.42) or nr != _beurt: return

func _ruim_op() -> void:
	_beurt += 1
	zwijg()
	klaar_ = ""
	_vliegt.clear()
	for k: String in _stapel: _stapel[k].clear()
	for q: Dictionary in slots: if q["soort"] == "ding": q["weg"] = false
	s["erin"].clear()
	s["wiel"] = 0
	_hoek = 0.0
	if not r.get("vrij", false): s["lamp"] = r["begin"].get("lamp", false)
	if r.get("vrij", false): _log.clear()
	if r.get("vrij", false): for k: String in s["plek"]: if s["plek"][k] != "": _log.append(["plek", s["plek"][k], k])
	if r.get("vrij", false) and s["lamp"]: _log.append(["lamp", true])
	for b: Button in [_nog, _verder, _geef]: b.hide()
	if r.get("vrij", false): _leg()
	_bak.queue_redraw()

# ------------------------------------------------------------------ Bever schrijft mee

const PLEK := {"op": "op de kist", "links": "links aan de kist", "rechts": "rechts aan de kist", "in": "in de kist"}
const DING := {"rood": "een rode bol", "geel": "een gele bol", "groen": "een groene bol", "paars": "een paarse bol", "oranje": "een oranje bol", "blauw": "de blauwe bol", "deeg": "een bol deeg", "ei": "een ei"}

func _schrijf(wat: Array) -> void:
	_was = s.duplicate(true)
	if papier.wijst() >= 0 and not r.get("vrij", false) and r["stappen"][papier.wijst()][2].all(func(e: Array) -> bool: return V.klopt(e, s, regent)): papier.wijs(-1)      # die stap staat er nu: dan hoeft hij niet meer op te lichten
	if not r.get("vrij", false): return
	match str(wat[0]):
		"eruit":
			for i in range(_log.size() - 1, -1, -1): if _log[i][0] == "ding" and _log[i][1] == wat[1]:
				_log.remove_at(i)
				break
		"weg": _log = _log.filter(func(q: Array) -> bool: return not (q[0] == "plek" and q[1] == wat[1] and q[2] == wat[2]))
		"wiel":
			_log = _log.filter(func(q: Array) -> bool: return q[0] != "wiel")
			if wat[1] != 0: _log.append(wat)
		"lamp":
			if not _log.is_empty() and _log[-1][0] == "lamp": _log.pop_back()
			else: _log.append(wat)
		_: _log.append(wat)
	_leg()

func _meegeschreven() -> Array:
	var z: Array = []
	var dingen: Array = []
	for q: Array in _log + [["eind"]]:
		if q[0] == "ding":
			dingen.append(DING[q[1]])
			continue
		if not dingen.is_empty():
			var groep: Array = []
			for d: String in dingen:
				if not groep.is_empty() and groep[-1][0] == d: groep[-1][1] += 1
				else: groep.append([d, 1])
			var wat: Array = groep.map(func(g: Array) -> String: return g[0] if g[1] < 3 else "%s %s" % [R.GETAL[mini(g[1], 9)], {"een bol deeg": "bollen deeg", "een ei": "eieren"}.get(g[0], str(g[0]).trim_prefix("een ").trim_prefix("de ").replace("bol", "bollen"))])
			var regel := ""
			for i in wat.size(): regel += ("Leg er %s in" if i == 0 else ", dan %s") % wat[i] + (", en nog een" if groep[i][1] == 2 else "")
			z.append(regel + ".")
			dingen.clear()
		match str(q[0]):
			"plek": z.append("Zet de %s %s." % [q[1], PLEK[q[2]]])
			"lamp": z.append("Doe de lamp %s." % ("aan" if q[1] else "uit"))
			"wiel": z.append("Draai het wiel %s naar %s%s." % [R.SLAG[absi(q[1])], "rechts" if q[1] > 0 else "links", ", dus niet naar rechts" if q[1] < 0 else ""])
	return z

## Het vel dat Bever schreef wordt een opdracht voor een ander: de kist is weer leeg, en wat er net uitkwam is waar hij voor is.
func _geef_door() -> void:
	var z := _meegeschreven()
	var delen: Array = []
	for d: String in s["plek"].values(): if d != "": delen.append(d)
	for d: String in ["trechter", "toeter", "veer"]: if not d in delen and delen.size() < 5: delen.append(d)
	var dingen: Array = []
	for q: Array in _log: if q[0] == "ding": dingen.append(q[1])
	for d: String in ["geel", "ei", "deeg"]: if dingen.size() < 5: dingen.append(d)
	delen.sort()
	dingen.sort()
	var lamp: bool = _log.any(func(q: Array) -> bool: return q[0] == "lamp")
	begin_recept({"id": "van_jou", "naam": "Jouw machine", "plaat": "ster", "klant": "geit@cafe", "wens": "Geef het toestel aan iemand anders. Die mag nu bouwen.", "delen": delen, "begin": {}, "dingen": dingen, "lamp": lamp or true,
		"stappen": z.slice(0, 7).map(func(q: String) -> Array: return [q, [], []]), "doel": uitkomst.duplicate(true), "dank": "Precies wat de ander ook maakte. Hap."})

# ------------------------------------------------------------------ hints

func _hint(nr: int) -> void:
	if _keuze != null or klaar_ == "loopt" or r.is_empty() or r.get("vrij", false): return
	if klaar_ == "na": return
	var i := V.waar_niet(r, s, regent)
	if i < 0:
		_bibber["hendel"] = t + 2.0
		Geluid.speel("hint", -8.0)
		return
	papier.wijs(i, r["stappen"][i][1] if nr % 2 == 1 else [])
	bever.doe("wijs", 1500)
	Geluid.speel("hint", -10.0)
	if nr % 2 == 0: return
	for e: Array in r["stappen"][i][2]:
		if V.klopt(e, s, regent): continue
		match str(e[0]):
			"plek": for j in slots.size(): if slots[j]["naam"] == e[2] and not slots[j]["weg"]: _bibber["slot%d" % j] = t + 2.0
			"wiel": _bibber["wiel"] = t + 2.0
			"lamp": _bibber["lamp"] = t + 2.0
			_: for j in slots.size(): if slots[j]["soort"] == "ding" and not slots[j]["weg"]: _bibber["slot%d" % j] = t + 1.2

func _tril(wat: String) -> Vector2: return Vector2(sin(t * 31.0) * 2.0, 0) if _bibber.get(wat, 0.0) > t else Vector2.ZERO

# ------------------------------------------------------------------ tekenen

func _teken_werk() -> void:
	if r.is_empty(): return
	var d := _werk
	var sch := Vector2(sin(t * 47.0), sin(t * 61.0) * 0.6) * _schud
	sch = sch.round()
	var raam := _raam.round()
	Vel.teken(d, VEL, "raam/" + ("regen" if regent else "zon"), raam)
	if regent: for i in 9:
		var q := Vector2(-24 + i * 6.0, fposmod(t * 70.0 + i * 17.0, 38.0) - 20.0)
		d.draw_rect(Rect2((raam + q).round(), Vector2(1, 4)), Color("d5e2f2", 0.8))
	if _vogel < 1.5:                                                       # tik op het raam, en er vliegt iets langs
		var q := (raam + Vector2(-23.0 + _vogel * 30.0, -8.0 - sin(_vogel * 4.0) * 3.0)).round()
		var op := 2.0 if int(_vogel * 9.0) % 2 else 0.0
		for i in 3: for z: float in [-1.0, 1.0]: if absf(q.x + z * i - raam.x) < 23.0: d.draw_rect(Rect2(q + Vector2(z * i, op - i if op > 0.0 else i - 2.0), Vector2(1, 1)), Color("4b3f52"))
	if _meter > 0.0:                                                       # de wijzer: draait de machine, dan staat hij te trillen in het rood
		var c := Vector2(57, 138)
		d.draw_circle(c, 7.0, Color("fdf6e6"))
		var a := -0.9 + 2.6 * _meter
		for i in 7: d.draw_rect(Rect2((c + Vector2(sin(a), -cos(a)) * i).round(), Vector2(1, 1)), Color("c8434a") if i > 1 else Color("4b3550"))
	for k: String in ["links", "rechts", "op"]: if s["plek"][k] != "" and not _komt_eraan(k): Vel.teken(d, VEL, "%s/%s" % [s["plek"][k], k], SPOT[k] + sch)
	Vel.teken(d, VEL, "kist", Vector2(X, BANK) + sch)
	var g: float = maxf(_gloei, 0.55 if s["lamp"] else 0.0)
	if g > 0.0: Vel.teken(d, VEL, "gloed", SPOT["in"] + Vector2(-0, 0) + sch, Vector2.ONE, Color(1, 1, 1, g * (0.72 + 0.12 * sin(t * 9.0))))
	if s["plek"]["in"] != "" and not _komt_eraan("in"):
		var w := Vector2(roundf(sin(t * 26.0) * 2.0), 0) if _aan and s["wiel"] != 0 and s["plek"]["in"] == "naalden" else Vector2(0, roundf(absf(sin(t * 13.0)) * 3.0)) if _aan and s["wiel"] != 0 else Vector2.ZERO
		Vel.teken(d, VEL, s["plek"]["in"] + "/in", SPOT["in"] + Vector2(0, -3) + w + sch)
	var n := 0
	var deksel := 0
	for e: Dictionary in s["erin"]:
		var soort := str(e["ding"])
		var plaat: String = {"deeg": "deeg/0", "ei": "ei/0", "blauw": "vogel/slaapt"}.get(soort, "bol/" + soort)
		var eind := SPOT["in"] + Vector2(-14.0 + (n % 4) * 9.5, 18.0 - (n / 4) * 9.0) if e["in"] else SPOT["op"] + Vector2(-30.0 + deksel * 15.0, -8.0 if s["plek"]["op"] == "" else -7.0)
		if s["plek"]["op"] == "veer" and not e["in"]: eind = SPOT["op"] + Vector2(-9.0 + deksel * 9.0, -40.0)
		var q: float = clampf((t - e.get("t0", -9.0)) / 0.3, 0.0, 1.0) if not Hoofd.rust else 1.0
		if q < 1.0:
			var via: Vector2 = SPOT["op"] + Vector2(0, -36) if e["in"] else eind
			Vel.teken(d, VEL, plaat + "/2", (e["van"].lerp(via, q) + Vector2(0, -sin(q * PI) * 26.0)).round())
		elif e["in"]:
			if not (_aan and uitkomst.get("blijft", []).is_empty()): Vel.teken(d, VEL, plaat + "/1", eind.round() + sch + Vector2(0, roundf(absf(sin(t * 15.0 + n)) * 3.0) * -1.0 if _aan else 0.0))
		elif not _aan: Vel.teken(d, VEL, plaat + "/2", eind.round() + sch)
		if e["in"]: n += 1
		else: deksel += 1
	Vel.teken(d, VEL, "glas", SPOT["in"] + sch, Vector2.ONE, Color(1, 1, 1, 0.16))
	Vel.teken(d, VEL, "wiel#%d" % posmod(roundi(_hoek / 15.0), 24), WIEL + sch + _tril("wiel"))
	if r["lamp"]: Vel.teken(d, VEL, "lamp#%d" % (1 if s["lamp"] else 0), LAMP + sch + _tril("lamp"))
	if not hand.is_empty() and slots[hand["slot"]]["soort"] == "deel":
		for k: String in VAK:
			if (slots[hand["slot"]]["naam"] in KOPPEN) != (k == "in"): continue
			var v: Rect2 = VAK[k].grow(1.0 + roundf(sin(t * 5.0)))
			d.draw_rect(v, Color(1, 0.95, 0.62, 0.38))
			for z: Array in [[v.position, Vector2(v.size.x, 2)], [Vector2(v.position.x, v.end.y - 2), Vector2(v.size.x, 2)], [v.position, Vector2(2, v.size.y)], [Vector2(v.end.x - 2, v.position.y), Vector2(2, v.size.y)]]: d.draw_rect(Rect2(z[0], z[1]), Color("fff3b8"))
	elif not hand.is_empty():
		var w := Rect2(X - 24, 150 + roundf(sin(t * 5.0) * 2.0), 48, 8)
		d.draw_colored_polygon(PackedVector2Array([w.position + Vector2(12, 0), w.position + Vector2(36, 0), w.position + Vector2(24, 11)]), Color("fff3b8"))

func _teken_lucht() -> void:
	for doel: String in _stapel: for i in _stapel[doel].size(): Vel.teken(_lucht, VEL, "%s/%d" % [_stapel[doel][i]["vorm"], _stapel[doel][i]["maat"]], _stapelplek(doel, i).round())
	for q: Dictionary in _vliegt:
		var naar := _stapelplek(q["doel"])
		var w: float = clampf(q["t"], 0.0, 1.0)
		var p: Vector2 = q["van"].lerp(naar, w) + Vector2(0, -4.0 * w * (1.0 - w) * q["hoog"])
		Vel.teken(_lucht, VEL, "%s/%d" % [q["k"]["vorm"], q["k"]["maat"]], p.round())
	for q: Dictionary in _damp:
		if q["t"] <= 0.0: continue
		var naam: String = q["s"]
		if naam in ["stoom", "rook"]: naam += "#%d" % mini(2, int(q["t"] * 3.0))
		Vel.teken(_lucht, VEL, naam, q["p"].round(), Vector2.ONE, Color(1, 1, 1, clampf((1.0 - q["t"]) * 2.0, 0.0, 1.0) * (0.85 if q["s"] in ["stoom", "rook"] else 1.0)))

func _teken_bak() -> void:
	if r.is_empty() or _keuze != null: return
	var d := _bak
	var b := _bakvak
	d.draw_rect(b, Color("8a5f43"))
	d.draw_rect(Rect2(b.position, Vector2(b.size.x, 4)), Color("5f3f33"))
	d.draw_rect(Rect2(b.position + Vector2(0, 4), Vector2(b.size.x, 3)), Color("c08a5e"))
	var knoppen := _nog.visible or _geef.visible
	var px := heel_px(1.05)
	if not knoppen: for i in slots.size():
		var q: Dictionary = slots[i]
		var v: Rect2 = q["vak"].grow(-3.0)
		d.draw_rect(v, Color("6f4b39"))
		d.draw_rect(Rect2(v.position, Vector2(v.size.x, 3)), Color("593b30"))
		d.draw_rect(Rect2(v.position.x, v.end.y - 3, v.size.x, 3), Color("a97550"))
		if q["weg"] and not (r.get("vrij", false) and q["soort"] == "ding") or _reis.any(func(o: Dictionary) -> bool: return o["q"] == q and o["plek"] == ""): continue
		var p := Vel.plaat(VEL, _plaatnaam(q))
		var m := minf(px if q["soort"] == "deel" else heel_px(1.7), minf((v.size.x - 2.0) / p.maat().x, (v.size.y - 4.0) / p.maat().y))
		d.draw_texture_rect(p.tex, Rect2(v.get_center() - p.maat() * m * 0.5 + _tril("slot%d" % i), p.maat() * m), false)
		if q["naam"] == "blauw": for j in 2:                                  # een bol wol snurkt niet
			var zt := fmod(t * 0.45 + j * 0.5, 1.0)
			d.draw_string(Stijl.KNOP, v.get_center() + Vector2(10.0 + zt * 9.0 + sin(zt * 7.0) * 2.0, -6.0 - zt * 15.0), "z", HORIZONTAL_ALIGNMENT_LEFT, -1, 11 + int(zt * 5.0), Color("dff1f6", sin(zt * PI)))
	var hp := heel_px(1.45)
	d.draw_rect(Rect2(size.x - 82.0, b.position.y + 7.0, 2, b.size.y), Color("5f3f33"))
	Vel.teken(d, VEL, "hendel#%d" % clampi(roundi(_hendel * 2.0), 0, 2), Vector2(size.x - 41.0, b.end.y - Hoofd.randen[3] - 28.0) + _tril("hendel"), Vector2(hp, hp))

func _teken_hand() -> void:
	for o: Dictionary in _reis:
		var vp := Vel.plaat(VEL, _plaatnaam(o["q"]))
		var vq: Vector2 = o["van"].lerp(o["naar"], o["t"]) - Vector2(0, sin(o["t"] * PI) * 34.0)
		_handvlak.draw_texture_rect(vp.tex, Rect2(vq - vp.maat() * schaal * 0.5, vp.maat() * schaal), false)
	if hand.is_empty(): return
	var q: Dictionary = slots[hand["slot"]]
	var p := Vel.plaat(VEL, _plaatnaam(q))
	_handvlak.draw_texture_rect(p.tex, Rect2(hand["p"] - p.maat() * schaal * 0.5 - Vector2(0, 26), p.maat() * schaal), false)

# ------------------------------------------------------------------ voor de proef

func stand() -> Dictionary:
	return {"spel": "machine", "machine": r.get("id", ""), "fase": "kies" if _keuze != null else klaar_, "regent": regent, "plek": s["plek"], "wiel": s["wiel"], "lamp": s["lamp"], "erin": s["erin"].map(func(e: Dictionary) -> String: return e["ding"]), "goed": not uitkomst.is_empty() and R.gelijk(uitkomst, _doel) if not _doel.is_empty() else false, "zegt": {"klant": zegt("klant"), "bever": zegt("bever")}}

func vlakken() -> Dictionary:
	if _keuze != null or r.is_empty(): return {}
	var uit := {"hendel": _hendelvak, "wiel": Rect2(op_scherm(WIEL) - Vector2(24, 24) * schaal, Vector2(48, 48) * schaal), "lamp": Rect2(op_scherm(LAMP + Vector2(-14, -28)), Vector2(28, 28) * schaal)}
	for k: String in VAK: uit["spot_" + k] = Rect2(op_scherm(VAK[k].position), VAK[k].size * schaal)
	for i in slots.size(): uit["slot%d_%s%s" % [i, slots[i]["naam"], "_weg" if slots[i]["weg"] else ""]] = slots[i]["vak"]
	return uit
