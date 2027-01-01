# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 1, hoofdstukje 5: De klok. Woord voor woord naar verhalen/uitgeschreven/klopt-1.md.
## Om de klepel zit een sok. Het kind past het lange, smalle knipsel op iedereen, leest de laatste verklaring, en zet de burgemeester op zijn blote voet.
const Plein := preload("res://verhaal/plein.gd")
const KLEPEL := Vector2(135, 182)
const Zo := preload("res://verhaal/film.gd")
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	Staat.pak("knipsel/lang")
	var delen: Array[Callable] = [_trap, _sok, _film, _wie, _verklaring, _zin, _tik_stil, _waarom, _wet, _taart, _haakje]
	var van := r.vanaf(delen.size())
	if van in [1, 2]: await _klokkamer()
	if van in [4]: await _plein()
	if van in [5, 6, 7, 8]:
		await _klokkamer()
		if van == 5: await r.leg_versie("reiger")
		if van > 6: _reiger_boven()
	await r.speel_delen(delen, van)
	await r.klaar()

## Twee sporen in het stof. Naar de klok toe: twee gladde vegen, om en om. Van de klok af: een veeg, een vogelpoot, een veeg, een vogelpoot. Niemand zegt er iets over.
class Sporen extends Node2D:
	func _draw() -> void:
		var poot := Platen.plaat("gemeen", "spoor/vogel/0")
		for i in 7:
			var heen := Vector2(188, 296).lerp(Vector2(132, 262), i / 6.0) + Vector2(3, -4) * (1.0 if i % 2 else -1.0)
			_veeg(heen)
			var terug := Vector2(150, 276).lerp(Vector2(214, 314), i / 6.0) + Vector2(3, -4) * (1.0 if i % 2 else -1.0)
			if i % 2: draw_texture_rect(poot.tex, Rect2(terug - Vector2(7, 5), Vector2(14, 10)), false, Color(0.16, 0.14, 0.3, 0.75))
			else: _veeg(terug)
	func _veeg(p: Vector2) -> void:
		draw_set_transform(p, 0.5, Vector2(1.0, 0.45))
		draw_circle(Vector2.ZERO, 5.5, Color(0.16, 0.14, 0.3, 0.42))
		draw_set_transform(Vector2.ZERO)

func _klokkamer() -> void:
	await r.begin("klokkamer", {"avond": true}, func() -> void:
		r.echt.toon("klepel", false)
		r.echt.toon("klepel_sok", true)
		r.echt.beeld("klepel_sok", "klepel_sok#0")
		r.echt.zet_dier("luiaard", "luiaard", r.px(56, 322), 0, "zit")
		var sporen := Sporen.new()
		sporen.z_index = 1
		r.echt.add_child(sporen)
		r.zet_haak(Vector2(214, 322))
		r.vak("klepelvak", Rect2(118, 120, 36, 98))
		r.vak("rivier", Rect2(196, 130, 44, 40))
		r.vondst("rivier", func() -> void: await r.zeg("een_fles"))
		r.vondst("raderen", func() -> void:
			r.echt.grapje("raderen")
			await _bof()
			await r.zeg(["luiaard_mooi_geluid", "waar_de_klepel_hangt"]))
		var duif := [0]
		r.vondst("duif", func() -> void:
			duif[0] += 1
			if duif[0] % 2 == 0:                               # zij was er vannacht toch bij?
				r.echt.beeld("duif", "duif#2")
				await r.zeg("luiaard_zij_slaapt_overal_doorheen")
				if r.op_plek(): r.echt.beeld("duif", "duif#0")
				return
			r.echt.grapje("duif")
			r.hoor("koekoek", -8.0)
			await r.haak_naar(Vector2(30, 318))
			await r.zeg("zeg_dat_ik_er_niet_ben")))

## De klok zwaait een klein stukje: bof.
func _bof() -> void:
	if not r.op_plek(): return
	for n in [1, 0, 2, 0]:
		if not r.op_plek(): return
		r.echt.beeld("klok", "klok#%d" % n)
		r.echt.beeld("klepel_sok", "klepel_sok#%d" % n)
		if n == 1: r.hoor("plof", 1.0)
		await r.pauze(0.22)

# ------------------------------------------------------------------ 1 naar boven

func _trap() -> void:
	r.stap("trap")
	await r.begin("torentrap", {}, func() -> void:
		r.echt.toon("gat", false)
		r.echt.toon("straal", false)
		r.echt.modulate = Color(0.56, 0.58, 0.90)
		r.vak("boven", Rect2(190, 2, 52, 84))
		r.zet_haak(Vector2(150, 322)))
	if r.gestopt: return
	await r.pauze(0.5)
	r.wijs("boven")
	await r.tik("boven", ["hint_de_trap_is_leeg", func() -> void:
		for i in 3:
			r.hoor("tik", -6.0)
			r.echt.deel.strooi("kruimel", Vector2(196 - i * 34, 92 + i * 16), 3, 5.0)
			await r.pauze(0.3)])
	r.hoor("krak")
	await r.haak_naar(Vector2(206, 66))

func _sok() -> void:
	r.stap("sok")
	await _klokkamer()
	if r.gestopt: return
	await r.pauze(0.8)
	r.echt.dier("luiaard").draai(3)
	await r.pauze(0.5)
	r.echt.dier("luiaard").draai(0)
	await r.zeg(["luiaard_het_is_al_gedaan", "luiaard_netjes_wel", "een_sok_dus_toch"])
	r.wijs("klepel_sok")
	await r.tik(["klepel_sok", "klepelvak"], [func() -> void: r.echt.schuif("klepel_sok", Vector2(1, 0))])
	await _bof()
	await r.pauze(0.3)

# ------------------------------------------------------------------ 2 zo was het

func _film() -> void:
	r.stap("film")
	if r.gestopt: return
	await r.haak_naar(Vector2(214, 322))
	r.zaak.bakje.wiebel = 1.2
	await r.zeg("leg_het_neer")
	await r.film(Zo.new(r), ["hint_begin_bij_het_begin"], "daar_springt_het")

# ------------------------------------------------------------------ 3 wie

func _plein() -> void:
	await r.begin("praatplein", {"avond": true}, func() -> void:
		Plein.zet(r, 24.0, ["reiger"])
		r.echt.zet_klok(9, 5.0, Versie.KLOK, Versie.KLOK_LAAG)
		r.echt.zet_dier("geit", "geit@cafe", r.px(92, 250), 0, "kauwt")
		r.echt.zet_dier("bever", "bever", r.px(132, 306), 0, "")
		for m: Array in [["meeuw1", 222, 214, 3], ["meeuw2", 246, 226, 3], ["meeuw3", 40, 316, 0]]: r.echt.zet_dier(m[0], "meeuw", r.px(m[1], m[2]), m[3])
		r.zet_haak(Vector2(178, 334)))

func _wie() -> void:
	r.stap("wie")
	await _plein()
	if r.gestopt: return
	await r.pauze(0.5)
	await r.zeg("lang_en_smal_op_een_sok")
	await r.pas("lang", "reiger", ["hint_pas_het_op_iemand", "hint_wie_draagt_sokken"], func(wie: String) -> void:
		var zin: String = {"geit": "geit_smal_ik", "bever": "bever_te_lang", "meeuw1": "meeuw_waar_ben_ik", "meeuw2": "meeuw_waar_ben_ik", "meeuw3": "meeuw_waar_ben_ik", "haak": "ik_heb_een_staart"}.get(wie, "")
		if zin != "": await r.zeg(zin)
		else: r.hoor("rekt", -10.0), ["geit", "bever", "meeuw3"])
	if r.gestopt: return
	await r.haak_naar(Vector2(150, 262))
	await r.zeg(["op_een_poot_na", "zwijger_reiger"])

# ------------------------------------------------------------------ 4 de verklaring van de burgemeester

func _verklaring() -> void:
	r.stap("verklaring")
	if r.gestopt: return
	r.houding("reiger", "buigtA")
	await r.pauze(0.6)
	r.houding("reiger", "")
	r.echt.zet_ding("vel_reiger", "klopt", "vel", Vector2(170, 206), 2000)
	r.hoor("vel_over", -4.0)
	await r.zeg(["reiger_die_had_ik_al_klaar", "al_klaar_natuurlijk"])
	await r.tik(["vel_reiger", "reiger"], [func() -> void: r.wijs("vel_reiger")])
	if r.gestopt: return
	r.echt.weg_ding("vel_reiger")
	await r.lees_vel("reiger")
	await r.zeg("naar_boven")
	await r.tik(["torendeur", "bogen"], ["naar_boven"])
	r.hoor("deur")
	await _klokkamer()
	await r.pauze(0.4)
	await r.leg_versie("reiger")

func _zin() -> void:
	r.stap("zoeken")
	if r.gestopt: return
	r.vak("klepelvak", Rect2(118, 120, 36, 98))
	await r.zoek("reiger", {"bij": ["klepel", "klepel_sok", "klepelvak"], "doel": "klepelvak", "kijk": {"klepel": KLEPEL, "klepel_sok": KLEPEL, "klepelvak": KLEPEL},
		"hints": ["hint_wat_hangt_er_echt", func() -> void:
			for i in 16:
				if not r.op_plek(): return
				r.echt.schuif("klepel_sok", Vector2(sin(i * 0.9) * 2.0, 0))
				await r.pauze(0.05)], "stroken_hints": ["hint_wat_hangt_er_echt", [5]]})

# ------------------------------------------------------------------ 5 tik, stil

func _reiger_boven() -> void:
	r.echt.zet_dier("reiger", "reiger@kettingsok", r.px(206, 300), 3, "")
	r.vak("pootveren", Rect2(188, 262, 36, 30))

func _tik_stil() -> void:
	r.stap("tik_stil")
	if r.gestopt: return
	await r.pauze(0.9)
	for i in 4:
		if i % 2 == 0: r.hoor("klok_tik", -9.0 + i * 2.0)
		await r.pauze(0.55)
	r.haak_naar(Vector2(96, 330))
	await r.zeg("hoor_je_dat")
	for i in 4:
		if i % 2 == 0: r.hoor("klok_tik", -4.0 + i * 1.5)
		await r.pauze(0.5)
	if not r.op_plek(): return
	_reiger_boven()
	r.doe("luiaard", "kijk", 900)
	await r.pauze(0.7)
	r.houding("reiger", "beledigd")
	await r.zeg("reiger_dat_zeg_je_zo")
	r.houding("reiger", "")
	await r.zeg("er_hangt_wel_iets_aan")
	await r.tik(["pootveren", "reiger"], ["hint_waar_is_de_andere", func() -> void: r.doe("reiger", "sluip", 500)])
	if r.gestopt: return
	await r.pauze(0.5)
	r.houding("reiger", "betraptA")
	r.hoor("klok_tik")
	r.echt.deel.strooi("stof", Vector2(212, 300), 4, 6.0)
	for id: String in ["luiaard", "haak"]: r.doe(id, "schrik", 700)
	await r.pauze(1.3)
	await r.zeg(["reiger_die_wet_is_van_mij", "reiger_ik_woon_naast_de_toren", "reiger_op_mijn_sokken", "waarom_geen_andere", "reiger_er_is_maar_een_paar", "luiaard_niet_gehoord", "reiger_dank_je"])

# ------------------------------------------------------------------ 6 waarom hij liep

func _waarom() -> void:
	r.stap("waarom")
	if r.gestopt: return
	await r.zeg(["waarom_niet_gevlogen", "reiger_probeer_het_maar"])
	if not await r.losse_strook("vloog"):                      # wie het niet wil zien, krijgt het te horen
		await r.zeg("reiger_een_reiger_krast")
		return
	if not r.op_plek(): return
	# Hij vloog weg door de boog: in de film, op papier
	r.versie.zet("praatplein", true)
	Versie.zet(r.versie, {"klok": [12, 20], "dingen": {"zeil": false, "wijzers": false, "kaartjes": false}})
	await r.doek.leg_vel()
	await r.pauze(0.5)
	if not r.op_plek(): return
	var d: Node2D = r.versie.zet_dier("reiger_papier", "reiger@kettingsok", Platen.van_plek(r.versie.plek, Vector2(126, 84)), 0, "vlieg")
	d.zet_schaduw(false)
	d.diep = 900.0
	var licht := r.versie
	var t := r.create_tween()
	t.tween_method(func(g: float) -> void: if is_instance_valid(d): d.position = Vector2(126, 84).lerp(Vector2(250, -40), g), 0.0, 1.0, 0.02 if Hoofd.rust else 1.5)
	await r.pauze(0.25)
	r.hoor("krijs", 3.0)
	r.hoor("scheur", -8.0)
	r.doek.tril = 5.0
	_kraak()
	await r.pauze(0.7)
	if not r.op_plek(): return
	r.doek.tril = 0.0
	var g := licht.zet_dier("geit_papier", "geit@cafe", Platen.van_plek(licht.plek, Vector2(46, 150)), 0, "schrik")      # Geit hangt uit haar raam
	g.zet_schaduw(false)
	for i in 5: r.hoor("klik", -4.0)
	await r.zeg(["geit_wie_krast_daar", "reiger_daarom"])
	await r.doek.haal_vel_weg()

func _kraak() -> void:
	if Hoofd.rust or not r.op_plek(): return
	var l := Label.new()
	l.text = "KRAAAK!"
	l.add_theme_font_override("font", Stijl.LEES_VET)
	l.add_theme_font_size_override("font_size", 44)
	l.add_theme_color_override("font_color", Color("3d2b23"))
	l.add_theme_color_override("font_outline_color", Color("fff3d6"))
	l.add_theme_constant_override("outline_size", 12)
	l.position = Vector2(40, 130)
	l.rotation = -0.12
	l.pivot_offset = Vector2(90, 26)
	r.doek.voor.add_child(l)
	var t := l.create_tween()
	l.scale = Vector2(0.3, 0.3)
	t.tween_property(l, "scale", Vector2(1.1, 1.1), 0.14)
	t.tween_property(l, "scale", Vector2.ONE, 0.1)
	t.tween_interval(1.1)
	t.tween_property(l, "modulate:a", 0.0, 0.3)
	t.tween_callback(l.queue_free)

# ------------------------------------------------------------------ 7 wet 2

func _wet() -> void:
	r.stap("wet")
	if r.gestopt: return
	r.houding("reiger", "")
	for i in 3:
		r.hoor("pen", -3.0)
		r.doe("reiger", "buigt", 700)
		await r.pauze(0.6)
	await r.lees_vel("wet_2")
	await r.zeg(["luiaard_dat_doe_ik_wel", "om_twaalf_uur_beginnen"])

# ------------------------------------------------------------------ 8 de taart

func _taart() -> void:
	r.stap("taart")
	await _plein()
	if r.gestopt: return
	r.echt.zet_klok(9, 14.0, Versie.KLOK, Versie.KLOK_LAAG)
	r.echt.zet_ding("taart", "gemeen", "tas/taart", Vector2(44, 200), 1352)
	r.echt.dier("reiger").houding = "betraptA"
	r.zaak.bakje.weg("lang")
	r.zaak.zet_bakje()
	await r.pauze(0.6)
	await r.zeg("geit_slotje_lekker")
	r.hoor("hap")
	await r.zeg("bever_acht_stukken")
	for id: String in ["geit", "bever", "meeuw1", "meeuw2", "meeuw3"]:
		r.doe(id, "juich" if id != "geit" else "blij", 900)
		await r.pauze(0.15)
	r.hoor("hap")
	await r.pauze(0.6)
	r.houding("reiger", "")
	await r.zeg("reiger_koud")
	await r.doek.kijk_op(Versie.KLOK, 2.0, 0.5, 0.8)
	r.hoor("klok_tik")
	if r.op_plek(): r.echt.klok.minuut = 15.0
	await r.doek.kijk_op(Vector2.INF, 1.0, 0.5, 0.6)
	r.houding("meeuw1", "sip")                                 # een meeuw duikt toch, uit gewoonte
	await r.pauze(1.4)
	r.houding("meeuw1", "")
	for i in 6:
		r.hoor("noot_%d" % (1 + i % 2), -7.0)
		await r.pauze(0.24)
	await r.haak_naar(Plein.VOOR)
	r.houding("haak", "haakjes")
	await r.zeg("ik_wist_het")
	await r.pauze(0.9)
	await r.zeg("ik_wist_het_niet")
	r.houding("haak", "")

# ------------------------------------------------------------------ het haakje naar zaak 2

func _haakje() -> void:
	r.stap("haakje")
	if r.gestopt: return
	for i in 4:
		r.hoor("krak", -8.0)
		await r.pauze(0.3)
	if not r.op_plek(): return
	r.echt.toon("zeil", true)
	r.echt.deel.strooi("stof", Vector2(160, 236), 14, 50.0)
	r.hoor("plof")
	await r.pauze(0.9)
	r.echt.grapje("zeil")
	r.hoor("ting")
	await r.pauze(0.7)
	await r.haak_naar(Vector2(96, 300))
	await r.zeg("dat_stond_er_niet")
	await r.pauze(0.8)
