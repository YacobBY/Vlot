# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vrije straat: acht borden die allemaal werken, in elke volgorde, en zo vaak als je wilt. Vind je een gat, dan gebeurt er iets, en dan komt Reiger het dichtplakken; de volgende keer pak je iets anders.
## Wat het strookje zegt geldt meteen: staat er "behalve een emmer", dan is het ook meteen weer dag.
const REGEL := {"bord1": "gras", "bord2": "slagboom", "bord3": "friet", "bord4": "donker", "bord5": "donker", "bord6": "tram", "bord7": "pijl", "bord8": "alarm", "boom": "boom"}
const TEKST := {"bord1": "Het gras", "bord2": "Deze weg", "bord3": "Gratis friet", "bord4": "De lantaarn", "bord5": "donker", "bord6": "De tram", "bord7": "De pijl", "bord8": "Alarm!", "boom": "Bomen"}
## Wat je de eerste keer bij een bord vindt: weer iets om mee te proberen.
const VONDST := {"gras": "schepnet", "slagboom": "zeep", "friet": "friet", "donker": "veer", "tram": "wekker", "pijl": "sjaal", "boom": "ballon"}
const ZIN := {"gras": "gras_mag", "slagboom": "weg_mag", "friet": "friet_mag", "donker": "nacht_mag", "tram": "tram_mag", "pijl": "pijl_mag", "alarm": "alarm_mag", "boom": "boom_mag"}
const PLAKT := ["genoteerd", "niet_voorzien", "gat_weer_dicht", "zo_staat_het_er_nu"]
var r: Regie
var s: Rechtstraat
var _wil := ""
var _nu := ""
var _keer := 0
var _nacht := false
var _bezig := false
var _raar := 0                          ## elke verandering krijgt een nummer: blijft het even zo, dan heeft Reiger er iets over te zeggen
var _raar_gezegd := 0
var _gezegd := {}                       ## wat Puntkomma al gezegd heeft over wat net niet klopte

func speel(regie: Regie) -> void:
	r = regie
	s = Rechtstraat.new(r)
	await r.begin("rechtstraat", {"staplek": "speler", "dicht": ["sluis"]}, _zet_klaar)
	r.stap("straat")
	await r.pauze(0.6)
	if Staat.is_uit(5) and not Staat.heeft("achteruit"): await _achteruit()
	_wil = Brug.uit_adres("bord")
	if _wil == "": await r.zeg(["straat_vrij", "straat_lees_er_een"])
	while not r.gestopt and r._uitgang == "":
		if _nu == "": await _wacht_op_bord()
		if r.gestopt or r._uitgang != "": break
		await _bord(_nu)
	if r.gestopt: return
	r.stap("klaar")
	Staat.uit(Hoofd.STRAAT)
	Hoofd.nu.naar_titel()

## Het haakje naar verhaal 2, een keer, als je na de brief de straat op komt: er loopt iemand voorbij. Achteruit.
func _achteruit() -> void:
	Staat.pak("achteruit")
	var p: Dictionary = r.wereld.plek
	var v := Platen.van_plek(p, Vector2(296, 340))
	var n: Node2D = r.wereld.zet_dier({"id": "schildpad", "plaat": "schildpad", "x": v.x, "z": v.y, "kijkt": 3})
	n.om = true                                                      # hij kijkt de andere kant op dan hij loopt
	r.dan(func() -> void:
		await n.ga(PackedVector2Array([Platen.van_plek(p, Vector2(-44, 340))]))
		if r.op_plek(): r.wereld.haal_weg("schildpad"))
	await r.pauze(1.5)
	await r.zeg(["die_loopt_achteruit", "daar_hangt_een_bord_over"])

func _zet_klaar() -> void:
	s.klaarzetten(TEKST)
	for b: String in s.schrift: s.schrift[b].z_index += 1
	var l: Array = Regels.alles()["zak"].duplicate()              # hiermee, en met wat er op straat staat, heeft elk bord minstens drie uitwegen; tests/regels.gd telt het na
	for id: String in Staat.gegevens["gevonden"]: if not id in l: l.append(id)
	r.vul_tas(l)
	r.handen.los = Regels.alles()["op_straat"].duplicate()          # ook wie en wat hier gewoon staat kun je pakken
	r.bij_tik = func(wat: String) -> void: if REGEL.has(Rechtstraat.bord_van(wat)): _wil = Rechtstraat.bord_van(wat)
	r.bij_verandering = _veranderd
	_strookjes()

## Op een bord waar al eens iets bij geplakt is zie je dat van ver.
func _strookjes() -> void:
	for b: String in s.schrift:
		var n: int = Regels.geleerd.get(Regels.regel(REGEL[b])["leert"], []).size()
		s.schrift[b].strookjes = mini(n, 4)
		s.schrift[b].queue_redraw()

func _wacht_op_bord() -> void:
	r._wacht = {"soort": "borden", "wat": ""}
	await r.wacht_op(func() -> bool: return _wil != "" or r._uitgang != "", [func() -> void:
		if not _bezig: await r.zeg("straat_lees_er_een"), func() -> void:
		if _bezig: return
		for b: String in ["bord3", "bord2", "bord1", "bord8", "bord4", "bord6", "bord7"]:
			if not Regels.geleerd.has(Regels.regel(REGEL[b])["leert"]): return r.handen.wijs_tik(r.wereld.ding_vlak(b).get_center())])
	r._wacht = {"soort": "", "wat": ""}
	_nu = _wil

func _bord(b: String) -> void:
	_wil = ""
	var id: String = REGEL[b]
	var w: String = Regels.regel(id)["leert"]
	if b == "bord5": r.bord.open_woord(w)
	r.bord.klap = true                                               # het regelbord hangt hier over de bovenste borden: met het lipje schuif je het omhoog, en dan kun je erbij
	var spoor := await r.regel(id, ["straat_woord"], ["straat_lees_precies", "straat_in_de_zak"], func() -> bool: return _wil != "" and REGEL[_wil] != id or r._uitgang != "")
	if r.gestopt or r._uitgang != "": return
	if spoor.is_empty():                                             # een ander bord
		_nu = _wil
		return
	_wil = ""
	_bezig = true
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	await call("_" + id)
	if r.gestopt: return
	if VONDST.has(id) and not VONDST[id] in Staat.gegevens["gevonden"]:
		Staat.gegevens["gevonden"].append(VONDST[id])
		Staat.bewaar()
		if not VONDST[id] in r.tas.spullen: await r.krijg(VONDST[id], r.figuur.position - Vector2(0, 30))
	await s.ambtenaar(id, spoor, PLAKT[_keer % PLAKT.size()])
	_keer += 1
	if r.gestopt: return
	_strookjes()
	_licht()
	r.handen.mag_slepen = true
	r.handen.mag_lopen = true
	_bezig = false
	if spoor.has("vol"):                                             # wie alles uitlas mag altijd; dan is dit bord klaar
		await r.zeg("alles_uitgelezen")
		r.bord.weg()
		_nu = ""

# ------------------------------------------------------------------ wat er altijd geldt

## Het wordt donker zodra iemand niets meer ziet, waar je ook staat.
func _licht() -> void:
	var wil := Regels.klopt("donker", r.figuur.t)
	if wil == _nacht or not r.op_plek(): return
	_nacht = wil
	r.wereld.zet_licht("avond" if wil else "dag")
	r.wereld.zet_beeld("lantaarn", "lantaarn#aan" if wil else "lantaarn#uit")
	r.wereld._schok(r.wereld.ding("bord4"))
	r.hoor("klik")
	r.hoor("uil" if wil else "koekoek", -8.0)

func _veranderd() -> void:
	_licht()
	_raar += 1
	if _bezig: return
	for p: String in Regels.PLEKKEN: if r.figuur.t[p] == "puntkomma" and not _gezegd.has("zelf" + p):      # hij is geen voorwerp, maar hij blijft beleefd
		_gezegd["zelf" + p] = true
		r.dan(func() -> void: await r.zeg("zelf_" + p))
		return
	if Staat.gegevens["verboden"].any(func(v: Dictionary) -> bool: return Regels.zelfde(v, r.figuur.t)): r.dan(_mag_niet_meer)
	else:
		r.dan(_bijna.bind(_raar))
		r.dan(_geen_regel.bind(_raar))

## Klopt het net niet, dan zegt Puntkomma waarom.
func _bijna(nr: int) -> void:
	await r.pauze(1.5)
	if r.gestopt or nr != _raar or _bezig or _nu == "" or r.gesprek.visible or r.handen.sleept != "": return
	var zin := Regels.bijna(Regels.regel(REGEL[_nu])["leert"], r.figuur.t)
	if zin == "" or _gezegd.has(zin): return
	_gezegd[zin] = true
	r.doe("maatje", "kijk", 900)
	await r.zeg_zelf("puntkomma", zin)

## Doe je iets waar echt niemand aan gedacht heeft, dan komt Reiger kijken. Hij is onder de indruk, en maakt er meteen een regel van; over precies wat jij doet, en hij geldt ook meteen.
func _geen_regel(nr: int) -> void:
	await r.pauze(3.6)
	await r.tot(func() -> bool: return not r.gesprek.visible, 12.0)
	if r.gestopt or nr != _raar or _bezig or r.handen.sleept != "" or _raar_gezegd >= 4 or r.wereld.dier("reiger") != null: return
	var t: Dictionary = r.figuur.t.duplicate()
	var vol := Regels.PLEKKEN.filter(func(p: String) -> bool: return t[p] != "").size()
	if not (vol >= 2 and int(t["benen"]) != 2 or vol == 3): return
	_raar_gezegd += 1
	_bezig = true
	r.handen.mag_slepen = false
	var n := await s.reiger_komt()
	if r.gestopt: return
	n.doe("kijk", 1200)
	await r.zeg("geen_regel_voor")
	if r.gestopt: return
	n.doe("krast", 1500)
	r.hoor("pen")
	await r.pauze(0.9)
	if r.gestopt: return
	var zin := Regels.verbod(t)
	r.bord.toon_zin(zin, Color("#B8453C"))
	r._leg()
	await r.pauze(0.8 + zin.length() * 0.045)
	await r.zeg("nu_wel")
	Staat.gegevens["verboden"].append(t)
	Staat.bewaar()
	await _val()
	await s.reiger_gaat(n)
	await r.pauze(0.6)
	_klaar_met_verbod()

func _mag_niet_meer() -> void:
	_bezig = true
	r.handen.mag_slepen = false
	r.bord.toon_zin(Regels.verbod(r.figuur.t), Color("#B8453C"))
	r._leg()
	await r.pauze(0.9)
	await _val()
	await r.zeg("dat_hangt_er_al")
	_klaar_met_verbod()

func _klaar_met_verbod() -> void:
	if r.gestopt: return
	_bezig = false
	r.handen.mag_slepen = true
	if _nu != "":                                                     # het bord waar je mee bezig was komt terug
		r.bord.klap = true
		r.bord.toon(REGEL[_nu])
		r.bord.open_woord(Regels.regel(REGEL[_nu])["leert"])
		r._leg()
	else: r.bord.weg()

## Wat verboden is, dat gaat ook echt niet: alles valt, en jij ook.
func _val() -> void:
	if r.gestopt: return
	r.hoor("rommel")
	r.wereld.beef(Vector2(1, 2), 0.3)
	r.deeltjes("stof", r.figuur.position, 14, 24.0)
	r.handen_leeg()
	r.figuur.stand(0)
	await r.pauze(1.0)
	if not r.gestopt: r.figuur.stand(2)

# ------------------------------------------------------------------ wat er gebeurt als een regel geldt

func _gras() -> void:
	await s.gras_op()
	if r.gestopt: return
	r.doe("speler", "blij", 800)
	await r.zeg("gras_mag")
	await s.gras_af()
	if r.op_plek(): r.wereld.zet_beeld("gras", "gras#recht")

func _slagboom() -> void:
	await s.slagboom(true)
	await r.zeg("weg_mag")
	await s.rit()
	await s.slagboom(false)

func _friet() -> void:
	await s.luik(true)
	if r.gestopt: return
	r.hoor("plop")
	r.wereld.zet_beeld("friet", "friet#1")
	r.deeltjes("kruimel", Vector2(236, 214), 12, 14.0)
	await r.zeg("friet_mag")
	r.hoor("hap")
	r.deeltjes("kruimel", r.figuur.vlak().get_center() - Vector2(0, 10), 8, 8.0)
	await r.pauze(0.5)
	if r.gestopt: return
	r.wereld.zet_beeld("friet", "friet#0")
	await s.luik(false)

func _donker() -> void:
	r.hoor("lichtjes")
	r.doe("maatje", "kijk", 900)
	await r.pauze(0.9)
	await r.zeg("nacht_mag")

func _tram() -> void:
	await r.zeg("tram_mag")
	await s.tram_rit()

## Iedereen gaat de kant op van de pijl: Puntkomma, en wie er verder nog in de straat was.
func _pijl() -> void:
	var rechts: bool = r.figuur.kant() == 0
	var van := Vector2(-34, 334) if rechts else Vector2(304, 334)
	var naar := Vector2(304, 334) if rechts else Vector2(-34, 334)
	var p: Dictionary = r.wereld.plek
	r.hoor("zwiep")
	r.dan(func() -> void: await r.zeg("pijl_mag"))
	var lopers := [["schildpad", "schildpad"], ["otter", "otter"], ["raaf", "raaf"]]
	for i in lopers.size():
		var q := van + Vector2((-44.0 if rechts else 44.0) * i, [0, -8, 4][i])
		var v := Platen.van_plek(p, q)
		r.wereld.zet_dier({"id": lopers[i][0], "plaat": lopers[i][1], "x": v.x, "z": v.y, "kijkt": 0 if rechts else 3})
		r.wereld.dier(lopers[i][0]).ga(PackedVector2Array([Platen.van_plek(p, naar + Vector2(0, [0, -8, 4][i]))]))
	await r.wereld.dier("maatje").ga(PackedVector2Array([Platen.van_plek(p, naar + Vector2(0, -14))]))
	await r.pauze(1.6)
	if r.gestopt: return
	for l: Array in lopers: r.wereld.haal_weg(l[0])
	var m: Node2D = r.wereld.dier("maatje")
	m.zet_neer(Platen.van_plek(p, van + Vector2(0, -14)))      # en aan de andere kant komt hij er weer in
	await m.ga(PackedVector2Array([Platen.van_plek(p, r.figuur.position + Vector2(-50 if r.figuur.position.x > 90.0 else 50, 12))]))

## Bij een alarm gaat iedereen liggen. Echt iedereen.
func _alarm() -> void:
	r.hoor("toeter")
	r.wereld.beef(Vector2(1, 2), 0.5)
	r.deeltjes("ster", r.figuur.vlak().get_center() - Vector2(0, 20), 10, 20.0)
	await r.pauze(0.35)
	if r.gestopt: return
	r.wereld.dier("maatje").houding = "slaapt"
	r.figuur.stand(0)
	r.wereld.zet_beeld("bloem", "bloem#2")
	r.hoor("plof")
	var d: Dictionary = r.wereld.ding("duif")
	d["bezig"] = true
	if not Hoofd.rust:
		var t := r.wereld.create_tween()
		t.tween_method(func(g: float) -> void: r.wereld.schuif_op(d, Vector2(26.0 * g, 150.0 * g * g)), 0.0, 1.0, 0.5)
		d["s"].z_index += 400
	await r.zeg("alarm_mag")
	await r.pauze(0.7)
	await r.zeg("alarm_voorbij")
	if r.gestopt: return
	r.wereld.dier("maatje").houding = ""
	r.figuur.stand(2)
	r.wereld.zet_beeld("bloem", "bloem#0")
	if not Hoofd.rust:
		r.hoor("vleugels")
		r.wereld.laat_zien(d, "duif#vliegt0")
		var t := r.wereld.create_tween()
		t.tween_method(func(g: float) -> void: r.wereld.schuif_op(d, Vector2(26.0, 150.0) * (1.0 - g)), 0.0, 1.0, 0.5)
		t.tween_callback(func() -> void:
			d["s"].z_index -= 400
			d["bezig"] = false)

## Een boom krijgt water: Puntkomma komt met de gieter, en er gaat een duif op je zitten.
func _boom() -> void:
	r.figuur.kijk_naar(r.figuur.position + Vector2(-40, 0))
	var bij := r.figuur.position + Vector2(-46 if r.figuur.position.x > 110.0 else 46, 8)
	await r.loop("maatje", Platen.van_plek(r.wereld.plek, bij))
	if r.gestopt: return
	r.wereld.dier("maatje").kijk_naar(r.figuur.position)
	r.wereld.dier("maatje").houding = "wijs"
	var g := Sprite2D.new()
	g.texture = Spullen.plaat("gieter").tex if Platen.heeft("spul", "gieter") else null
	g.flip_h = bij.x > r.figuur.position.x
	g.position = r.figuur.position + Vector2(-26 if not g.flip_h else 26, -96)
	g.z_index = 3900
	r.wereld.toneel().add_child(g)
	g.rotation = 0.5 if not g.flip_h else -0.5
	r.dan(func() -> void: await r.zeg("boom_mag"))
	for i in 12:
		if r.gestopt: return
		r.deeltjes("druppel", r.figuur.position + Vector2(randf_range(-10, 10), -84), 3, 9.0)
		if i % 3 == 0: r.hoor("plonsje", -8.0)
		await r.pauze(0.16)
	g.queue_free()
	if r.gestopt: return
	r.wereld.dier("maatje").houding = ""
	r.hoor("blaadjes")
	r.deeltjes("blad", r.figuur.position - Vector2(0, 60), 14, 26.0)
	await r.pauze(0.8)
