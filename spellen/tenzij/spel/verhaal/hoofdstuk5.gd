# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 5: Een brief. Woord voor woord naar verhalen/uitgeschreven/tenzij-1.md.
## Otter bezorgt op wat hij ziet: waar een ladder staat, wie er zwaait, en waar een gat met een klep zit. Zorg dat het bij jou klopt.
const LADDER := Vector2(186, 300)
var r: Regie
var _ladder := false                     ## de ladder staat bij jou
var _luik := true                       ## het luikje staat open
var _wissel := 0
var _naam := ""
var _neus := false                       ## de buste heeft zijn neus terug
var _zwaaide := false                    ## de handschoen aan de haak zwaaide zelf

func speel(regie: Regie) -> void:
	r = regie
	await r.begin("gevonden", {"maatje": "", "staplek": "speler", "dicht": ["hal"]}, _zet_klaar)
	for d: Callable in [_schrijven, _bezorgen, _post, _de_brief, _register, _ochtend].slice(Hoofd.begin_bij()): if not r.gestopt: await d.call()
	await r.klaar(Hoofd.STRAAT)                                      # je hebt je naam terug, en buiten hangen acht borden

func _zet_klaar() -> void:
	var w := r.wereld
	w.plek = w.plek.merged({"grapjes": w.plek["grapjes"].filter(func(g: Dictionary) -> bool: return not g["id"] in ["lamp", "luikje", "kaartje", "handschoen"])}, true)
	w.zet_beeld("lamp", "lamp#aan")
	w.toon_ding("sleutel", false)
	w.ding("luikje")["g"]["vlak"] = [204, 124, 58, 62]
	w.ding("ladder")["g"]["vlak"] = [2, 120, 30, 190]
	var v := Platen.van_plek(w.plek, Vector2(190, 240))
	var p: Node2D = w.zet_dier({"id": "puntkomma", "plaat": "wezel", "x": v.x, "z": v.y, "kijkt": 3, "houding": "zit"})
	p.z_index = r.figuur.z_index + 2
	r.figuur.houding = "zit"
	r.vul_tas([])
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false

func _schrijven() -> void:
	r.stap("schrijven")
	await r.pauze(0.8)
	await r.zeg("niemand_weet_waar_ik_voor_ben")
	r.doe("puntkomma", "kijk", 1200)
	await r.pauze(1.2)
	await r.zeg("o")
	if r.gestopt: return
	r.wereld.dier("puntkomma").houding = "schrijft"
	for i in 3:
		r.hoor("pen")
		await r.pauze(0.55)
	if r.gestopt: return
	r.wereld.dier("puntkomma").houding = "zit"
	await r.lees([{"t": "Aan: Niemand", "kop": true}, {"t": "Plank 3, nummer 14"}, {"t": "Gevonden voorwerpen, Stadhuis"}])
	if r.gestopt: return
	r.hoor("luikje_open")
	r.wereld.zet_beeld("luikje", "luikje#open")
	await r.zeg("nu_is_het_post")

# ------------------------------------------------------------------ Otter bezorgt

func _bezorgen() -> void:
	r.stap("bezorgen")
	r.wereld.gegevens["tikbaar"] = ["ladder", "luikje"]
	r.wereld.maak_tikbaar()
	r.zet_ding("neus", "neus", Vector2(64, 262), 0.0, 60.0)
	r.handen.los = {"handschoen": "handschoen", "neus": "neus"}
	r.handen.doelen["buste"] = r._doel.bind("buste")
	r.handen.gelegd.connect(_zet_neus)
	r.handen.wil = "hand"
	r.handen.mag_slepen = true
	r.figuur.houding = ""
	r.bij_tik = _zet_goed
	r.bij_verandering = func() -> void: _wissel += 1
	var keer := 0
	while not r.gestopt:
		var mis := await _poging(keer == 0)
		if r.gestopt or mis == "": break
		keer += 1
		var was := _wissel
		r._wacht = {"soort": "zetgoed", "wat": mis}
		var h: Array = {"ladder": ["hij_kijkt_waar_de_ladder_staat", ["altijd_hetzelfde", func() -> void: r.handen.wijs_tik(r._vlak_van("ladder").get_center())]],
			"zwaai": ["hier_hangen_handschoenen", func() -> void: r.handen.doe_voor(r.handen._vlak_los("handschoen").get_center(), r.handen._kring("hand"), "handschoen")],
			"bus": ["dat_heb_ik_gedaan", func() -> void: r.handen.wijs_tik(r._vlak_van("luikje").get_center())]}[mis]
		await r.wacht_op(func() -> bool: return _wissel != was and r.handen.sleept == "", h)
		r._wacht = {"soort": "", "wat": ""}
		await r.pauze(0.5)
	r.bij_tik = Callable()
	r.bij_verandering = Callable()
	r.handen.doelen.erase("buste")
	r.handen.gelegd.disconnect(_zet_neus)

func _zet_neus(id: String, waar: String) -> void:
	if id == "handschoen" and waar in Regels.PLEKKEN and waar != "hand":      # een handschoen hoort om je hand, waar op jezelf je hem ook loslaat
		r.figuur.haal(waar, false)
		r.figuur.zet("hand", id)
		return
	if waar != "buste": return
	if id != "neus":
		r.handen.terug_naar(id)
		return
	_neus = true
	r.hoor("klonk")
	r.zet_ding("neus_op", "neus", Vector2(45, 223), 0.0, 60.0)
	r.wereld.ding("neus_op")["s"].scale = Vector2(0.55, 0.55)
	r.handen.los.erase("neus")

func _zet_goed(wat: String) -> void:
	if wat == "handschoen":                                            # tik erop, en hij zwaait
		_zwaaide = true
		r.hoor("doek")
		for i in 6:
			if r.gestopt: return
			r.wereld.laat_zien(r.wereld.ding("handschoen"), "handschoen#%d" % (1 + i % 2))
			await r.pauze(0.16)
		if r.op_plek(): r.wereld.laat_zien(r.wereld.ding("handschoen"))
		return
	if wat == "ladder":
		_ladder = not _ladder
		r.hoor("roeispaan")
		r.wereld.zet_beeld("ladder", "ladder#2" if _ladder else "ladder")
		r.wereld.ding("ladder")["g"]["vlak"] = [2, 120, 30, 190] if not _ladder else [166, 120, 32, 190]
		_wissel += 1
	elif wat == "luikje":
		_luik = not _luik
		r.hoor("luikje_open" if _luik else "luikje_dicht")
		r.wereld.zet_beeld("luikje", "luikje#open" if _luik else "luikje#dicht")
		_wissel += 1
	elif wat == "otter": r.dan(func() -> void: await r.lees(_stappen()))

func _stappen() -> Array: return [{"t": "Bezorgen in drie stappen", "kop": true}, {"t": "1. Ga naar het adres.", "plaatje": "ladder"}, {"t": "2. Geef de brief aan wie er woont.", "plaatje": "handschoen"}, {"t": "3. Is er een brievenbus, gebruik dan die.", "plaatje": "ding/luikje#open"}]

## Een keer bezorgen. Geeft waar het misging, of "" als het lukt.
func _poging(eerst: bool) -> String:
	r.hoor("deur")
	var v := Platen.van_plek(r.wereld.plek, Vector2(300, 334))
	var o: Node2D = r.wereld.zet_dier({"id": "otter", "plaat": "otter", "x": v.x, "z": v.y, "kijkt": 3, "houding": "glijdt"})
	var s := Rechtstraat.new(r)
	r.hoor("zwiep")
	await s.spring(o, Vector2(200, 328), 0.0, 0.5)
	if r.gestopt: return ""
	o.houding = "geeft"
	if eerst:
		await r.zeg("post_voor_hier_ergens")
		await r.lees(_stappen())
	if r.gestopt: return ""
	await r.zeg("waar_een_ladder_staat")
	o.houding = ""
	if not _ladder:
		await s.spring(o, Vector2(40, 262), 20.0, 0.7)
		await r.zeg("u_mist_een_neus" if not _neus else "mooie_neus")
		await _weg(o, s)
		r.hoor("zwiep")
		await r.zeg("afzender_mag_terughalen")
		return "ladder"
	await s.spring(o, Vector2(196, 262), 20.0, 0.7)
	if r.gestopt: return ""
	o.z_index = r.figuur.z_index + 6
	o.draai(3)
	_zwaaide = false
	r._getikt = ""
	await r.zeg("wie_zwaait_die_woont_er")
	if r.figuur.t["hand"] != "handschoen":
		if r._getikt == "handschoen" and not _zwaaide: r.dan(_zet_goed.bind("handschoen"))      # erop getikt terwijl hij nog praatte telt ook
		await r.tot(func() -> bool: return _zwaaide or r.figuur.t["hand"] == "handschoen", 3.0 if not Hoofd.vlug else 0.5)
		if r.gestopt: return ""
		if _zwaaide:                                                   # wie zwaait, die woont er; zo staat het op zijn tas
			await s.spring(o, Vector2(222, 268), 8.0, 0.4)
			await r.zeg("wat_een_koude_hand")
			r.hoor("papier")
			await _weg(o, s)
			return "zwaai"
		await r.zeg("niemand_thuis")
		await _weg(o, s)
		return "zwaai"
	r.figuur._wieg["hand"][1] = 12.0
	if _luik:
		await r.zeg("een_gat_met_een_klep")
		r.hoor("papier")
		await _weg(o, s)
		await r.zeg("regel_drie")
		return "bus"
	await r.zeg("dan_maar_gewoon")
	return ""

func _weg(o: Node2D, s: Rechtstraat) -> void:
	if r.gestopt: return
	o.houding = "glijdt"
	r.hoor("zwiep")
	await s.spring(o, Vector2(310, 334), 10.0, 0.6)
	if r.op_plek(): r.wereld.haal_weg("otter")

func _post() -> void:
	r.stap("post")
	r.handen.los = {}
	r.handen.mag_slepen = false
	r.handen_leeg()
	r.figuur.zet("hand", "brief")
	r.hoor("gelukt")
	r.bord.toon_zin("Een inwoner is wie post krijgt.", Color("#7A4B2A"))
	r.deeltjes("ster", r.figuur.vlak().get_center(), 16, 26.0)
	await r.pauze(1.8)
	if r.gestopt: return
	r.hoor("luikje_open")
	r.wereld.zet_beeld("luikje", "luikje#open")
	r.wereld.zet_dier({"id": "reiger", "plaat": "reiger@sok", "staplek": "luikje"})
	await r.zeg(["post_op_plank_drie", "dan_woont_daar_iemand", "jij_bent_die_paal"])
	r.bord.weg()

func _de_brief() -> void:
	r.stap("brief")
	await r.lees([{"t": "Aan Niemand, plank 3, nummer 14.", "kop": true}, {"t": "Ik schrijf u omdat iemand het moet doen; ik ben de enige die weet waar u ligt.", "klein": true},
		{"t": "De vlek is van mij. Het was mijn laatste dag. Ik schreef uw naam in het register, netjes, met mijn beste pen. Toen zei Reiger achter mij: \"Peekaa, je kunt gaan.\" Ik schrok; de pen ook.", "klein": true},
		{"t": "Ik weet dus hoe u heet. Maar hier telt alleen wat er staat; en er stond een vlek.", "klein": true}, {"t": "Ik had het meteen moeten zeggen. Dat heb ik niet gedaan; nu wel.", "klein": true}, {"t": "Hoogachtend,", "klein": true}, {"t": "Puntkomma (voluit)", "klein": true}])
	r.doe("puntkomma", "friemelt", 1400)
	await r.pauze(1.2)

## Je vult je naam in, en wat je verder bent. Het mag alles zijn, en ook leeg blijven.
func _register() -> void:
	if r.gestopt: return
	r.stap("register")
	await r.zeg("dat_vult_u_zelf_in")
	_naam = await _schrijf("naam", 14)
	var verder := await _schrijf("verder", 24)
	if r.gestopt: return
	if _naam == "": _naam = "Iemand"
	Staat.gegevens["naam"] = _naam
	Staat.gegevens["verder"] = verder
	Staat.bewaar()
	await r.pauze(0.6)
	await r.zeg(["zo_staat_het_er", "loket_drie_is_waar_ik_sta"])
	r.vul_tas(["stempel_afgehaald"])
	r.tas.labels = {"stempel_afgehaald": "AFGEHAALD"}
	r.toon_blad([{"t": "Register van gevonden voorwerpen", "kop": true}, {"t": "13 - een sleutel - van: " + _naam, "vul": "sleutel"}, {"t": "14 - %s - van: %s" % ["een paraplu" if Staat.gegevens["was"] != "handschoen" else "een handschoen", _naam], "vul": "jij"}])
	for w: String in ["sleutel", "jij"]:
		r.handen.mag_slepen = true
		await r.leg_op("blad:" + w, ["stempel_afgehaald"])
		if r.gestopt: return
		r.handen.terug_naar("stempel_afgehaald")
		r.blad.stempel(w, "AFGEHAALD")
		await r.pauze(0.8)
	r.blad_weg()
	r.tas.labels = {}
	r.vul_tas([])
	var s := Rechtstraat.new(r)
	await s.spring(r.figuur, Vector2(120, 322), 24.0, 0.6)
	if r.gestopt: return
	var v := Platen.van_plek(r.wereld.plek, Vector2(216, 332))      # Schildpad stoft beneden gewoon door
	r.wereld.zet_dier({"id": "schildpad", "plaat": "schildpad", "x": v.x, "z": v.y, "kijkt": 3})
	await r.zeg("veertien_is_weg")

func _schrijf(wat: String, lang: int) -> String:
	if r.gestopt: return ""
	r.toon_blad([{"t": "Register van inwoners", "kop": true}, {"t": "Naam:" if wat == "naam" else "Naam: " + (_naam if _naam != "" else "Iemand")}, {"t": "Is verder:"}], true)
	r._leg()
	if Hoofd.rust: return "Sam" if wat == "naam" else "een wasbeer"
	var t := Toetsen.open(r.handen, lang)
	var i := 1 if wat == "naam" else 2
	var begin: String = r.blad.inhoud[i]["t"]
	var uit := [""]
	var af := [false]
	t.veranderd.connect(func(q: String) -> void:
		r.blad.inhoud[i]["t"] = begin + " " + q
		r.blad.leg())
	t.klaar.connect(func(q: String) -> void:
		uit[0] = q
		af[0] = true)
	r._wacht = {"soort": "schrijf", "wat": wat}
	await r.tot(func() -> bool: return af[0])
	r._wacht = {"soort": "", "wat": ""}
	if is_instance_valid(t): t.queue_free()
	return uit[0]

# ------------------------------------------------------------------ de ochtend daarna

func _ochtend() -> void:
	if r.gestopt: return
	var s := load("res://verhaal/hoofdstuk1.gd") as GDScript
	await r.begin("loketten", {"staplek": "speler", "dicht": ["straat"]}, func() -> void:
		r.wereld.zet_beeld("luik3", "luik3#open")
		r.wereld.zet_dier({"id": "reiger", "plaat": "reiger@sok", "staplek": "reiger"})
		r.wereld.toneel().add_child(s.Zijdeur.new())
		Opschrift.hang(r.wereld, "bord", str(Regels.regel("paraplu")["tekst"]).replace("{", "").replace("}", "") + " " + Regels.tekst("paraplu"), 0.84, 17.0).z_index = 1
		r.figuur.zet("hand", "sleutel")
		r.vul_tas([])
		r.handen.mag_slepen = false
		r.handen.mag_lopen = false)
	r.stap("ochtend")
	await r.loop("speler", Platen.van_plek(r.wereld.plek, Vector2(176, 300)))
	if r.gestopt: return
	r.bord.toon_zin("Niemand mag hier door.", s.KOPER)
	await r.pauze(1.8)
	r.hoor("klik")
	await r.zeg(["zonde_van_de_friet", "volgende_2"])
	r.doe("reiger", "kijk", 1400)
	await r.pauze(1.4)
	await r.zeg("puntkomma_zegt_reiger")
	r.bord.weg()
	r.doe("maatje", "buigt", 1600)
	await r.pauze(1.5)
	if r.gestopt: return
	var v := Platen.van_plek(r.wereld.plek, Vector2(-40, 334))
	var o: Node2D = r.wereld.zet_dier({"id": "otter", "plaat": "otter", "x": v.x, "z": v.y, "kijkt": 0, "houding": "glijdt"})
	r.hoor("zwiep")
	await Rechtstraat.new(r).spring(o, Vector2(124, 326), 0.0, 0.8)
	if r.gestopt: return
	o.houding = "geeft"
	await r.zeg("post_voor_jou")
	await r.lees([{"t": "Bericht van het stadhuis", "kop": true}, {"t": "Uw paraplu is gevonden. U haalt hem af aan loket 3."}, {"t": "Neem uzelf mee."}])
