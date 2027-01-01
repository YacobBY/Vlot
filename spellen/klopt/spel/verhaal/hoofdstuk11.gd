# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 3, hoofdstukje 1: Precies hetzelfde. Woord voor woord naar verhalen/uitgeschreven/klopt-3.md.
## Iedereen zegt hetzelfde, met dezelfde hik, en heeft hetzelfde blad. Scheuren levert niets op: ze doen gewoon stap zes. Wat blijft liggen is het wit: een recht stuk straat waar niemand iets over zegt.
const Plein3 := preload("res://verhaal/plein3.gd")
const WIE := {"geit": ["geit@cafe", 40, 306, 0], "hamster": ["hamster", 128, 334, 3], "wolf": ["wolf", 214, 346, 3, "breit"], "reiger": ["reiger@kettingsok", 172, 318, 3],
	"meeuw1": ["meeuw", 194, 206, 3], "meeuw2": ["meeuw", 214, 214, 3], "meeuw3": ["meeuw", 234, 206, 3], "mos": ["luiaard", 26, 356, 2, "ligt"]}
const HAAK := Vector2(92, 344)
const VIJF: Array[String] = ["geit", "hamster", "meeuw1", "wolf", "reiger"]
const ZEGT := {"geit": ["geit_gisteren"], "hamster": ["bakker_gisteren"], "meeuw1": ["meeuw_gisteren_1", "meeuw_gisteren_2", "meeuw_gisteren_3"], "wolf": ["wolf_gisteren"], "reiger": ["reiger_gisteren"]}
const BAAN := Vector2(52, 292)
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_geen_rij, _allemaal, _het_blad, _geit, _baan]
	var van := r.vanaf(delen.size())
	if van == 0:
		Staat.geef("baan_ligt")
		for d: String in ["geit", "hamster", "meeuw", "wolf", "reiger"]: Staat.geef("baan/" + d)
	if van > 1: await r.begin("praatplein", {}, _plein)
	if van == 4: _wit_blijft()
	await r.speel_delen(delen, van)
	await r.klaar()

func _plein() -> void:
	Plein3.zet(r, WIE)
	for m in 3: r.echt.dier("meeuw%d" % (m + 1)).zet_schaduw(false)      # op de rand van de fontein
	r.echt.zet_ding("bezem", "klopt_tram", "bezem", Vector2(60, 308), 1640)
	for q: Array in [["geit", [Plein3.STEEG, Vector2(26, 296)]], ["hamster", [Plein3.STEEG + Vector2(0, 8), Vector2(60, 326), Vector2(112, 340)]], ["reiger", [Plein3.STEEG + Vector2(0, 14), Vector2(90, 338), Vector2(156, 326)]],
			["wolf", [Plein3.STEEG + Vector2(0, 20), Vector2(110, 352), Vector2(186, 352)]], ["meeuw1", [Vector2(196, 262), Vector2(206, 226)]]]: Plein3.spoor(r.echt, "nat_" + str(q[0]), Plein3.NAT[q[0]], q[1])
	r.vak("natspoor", Rect2(0, 276, 32, 24))
	r.zet_haak(HAAK)
	r.vondst("mos", func() -> void:
		r.hoor("snurk", -6.0)
		await r.pauze(0.5))
	r.vak("rol", Rect2(110, 166, 44, 40))
	r.vondst("rol", func() -> void:                            # er hangt nog een blad in, en daar staat bijna niets op
		r.hoor("papier", -4.0)
		await r.lees_vel("uitleg_zwijgen")
		await r.zeg("die_is_af"))
	r.vondst("machine", func() -> void:                        # de g en de e zitten aan elkaar vast, en in het stof staat een hoef
		r.hoor("knars", -4.0)
		await r.zeg("twee_toetsen_tegelijk")
		await r.zeg("geit_niets_van_ver"))

# ------------------------------------------------------------------ 1 geen rij

func _geen_rij() -> void:
	r.stap("geen_rij")
	await r.begin("telefooncel", {}, func() -> void:
		r.echt.toon("taart", false)
		r.zet_haak(Vector2(166, 42), 3)                       # op de hoorn
		r.vak("raampje", Rect2(188, 72, 34, 54))
		r.vak("deur", Rect2(224, 74, 40, 122))
		r.vondst("telefoon", _telefoon))
	if r.gestopt: return
	await r.pauze(0.4)
	r.bordje("Zaterdag", 1.5, 0.66)
	await r.pauze(1.7)
	await r.zeg(["geen_rij", "in_praatum"])
	await r.tik("deur", ["hint_wat_er_niet_gebeurt", func() -> void:
		r.hoor("piept", -4.0)
		r.wijs("deur")
		await r.pauze(0.7)])
	r.hoor("deur")

func _telefoon() -> void:
	r.hoor("hoorn")
	await r.pauze(0.3)
	r.hoor("telefoon", -6.0)
	await r.pauze(1.1)
	r.hoor("hoorn")
	if Staat.is_uit(15): await r.zeg("regelrecht_geen_regel")      # de zaak is al dicht: dan belt er iemand van heel ver stroomafwaarts
	else: await r.zeg(["schildpad_die_van_gisteren_ook_niet", "zij_zegt_iets_anders"])
	r.hoor("klik")

# ------------------------------------------------------------------ 2 iedereen zegt hetzelfde

func _allemaal() -> void:
	r.stap("allemaal")
	await r.begin("praatplein", {}, _plein)
	if r.gestopt: return
	await r.pauze(0.8)
	var gehad: Array[String] = []
	while not r.gestopt:
		var over := VIJF.filter(func(d: String) -> bool: return not d in gehad)
		if gehad.size() >= 3 and "reiger" in gehad: break
		if gehad.size() >= 3: over = ["reiger"]                 # de burgemeester, die niets ontkent: dat moet je gehoord hebben
		for d: String in over: r.echt.dier(d).zet_wolk(true)
		var mag: Array = over.duplicate()
		if "meeuw1" in over: mag.append_array(["meeuw2", "meeuw3"])
		var wie := await r.tik(mag, ["hint_vraag_hoe_het_was", func() -> void:
			r.hoor("schuif", -8.0)
			r.doe("geit", "kijk", 700)
			await r.pauze(0.7)])
		if r.gestopt: return
		if wie.begins_with("meeuw"): wie = "meeuw1"
		for d: String in over: r.echt.dier(d).zet_wolk(false)
		await r.zeg(ZEGT[wie])
		gehad.append(wie)
		_geeft_blad(wie)
		if wie == "reiger":
			await r.pauze(1.6)                                 # Haak wacht. De burgemeester zegt verder niets
			await r.zeg("geen_ik_was_het_niet")
			await r.pauze(0.9)
			r.hoor("druppel", -2.0)
			r.echt.deel.strooi("druppel", Vector2(174, 292), 2, 3.0)
			await r.pauze(0.7)
			await r.zeg("nu_maak_ik_me_zorgen")
		elif gehad.size() == 2: await r.zeg("dat_zei_de_vorige_ook")
		elif gehad.size() == 3: await r.zeg("dezelfde_hik")
	if r.gestopt: return
	var rest := VIJF.filter(func(d: String) -> bool: return not d in gehad)
	if not rest.is_empty():
		await r.zeg("de_anderen_zeggen_hetzelfde")
		for d: String in rest: await _geeft_blad(d)

func _geeft_blad(wie: String) -> void:
	if not r.op_plek(): return
	r.doe(wie, "blij", 500)
	await r.naar_bakje("blad_" + wie, Platen.plaat("klopt_ding", "blad"), r.echt.vlak_van(wie).get_center())

# ------------------------------------------------------------------ 3 het blad

func _het_blad() -> void:
	if r.gestopt: return
	r.stap("het_blad")
	await r.lees_vel("gisteren")
	await r.leg_op_elkaar(["geit@cafe", "hamster", "meeuw", "wolf", "reiger@kettingsok"], ["hint_leg_ze_op_elkaar"])
	await r.zeg("vijf_keer_hetzelfde_blad")
	for d in VIJF: if r.op_plek(): r.zaak.bakje.weg("blad_" + d)
	if r.op_plek(): r.zaak.zet_bakje()

# ------------------------------------------------------------------ 4 de versie van Geit

func _geit() -> void:
	if r.gestopt: return
	r.stap("geit")
	r.echt.dier("geit").zet_wolk(true)
	await r.tik("geit", [func() -> void:
		r.hoor("schuif", -6.0)
		r.doe("geit", "kijk", 900)
		await r.pauze(0.8), "geit_niets"])
	if r.gestopt: return
	r.echt.dier("geit").zet_wolk(false)
	await r.leg_versie("v_geit")                               # het blad is al gelezen: het schuift meteen over het plein
	if r.gestopt: return
	r.zaak.praat.stil()
	var hier := Vector2(24, 292)
	await r.zoek("v_geit", {"bij": ["natspoor", "geit", "nat_geit_0", "nat_geit_1", "geit_thuis"], "doel": "natspoor", "kijk": {"natspoor": hier, "geit": hier, "nat_geit_0": hier, "nat_geit_1": hier, "geit_thuis": hier}, "zoom": 2.2,
		"hints": ["hint_kijk_achter_haar", func() -> void:
			r.echt.deel.strooi("ster", Vector2(18, 290), 5, 14.0)
			r.hoor("glinster", -8.0)
			await r.pauze(0.6)], "stroken_hints": ["hint_kijk_achter_haar", [3]]})
	if r.gestopt: return
	r.stap("stap_zes")
	_wit_blijft()
	r.houding("geit", "kauwt")
	await r.pauze(1.0)
	r.houding("geit", "")
	r.echt.dier("geit").draai(0)
	await r.zeg(["geit_niets", "stap_zes"])

# ------------------------------------------------------------------ 5 wat blijft liggen

func _wit_blijft() -> void: if r.op_plek(): r.echt.zet_plaat("baan", Toneel.knipsel(Platen.plaat("klopt_tram", "baan")), BAAN, 4)

func _baan() -> void:
	if r.gestopt: return
	r.stap("baan")
	r.haak_naar(Vector2(104, 322))
	r.wijs("baan")
	await r.zeg("wat_ze_niet_zegt")
	await r.tik("baan", ["hint_dat_witte", func() -> void:
		r.hoor("ritsel", -4.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("baan", Vector2(0, -absf(sin(i * 0.8)) * 3.0))
			await r.pauze(0.05)])
	if r.gestopt: return
	await r.knip_los("baan", Toneel.knipsel(Platen.plaat("klopt_tram", "baan")), "geit")
	Staat.pak("baan/geit")
	r.haak_naar(Vector2(60, 340))
	if r.op_plek(): r.zaak.bakje.wiebel = 1.0
	await r.zeg("het_gaat_verder")
	await r.pauze(0.7)
