# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://verhaal/zaak2.gd"
## Zaak 2, hoofdstukje 1: Een bladzij per persoon. Woord voor woord naar verhalen/uitgeschreven/klopt-2.md.
## Er staat iets groots onder een zeil op het plein. Bakker zweert dat het een oven is, de meeuwen zweren dat het een orgel is, en ze hebben allebei een blad dat het zegt. Het kind knipt uit wat er echt op
## het blad staat, en voelt aan het zeil.
const WIE := {"hamster": ["hamster@blad", 194, 318, 3], "meeuw1": ["meeuw", 62, 318, 0], "meeuw2": ["meeuw", 34, 304, 0], "meeuw3": ["meeuw", 38, 338, 0], "reiger": ["reiger@kettingsok", 250, 200, 3], "mos": ["luiaard", 198, 232, 2, "ligt"]}
const VEL_MEEUWEN := Vector2(86, 296)

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_telefoon, _het_ding, _bakker, _meeuwen, _drie]
	var van := r.vanaf(delen.size())
	if van == 0: for d: String in Plein2.DELEN + ["lijn"]: for k: String in ["knip/", "zeil/"]: Staat.geef(k + d)      # de zaak begint opnieuw
	if van > 1: await r.begin("praatplein", {}, _plein)
	await r.speel_delen(delen, van)
	_leeft = ""
	await r.klaar()

func _plein() -> void:
	Plein2.zet(r, WIE)
	r.echt.zet_ding("vel_orgel", "klopt", "vel_meeuwen", VEL_MEEUWEN, 1640)
	r.zet_haak(Plein2.VOOR)
	r.vondst("torendeur", _briefje)
	r.vondst("briefje", _briefje)
	r.vondst("reiger", func() -> void: await r.zeg(["reiger_niet_besteld", "niemand_vroeg_iets"]))
	for v: String in ["zeil", "slinger", "wielen", "rode_touw"]: r.vondst(v, func() -> void: await Plein2.wapper(r))

func _briefje() -> void:
	r.wijs("briefje")
	r.hoor("papier", -4.0)
	await r.lees_vel("briefje_toren")
	await r.zeg("dat_was_dinsdag")

# ------------------------------------------------------------------ 1 de telefoon

func _telefoon() -> void:
	r.stap("telefoon")
	await r.begin("telefooncel", {}, func() -> void:
		r.echt.toon("taart", false)
		r.zet_haak(Vector2(74, 54), 0)
		r.vak("raam", Rect2(188, 72, 34, 54)))
	if r.gestopt: return
	await r.pauze(0.4)
	r.bordje("Vrijdag", 1.5, 0.66)
	await r.pauze(1.5)
	await _neem_op(["bakker_aan_de_telefoon"])
	await r.pauze(0.5)
	await _neem_op(["meeuw_er_staat_een_orgel", "meeuw_op_het_plein", "meeuw_en_het_is_van_ons"])
	if r.gestopt: return
	await r.haak_naar(Vector2(186, 134))
	var k := Kijkje.maak("praatplein", func(t: Toneel) -> void:        # door het raampje: een ding, en allemaal eromheen
		for d: String in ["wijzers", "kaartjes"]: t.toon(d, false)
		t.zet_klok(9, 5.0, Versie.KLOK, Versie.KLOK_LAAG)
		t.zet_ding("zeil", Plein2.VEL, "zeil#0", Plein2.C, Plein2.LAAG)
		for id: String in ["hamster", "meeuw1", "meeuw2"]: t.zet_dier(id, WIE[id][0], Platen.van_plek(t.plek, Vector2(WIE[id][1], WIE[id][2])), WIE[id][3]), 112.0)
	k.tot = r.zaak.vlak.end.y
	r.zaak.boven.add_child(k)
	await r.pauze(0.5)
	await r.zeg("een_oven_en_een_orgel")
	await r.pauze(0.7)
	if is_instance_valid(k): k.sluit()
	r.hoor("deur")

func _neem_op(ids: Array) -> void:
	if r.gestopt: return
	_rinkel()
	await r.tik("telefoon", ["hint_hij_rinkelt", func() -> void: await _rinkel()])
	if r.gestopt: return
	r.hoor("hoorn")
	r.echt.schuif("telefoon", Vector2.ZERO)
	await r.pauze(0.35)
	await r.zeg(ids)
	r.hoor("klik")
	r.zaak.praat.stil()

func _rinkel() -> void:
	r.hoor("telefoon", -3.0)
	for i in 18:
		if not r.op_plek() or r._wacht["soort"] != "tik" and i > 2: break
		r.echt.schuif("telefoon", Vector2(sin(i * 2.2) * 2.0, 0))
		await r.pauze(0.045)
	if r.op_plek(): r.echt.schuif("telefoon", Vector2.ZERO)

# ------------------------------------------------------------------ 2 het ding

func _het_ding() -> void:
	r.stap("ding")
	await r.begin("praatplein", {}, _plein)
	if r.gestopt: return
	await r.pauze(0.5)
	await Plein2.wapper(r)
	await r.pauze(0.3)
	r.houding("hamster", "omhoog")
	await r.zeg("bakker_daar_ben_je")
	r.houding("hamster", "")
	for q: Array in [["meeuw1", "meeuw_een_orgel"], ["meeuw2", "meeuw_hier_staat_het"], ["meeuw3", "meeuw_op_ons_blad"]]:
		r.doe(q[0], "krijst", 800)
		await r.zeg(q[1])
	await r.zeg("geen_van_tweeen")

# ------------------------------------------------------------------ 3, 4 en 5 Bakker

func _bakker() -> void:
	r.stap("bakker")
	if r.gestopt: return
	r.echt.dier("hamster").zet_wolk(true)
	r.houding("hamster", "omhoog")
	await r.tik("hamster", [func() -> void:
		r.doe("hamster", "wuif", 900)
		await r.zeg("bakker_daar_ben_je")])
	if r.gestopt: return
	r.echt.dier("hamster").zet_wolk(false)
	r.houding("hamster", "")
	await getuige({"blad": "blad_bakker", "vel": "bakker", "vlug": true, "eerst": ["waar_staat_dat", "wat_op_het_blad_staat"],
		"goed": {"rooster": "rooster_staat_erop"}, "bedacht": {"schoorsteen": "staat_nergens", "deur": "staat_nergens"}, "romp": {"oven": "dat_zegt_het_blad_niet", "brood1": "dat_zegt_het_blad_niet", "brood2": "dat_zegt_het_blad_niet", "brood3": "dat_zegt_het_blad_niet"},
		"hints": ["hint_welk_ding_noemt_het", func() -> void: await _rammel("rooster")],
		"raak": _koud, "kijk": {"zeil": Vector2(118, 216), "slinger": Vector2(118, 216), "wielen": Vector2(118, 216), "rode_touw": Vector2(118, 216)},
		"zoek_hints": ["hint_voel_eens", func() -> void: await Plein2.wapper(r)], "stroken_hints": ["hint_voel_eens", [3, 4]]})
	if r.gestopt: return
	r.stap("bakker_slikt")
	r.echt.dier("hamster").doe("slikt", 1400)
	r.hoor("hap", -4.0)
	await r.pauze(0.9)
	await r.zeg("bakker_het_had_gekund")

func _koud() -> void:
	await r.doek.naar(Doek.WEG, 0.35)
	await Plein2.hand(r, Plein2.C + Vector2(6, -34))
	await Plein2.rilling(r, true)
	await Plein2.haak_erop(r)
	await r.zeg("koud")

# ------------------------------------------------------------------ 6 de drie meeuwen

func _meeuwen() -> void:
	if r.gestopt: return
	r.stap("meeuwen")
	for m in 3: r.echt.dier("meeuw%d" % (m + 1)).zet_wolk(true)
	await r.tik(["vel_orgel", "meeuw1", "meeuw2", "meeuw3"], [func() -> void:
		r.hoor("schuif", -4.0)
		for i in 12:
			if r.op_plek(): r.echt.schuif("vel_orgel", Vector2(sin(i * 1.3) * 3.0, -absf(sin(i * 0.9)) * 4.0))
			await r.pauze(0.05), "meeuw_op_ons_blad"])
	if r.gestopt: return
	for m in 3: r.echt.dier("meeuw%d" % (m + 1)).zet_wolk(false)
	r.echt.weg_ding("vel_orgel")
	await getuige({"blad": "blad_meeuwen", "vel": "meeuwen2",
		"goed": {"toetsen": "dat_staat_op_het_blad", "bel": "dat_staat_op_het_blad"}, "bedacht": {"pijpen": "pijpen_staat_nergens", "bordje": "staat_nergens"}, "romp": {"orgel": "dat_zegt_het_blad_niet", "tranen": "dat_zegt_het_blad_niet"},
		"hints": ["hint_hun_blad", func() -> void: await _rammel("toetsen" if r.versie.heeft("toetsen") else "bel")], "na": ["dat_witte_lijntje"],
		"raak": _hoe_hoog, "bij": ["zeil", "slinger", "wielen", "rode_touw", "dak"], "zoom": 1.25, "kijk": {"zeil": Vector2(126, 176), "slinger": Vector2(126, 176), "wielen": Vector2(126, 176), "rode_touw": Vector2(126, 176), "dak": Vector2(126, 176)},
		"zoek_hints": ["hint_hoe_hoog", func() -> void: await Plein2.wapper(r)], "stroken_hints": ["hint_hoe_hoog", [2, 3]]})
	if r.gestopt: return
	r.stap("korte_pijpen")
	for m in 3: r.houding("meeuw%d" % (m + 1), "sip")
	await r.zeg(["meeuw_dan_zijn_het", "meeuw_korte_pijpen", "meeuw_heel_korte"])
	for m in 3: r.houding("meeuw%d" % (m + 1), "")

## Haak gaat op het zeil staan, en kijkt omhoog naar het dak van het cafe.
func _hoe_hoog() -> void:
	await r.doek.naar(Doek.WEG, 0.35)
	await r.haak_naar(Plein2.OP_HET_ZEIL, 0.6)
	if not r.op_plek(): return
	r.haak.draai(2)
	r.wijs("dak")
	await r.pauze(0.9)
	r.haak.draai(3)
	await r.zeg("hint_hoe_hoog")

# ------------------------------------------------------------------ het haakje: er komen er nog drie

func _drie() -> void:
	if r.gestopt: return
	r.stap("nog_drie")
	await r.haak_naar(Plein2.VOOR)
	r.haak_naar(Plein2.VOOR + Vector2(-28, 2))
	r.echt.loop("hamster", r.px(152, 310))                    # Bakker doet een stap opzij
	for q: Array in [["wolf", "wolf@blad", 300, 366, 234, 350], ["specht", "specht@blad", 304, 352, 190, 346], ["schildpad", "schildpad@tram", 300, 384, 146, 357]]:
		if not r.op_plek(): return
		var d := r.echt.zet_dier(q[0], q[1], r.px(q[2], q[3]), 3)
		d.ga(PackedVector2Array([r.px(q[4], q[5])]))
		r.hoor("stap_steen", -6.0)
		await r.pauze(0.35)
	await r.pauze(1.3)
	for id: String in ["wolf", "specht", "schildpad"]:
		if r.op_plek() and r.echt.dier(id) != null: r.echt.dier(id).zet_wolk(true)
	await r.zeg("nog_drie_bladen")
	await r.pauze(0.7)
