# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 3, hoofdstukje 3: De fontein. Woord voor woord naar verhalen/uitgeschreven/klopt-3.md.
## De natte sporen komen uit het steegje. In het hofje staat een oude fontein, en onder het mos een versje: wie wenst, staat met links in het water en zwijgt. Op de bodem liggen geen munten maar tramkaartjes.
const Plein3 := preload("res://verhaal/plein3.gd")
const VERS: Array[String] = ["Wie wenst, staat met links in het water en zwijgt,", "want vertel je je wens, dan is niets wat je krijgt.", "Gooi geen munt, maar een ding waar je wens bij behoort.", "Dan weet ik je wens, ook al zeg je geen woord."]
const TENEN := [[92, 232, "nat_hoef"], [112, 241, "nat_vogel"], [130, 247, "nat_vogel"], [148, 250, "nat_vogel"], [168, 249, "nat_poot"], [190, 244, "nat_wolf"], [212, 235, "nat_vogel"]]      ## zeven keer links, met de tenen naar het water
const HAAK := Vector2(96, 300)
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_sporen, _hofje, _mos, _bodem, _halte, _terug]
	var van := r.vanaf(delen.size())
	if van in [1, 2, 3, 4]: await r.begin("fonteinhof", {}, _hof.bind(van))
	await r.speel_delen(delen, van)
	await r.klaar()

# ------------------------------------------------------------------ 1 de andere kant op

func _sporen() -> void:
	r.stap("sporen")
	await r.begin("praatplein", {}, func() -> void:
		Plein3.zet(r, {"geit": ["geit@cafe", 54, 312, 0], "reiger": ["reiger@kettingsok", 172, 318, 3], "meeuw1": ["meeuw", 194, 206, 3], "meeuw2": ["meeuw", 214, 214, 3]}, 11, 0.0)
		for q: Array in [["nat_hoef", 286, 0.0], ["nat_poot", 294, 9.0], ["nat_wolf", 302, 4.0], ["nat_vogel", 310, 14.0], ["nat_vogel", 320, 2.0]]: Plein3.spoor(r.echt, "s%d" % q[1], q[0], [Vector2(-8 + q[2], q[1]), Vector2(230, int(q[1]) + 22)], 34.0)
		r.vak("sporen", Rect2(0, 276, 190, 62))
		r.zet_haak(Vector2(140, 346)))
	if r.gestopt: return
	await r.pauze(0.6)
	r.wijs("sporen")
	r.alvast(["sporen"])
	await r.zeg("de_andere_kant")
	await r.tik("sporen", ["hint_hetzelfde_pad", func() -> void:
		r.hoor("plons", -14.0)
		r.echt.deel.strooi("druppel", Vector2(14, 290), 4, 12.0)
		await r.pauze(0.7)])
	if r.gestopt: return
	for i in 3:                                              # Haak volgt ze, het steegje in
		await r.haak_naar(Vector2(100 - i * 50, 316 - i * 10), 0.34)
		r.hoor("stap_steen", -6.0)
	r.hoor("plons", -12.0)

# ------------------------------------------------------------------ 2 het hofje

func _hof(van: int) -> void:
	for d: String in ["kaartjes", "natspoor"]: r.echt.toon(d, false)
	if van > 2:
		r.echt.toon("mos", false)
		if van > 3: r.echt.toon("kaartjes")
	for i in TENEN.size(): r.echt.zet_ding("teen%d" % i, "klopt_tram", TENEN[i][2], Vector2(TENEN[i][0], TENEN[i][1]), 3)
	for q: Array in [["nat_hoef", [Vector2(10, 352), Vector2(88, 262)]], ["nat_wolf", [Vector2(40, 356), Vector2(176, 272)]], ["nat_vogel", [Vector2(70, 358), Vector2(206, 264)]]]: Plein3.spoor(r.echt, "h_" + str(q[0]), q[0], q[1], 32.0)
	r.echt.zet_ding("breinaald", "klopt_tram", "breinaald", Vector2(50, 158), 1400)
	r.vak("afdrukken", Rect2(82, 224, 140, 34))
	r.vak("bekken", Rect2(112, 160, 90, 54))
	r.vak("rand", Rect2(86, 196, 142, 50))
	r.vak("boom", Rect2(24, 104, 34, 70))
	r.vak("bord", Rect2(24, 104, 34, 70))
	r.zet_haak(HAAK, 0)
	r.vondst("breinaald", func() -> void: await r.zeg("wolf_laat_overal_iets_liggen"))
	r.vondst("bank", func() -> void: await r.zeg("wolf_laat_overal_iets_liggen"))

func _hofje() -> void:
	r.stap("hofje")
	await r.begin("fonteinhof", {}, _hof.bind(0))
	if r.gestopt: return
	await r.pauze(0.9)
	r.hoor("plons", -14.0)
	for i in TENEN.size():                                   # Haak loopt de rij langs, en telt
		if not r.op_plek(): return
		await r.haak_naar(Vector2(TENEN[i][0], float(TENEN[i][1]) + 22.0), 0.22)
		r.hoor("tik", -6.0)
		r.echt.deel.strooi("druppel", Vector2(TENEN[i][0], TENEN[i][1]), 1, 2.0)
		await r.pauze(0.12)
	await r.zeg("zeven_allemaal_links")
	if r.haak != null and r.op_plek(): r.haak.draai(3)
	await r.zeg("dat_kan_er_maar_een_goed")

# ------------------------------------------------------------------ 3 het mos

func _mos() -> void:
	if r.gestopt: return
	r.stap("mos")
	r.haak_naar(Vector2(206, 268))
	await r.tik(["mos", "rand", "fontein", "vast_5"], ["hint_onder_het_groen", func() -> void:
		r.hoor("ritsel", -4.0)
		r.echt.deel.strooi("blad", Vector2(140, 222), 4, 24.0)
		await r.pauze(0.6)])
	if r.gestopt: return
	await r.veeg_schoon(VERS, "mos", Vector2(150, 196), func(nr: int) -> void:
		if nr == 0: await r.bij_het_mos(["met_links_in_het_water"])
		elif nr == 1: await r.bij_het_mos(["en_zwijgt"]), ["hint_onder_het_groen"])
	if r.gestopt: return
	Staat.pak("vel/versje_fontein")
	r.echt.toon("mos", false)

# ------------------------------------------------------------------ 4 en 5 de bodem

func _bodem() -> void:
	if r.gestopt: return
	r.stap("bodem")
	r.zaak.praat.stil()
	await r.haak_naar(Vector2(176, 236))                       # hij kijkt over de rand, in het water
	await r.tik(["water", "bekken"], ["hint_wat_gooiden_ze_dan", func() -> void:
		r.hoor("plop", -6.0)
		r.echt.deel.strooi("druppel", Vector2(150, 190), 4, 20.0)
		await r.pauze(0.6)])
	if r.gestopt: return
	r.hoor("plons", -6.0)
	for i in 3:
		if r.op_plek(): r.echt.deel.strooi("druppel", Vector2(150, 190), 4, 30.0)
		await r.pauze(0.25)
	if not r.op_plek(): return
	r.echt.toon("kaartjes")
	r.echt.beeld("kaartjes", "kaartjes#0")
	r.hoor("glinster")
	await r.doek.kijk_op(Vector2(156, 190), 2.1, 0.5, 0.8)
	var nr := 0
	await r.tik(["kaartjes", "bekken"], [func() -> void:
		r.hoor("plop", -8.0)
		if r.op_plek(): r.echt.beeld("kaartjes", "kaartjes#1")
		await r.pauze(0.5)
		if r.op_plek(): r.echt.beeld("kaartjes", "kaartjes#0")])
	if r.gestopt: return
	await _kaartje(nr)
	await r.zeg("kaartjes")
	await r.pauze(1.6)                                         # hij zwijgt lang
	await r.zeg(["o", "niet_zeggen"])
	r.stap("bewijs")
	await r.zeg("dit_is_bewijs")
	while not r.gestopt and nr < 2:                            # elk kaartje is hetzelfde, en van elk zie je van wie het was
		nr += 1
		await r.tik(["kaartjes", "bekken"], [func() -> void:
			r.hoor("plop", -8.0)
			if r.op_plek(): r.echt.beeld("kaartjes", "kaartjes#1")
			await r.pauze(0.5)
			if r.op_plek(): r.echt.beeld("kaartjes", "kaartjes#0")])
		if r.gestopt: return
		await _kaartje(nr)
	r.hoor("plons", -10.0)                                     # meenemen kan niet: het glipt weg
	await r.zeg("laat_ze_maar_liggen")
	await r.doek.kijk_op()
	r.vondst("bekken", func() -> void:
		r.houding("haak", "")
		await r.zeg(["nee", "ik_wens_niets"]))
	r.vondst("water", func() -> void: await r.zeg(["nee", "ik_wens_niets"]))

const VAN_WIE := [3, 1, 5, 2, 4]                               ## in deze volgorde komen ze boven: meel, een hap, het stempel, een snavel, een draad wol
func _kaartje(nr: int) -> void:
	r.hoor("plop")
	await r.lees_vel("kaartje_%d" % VAN_WIE[nr % VAN_WIE.size()])
	r.hoor("plop", -6.0)

# ------------------------------------------------------------------ 6 de halte

func _halte() -> void:
	if r.gestopt: return
	r.stap("halte")
	r.zaak.praat.stil()
	r.haak_naar(Vector2(84, 236))
	await r.tik(["boom", "vast_2"], ["hint_ijzer_in_zijn_bast", func() -> void:
		r.hoor("ting", -10.0)
		r.echt.deel.strooi("blad", Vector2(44, 110), 4, 26.0)
		r.wijs("boom")
		await r.pauze(0.6)])
	if r.gestopt: return
	await r.veeg_schoon(["HALTE FONTEIN", "Tram van Praatum"], "bast", Vector2(44, 138), func(_nr: int) -> void: r.hoor("klonk", -8.0), ["hint_ijzer_in_zijn_bast"])
	if r.gestopt: return
	await r.lees_vel("bord_halte")
	await r.zeg(["hier_stopte_hij", "krijt_ouder_dan_ik"])
	r.echt.zet_ding("blikje", "klopt_tram", "blikje", Vector2(62, 186), 1500)
	r.vondst("blikje", func() -> void: await r.zeg("lang_niemand_mee_geschreven"))
	await r.pauze(0.8)

# ------------------------------------------------------------------ het haakje

func _terug() -> void:
	if r.gestopt: return
	r.stap("terug")
	await r.begin("praatplein", {}, func() -> void:
		Plein3.zet(r, {"schildpad": ["schildpad@tram", 236, 342, 3]}, 17, 50.0)
		r.zet_haak(Vector2(110, 340)))
	if r.gestopt: return
	r.hoor("brom", -16.0)
	await r.pauze(0.7)
	await r.zeg("ze_knipperden_niet")
	await r.pauze(1.1)
	await r.zeg("dat_waren_geen_ogen")
	r.hoor("stap_steen", -8.0)
	r.wijs("schildpad")
	await r.echt.loop("schildpad", [r.px(150, 356), r.px(30, 342), r.px(-26, 336)])      # recht en langzaam, de straat in, met droge voeten. Allebei
	await r.pauze(0.5)
