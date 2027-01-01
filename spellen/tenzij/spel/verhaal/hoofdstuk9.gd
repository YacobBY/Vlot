# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2 (Artikel 9), hoofdstukje 4: De deur. Woord voor woord naar verhalen/uitgeschreven/tenzij-2.md.
## Bever schreef dertig waarschuwingen. Het kind mag het oudste bordje echt weghalen, en ziet dan wat er gebeurt als niemand zegt wat er bij die deur moet.
var r: Regie
var d: Deur
var _bezig := false
var _hield := ""
var _gezegd := {}

func speel(regie: Regie) -> void:
	r = regie
	d = Deur.new(r)
	await r.begin("sluisdeur", {"staplek": "speler", "blijf": true, "dicht": ["kade"]}, _zet_klaar)
	for s: Callable in [_waarschuwing, _straal, _bordje, _leeg].slice(mini(Hoofd.begin_bij(), 3)): if not r.gestopt: await s.call()
	await r.klaar(10)

func _zet_klaar() -> void:
	d.deur_klaar()
	d.zet("bever", "bever@sluis", Vector2(196, 314), 3)
	d.emmer("bever", true, "k_zuidwester#boven", Vector2(0, 15))
	d.emmer("maatje", true, "k_emmertje#boven", Vector2(0, 2))
	r.figuur.zet_neer(d.px(Vector2(136, 316)))
	r.figuur.draai(3)
	r.wereld.dier("maatje").zet_neer(d.px(Vector2(76, 302)))
	r.zet_ding("bundel", "k_bundel", Vector2(158, 334))
	r.vul_tas([])
	r.tas.hangt = [["Op de Sluiskade loopt men achteruit.", "#B8453C"], ["Wie de sluis ziet, draait zich om.", "#2F7C80"], ["Op de kade draagt men een emmer.", "#B8453C"]]
	r.figuur.zet("hand", "emmer")
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.handen.vind = ["oudbord", "scheur", "straal", "bundel"]
	r.bij_tik = _tik

func _nu(wat: String) -> void: r._wacht = {"soort": "eigen", "wat": wat}

# ------------------------------------------------------------------ 1. dertig keer geschreven, dertig keer terug

func _waarschuwing() -> void:
	r.stap("waarschuwing")
	r.dan(func() -> void: await d.spettert(3.0))
	await r.pauze(0.7)
	if r.gestopt: return
	r.doe("maatje", "schrik", 500)                                    # het straaltje spuit precies op hem, en als hij opzij gaat, gaat het mee
	await d.ga("maatje", Vector2(104, 306))
	r.hoor("druppel")
	if not r.op_plek(): return
	r.wereld.schuif_op(r.wereld.ding("straal"), Vector2(26, 0))
	r.deeltjes("druppel", Vector2(102, 270), 8, 10.0)
	r.doe("maatje", "schrik", 400)
	await r.pauze(0.7)
	await d.ga("maatje", Vector2(84, 318))
	if r.op_plek(): r.wereld.schuif_op(r.wereld.ding("straal"))
	await r.tik("bundel")
	await r.lees([{"t": "Waarschuwing 30", "kop": true}, {"t": "Aan het stadhuis."}, {"t": "De sluisdeur scheurt. Kom kijken."}, {"t": "Bever, sluiswachter"}, {"t": "Stempel: NIET ONTVANGEN. Een waarschuwing telt alleen op {formulier 12|formulier12}.", "klein": true}])
	await r.lees([{"t": "Waarschuwing 29", "kop": true}, {"t": "De sluisdeur scheurt. Kom kijken."}, {"t": "Stempel: NIET ONTVANGEN.", "klein": true}])
	await r.lees([{"t": "Waarschuwing 28", "kop": true}, {"t": "De sluisdeur scheurt. Kom kijken."}, {"t": "Stempel: NIET ONTVANGEN.", "klein": true}])
	await r.zeg(["dertig_keer_geschreven", "dertig_keer_terug", "klopt_niet_goed"])

# ------------------------------------------------------------------ 2. de straal tegenhouden

func _straal() -> void:
	if r.gestopt: return
	r.stap("straal")
	d.straal(2)
	r.dan(func() -> void: await d.spettert(4.0))
	r.wereld.beef(Vector2(1, 1), 0.2)
	r.hoor("krak")
	r.handen.mag_slepen = true
	r.handen.los = {"dier:maatje": "puntkomma"}
	r.handen.doelen["straal"] = func() -> Rect2: return r.handen._scherm(Rect2(44, 150, 60, 120)) if r.op_plek() else Rect2()
	r._gelegd = []
	_nu("straal")
	var wijs := func() -> void: if r.op_plek() and not _bezig: r.handen.wijs_tik(r.handen._scherm(Rect2(60, 200, 30, 50)).get_center())
	await r.wacht_op(func() -> bool:
		if not r._gelegd.is_empty() and not _bezig: r.dan(_puntkomma_ervoor)
		return _hield != "" and not _bezig, [wijs, [func() -> void: if not _bezig: await r.zeg("als_er_iets_tegenaan_staat"), wijs], wijs])
	r.handen.doelen.erase("straal")
	r.handen.los = {}
	r._wacht = {"soort": "", "wat": ""}
	await r.zeg(["ik_kan_hem_maken", "niet_alleen", "veel_iemand"])

## Een tik op de straal: wat je doet hangt af van hoe je erbij staat.
func _tegenhouden() -> void:
	var t: Dictionary = r.figuur.t
	r.handen.mag_slepen = false
	if int(t["benen"]) == 0:                                            # plat ertegenaan: hij stopt, maar nu kun je niets anders meer
		_hield = "plat"
		await d.rol(r.figuur, Vector2(78, 296), 0.8, 2.0)
		d.straal(0)
		r.hoor("plof")
		await r.pauze(1.8)
		await d.rol(r.figuur, Vector2(136, 316), 0.7, 2.0)
	elif t["hand"] == "emmer" or t["boven"] == "emmer":                 # de emmer loopt vol, en dan loopt hij over
		_hield = "emmer"
		await d.ga("speler", Vector2(60, 300))
		for i in 6:
			if r.gestopt: return
			r.hoor("plonsje", -8.0 + i)
			r.deeltjes("druppel", r.figuur.ding_vlak("hand").get_center() if t["hand"] == "emmer" else Vector2(74, 262), 3, 6.0)
			await r.pauze(0.28)
		r.hoor("plons", -2.0)
		r.deeltjes("druppel", Vector2(74, 282), 16, 20.0)
		await r.pauze(0.6)
		await d.ga("speler", Vector2(136, 316))
	else:
		_hield = "niets"
		r.hoor("plons", -4.0)
		r.doe("speler", "schrik", 500)
		await r.pauze(0.8)
	if r.gestopt: return
	d.straal(2)
	r.handen.mag_slepen = true

func _puntkomma_ervoor() -> void:
	_bezig = true
	r._gelegd = []
	_hield = "puntkomma"
	r.handen.terug_naar("puntkomma")
	r.handen.mag_slepen = false
	var m: Node2D = r.wereld.dier("maatje")
	m.zet_neer(d.px(Vector2(74, 288)))
	d.emmer("maatje", false)
	m.draai(0)
	d.straal(0)
	r.hoor("plof")
	await r.zeg("tot_ik_moet_niezen")
	await r.pauze(0.5)
	if r.gestopt: return
	r.hoor("nies")
	m.doe("schrik", 500)
	d.straal(2)
	r.deeltjes("druppel", Vector2(78, 262), 16, 22.0)
	await r.pauze(0.5)
	await d.ga("maatje", Vector2(84, 318))
	d.emmer("maatje", true, "k_emmertje#boven", Vector2(0, 2))
	r.handen.mag_slepen = true
	_bezig = false

func _tik(wat: String) -> void:
	if _bezig or r._wacht["soort"] != "eigen": return
	_bezig = true
	var was: Dictionary = r._wacht
	match wat:
		"straal", "scheur":
			if was["wat"] == "straal": await _tegenhouden()
			else:                                                         # het hout kreunt, lang en laag
				r.hoor("krak", -2.0)
				r.wereld.beef(Vector2(1, 0), 0.5)
				await r.pauze(0.6)
		"oudbord": if not _gezegd.has("tanden") and was["wat"] != "keus":
			_gezegd["tanden"] = true
			await r.zeg("geen_spijkers_bij_me")
		"bundel": if not _gezegd.has("een"):
			_gezegd["een"] = true
			await r.lees([{"t": "Waarschuwing 1", "kop": true}, {"t": "Aan het stadhuis."}, {"t": "Er zit een haartje in de sluisdeur. Het is vast niets."}, {"t": "Bever"}])
			r._wacht = was
	_bezig = false

# ------------------------------------------------------------------ 3. mag het eraf?

func _bordje() -> void:
	if r.gestopt: return
	r.stap("bordje")
	r.handen.mag_slepen = false
	r.dier_kijkt("maatje", 1)
	await r.zeg("wij_staan_waar_hij_hangt")
	if r.gestopt: return
	r.handen.vind = ["bundel", "scheur"]
	r.figuur.haal("hand")
	r.handen.mag_slepen = true
	r.handen.los = {"oudbord": "bordje_oud"}
	r._gelegd = []
	_nu("keus")
	r.wereld.gloei(["oudbord"])
	var eraf := func() -> bool: return r.figuur.t.values().has("bordje_oud")
	r.dan(func() -> void:
		await r.pauze(3.0)
		if r.op_plek() and str(r._wacht["wat"]) == "keus" and not eraf.call(): r.handen.doe_voor(r.wereld.ding_vlak("oudbord").get_center(), r.handen._kring("hand"), "bordje_oud"))
	await r.tot(eraf, 9.0)
	await r.tot(func() -> bool: return r.handen.sleept == "", 20.0)
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	r.wereld.gloei([])
	if not eraf.call():
		await r.zeg(["dan_komen_ze_kijken", "met_zijn_allen", "op_een_deur_die_breekt"])
		if r.gestopt: return
		_nu("keus")                                                   # het kan nog steeds
		await r.tot(eraf, 5.0)
		await r.tot(func() -> bool: return r.handen.sleept == "", 20.0)
		r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	if eraf.call(): await _iedereen_komt()
	r.handen.los = {}
	r.handen.mag_slepen = false

func _iedereen_komt() -> void:
	r.stap("iedereen")
	r.handen.mag_slepen = false
	r.hoor("krak")                                                   # het zat vastgebeten, zonder spijkers; het hout piept
	r.wereld.toon_ding("oudbord", true)
	r.wereld.zet_beeld("oudbord", "oudbord#weg")
	d.oud.hide()
	await r.pauze(1.3)
	if r.gestopt: return
	for id: String in ["schildpad", "otter", "reiger", "raaf"]: d.buiten(id)
	d.dier("otter").houding = "glijdt"
	r.dan(func() -> void: await d.erheen("schildpad", true, Vector2(120, 292)))
	await r.zeg("daar_mocht_je_nooit_bij")
	if r.gestopt: return
	r.dan(func() -> void: await d.erheen("otter", true, Vector2(58, 296)))
	await r.zeg("je_mag_erbij")
	if r.gestopt: return
	r.dan(func() -> void: await d.erheen("reiger", true, Vector2(26, 290)))
	await r.pauze(0.5)
	await d.erheen("raaf", true, Vector2(96, 288))
	if r.gestopt: return
	for i in 3:                                                      # bonk, bonk, bonk, precies op de scheur
		r.hoor("bonk", -2.0)
		r.wereld.beef(Vector2(2, 2), 0.25)
		await r.pauze(0.3)
	r.hoor("krak")
	d.straal(3)
	r.dan(func() -> void: await d.spettert(5.0))
	await r.zeg(["een_terug", "twee_allemaal"])
	if r.gestopt: return
	await r.pauze(1.0)                                                # niemand gaat terug: er hangt geen regel die het zegt
	r.handen.los = {}
	r.handen.mag_slepen = true
	r.handen.doelen["oudbord"] = func() -> Rect2: return r.wereld.ding_vlak("oudbord") if r.op_plek() else Rect2()
	r._gelegd = []
	_nu("terughangen")
	var doe := func() -> void: if r.op_plek(): r.handen.doe_voor(r.handen._kring("hand"), r.wereld.ding_vlak("oudbord").get_center(), "bordje_oud")
	await r.wacht_op(func() -> bool: return not r._gelegd.is_empty() and r._gelegd[1] == "oudbord" or not r.figuur.t.values().has("bordje_oud") and r.handen.sleept == "", [doe])
	r.handen.doelen.erase("oudbord")
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	r.handen.mag_slepen = false
	for p: String in Regels.PLEKKEN: if r.figuur.t[p] == "bordje_oud": r.figuur.haal(p)
	r.hoor("klop")
	r.wereld.toon_ding("oudbord", true)
	r.wereld.zet_beeld("oudbord", "oudbord")
	d.oud.show()
	await r.pauze(0.6)
	await r.zeg("van_de_deur_af_mag")
	if r.gestopt: return
	d._zet_met("otter", "otter", "")
	d.dier("otter").doe("blij", 700)                                   # hij wil nog een keer kloppen, maar hij kan alleen nog van de deur af
	await r.pauze(0.5)
	r.dan(func() -> void:
		await d.terug("otter")
		await d.ga("otter", Vector2(-50, 356))
		d.weg("otter"))
	await r.zeg("ik_ga_kennelijk_weg")
	for id: String in ["schildpad", "raaf", "reiger"]:
		if r.gestopt: return
		r.dan(func() -> void:
			await d.terug(id)
			await d.ga(id, Vector2(-54 if id == "reiger" else 320, 356))
			d.weg(id))
		await r.pauze(0.7)
	await r.pauze(0.8)
	d.straal(1)

# ------------------------------------------------------------------ 4. dan hangen wij er een op

func _leeg() -> void:
	if r.gestopt: return
	r.stap("leeg")
	d.straal(1)
	await r.zeg(["ze_doen_niet_wat_ik_zeg", "ze_doen_wat_er_hangt"])
	if r.gestopt: return
	await d.ga("maatje", Vector2(160, 322))
	r.dier_kijkt("maatje", 0)
	await r.zeg("artikel_negen")
	if r.gestopt: return
	r.hoor("papier")
	r.zet_ding("bordje", "k_bordje", Vector2(138, 268))
	r.deeltjes("ster", Vector2(138, 254), 8, 20.0)
	r.wijs("bordje")
	await r.zeg("een_goede")
	await r.pauze(1.0)

func kind() -> Array:
	match str(r._wacht["wat"]):
		"straal": return [["sleep", "los:dier:maatje", "doel:straal"], ["tik", "ding:straal"]]
		"keus": return [["tik", "ding:scheur"], ["sleep", "los:oudbord", "kring:hand"]]
		"terughangen": return [["sleep", "hand", "doel:oudbord"]]
	return []
