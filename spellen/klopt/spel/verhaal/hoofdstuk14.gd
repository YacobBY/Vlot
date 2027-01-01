# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 3, hoofdstukje 4: De schuur. Woord voor woord naar verhalen/uitgeschreven/klopt-3.md.
## Schildpad verzwijgt niets: in haar versie is nergens wit, en haar voeten zijn droog. Ze denkt dat er een feest was waar ze niet voor gevraagd is. En ze is de draad kwijt, al elf jaar.
const Remise := preload("res://verhaal/remise.gd")
var r: Regie
var _versie := false

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_sleutel, _in_de_schuur, _dienstboek, _geen_wit, _zin_zeven, _de_draad, _zeven_uur]
	var van := r.vanaf(delen.size())
	if van == 3: van = 2                                       # de versie hoort bij het boek
	if van in [2, 4, 5]: await r.begin("remise", {}, _remise.bind(true))
	await r.speel_delen(delen, van)
	await r.klaar()

# ------------------------------------------------------------------ 1 de sleutel

func _sleutel() -> void:
	r.stap("sleutel")
	await r.begin("schuur", {}, func() -> void:
		r.echt.zet_dier("schildpad", "schildpad@tram", r.px(-26, 334), 0)
		r.vak("deur", Rect2(50, 56, 170, 206))
		r.zet_haak(Vector2(96, 330), 0))
	if r.gestopt: return
	await r.pauze(0.5)
	r.hoor("stap_steen", -6.0)
	await r.echt.loop("schildpad", [r.px(120, 340), r.px(206, 306)])
	if not r.op_plek(): return
	r.hoor("klonk", -4.0)                                      # de emmer omhoog, en daar ligt hij
	r.echt.beeld("emmer", "emmer#1")
	r.echt.toon("sleutel")
	r.echt.beeld("sleutel", "sleutel#0")
	r.wijs("sleutel")
	await r.pauze(1.0)
	if not r.op_plek(): return
	r.echt.toon("sleutel", false)
	await r.echt.loop("schildpad", r.px(158, 288))
	r.hoor("klik")
	if r.op_plek(): r.echt.toon("slot", false)
	await r.pauze(0.5)
	await r.echt.loop("schildpad", r.px(202, 302))
	if not r.op_plek(): return
	r.echt.beeld("emmer", "emmer#0")                            # de sleutel terug, de emmer erop
	r.hoor("klonk", -6.0)
	r.echt.dier("schildpad").draai(3)
	await r.zeg("schildpad_goedenavond")
	await r.tik("deur", [func() -> void:
		r.hoor("piept", -4.0)
		r.echt.deel.strooi("stof", Vector2(135, 250), 5, 40.0)
		await r.pauze(0.7)])
	r.hoor("deur")
	r.hoor("piept", -6.0)

# ------------------------------------------------------------------ 2 de remise

func _remise(binnen: bool) -> void:
	Remise.zet(r)
	if binnen: Remise.in_de_tram(r)
	else: r.echt.zet_dier("schildpad", "schildpad@tram", r.px(222, 318), 3)
	r.zet_haak(Vector2(70, 330), 0)
	r.vondst("bel", func() -> void:
		r.hoor("ting")
		await r.zeg("schildpad_die_doet_het_nog"))
	r.vondst("spin", func() -> void:
		r.hoor("plop", -10.0)
		await r.zeg("zij_heeft_wel_een_draad"))
	r.echt.zet_ding("kaartjesrol", "klopt_tram", "kaartjesrol", Vector2(178, 198), 1400)
	r.vondst("kaartjesrol", func() -> void: await r.zeg("schildpad_zodra_er_een_rit_is"))
	r.echt.zet_ding("boek", "klopt_tram", "boek", Vector2(36, 214), 1400)
	r.vondst("boek", _oud_boek)

func _oud_boek() -> void:
	r.hoor("papier")
	await r.lees_vel("dienstboek_oud")
	await r.zeg("schildpad_dat_hoort_zo")

func _in_de_schuur() -> void:
	r.stap("remise")
	await r.begin("remise", {}, _remise.bind(false))
	if r.gestopt: return
	await r.pauze(0.8)
	r.wijs("lampen")
	await r.zeg("lampen_ik_zei_het")
	await r.echt.loop("schildpad", r.px(196, 306))
	if not r.op_plek(): return
	r.hoor("stap_hout")
	Remise.in_de_tram(r)
	await r.pauze(0.6)
	r.hoor("ritsel", -8.0)                                     # ze poetst een lamp met haar mouw
	r.echt.deel.strooi("ster", Vector2(105, 232), 6, 12.0)
	await r.pauze(0.7)
	r.hoor("ting")
	r.wijs("bel")
	await r.pauze(1.4)
	await r.zeg("schildpad_vertrekt_niet")
	await r.pauze(0.6)

# ------------------------------------------------------------------ 3 het dienstboek

func _dienstboek() -> void:
	if r.gestopt: return
	r.stap("dienstboek")
	r.hoor("schuif")
	for i in 8:
		if r.op_plek(): r.echt.schuif("boek", Vector2(i * 4.0, i * 9.0))
		await r.pauze(0.035)
	await r.zeg("schildpad_gisteren_lezen")
	await r.tik("boek", [func() -> void:
		r.hoor("papier", -4.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("boek", Vector2(28 + sin(i * 2.0) * 2.0, 63))
			await r.pauze(0.05)])
	if r.gestopt: return
	await r.lees_vel("dienstboek_1")
	await r.in_versie("dienstboek_2")
	if r.op_plek(): r.echt.schuif("boek", Vector2.ZERO)

## Haak zoekt de hele versie door. Er is geen wit.
func _geen_wit() -> void:
	if r.gestopt: return
	r.stap("geen_wit")
	r.zaak.praat.stil()
	r.haak_naar(Vector2(40, 330))
	await _wandel()
	for p: Vector2 in [Vector2(60, 250), Vector2(128, 216), Vector2(206, 178), Vector2(232, 250), Vector2(120, 300)]:
		if r.gestopt: return
		await r.haak_naar(p, 0.45)
		r.doe("haak", "kijk", 400)
		await r.pauze(0.35)
	await r.zeg("geen_wit")
	await r.pauze(0.5)
	await r.zeg("en_droge_voeten")
	await r.pauze(0.5)
	if r.op_plek(): await r.doek.haal_vel_weg(0.9)

## Zij loopt door de straat. Alle deuren staan open, en er is niemand.
func _wandel() -> void:
	var v := r.versie
	if not r.op_plek(): return
	r.hoor("stap_steen", -6.0)
	for p: Vector2 in [Vector2(70, 292), Vector2(122, 262), Vector2(176, 236), Vector2(226, 212)]:
		if not r.op_plek() or v.dier("schildpad") == null: return
		await v.loop("schildpad", Platen.van_plek(v.plek, p))
		if v.dier("schildpad") != null: v.dier("schildpad").doe("kijk", 500)
		await r.pauze(0.4)
	# heel ver weg, boven de daken, een paar slingers en een lampion: zo stelt zij het zich voor
	r.hoor("noot_1", -16.0)
	v.deel.strooi("noot", Vector2(168, 44), 3, 20.0)
	await r.pauze(0.5)

# ------------------------------------------------------------------ 4 zin 7

func _zin_zeven() -> void:
	if r.gestopt: return
	r.stap("zin_zeven")
	await r.haak_naar(Vector2(96, 320))
	await r.pauze(1.3)                                         # ze kijkt het kind aan. Ze vraagt niets
	await r.zeg("er_was_g")
	r.hoor("klapper", -6.0)
	await r.zeg("ik_zei_niets")
	await r.pauze(0.5)
	r.houding("schildpad", "zit_pet")
	await r.zeg("schildpad_dat_geeft_niet")
	r.houding("schildpad", "zit")

# ------------------------------------------------------------------ 5 de draad

func _de_draad() -> void:
	if r.gestopt: return
	r.stap("de_draad")
	await r.tik(["haken"] + range(5).map(func(i: int) -> String: return "haak%d" % i), ["hint_boven_de_tram", func() -> void:
		r.hoor("piept", -6.0)
		for i in 10:
			if r.op_plek(): r.echt.schuif("haak1", Vector2(sin(i * 1.2) * 2.0, 0))
			await r.pauze(0.06)])
	if r.gestopt: return
	await r.doek.kijk_op(Vector2(146, 90), 1.6, 0.5, 0.7)
	r.haak_naar(Vector2(190, 120))
	await r.zeg(["schildpad_de_draad_kwijt", "dat_zeg_je_zo", "schildpad_die_draad"])
	for i in 5:                                              # Haak kijkt naar de haken
		r.hoor("tik", -10.0)
		if r.op_plek(): r.echt.deel.strooi("ster", Remise.HAKEN[i] + Vector2(0, 12), 1, 2.0)
		await r.pauze(0.16)
	await r.zeg("deze_keer_niet")
	await r.doek.kijk_op()

# ------------------------------------------------------------------ 6 zeven uur, en het haakje

func _zeven_uur() -> void:
	if r.gestopt: return
	r.stap("zeven_uur")
	await r.begin("schuur", {"avond": true}, func() -> void:
		r.echt.zet_dier("schildpad", "schildpad@zonderpet" if Platen.heeft("dieren", "schildpad@zonderpet/rust/0") else "schildpad@tram", r.px(180, 300), 3)
		r.zet_haak(Vector2(90, 330), 0))
	if r.gestopt: return
	r.hoor("klik", -4.0)
	await r.pauze(0.7)
	await r.echt.loop("schildpad", r.px(206, 306))
	if r.op_plek(): r.echt.beeld("emmer", "emmer#1")
	r.hoor("klonk", -6.0)
	await r.pauze(0.5)
	if r.op_plek(): r.echt.beeld("emmer", "emmer#0")
	r.hoor("klonk", -8.0)
	await r.echt.loop("schildpad", [r.px(120, 344), r.px(-30, 338)])
	await r.pauze(0.6)
	r.echt.haal_weg("schildpad")
	await r.zeg("een_draad_loopt_niet_weg")
	await r.haak_naar(Vector2(160, 320))
	await r.zeg(["overdag", "dan_is_het_een_klus", "vannacht_dus"])
	await r.pauze(0.7)
