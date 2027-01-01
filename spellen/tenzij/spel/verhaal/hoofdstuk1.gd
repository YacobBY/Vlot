# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 1: De vlek. Woord voor woord naar verhalen/uitgeschreven/tenzij-1.md.
## Wat het kind leest: de regel van de paraplu, het bericht, het register met de vlek, het formulier, en het bordje bij de zijdeur.
const TAS := ["koekenpan", "vis", "hond", "bal", "laars", "boek", "kussen", "badeend", "ladder", "toeter"]
const KOPER := Color("B5713A")
var r: Regie
var _bord: Opschrift
var _nummer: Opschrift
var _deur: Zijdeur
var _bel := 0
var _gezegd := {}
var _inkt := false                       ## wie op de vlek tikt heeft inkt aan zijn vinger

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_in_de_rij, _paraplu, _briefje, _formulier, _puntkomma, _zijdeur]
	var van := clampi(Hoofd.begin_bij(), 0, delen.size() - 1)      # voor proeven en foto's
	await r.begin("loketten", {"maatje": "", "dicht": ["straat"], "staplek": "speler"}, _zet_klaar)
	if van > 1: await r.loop("speler", "loket")
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar(2)

func _zet_klaar() -> void:
	var w := r.wereld
	w.zet_beeld("luik3", "luik3#open")
	w.zet_dier({"id": "reiger", "plaat": "reiger@sok", "staplek": "reiger"})
	w.zet_dier({"id": "schildpad", "plaat": "schildpad", "staplek": "bezoeker", "kijkt": 3})
	r.zet_ding("doos", "doos", Vector2(56, 300), 0.0, -2.0)
	var v := Platen.van_plek(w.plek, Vector2(56, 300))
	w.zet_dier({"id": "puntkomma", "plaat": "wezel", "x": v.x, "z": v.y, "kijkt": 0, "houding": "zit"})
	w.dier("puntkomma").hoogte = 11.0
	w.dier("puntkomma").diep = 3.0
	w.dier("puntkomma").zet_neer(v)
	r.handen.los = {"plant": "plant", "bel": "bel", "stempel": "stempel", "doos": "doos", "dier:reiger": "reiger"}
	r.handen.mee = {"doos": "puntkomma"}
	_bord = Opschrift.hang(w, "bord", "", 0.84, 17.0)
	_bord.z_index = 1
	_nummer = Opschrift.hang_in(w, Rect2(207, 217, 29, 24), "7", 24.0, Color("2f6e73"))
	_nummer.z_index = w.ding("nummertje")["s"].z_index + 1
	_zet_bord()
	_deur = Zijdeur.new()
	w.toneel().add_child(_deur)
	r.vul_tas(TAS)
	r.handen.mag_slepen = false
	r.bij_tik = _vind

func _zet_bord() -> void: if is_instance_valid(_bord): _bord.zet(str(Regels.regel("paraplu")["tekst"]).replace("{", "").replace("}", "") + (" " + Regels.tekst("paraplu") if Regels.geleerd.has("paraplu") else ""))

# ------------------------------------------------------------------ 1 tot en met 3: de rij en de paraplu

func _in_de_rij() -> void:
	r.stap("rij")
	await r.pauze(0.9)
	r.hoor("tiktak", -4.0)
	r.doe("schildpad", "kijk", 900)
	await r.zeg(["u_staat_in_de_rij", "sinds_de_vorige_klok"])

func _paraplu() -> void:
	r.stap("paraplu")
	await r.zeg("er_hangt_een_bord")
	if r.gestopt: return
	r.bij_verandering = _let_op
	_bord.zet("")                                                    # de zin hangt nu voor je neus; twee keer lezen hoeft niet
	var s := await r.regel("paraplu", ["stippellijn", "tik_op_het_woord"], ["elk_voorwerp", "plant_lenen"])
	r.bij_verandering = Callable()
	if r.gestopt: return
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.doe("reiger", "kijk", 900)
	await r.zeg("alles_uitgelezen" if s.has("vol") else "een_paraplu_u_gaat_voor" if s.get("ding", "") != "reiger" else "reiger_is_paraplu")
	if r.gestopt: return
	r.wereld.dier("schildpad").houding = "schildA"                  # haar kop erin: dat gaat sneller dan opzij stappen
	r.hoor("plop")
	await r.pauze(0.5)
	if r.gestopt: return
	r.wereld.zet_beeld("koord", "koord#los")
	r.hoor("klik")
	await r.loop("speler", "loket")
	if r.gestopt: return
	r.figuur.draai(0)
	if s.get("ding", "") == "reiger":                               # hij stapt van je hoofd af, recht achter zijn eigen loket
		r.hoor("vleugels")
		r.handen_leeg()
		await r.pauze(0.5)
	await r.leer("paraplu", s, "dat_gat_is_dicht")
	if r.gestopt: return
	r.wereld.dier("schildpad").houding = ""
	_zet_bord()
	r.bord.weg()
	r.handen_leeg()

## Wat Puntkomma ervan vindt als je iets doet dat net niet klopt.
func _let_op() -> void:
	var t := r.figuur.t
	if (t["boven"] in ["puntkomma", "doos"]) and not _gezegd.has("doos"):
		_gezegd["doos"] = true
		r.dan(func() -> void: await r.zeg("ik_ben_geen_voorwerp"))
	elif t["boven"] == "" and (t["hand"] != "" or t["voet"] != "") and not _gezegd.has("boven"):
		_gezegd["boven"] = true
		r.dan(func() -> void:
			await r.pauze(5.0)
			if not r.gestopt and r.figuur.t["boven"] == "" and r.stand()["wacht"]["soort"] == "regel": await r.zeg("boven_uw_hoofd"))

# ------------------------------------------------------------------ 4: het briefje en het register

func _briefje() -> void:
	r.stap("briefje")
	r.vul_tas(["brief"])
	r.handen.los = {}
	await r.zeg("waarvoor_komt_u")
	if r.gestopt: return
	r.toon_blad([{"t": "Bericht van het stadhuis", "kop": true}, {"t": "Uw sleutel is gevonden. U haalt hem af aan loket 3."}, {"t": "Neem uzelf mee."}])
	await r.leg_op("reiger", ["brief"])
	if r.gestopt: return
	r.blad_weg()
	r.tas.vul([])
	r.hoor("papier")
	await r.zeg(["sleutel_nummer_dertien", "naam_in_register"])
	if r.gestopt: return
	r.wereld.zet_beeld("register", "register#vlek")
	r.hoor("blad")
	r.toon_blad([{"t": "Register van gevonden voorwerpen", "kop": true}, {"t": "12 - een laars (links) - van: Otter - afgehaald"}, {"t": "13 - een sleutel - van:", "vlek": true}, {"t": "       - ligt klaar"}, {"t": "14 -"}])
	await r.pauze(3.4)
	if r.gestopt: return
	for i in 4:                                                     # onder de plant valt een naambordje op de tegels, en het klettert lang na
		r.hoor("klonk", -4.0 * i)
		await r.pauze(0.16 - 0.02 * i)
	r.doe("puntkomma", "schrik", 700)
	await r.pauze(0.8)
	r.hoor("vlek")
	await r.zeg(["een_vlek", "zonder_naam", "maar_een_vlek"])
	r.blad_weg()

# ------------------------------------------------------------------ 5 en 6: het formulier

func _formulier() -> void:
	r.stap("formulier")
	r.vul_tas(["stempel_afgehaald", "stempel_niemand"] + (["inkt"] if _inkt else []))
	r.tas.labels = {"stempel_afgehaald": "AFGEHAALD", "stempel_niemand": "NIEMAND", "inkt": "INKT"}
	await r.zeg("er_moet_iets_staan")
	if r.gestopt: return
	r.toon_blad([{"t": "Formulier voor het afhalen", "kop": true}, {"t": "Naam:", "vul": "naam"}, {"t": "Vul de naam in zoals hij in het register staat. Staat er geen naam, dan vult u in: niemand.", "klein": true}])
	while not r.gestopt:
		var wat := await r.leg_op("blad:naam", ["stempel_niemand", "stempel_afgehaald", "inkt"], ["kleine_regel", "geen_naam_wat_dan"])
		if r.gestopt: return
		r.handen.terug_naar(wat)
		if wat == "inkt":
			await _zelfde_vlek()
			continue
		if wat == "stempel_niemand": break
		await r.zeg("eerst_de_naam")
	r.blad.stempel("naam", "NIEMAND")
	r.figuur.t["naam"] = "niemand"
	r.wereld.beef(Vector2(0, 2), 0.25)
	await r.pauze(1.2)
	if r.gestopt: return
	r.tas.vul([])
	r.toon_blad([{"t": "Niemand haalt sleutel 13 af.", "kop": true}])
	await r.zeg("niemand_haalt_af")
	r.doe("reiger", "kijk", 1200)
	await r.pauze(0.9)
	if r.gestopt: return
	r.hoor("luikje_open")                                            # naast hem gaat een luikje open, en daar ligt hij; heel rustig
	r.wereld.zet_beeld("luik4", "luik4#open")
	r.zet_ding("sleutel", "sleutel", Vector2(164, 172))
	await r.pauze(0.5)
	await r.zeg("dan_blijft_hij_liggen")
	r.blad_weg()
	await r.pauze(0.5)
	await r.zeg("volgende")
	if r.gestopt: return
	r.wereld.toon_ding("sleutel", false)
	r.wereld.zet_beeld("luik4", "luik4#dicht")
	r.hoor("luikje_dicht")
	_nummer.zet("8")
	r.hoor("klik")
	await r.pauze(0.5)

## Een vlek achter "Naam": zoals hij in het register staat. Het klopt, en daarom komt er een strookje bij.
func _zelfde_vlek() -> void:
	r.blad.inhoud[1] = {"t": "Naam:", "vlek": true}
	r.blad.leg()
	r.hoor("vlek")
	r.doe("reiger", "kijk", 2000)
	await r.pauze(1.6)
	await r.zeg("dezelfde_vlek")
	if r.gestopt: return
	r.tas.vul(["stempel_afgehaald", "stempel_niemand"])
	r.toon_blad([{"t": "Formulier voor het afhalen", "kop": true}, {"t": "Naam:", "vul": "naam"}, {"t": "Vul de naam in zoals hij in het register staat, in letters. Staat er geen naam, dan vult u in: niemand.", "klein": true}])
	r.hoor("plakken")
	await r.zeg("dat_gat_is_dicht")

# ------------------------------------------------------------------ 7 en 8: Puntkomma, en de deur

func _puntkomma() -> void:
	r.stap("puntkomma")
	var p: Node2D = r.wereld.dier("puntkomma")
	p.houding = ""
	r.hoor("zwiep")
	var hier: Vector2 = r.figuur.voet()
	for q: Vector2 in [Vector2(90, 318), Vector2(150, 302), hier + Vector2(-46, 34)]:      # in een zigzag
		if r.gestopt: return
		await r.loop("puntkomma", Platen.van_plek(r.wereld.plek, q))
	if r.gestopt: return
	p.kijk_naar(r.figuur.voet())
	p.doe("buigt", 1100)
	await r.pauze(0.8)
	await r.zeg(["ik_ben_puntkomma", "peekaa_werkt_hier_niet", "voluit", "niemand_weet_waar_hij_voor_is"])
	if r.gestopt: return
	p.kijk_naar(r.figuur.voet())
	p.doe("friemelt", 1400)
	await r.pauze(1.4)

func _zijdeur() -> void:
	r.stap("zijdeur")
	r.dan(func() -> void: await r.loop("puntkomma", Platen.van_plek(r.wereld.plek, Vector2(206, 296))))
	await r.loop("speler", Platen.van_plek(r.wereld.plek, Vector2(168, 306)))
	if r.gestopt: return
	r.figuur.draai(0)
	r.doe("puntkomma", "wijs", 1500)
	KijkRing.op(r.wereld, Vector2(252, 168), 18.0)
	r.bord.toon_zin("Niemand mag hier door.", KOPER)
	await r.pauze(2.4)
	if r.gestopt: return
	r.hoor("klik")
	await r.pauze(0.5)
	r.hoor("deur_kraakt")
	_deur.ga_open()
	await r.pauze(0.9)
	await r.zeg("honderd_jaar_dicht")
	if r.gestopt: return
	r.bord.weg()
	await r.weg_door("straat")

# ------------------------------------------------------------------ kleine dingen om te vinden

func _vind(wat: String) -> void:
	match wat:
		"vlek": if not _inkt:
			_inkt = true
			r.hoor("vlek")
			r.deeltjes("stof", r.figuur.vlak().get_center(), 4, 6.0)
		"klok":
			r.wereld.zet_beeld("luik3", "luik3#dicht")
			r.hoor("luikje_dicht")
			r.wereld.dier("reiger").visible = false
			await r.zeg("pauze")
			await r.pauze(1.6)
			if r.gestopt: return
			r.wereld.zet_beeld("luik3", "luik3#open")
			r.hoor("luikje_open")
			r.wereld.dier("reiger").visible = true
		"bel":
			_bel += 1
			r.hoor("ting")
			if _bel == 1: await r.zeg("bel_noodgevallen")
			elif _bel == 2: await r.zeg("is_dit_een_noodgeval")
			else: r.doe("reiger", "wuif", 700)
		"schildpad": await r.zeg("ik_kom_voor_mijn_bril")

## De zijdeur: van oud groen hout, met een koperen bordje erop. Hij zit dicht, tot er iemand komt die Niemand heet.
class Zijdeur extends Node2D:
	const HOEK := [Vector2(240, 233), Vector2(240, 128), Vector2(244, 119), Vector2(251, 114), Vector2(258, 118), Vector2(263, 128), Vector2(263, 264)]
	var _open := 0.0
	func _init() -> void: z_index = 2
	func ga_open() -> void:
		if Hoofd.rust: _open = 1.0
		else: create_tween().tween_method(func(g: float) -> void:
			_open = g
			queue_redraw(), 0.0, 1.0, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		queue_redraw()
	func _draw() -> void:
		var s := 1.0 - _open * 0.84                                  # hij draait om zijn linkerkant
		var p := PackedVector2Array(HOEK.map(func(q: Vector2) -> Vector2: return Vector2(240.0 + (q.x - 240.0) * s, q.y).round()))
		draw_colored_polygon(p, Color("3d6a66"))
		for i in 3: draw_line(Vector2(240.0 + (5.0 + i * 6.0) * s, 120 + i * 1.0), Vector2(240.0 + (5.0 + i * 6.0) * s, 239 + i * 8.0), Color("2c4f4f"), 1.0)
		draw_polyline(p + PackedVector2Array([p[0]]), Color("22383a"), 1.0)
		if s < 0.5: return
		draw_rect(Rect2(244, 160, 14 * s, 11), Color("8a5226"))
		draw_rect(Rect2(245, 161, 12 * s, 9), Color("d59a5c"))
		for y: int in [163, 166]: draw_rect(Rect2(247, y, 8 * s, 1), Color("5b8f7c"))
		draw_rect(Rect2(258, 196, 3, 4), Color("f2c75c"))
