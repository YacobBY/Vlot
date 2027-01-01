# SPDX-License-Identifier: GPL-3.0-or-later
extends "../gedeeld/spelbasis.gd"
## Mits: op het bord bij de poort is een woordje los. Zet er een in, en kijk wat de rij doet. Acht borden, en daarna een bord waar je allebei de helften zelf kiest.
##   toneel.gd  het plein      wet.gd  wat elk woordje betekent      borden.gd  de helften, de borden en de wensen van Puntkomma
const Toneel := preload("toneel.gd")
const Borden := preload("borden.gd")
const Wet := preload("wet.gd")
const Hoekman := preload("../gedeeld/puntkomma.gd")
## Op het eerste bord liggen er vier woordjes; bij elk volgend bord komen er bij.
const VANAF := {"als": 0, "tenzij": 0, "hoewel": 0, "totdat": 0, "mits": 1, "omdat": 1, "voordat": 2, "zodat": 3}

var toneel: Node2D
var bord := ZinBord.new()
var hoek := Hoekman.new()              ## Puntkomma, met wat hij graag wil zien
var tegels: Array[Control] = []
var nr := 0
var wens_nr := 0
var eigen := ["binnen", "regen"]
var _wenstekst := ""
var _stempel := 0.0
var _knop: Button                      ## het weer
var _vorige: Button
var _volgende: Button
var _nummer := Label.new()
var _niets := 0.0                      ## s zonder aanraking
var _hints := 0
var _terug_naar_wens := 0.0            ## over zoveel s staat de wens er weer
var _gekozen := ""

func bouw(g: Dictionary) -> void:
	nr = clampi(int(g.get("bord", 0)), 0, Borden.BORDEN.size())
	toneel = Toneel.new()
	kunst.add_child(toneel)
	toneel.gezegd.connect(func(p: Node2D, tekst: String) -> void: zeg(p, tekst, 18, 230.0))
	toneel.gelukt.connect(_gelukt)
	toneel.niet_gelukt.connect(func() -> void: if not zelf() and wens_nr < _wensen().size(): _even("Ook mooi. Maar mijn wens is nog niet uitgekomen. Een ander woordje misschien?"))
	toneel.omgeslagen.connect(func() -> void: _knop.queue_redraw())
	paneel.add_child(bord)
	bord.name = "bord"
	bord.getikt.connect(_op_bord)
	for w in Wet.WOORDEN:
		var k := Tegel.maak(w, "woord_" + w)
		paneel.add_child(k)
		tegels.append(k)
		k.getikt.connect(_kies.bind(w))
		k.neer.connect(func(p: Vector2) -> void:
			bord.boven = false
			bord.queue_redraw()
			if bord.get_global_rect().grow(14.0).has_point(p): _kies(w))
		k.sleept.connect(func(p: Vector2) -> void:
			bord.boven = bord.get_global_rect().grow(14.0).has_point(p)
			bord.queue_redraw())
	_vorige = knop("vorige", func() -> void: _naar(nr - 1))
	_vorige.draw.connect(func() -> void: pijl(_vorige, -1))
	_volgende = knop("volgende", func() -> void: _naar(nr + 1))
	_volgende.draw.connect(func() -> void: pijl(_volgende, 1))
	_nummer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nummer.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_nummer.add_theme_font_size_override("font_size", 16)
	_nummer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paneel.add_child(_nummer)
	_knop = knop("weer", func() -> void:
		_niets = 0.0
		toneel.klik(), "", "Zacht")
	_knop.draw.connect(_teken_weerknop)
	hoek.getikt.connect(_hint)
	laag.add_child(hoek)
	_zet_bord()

func leg() -> void:
	var v := veilig()
	var onder := v.end.y - 56.0
	var kolom := 4
	var b := minf(v.size.x - 16.0, 560.0)
	var x0 := (size.x - b) * 0.5
	var tb := (b - (kolom - 1) * 6.0) / kolom
	var er: Array = tegels.filter(func(k: Control) -> bool: return VANAF[k.tekst] <= nr)
	var rijen := ceili(er.size() / float(kolom))
	var ty := onder - rijen * 50.0 - 4.0
	for k in tegels: k.visible = k in er
	for i in er.size():
		var n := mini(kolom, er.size() - (i / kolom) * kolom)      # een rij die niet vol is staat in het midden
		er[i].leg(Rect2(x0 + (i % kolom) * (tb + 6.0) + (kolom - n) * (tb + 6.0) * 0.5, ty + (i / kolom) * 50.0, tb, 46.0))
	bord.maat = 23 if size.x < 430.0 else 26
	var bh := maxf(98.0, bord.hoogte(b))
	bord.size = Vector2(b, bh)
	bord.position = Vector2(x0, ty - bh - 10.0)
	bord._leg()
	zet_toneel(0.0, bord.position.y + 8.0, 430.0)
	for q: Array in [[_terug, 0.0, 52.0], [_knop, 58.0, b - 58.0 - 144.0], [_vorige, b - 138.0, 46.0], [_nummer, b - 92.0, 46.0], [_volgende, b - 46.0, 46.0]]:
		q[0].position = Vector2(x0 + q[1], onder + 2.0)
		q[0].size = Vector2(q[2], 50)
	hoek.position = v.position + Vector2(8, 8)
	hoek.size = Vector2(v.size.x - 16.0, 60.0)
	queue_redraw()

# ------------------------------------------------------------------ het bord

func zelf() -> bool: return nr >= Borden.BORDEN.size()

func _naar(n: int) -> void:
	if n < 0 or n > Borden.BORDEN.size(): return
	nr = n
	_gekozen = ""
	wens_nr = 0
	Geluid.speel("bord_neer")
	stil()
	_zet_bord()
	leg()
	for k in tegels: if VANAF[k.tekst] == nr and nr > 0: k.wiebel = 1.4          # een nieuw woordje
	if not Hoofd.rust:
		var y := bord.position.y
		bord.position.y -= 26.0
		create_tween().tween_property(bord, "position:y", y, 0.28).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func helften() -> Array: return eigen if zelf() else [Borden.BORDEN[nr]["hoofd"], Borden.BORDEN[nr]["bij"]]
func _wensen() -> Array: return [] if zelf() else Borden.BORDEN[nr]["wens"]

func _zet_bord() -> void:
	var h := helften()
	_schrijf()
	toneel.wet.woord = _gekozen
	toneel.bord(h[0], h[1])
	_vorige.visible = nr > 0
	_volgende.visible = not zelf()
	_nummer.text = "%d / %d" % [nr + 1, Borden.BORDEN.size() + 1]
	_zet_wens()
	_knop.queue_redraw()
	queue_redraw()

func _schrijf() -> void:
	var h := helften()
	var een := {"t": Borden.HOOFD[h[0]]["t"] + ","}
	var twee := {"t": Borden.BIJZIN[h[1]]["t"] + "."}
	if zelf():
		een["id"] = "hoofd"
		twee["id"] = "bij"
	bord.zet([een, {"gat": _gekozen}, twee])
	for k in tegels: k.gekozen = k.tekst == _gekozen

func _zet_wens() -> void:
	_stempel = 0.0
	_hints = 0
	_terug_naar_wens = 0.0
	var l := _wensen()
	toneel.wens = l[wens_nr] if wens_nr < l.size() else null
	_wenstekst = l[wens_nr][0] if wens_nr < l.size() else ("Nu bent u de baas. Tik op de woorden met stippeltjes eronder." if zelf() else "Dank u wel. Dit bord is klaar. Hiernaast hangt er nog een.")
	hoek.zeg(_wenstekst)

## Puntkomma zegt even iets anders; daarna staat zijn wens er weer.
func _even(tekst: String) -> void:
	if _stempel > 0.0: return
	hoek.zeg(tekst)
	_terug_naar_wens = 3.0 + tekst.length() * 0.08

## Wie op Puntkomma tikt krijgt een duwtje, elke keer een groter.
func _hint() -> void:
	if _stempel > 0.0: return
	_hints += 1
	if zelf(): _even(["Alles wat u op het bord zet, gebeurt. Dat is het mooie van regels.", "Probeert u eens: iedereen staat op zijn kop, zodat Geit langskomt."][(_hints - 1) % 2])
	elif wens_nr >= _wensen().size(): _even("Meer wensen heb ik niet; een ijsje misschien." if nr != 4 else "Meer wensen heb ik niet; ik heb al een ijsje gehad.")
	elif _hints % 3 == 1: _even("Leest u de zin eens hardop, met een woordje in het gat.")
	elif _hints % 3 == 2: _even("Ik denk aan een woordje dat begint met een %s. En u?" % Borden.HULP[nr][wens_nr][0])
	else: _even("Ik zou %s nemen. Maar ik ben ook maar een wezel." % Borden.HULP[nr][wens_nr])

func _kies(w: String) -> void:
	_niets = 0.0
	if _gekozen == w: w = ""
	_gekozen = w
	Geluid.speel("bord_aan" if w != "" else "blad")
	stil()
	_schrijf()
	toneel.woord(w)
	if w != "": for p: Node2D in toneel.rij: if p.visible and not p.loopt(): p.spring(5.0, 0.22)      # ze hebben het gelezen
	if zelf() and w != "": _even("En zie: ze doen precies wat er staat.")
	elif _terug_naar_wens > 0.0: hoek.zeg(_wenstekst)
	_knop.queue_redraw()

func _op_bord(id: String) -> void:
	_niets = 0.0
	if id == "gat":
		if _gekozen != "": _kies(_gekozen)
		else: for k in tegels: k.wiebel = 0.7
		return
	var lijst: Array = (Borden.HOOFD if id == "hoofd" else Borden.BIJZIN).keys()
	var i := 0 if id == "hoofd" else 1
	eigen[i] = lijst[(lijst.find(eigen[i]) + 1) % lijst.size()]
	Geluid.speel("papier", -6.0)
	stil()
	_zet_bord()
	leg()
	_wenstekst = "Tikt u nog eens, dan staat er weer iets anders." if _gekozen != "" else "Mooi. En welk woordje zet u ertussen?"
	hoek.zeg(_wenstekst)

func _gelukt() -> void:
	_stempel = 0.001
	hoek.stempel("GOEDGEKEURD!")
	Geluid.speel("gelukt", -6.0)
	await wacht(2.6)
	if not is_inside_tree() or _stempel <= 0.0: return
	wens_nr += 1
	_zet_wens()
	toneel.opnieuw_kijken()

func _process(delta: float) -> void:
	super(delta)
	_niets += delta
	if _stempel > 0.0: _stempel += delta
	if _terug_naar_wens > 0.0:
		_terug_naar_wens -= delta
		if _terug_naar_wens <= 0.0 and _stempel <= 0.0: hoek.zeg(_wenstekst)
	if _gekozen == "" and _niets > 5.0 and fmod(_niets, 5.0) < delta:
		bord.wenk = 1.4
		var er: Array = tegels.filter(func(k: Control) -> bool: return k.visible)
		er[randi() % er.size()].wiebel = 0.9
	if _niets > 24.0 and _stempel <= 0.0 and not zelf() and wens_nr < _wensen().size():      # het blijft stil: dan komt de hint vanzelf
		_niets = 0.0
		_hint()
	var klaar := not zelf() and wens_nr >= _wensen().size()                                  # dit bord is klaar: de pijl naar het volgende klopt
	_volgende.pivot_offset = _volgende.size * 0.5
	_volgende.scale = Vector2.ONE * (1.0 + 0.08 * absf(sin(t * 3.0)) * float(klaar))

# ------------------------------------------------------------------ tekenen

## De knop waarmee je zelf het weer omzet. Er staat op wat er dan gebeurt.
const ICOON := {"regen": "paraplu", "muziek": "muziekblad", "geit": "", "reiger": "", "sneeuw": "sjaal", "donker": "kaars_aan", "wind": "vlieger", "bel": "belletje"}
func _teken_weerknop() -> void:
	var bij: String = helften()[1]
	var tekst: String = Borden.BIJZIN[bij]["zet"][1 if toneel.wet.q else 0]
	var vak := Rect2(6, 4, 38, _knop.size.y - 11.0)
	var tex: Texture2D
	if bij in ["geit", "reiger"]:
		var q := Platen.portret(bij, "neutraal", 0)
		if q != null: tex = q.tex
	else: tex = Platen.plaat(SPUL, ICOON[bij]).tex
	if tex != null:
		var m := tex.get_size() * minf(minf(vak.size.x / tex.get_size().x, vak.size.y / tex.get_size().y), 1.5)
		_knop.draw_texture_rect(tex, Rect2(vak.get_center() - m * 0.5, m), false)
	var breed := _knop.size.x - 54.0
	var maat := 17
	while maat > 12 and Stijl.KNOP.get_string_size(tekst, HORIZONTAL_ALIGNMENT_LEFT, -1, maat).x > breed: maat -= 1
	_knop.draw_string(Stijl.KNOP, Vector2(48, _knop.size.y * 0.5 + maat * 0.34 - 2.0), tekst, HORIZONTAL_ALIGNMENT_LEFT, breed, maat, Stijl.INKT)

## Wie je aantikt legt uit wat er nu gebeurt, met de woorden van het bord; elke derde keer heeft hij iets anders te zeggen.
func antwoord(p: Node2D) -> String:
	if p in toneel.rij and p._tikken % 3 != 0: return Borden.zeg(toneel.hoofd, toneel.wet.woord, toneel.bij, toneel.wet.q, false)
	return p.grapje()
func tik_ding(p: Vector2) -> bool: return toneel.plek.tik(p)

func stand() -> Dictionary: return {"spel": "mits", "bord": nr, "woord": _gekozen, "wens": wens_nr, "q": toneel.wet.q, "doet": toneel._doet, "stempel": _stempel > 0.0}
func vlakken() -> Dictionary: return {"gat": Rect2(bord.global_position + bord.gat().position, bord.gat().size)}
func _draw() -> void:
	super()
	draw_rect(Rect2(0, toneelvlak.end.y, size.x, size.y), Color("efe3d2"))
	draw_rect(Rect2(0, toneelvlak.end.y, size.x, 3), Stijl.RAND)
