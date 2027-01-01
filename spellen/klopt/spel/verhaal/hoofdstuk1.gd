# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 1, hoofdstukje 1: De bekentenissen. Woord voor woord naar verhalen/uitgeschreven/klopt-1.md.
## De klok zwijgt, en iedereen heeft het gedaan. De drie meeuwen vertellen de eerste versie, en die scheurt vanzelf: zo leert het kind het vel schuiven zonder dat er iets op te lossen is.
const Plein := preload("res://verhaal/plein.gd")
const RIJ: Array[String] = ["geit", "bever", "meeuw1", "meeuw2", "meeuw3"]
var r: Regie
var _flikkert := false

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_kwartier, _brief, _rij, _meeuwen, _burgemeester, _toren, _luiaard, _terug]
	var van := r.vanaf(delen.size())
	if van > 0 and van < 6:
		await r.begin("praatplein", {}, func() -> void: Plein.zet(r, 15.0))
		r.zet_haak(Plein.VOOR)
		_vondsten()
	await r.speel_delen(delen, van)
	await r.klaar()

# ------------------------------------------------------------------ 1 het kwartier

func _kwartier() -> void:
	r.stap("kwartier")
	await r.begin("praatplein", {}, func() -> void:
		Plein.zet(r)
		r.zaak.zet_knoppen(false)
		for id in RIJ: r.echt.dier(id).draai(1 if id != "geit" else 2)      # iedereen staat met zijn rug naar ons toe, en kijkt naar de klok
		r.echt.dier("reiger").draai(2)
		r.zet_haak(Plein.OP_DE_CEL))
	if r.gestopt: return
	await r.pauze(0.9)
	await r.doek.kijk_op(Versie.KLOK + Vector2(0, 6), 2.4, 0.5, 1.1)
	await r.pauze(0.7)
	r.hoor("klok_tik")
	if r.op_plek(): r.echt.klok.minuut = 15.0
	await r.pauze(0.5)
	for id: String in RIJ + ["reiger"]:                        # iedereen duikt in elkaar
		if r.echt.dier(id) != null: r.echt.dier(id).draai(3 if id == "reiger" else 0)
		r.houding(id, "sip")
	r.hoor("zwiep", -6.0)
	await r.doek.kijk_op(Vector2.INF, 1.0, 0.5, 0.5)
	await r.pauze(1.7)                                         # en er gebeurt niets
	for id: String in ["reiger", "bever", "meeuw2", "geit", "meeuw1", "meeuw3"]:
		r.houding(id, "")
		r.doe(id, "kijk", 700)
		await r.pauze(0.28)
	await r.pauze(0.5)
	r.hoor("juich")
	for id: String in RIJ + ["reiger"]: r.doe(id, "juich", 1900)
	await r.pauze(1.5)
	r.zaak.zet_knoppen(true)
	r.alvast(["cel"])                                         # wie nieuwsgierig is hoeft niet te wachten tot Haak uitgepraat is
	await r.zeg(["kwart_over_drie", "ik_geloof_er_niets_van"])
	await r.haak_naar(Plein.VOOR)
	r.houding("haak", "haakjes")
	await r.zeg("ik_ben_haak")
	r.houding("haak", "")
	_vondsten()

# ------------------------------------------------------------------ 2 en 3 het kantoor, en de brief

func _brief() -> void:
	r.stap("kantoor")
	_wiebel()
	await r.zeg("dat_is_je_kantoor")
	await r.tik("cel", ["hint_de_cel", func() -> void:
		r.hoor("telefoon", -3.0)
		_wiebel()
		await r.zeg("hint_hij_gaat")])
	if r.gestopt: return
	r.stap("brief")
	r.hoor("piept")
	_wiebel()
	await r.pauze(0.55)
	if not r.op_plek(): return
	r.echt.beeld("cel", "cel#1")
	r.hoor("deur", -4.0)
	r.haak_naar(Vector2(206, 286), 0.45)
	await r.doek.kijk_op(Vector2(226, 268), 3.2, 0.5, 0.7)      # naar binnen: van buiten past er een telefoon in, van binnen een heel kantoor
	await r.begin("telefooncel", {}, func() -> void:
		r.echt.toon("taart", false)
		r.echt.zet_ding("envelop", "klopt", "envelop", Vector2(122, 262), 2400)
		r.zet_haak(Vector2(176, 318), 3)
		r.vondst("telefoon", _telefoon))
	if r.gestopt: return
	await r.pauze(0.9)
	r.doe("haak", "kijk", 800)
	r.echt.deel.strooi("stof", Vector2(122, 256), 6, 12.0)
	await r.haak_naar(Vector2(146, 286))
	r.wijs("envelop")
	await r.tik("envelop", [func() -> void:
		r.hoor("schuif")
		await r.haak_naar(Vector2(140, 272))])
	if r.gestopt: return
	r.echt.weg_ding("envelop")
	await r.lees_vel("brief_luiaard")
	await r.zeg(["brief_van_dinsdag", "eerlijkste_dief"])
	r.hoor("deur")
	await r.begin("praatplein", {}, func() -> void:
		Plein.zet(r, 15.0)
		r.zet_haak(Vector2(206, 330)))
	_vondsten()
	r.vondst("cel", _telefoon)

func _wiebel() -> void:
	if not r.op_plek(): return
	for i in 9:
		if not r.op_plek(): return
		r.echt.schuif("cel", Vector2(sin(i * 2.1) * 1.6, 0))
		await r.pauze(0.045)
	if r.op_plek(): r.echt.schuif("cel", Vector2.ZERO)

# ------------------------------------------------------------------ 4 de rij

func _rij() -> void:
	r.stap("rij")
	r.haak_naar(Plein.VOOR)
	for id: String in RIJ:
		r.echt.dier(id).zet_wolk(true)
		r.doe(id, "wuif", 900)
	r.echt.zet_ding("vel_meeuwen", "klopt", "vel_meeuwen", Vector2(96, 282), 2300)
	r.vondsten.erase("taart")
	var gehad := {}
	while not r.gestopt:
		var rij := ["geit", "bever", "meeuw1", "meeuw2", "meeuw3", "vel_meeuwen"]
		if gehad.has("taart"): rij.push_front("vel_meeuwen")      # een hand wijst straks aan wat het eerst nodig is
		var wie := await r.tik(rij, ["hint_tik_er_een_aan", func() -> void:
			_wapper()
			await r.zeg("hint_pak_dat_vel")])
		if r.gestopt: return
		if r.echt.dier(wie) != null: r.echt.dier(wie).zet_wolk(false)
		match wie:
			"geit":
				r.echt.zet_ding("vel_geit", "klopt", "vel_hap", Vector2(200, 280), 2300)
				await r.zeg("geit_ik_heb_het_gedaan")
				r.houding("geit", "kauwt")
				await r.zeg("geit_die_hoek")
				r.houding("geit", "")
				if not gehad.has("taart"):                       # zonder dit kaartje snapt niemand waarom er een rij staat
					gehad["taart"] = true
					await _kaartje()
			"bever": await r.zeg("bever_stap_een")
			"vel_meeuwen":
				if not gehad.has("taart"): await _kaartje()
				break
			_:
				if gehad.has("meeuw"):                           # de tweede keer pakken we het vel gewoon aan
					if not gehad.has("taart"): await _kaartje()
					break
				gehad["meeuw"] = true
				for m in 3: r.echt.dier("meeuw%d" % (m + 1)).zet_wolk(false)
				_wapper()
				await r.zeg(["meeuw_wij_waren_het", "meeuw_ik_vooral", "meeuw_nee_ik_vooral"])
				_wapper()
	for id: String in RIJ: if r.op_plek(): r.echt.dier(id).zet_wolk(false)

## Bij de taart staat een kaartje: een taart voor de dader.
func _kaartje() -> void:
	if r.gestopt: return
	r.echt.dier("geit").draai(3)
	r.haak_naar(Vector2(86, 252))
	r.wijs("taart")
	for i in 10:
		if not r.op_plek(): return
		r.echt.schuif("taart", Vector2(sin(i * 2.0) * 1.5, 0))
		await r.pauze(0.045)
	r.echt.schuif("taart", Vector2.ZERO)
	r.zaak.praat.stil()
	var wolkjes := RIJ.filter(func(id: String) -> bool: return r.echt.dier(id).wacht_op_je)
	for id: String in RIJ: r.echt.dier(id).zet_wolk(false)      # nu wacht alleen de taart
	await r.doek.kijk_op(Vector2(52, 214), 1.9, 0.5, 0.6)
	await r.tik(["taart"], [func() -> void: r.hoor("ting")])      # geen zin hiervoor: een hand wijst meteen naar het kaartje
	if r.gestopt: return
	r.doek.kijk_op()
	for id: String in wolkjes: r.echt.dier(id).zet_wolk(true)
	await r.lees_vel("kaartje_taart")
	await r.zeg("nu_heeft_iedereen_het_gedaan")
	r.echt.dier("geit").draai(0)
	r.haak_naar(Plein.VOOR)
	r.vondst("taart", func() -> void: await r.zeg("geit_dat_slotje"))

## De voorste meeuw wappert met het vel.
func _wapper() -> void:
	r.hoor("schuif", -4.0)
	for i in 14:
		if not r.op_plek() or not r.echt.dingen.has("vel_meeuwen"): return
		r.echt.schuif("vel_meeuwen", Vector2(sin(i * 1.3) * 3.0, -absf(sin(i * 0.9)) * 4.0))
		await r.pauze(0.05)

# ------------------------------------------------------------------ 5 de eerste versie

func _meeuwen() -> void:
	r.stap("meeuwen")
	if r.op_plek(): r.echt.weg_ding("vel_meeuwen")
	await r.in_versie("meeuwen", _flikker)
	if r.gestopt: return
	r.stap("versie")
	await r.zeg("dit_is_wat_zij_vertellen")
	await r.zeg("veeg_eens")
	await r.veeg(["hint_met_je_vinger", func() -> void: await _hoekje()])
	if r.gestopt: return
	await r.pauze(0.8)
	r.stap("ruzie")
	for q: Array in [["meeuw1", "meeuw_die_wijzer_was_van_mij"], ["meeuw2", "meeuw_jij_kunt_niet_klokkijken"], ["meeuw3", "meeuw_jij_ook_niet"]]:
		if not r.op_plek(): return
		r.doek.tril = 1.0 + r.doek.tril * 1.4
		r.hoor("scheurtje", -6.0)
		r.doe(q[0], "krijst", 900)
		await r.zeg(q[1])
	if not r.op_plek(): return
	_flikkert = false
	r.doek.tril = 0.0
	await r.doek.scheur_kapot(Versie.KLOK)
	r.stap("gescheurd")
	r.wijs("klok")
	await r.zeg("dat_scheurt_vanzelf")
	r.houding("geit", "kauwt")
	await r.zeg("geit_zonde")
	r.houding("geit", "")

## Zin 4, 5 en 6 kunnen niet samen waar zijn: de wijzer springt van de fontein naar de lucht naar het dak, en steeds vlugger.
func _flikker() -> void:
	_flikkert = true
	var i := 0
	var s := 0.9
	while _flikkert and r.op_plek():
		for n in 3: r.versie.toon(["wijzer_fontein", "wijzer_lucht", "wijzer_dak"][n], n == i % 3)
		if r.versie.klok != null: r.versie.klok.grote = false; r.versie.klok.queue_redraw()
		if r.doek.aan and r.doek.scheur > 60.0: r.hoor("tik", -14.0)
		i += 1
		s = maxf(0.16, s * 0.965)
		await r.get_tree().create_timer(s).timeout

## Een hoekje van het papier wappert: het vel gaat uit zichzelf een eindje opzij, en weer terug.
func _hoekje() -> void:
	if not r.op_plek(): return
	await r.doek.naar(190.0, 0.7)
	await r.pauze(0.5)
	if r.doek.scheur > 180.0 and r.doek.scheur < 200.0: await r.doek.naar(Doek.DICHT, 0.6)

# ------------------------------------------------------------------ 6 de burgemeester

func _burgemeester() -> void:
	r.stap("burgemeester")
	await r.pauze(0.6)
	r.houding("reiger", "beledigd")
	r.wijs("reiger")
	await r.zeg("reiger_ik_was_het_niet")
	await r.tik(["reiger", "torendeur", "wetbord"], [func() -> void:
		await r.haak_naar(Vector2(140, 262))
		r._raak("reiger")])                                   # wie doorloopt, of onderaan tikt, hoort hem roepen
	await r.zeg(["reiger_die_sok_niet", "reiger_de_fontein_niet", "reiger_de_tram_niet", "reiger_de_taart_ook_niet"])
	r.houding("reiger", "")
	await r.haak_naar(Vector2(138, 258))
	await r.zeg("niemand_vroeg_iets")

# ------------------------------------------------------------------ 7 de deur van de toren

func _toren() -> void:
	r.stap("toren")
	await r.haak_naar(Vector2(134, 216))
	r.wijs("wetbord")
	await r.tik(["wetbord", "torendeur"], ["haak_hint_wet"])
	if r.gestopt: return
	await r.lees_vel("wet_1")
	await r.zeg("ook_om_drie_uur")
	r.wijs("torendeur")
	await r.tik("torendeur", ["hint_deur_niet_op_slot", func() -> void: r.hoor("piept")])
	r.hoor("piept")
	await r.pauze(0.5)
	r.hoor("deur")

# ------------------------------------------------------------------ 8 de trap

func _luiaard() -> void:
	r.stap("trap")
	await r.begin("torentrap", {}, func() -> void:
		Trap.zet(r)
		r.zet_haak(Vector2(196, 322)))
	if r.gestopt: return
	await r.pauze(0.9)
	await r.haak_naar(Trap.BIJ + Vector2(-34, 22))              # Haak probeert erlangs: eronderdoor past zijn kop, de rest niet
	r.doe("haak", "sip", 600)
	await r.pauze(0.6)
	r.hoor("plof", -4.0)
	await r.haak_naar(Trap.BIJ, 0.3)
	await r.pauze(0.3)
	r.hoor("zwiep")
	await r.haak_naar(Trap.WAAR + Vector2(14, -18), 0.45)      # en eroverheen: Luiaard pakt in zijn slaap alles vast wat hem aanraakt
	r.hoor("snurk", -4.0)
	r.doe("haak", "schrik", 900)
	await Trap.zwaai(r)
	r.hoor("plop_los")
	await r.haak_naar(Trap.BIJ, 0.3)
	r.doe("haak", "schudt", 900)
	await r.pauze(0.7)
	await r.haak_naar(Vector2(176, 318))
	await r.zeg("eroverheen_kan_ik_niet")
	await r.tik("luiaard", ["hint_het_ademt", func() -> void:
		r.hoor("snurk")
		await Trap.zwaai(r)])
	if r.gestopt: return
	await Trap.oog(r, true)
	await r.zeg("luiaard_bijna_boven")
	await Trap.oog(r, false)
	await r.zeg("nog_twaalf_treden")

const Trap := preload("res://verhaal/trap.gd")

# ------------------------------------------------------------------ 9 buiten staat Geit vooraan

func _terug() -> void:
	r.stap("geit_vooraan")
	await r.begin("praatplein", {}, func() -> void:
		Plein.zet(r, 24.0)
		r.echt.zet_ding("touw_eind", "klopt", "touw_eind", Vector2(200, 284), 2310)
		r.houding("geit", "kauwt")
		r.zet_haak(Plein.VOOR + Vector2(-6, 0)))
	if r.gestopt: return
	await r.pauze(0.7)
	r.doek.kijk_op(Vector2(184, 292), 1.7, 0.52, 0.9)
	await r.zeg(["geit_ik_eerst", "ze_kauwt_erop"])
	await r.pauze(0.8)

# ------------------------------------------------------------------ kleine dingen om te vinden

func _vondsten() -> void:
	if not r.op_plek(): return
	r.vondst("bogen", func() -> void:
		r.hoor("koekoek", -8.0)
		await r.zeg("daar_woont_een_duif"))
	r.vondst("poot", func() -> void: await r.zeg(["reiger_ik_sta_altijd_zo", "dat_is_het_gekke"]))
	r.vondst("taart", func() -> void: await r.zeg("geit_dat_slotje"))

func _telefoon() -> void:
	r.hoor("hoorn")
	await r.pauze(0.3)
	r.hoor("telefoon", -6.0)
	await r.pauze(1.3)
	r.hoor("hoorn")
	await r.zeg("schildpad_met_de_tram")
	r.hoor("klik")
