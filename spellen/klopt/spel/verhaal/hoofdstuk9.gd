# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://verhaal/zaak2.gd"
## Zaak 2, hoofdstukje 4: De laatste bladzij. Woord voor woord naar verhalen/uitgeschreven/klopt-2.md.
## Vijf getuigen, en niemand zei iets over het witte lijntje. Het is een snoer, de stekker ligt eruit, en in het stof staat wie erover viel. Luiaard liegt niet: hij zegt erbij wat hij niet weet.
const WIE := {"wolf": ["wolf", 28, 252, 0, "breit"], "hamster": ["hamster", 16, 292, 0], "specht": ["specht", 46, 306, 0], "schildpad": ["schildpad@tram", 78, 318, 0], "bever": ["bever", 114, 322, 0], "reiger": ["reiger@kettingsok", 250, 200, 3]}
const LUI := Vector2(174, 314)
const HAAK := Vector2(146, 346)
const LANTAARN := Vector2(176, 158)
const Acht := preload("res://verhaal/hoofdstuk8.gd")

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_witte_lijn, _stekker, _sporen, _luiaard, _zesde_blad, _want_dan]
	var van := r.vanaf(delen.size())
	for d: String in Plein2.DELEN: for k: String in ["knip/", "zeil/"]: Staat.pak(k + d)
	if van == 0: Staat.geef("zeil/lijn")
	else: for k: String in ["knip/", "zeil/"]: Staat.pak(k + "lijn")
	await r.begin("praatplein", {}, _plein.bind(van))
	await r.speel_delen(delen, van)
	_leeft = ""
	await r.klaar()

func _plein(van: int) -> void:
	Plein2.zet(r, WIE, 13, 10.0)
	Plein2.tekening(r)
	Acht.leg_bladen_neer(r, Bladen.GOED + (["zes"] if van > 4 else []))
	r.echt.zet_dier("luiaard", "luiaard", r.px(LUI.x, LUI.y), 3 if van > 2 else 2, "ligt" if van < 5 else "zit")
	r.vak("lijnplek", Rect2(150, 160, 40, 116))
	if van > 0: _snoer(true)
	if van > 1: _spoor()
	r.zet_haak(HAAK)
	_vondsten(van)

func _vondsten(van: int) -> void:
	r.vondst("reiger", func() -> void: await r.zeg("reiger_niet_besteld"))
	r.vondst("bever", func() -> void: await r.zeg("bever_die_wil_ik_hebben"))
	for v: String in ["zeil", "wielen", "rode_touw"]: r.vondst(v, func() -> void:
		await Plein2.rilling(r, true)
		await r.zeg("hij_is_koud"))
	if van < 3: r.vondst("luiaard", func() -> void:            # het hoopje mos ritselt een beetje
		r.hoor("ritsel", -4.0)
		r.echt.deel.strooi("blad", LUI + Vector2(0, -20), 3, 16.0)
		await r.pauze(0.4))

# ------------------------------------------------------------------ 1 de witte lijn

func _witte_lijn() -> void:
	r.stap("witte_lijn")
	await r.pauze(0.5)
	if r.zaak.bakje.heeft("lijn"):
		r.zaak.bakje.wiebel = 1.2
		await r.zeg("niemand_zegt_er_iets_over")
	else:                                                    # het lijntje zit er nog in: de versie van Bakker komt nog eens over het plein
		await r.leg_versie("bakker")
		r.wijs("lijn")
		await r.zeg("niemand_zegt_er_iets_over")
		await r.knip("lijn", [func() -> void:
			r.hoor("knip", -4.0)
			r.wijs("lijn")
			await r.pauze(0.5)])
		Staat.pak("knip/lijn")
		await r.zeg("die_neem_ik_mee")
		if r.op_plek(): await r.doek.haal_vel_weg()
	if r.gestopt: return
	await r.leg(["lijn"], "lijnplek", ["hint_naar_de_lantaarn", func() -> void:
		r.hoor("blaadjes", -4.0)
		r.echt.deel.strooi("blad", Vector2(170, 176), 5, 14.0)
		await r.pauze(0.6)], _past)
	Staat.pak("zeil/lijn")

## Waar het knipsel ligt waait het stof weg. Eronder ligt een snoer.
func _past(_id: String, p: Vector2) -> void:
	if not r.op_plek(): return
	var k := Toneel.knipsel(Platen.plaat(Plein2.VEL, "snoer"))
	var s := Sprite2D.new()
	s.texture = k.tex
	var plek := r.echt.px("zeil") + k.schuif + k.maat() * 0.5
	s.position = p
	r.doek.voor.add_child(s)
	r.hoor("past")
	if not Hoofd.rust:
		var t := r.create_tween()
		t.tween_property(s, "position", plek, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_interval(0.5)
		await t.finished
	if not r.op_plek(): return
	r.hoor("windvlaag")
	r.echt.deel.strooi("blad", Vector2(166, 200), 14, 40.0)
	r.echt.deel.strooi("stof", Vector2(172, 230), 14, 40.0)
	_snoer(false)
	if Hoofd.rust: s.queue_free()
	else:
		var t := r.create_tween()
		t.tween_property(s, "modulate:a", 0.0, 0.6)
		t.tween_callback(s.queue_free)
	await r.pauze(0.9)

func _snoer(meteen: bool) -> void:
	var e := r.echt
	if e.dingen.has("stof"):
		var st: Sprite2D = e.dingen["stof"]["s"]
		if meteen or Hoofd.rust: e.weg_ding("stof")
		else: r.create_tween().tween_property(st, "modulate:a", 0.0, 0.5)
	e.zet_ding("snoer", Plein2.VEL, "snoer", Plein2.C, 1200)
	e.zet_ding("stopcontact", Plein2.VEL, "stopcontact", Plein2.STOPCONTACT, 1090)
	e.zet_ding("stekker", Plein2.VEL, "stekker", Plein2.STEKKER, 1201)
	r.vak("lantaarn", Rect2(166, 140, 24, 20))

# ------------------------------------------------------------------ 2 de stekker

func _stekker() -> void:
	if r.gestopt: return
	r.stap("stekker")
	r.doek.kijk_op(Vector2(172, 186), 2.2, 0.5, 0.8)
	r.haak_naar(Vector2(206, 196))
	r.wijs("snoer")
	await r.tik(["stekker"], [func() -> void:
		r.hoor("tinkel", -6.0)
		r.echt.deel.strooi("ster", Plein2.STEKKER, 4, 8.0)
		await r.pauze(0.5)])
	if r.gestopt: return
	await r.zeg("eruit")
	await r.tik(["stopcontact", "lantaarn"], [func() -> void:
		r.hoor("glinster", -6.0)
		r.echt.deel.strooi("ster", Plein2.STOPCONTACT, 4, 8.0)
		await r.pauze(0.5)])
	if r.gestopt: return
	await r.lees_vel("bordje_stroom")
	await r.zeg("kortste_uitleg")
	await r.doek.kijk_op()

# ------------------------------------------------------------------ 3 de sporen

func _spoor() -> void:
	r.echt.zet_ding("sleepspoor", Plein2.VEL, "sleepspoor", Plein2.C + Vector2(78, -18), 3)
	r.echt.zet_ding("afdruk", Plein2.VEL, "afdruk", Plein2.C + Vector2(80, -30), 4)
	r.echt.zet_ding("spoor_sok", Plein2.VEL, "spoor_sok", Plein2.C + Vector2(52, -54), 5)
	for d: String in ["sleepspoor", "afdruk", "spoor_sok"]: r.vak(d, r.echt.vlak_van(d).grow(-5.0))      # een spoor is half doorzichtig: daar tik je zo doorheen

func _sporen() -> void:
	if r.gestopt: return
	r.stap("sporen")
	r.hoor("windvlaag", -6.0)
	r.echt.deel.strooi("stof", Vector2(186, 226), 18, 50.0)
	_spoor()
	if not Hoofd.rust: for d: String in ["sleepspoor", "afdruk", "spoor_sok"]:
		var s: Sprite2D = r.echt.dingen[d]["s"]
		s.modulate.a = 0.0
		r.create_tween().tween_property(s, "modulate:a", 1.0, 0.7)
	r.haak_naar(Vector2(140, 300))
	r.doek.kijk_op(Vector2(182, 240), 1.6, 0.5, 0.7)
	await r.pauze(0.9)
	var gehad := {}
	while not r.gestopt:
		var wie := await r.tik(["afdruk", "sleepspoor", "spoor_sok"] if not gehad.has("sok") else ["afdruk", "sleepspoor"], ["hint_twee_sporen", func() -> void:
			r.wijs("afdruk")
			r.hoor("stap_steen", -4.0)
			await r.pauze(0.5)])
		if r.gestopt: return
		if wie == "spoor_sok":
			gehad["sok"] = true
			await r.zeg(["klauw_sok", "reiger_netjes_overheen"])
			continue
		r.wijs("afdruk")
		await r.zeg("hier_is_iemand_gevallen")
		break
	# het sleepspoor wijst de weg: aan het eind ligt een hoopje mos
	await r.doek.kijk_op(LUI + Vector2(0, -14), 1.6, 0.5, 0.9)
	await r.tik("luiaard", [func() -> void:
		r.hoor("schuif", -6.0)
		r.doe("luiaard", "ligt_praat", 700)                    # een arm omhoog, en weer neer
		r.echt.deel.strooi("blad", LUI + Vector2(0, -16), 2, 14.0)
		await r.pauze(0.8), "hint_twee_sporen"])

# ------------------------------------------------------------------ 3 Luiaard

func _luiaard() -> void:
	if r.gestopt: return
	r.stap("luiaard")
	r.vondsten.erase("luiaard")
	r.haak_naar(Vector2(112, 346))
	r.hoor("gaap", -6.0)
	r.echt.dier("luiaard").draai(3)
	await r.doek.kijk_op()
	await r.zeg(["luiaard_net_onderweg", "sinds_wanneer", "luiaard_dinsdag"])
	await r.zeg("luiaard_opgeschreven")
	r.hoor("papier")
	await r.lees_vel("luiaard2")
	await r.in_versie("luiaard2b", func() -> void: r.versie.zet_dier("luiaard", "luiaard", r.px(139, 178), 3, "lig"))
	if r.gestopt: return
	r.stap("dinsdag")
	r.zaak.praat.stil()
	await _dinsdag()
	if r.gestopt: return
	r.wijs("lijn")
	await r.zeg("wit_daar")
	await r.pauze(1.0)
	await r.zeg("laat_maar")
	var witte := ["wit1", "wit2", "wit3", "wit4", "wit5"]
	var w := await r.tik(witte, [func() -> void:
		r.hoor("blaadjes", -4.0)
		r.wijs("wit2")
		await r.pauze(0.6), "wit_daar"])
	if r.gestopt: return
	var p: Vector2 = r.versie.gaten[w]["s"].position                # er past precies een blad in
	r.versie.haal_gat(w)
	r.versie.zet_ding("gevuld", Plein2.VEL, "blad", p, 3000)
	r.hoor("past")
	r.versie.deel.strooi("ster", p, 10, 22.0)
	await r.pauze(0.6)
	await r.zeg(["komen_aanwaaien", "dat_scheurt_niet"])
	_leeft = ""
	if r.op_plek(): await r.doek.haal_vel_weg(0.9)

## Zo ging het op dinsdag, zoals hij het vertelt.
func _dinsdag() -> void:
	var v := r.versie
	if Hoofd.rust or not r.op_plek():
		for i in 5: if r.op_plek(): _wit(i, Vector2([38, 88, 150, 206, 240][i], [66, 36, 30, 56, 98][i]))
		return
	_leeft = "dinsdag"
	_gloei()
	var lui: Node2D = v.dier("luiaard")
	r.hoor("rommel")                                           # hij rolt de deur uit, de laatste tree af
	for i in 16:
		if not r.op_plek(): return
		lui.position = Vector2(139, 178).lerp(Vector2(158, 204), i / 15.0) - Vector2(0, absf(sin(i * 0.8)) * 3.0)
		await r.pauze(0.05)
	r.hoor("plof", -4.0)
	lui.zet_neer(r.px(158, 204))
	lui.houding = "ligt"
	await r.pauze(1.0)
	lui.houding = "zit"
	await r.pauze(0.7)
	lui.houding = ""
	for i in 5:                                               # onder de rand van het zeil schuiven bladen uit, op een stapeltje
		if not r.op_plek(): return
		v.zet_ding("uit%d" % i, Plein2.VEL, "blad", Vector2(88 + i * 2, 292 - i * 3), 1560 + i)
		for n in 5:
			if r.op_plek(): v.schuif("uit%d" % i, Vector2(10, -12) * (1.0 - n / 4.0))
			await r.pauze(0.03)
		r.hoor("schuif", -8.0)
		await r.pauze(0.16)
	await v.loop("luiaard", r.px(192, 222))
	if not r.op_plek(): return
	r.hoor("zwiep", -4.0)                                      # zijn voet blijft haken, en hij valt, zo langzaam dat een meeuw intussen overvliegt
	r.wijs("lijn")
	lui.houding = "schrik"
	var m := v.zet_dier("vogel", "meeuw", r.px(-20, 70), 0, "vlieg")
	m.zet_schaduw(false)
	r.hoor("meeuw", -6.0)
	for i in 40:
		if not r.op_plek(): return
		m.position = Vector2(-20 + i * 8, 66 + sin(i * 0.3) * 5.0)
		if i == 18: lui.houding = "zit"
		if i == 30: lui.houding = "ligt"
		await r.pauze(0.06)
	v.haal_weg("vogel")
	r.hoor("plof")
	v.deel.strooi("stof", Vector2(192, 222), 10, 26.0)
	_leeft = ""                                                # het zoemen houdt op
	r.hoor("poef", -4.0)
	await r.pauze(0.5)
	if not r.op_plek(): return
	v.zet_ding("half", Plein2.VEL, "blad_zes", Vector2(176, 236), 1290)
	r.hoor("schuif", -6.0)
	await r.pauze(0.6)
	r.hoor("windvlaag")                                        # en de andere waaien weg: hij zag niet waarheen
	for i in 5:
		v.weg_ding("uit%d" % i)
		_wit(i, Vector2(88 + i * 2, 292 - i * 3))
	for n in 34:
		if not r.op_plek(): return
		for i in 5:
			var g := smoothstep(0.0, 1.0, clampf(n / 26.0 - i * 0.05, 0.0, 1.0))
			var s: Sprite2D = v.gaten["wit%d" % (i + 1)]["s"]
			s.position = Vector2(88 + i * 2, 292 - i * 3).lerp(Vector2([38, 88, 150, 206, 240][i], [66, 36, 30, 56, 98][i]), g) + Vector2(sin(n * 0.4 + i) * 6.0 * (1.0 - g), -sin(g * PI) * 20.0)
			s.rotation = sin(n * 0.25 + i) * 0.5 * (1.0 - g)
		await r.pauze(0.045)
	for i in 14:                                              # Luiaard begint te schuiven, naar de cel
		if not r.op_plek(): return
		if i % 4 == 0: r.hoor("schuif", -12.0)
		lui.position += Vector2(-0.4, 1.0)
		await r.pauze(0.08)

func _wit(i: int, p: Vector2) -> void: r.versie.zet_gat("wit%d" % (i + 1), {"vel": Plein2.VEL, "plaat": "blad", "px": [p.x, p.y], "laag": 3000})

## Het zeil gloeit, en er komen tikjes en een zoem uit.
func _gloei() -> void:
	var i := 0
	while _leeft == "dinsdag" and r.op_plek():
		i += 1
		if r.versie.dingen.has("zeil"): r.versie.dingen["zeil"]["s"].modulate = Color(1.18 + 0.1 * sin(i * 0.5), 1.04, 0.82)
		if i % 3 == 0: r.hoor("tik", -14.0)
		if i % 9 == 0: r.hoor("brom", -14.0)
		if i % 4 == 0: r.versie.deel.strooi("stof", Vector2(160, 232), 1, 6.0)
		await r.get_tree().create_timer(0.12).timeout
	if r.op_plek() and r.versie.dingen.has("zeil"): r.versie.dingen["zeil"]["s"].modulate = Color.WHITE

# ------------------------------------------------------------------ 4 het zesde blad

func _zesde_blad() -> void:
	if r.gestopt: return
	r.stap("zesde_blad")
	r.doek.kijk_op(LUI + Vector2(0, -18), 1.8, 0.5, 0.8)
	var lui := r.echt.dier("luiaard")
	r.hoor("gaap", -6.0)                                       # hij rolt om. Dat duurt even
	for h: String in ["ligt", "lig", "lig", "zit"]:
		if not r.op_plek(): return
		r.houding("luiaard", h)
		lui.draai(3)
		r.hoor("schuif", -12.0)
		await r.pauze(0.65)
	r.echt.zet_ding("blad_zes", Plein2.VEL, "blad_zes", LUI + Vector2(1, -18), 1700)
	r.echt.dingen["blad_zes"]["s"].rotation = -0.06
	r.wijs("blad_zes")
	await r.zeg("luiaard_wil_er_niet_af")
	await r.tik("blad_zes", [func() -> void:
		r.hoor("ritsel", -4.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("blad_zes", Vector2(sin(i * 2.0) * 1.5, 0))
			await r.pauze(0.05), "luiaard_wil_er_niet_af"])
	if r.gestopt: return
	r.hoor("rekt")
	for i in 6:
		if r.op_plek(): r.echt.schuif("blad_zes", Vector2(-i, -i * 1.5))
		await r.pauze(0.06)
	r.hoor("plop_los")
	r.doe("luiaard", "schrik", 500)
	r.echt.weg_ding("blad_zes")
	await r.lees_vel("blad_zes")
	await r.zeg(["want_dan_wat", "luiaard_ik_lag_erop"])
	if r.gestopt: return
	r.vondst("luiaard", _buik)
	r.vak("rugzak", Rect2(LUI.x + 8, LUI.y - 40, 18, 26))
	r.vondst("rugzak", func() -> void: await r.zeg("luiaard_die_van_vrijdag"))
	await r.doek.kijk_op()
	r.zaak.bakje.erbij("blad_zes", Platen.plaat(Plein2.VEL, "blad_zes"))
	r.zaak.zet_bakje()
	r.hoor("tas_in")
	await r.leg(["blad_zes"], "steen", ["hint_steen_zonder_blad", func() -> void:
		r.hoor("tik")
		for i in 8:
			if r.op_plek(): r.echt.schuif("steen", Vector2(sin(i * 2.0) * 2.0, 0))
			await r.pauze(0.05)], func(_id: String, _p: Vector2) -> void:
		r.hoor("past")
		Acht.leg_bladen_neer(r, Bladen.GOED + ["zes"])
		r.echt.deel.strooi("ster", r.echt.px("steen"), 10, 20.0)
		await r.pauze(0.5))

func _buik() -> void:
	var b := Buik.maak("Zet hem nooit uit, want dan")
	r.zaak.boven.add_child(b)
	await r.zeg("luiaard_ondersteboven")
	while is_instance_valid(b) and r.op_plek(): await r.get_tree().process_frame

# ------------------------------------------------------------------ nog eens aan de slinger, en het haakje

func _want_dan() -> void:
	if r.gestopt: return
	r.stap("nog_eens_draaien")
	await r.tik("slinger", [func() -> void:
		r.hoor("piept", -4.0)
		for n in [1, 2, 3, 2, 1, 0]:
			if r.op_plek(): r.echt.wissel("slinger", "slinger#%d" % n)
			await r.pauze(0.09)])
	if r.gestopt: return
	for n in 8:
		if not r.op_plek(): return
		r.echt.wissel("slinger", "slinger#%d" % ((n + 1) % 4))
		if n % 2 == 0: r.hoor("ratel", -6.0)
		await r.pauze(0.09)
	await r.lees_vel("strook_verder")
	r.stap("hij_staat_uit")
	await r.haak_naar(Vector2(206, 196))
	r.doek.kijk_op(Vector2(176, 180), 1.7, 0.5, 0.8)
	r.wijs("stekker")
	await r.zeg("hij_staat_uit")
	await r.doek.kijk_op()
	for k in [0, 1, 2, 3]:                                     # hij kijkt naar de daken, de toren, de lucht. Alles is gewoon
		if r.op_plek() and r.haak != null: r.haak.draai(k)
		await r.pauze(0.4)
	await r.zeg("ik_wil_weten_wat_er_dan")
	await r.pauze(0.7)
