# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://verhaal/zaak2.gd"
## Zaak 2, hoofdstukje 5: Aan. Woord voor woord naar verhalen/uitgeschreven/klopt-2.md.
## De stekker gaat erin, de zin komt af, en het zeil valt. Wat eronder staat heeft voor iedereen in Praatum een uitleg; voor Schildpad is er alleen een kop.
const WIE := {"wolf": ["wolf", 28, 252, 0, "breit"], "hamster": ["hamster", 14, 294, 0], "specht": ["specht", 36, 312, 0], "schildpad": ["schildpad@tram", 62, 332, 0], "bever": ["bever", 176, 316, 3],
	"reiger": ["reiger@kettingsok", 250, 200, 3], "luiaard": ["luiaard", 196, 346, 3, "ligt"], "geit": ["geit@cafe", 244, 334, 3], "meeuw1": ["meeuw", 222, 214, 3], "meeuw2": ["meeuw", 240, 222, 3], "meeuw3": ["meeuw", 256, 213, 3]}
const HAAK := Vector2(118, 346)

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_erin, _hoe_het_afloopt, _het_zeil, _praatum, _voor_iedereen, _typen, _avond]
	var van := r.vanaf(delen.size())
	for d: String in Plein2.DELEN + ["lijn"]: for k: String in ["knip/", "zeil/"]: Staat.pak(k + d)
	if van < 6: await r.begin("praatplein", {}, _plein.bind(van))
	await r.speel_delen(delen, van)
	_leeft = ""
	await r.klaar()

func _plein(van: int) -> void:
	Plein2.zet(r, WIE, 14, 0.0)
	r.echt.weg_ding("stof")
	r.echt.zet_ding("snoer", Plein2.VEL, "snoer", Plein2.C, 1200)
	r.echt.zet_ding("stopcontact", Plein2.VEL, "stopcontact", Plein2.STOPCONTACT, 1090)
	for m in 3: r.echt.dier("meeuw%d" % (m + 1)).zet_schaduw(false)      # op de telefooncel
	for m in 3: r.echt.dier("meeuw%d" % (m + 1)).z_index = 3900
	for d in Plein2.DELEN:                                     # waar elk onderdeel zit: op de tekening, en straks op de machine zelf
		var q := Platen.plaat(Plein2.VEL, "i_" + d)
		r.vak(d, Rect2(Plein2.C + q.schuif, q.maat()))
	if van < 3: Plein2.tekening(r)
	else: _machine()
	if van == 0: r.echt.zet_ding("stekker", Plein2.VEL, "stekker", Plein2.STEKKER, 1201)
	else:
		r.echt.zet_ding("stekker", Plein2.VEL, "stekker_in", Plein2.STOPCONTACT, 1091)
		_zoemt()
	r.zet_haak(HAAK)
	r.vondst("reiger", func() -> void: await r.zeg("reiger_niet_besteld"))

func _machine() -> void:
	for d: String in ["zeil", "slinger"] + Plein2.DELEN.map(func(q: String) -> String: return "i_" + q): r.echt.weg_ding(d)
	r.echt.zet_ding("machine", Plein2.VEL, "machine#0", Plein2.C, Plein2.LAAG)
	r.echt.zet_ding("kaartje", Plein2.VEL, "briefje", Vector2(62, 276), 1600)
	r.vondst("kaartje", func() -> void:
		await r.lees_vel("kaartje_zeil")
		await r.zeg(["regelrecht_nooit_van_gehoord", "reiger_ik_ook_niet"]))
	r.vondst("bever", func() -> void: await r.zeg("bever_kom_kijken"))

# ------------------------------------------------------------------ 1 de stekker

class Draad extends Node2D:
	var naar := Vector2.ZERO:
		set(v):
			naar = v
			queue_redraw()
	func _draw() -> void: if naar.length() > 2.0: draw_line(Vector2.ZERO, naar, Color("3d3245"), 3.0)

func _erin() -> void:
	r.stap("erin")
	await r.pauze(0.5)
	r.haak_naar(Vector2(220, 212))
	await r.doek.kijk_op(Vector2(175, 162), 3.0, 0.5, 0.8)
	var draad := Draad.new()                                   # het eind van het snoer gaat mee
	draad.position = Plein2.STEKKER + Vector2(1, 2)
	draad.z_index = 1200
	r.echt.add_child(draad)
	await r.sleep_ding("stekker", "stopcontact", ["hint_stekker_erin", "bever_stekker_nu"], func(v: Vector2) -> void: if is_instance_valid(draad): draad.naar = v)
	if r.gestopt or not r.op_plek(): return
	draad.naar = Plein2.STOPCONTACT - Plein2.STEKKER
	r.echt.zet_ding("stekker", Plein2.VEL, "stekker_in", Plein2.STOPCONTACT, 1091)
	r.hoor("klik")
	r.zaak.praat.stil()
	await r.pauze(1.2)                                         # eerst niets
	r.hoor("brom", -4.0)
	r.doek.kijk_op()
	_zoemt()
	for id: String in ["hamster", "specht", "schildpad", "bever", "geit"]: r.doe(id, "schrik", 500)
	await r.pauze(1.2)
	await r.zeg("bakker_zie_je_wel")
	await r.tik(["zeil", "slinger", "wielen", "rode_touw"] + Plein2.DELEN, [func() -> void: await Plein2.wapper(r), "hint_voel_eens"])
	if r.gestopt: return
	await Plein2.hand(r, Plein2.C + Vector2(6, -34))
	await Plein2.rilling(r, false)
	await r.zeg("warm")

## Hij staat aan: het zoemt, het gloeit, en de lucht trilt boven het rooster.
func _zoemt() -> void:
	if _leeft == "zoemt" or Hoofd.rust: return
	_leeft = "zoemt"
	var i := 0
	while _leeft == "zoemt" and r.op_plek():
		i += 1
		if r.echt.dingen.has("zeil") and r.echt.heeft("zeil"): r.echt.dingen["zeil"]["s"].modulate = Color(1.10 + 0.07 * sin(i * 0.35), 1.02, 0.86)
		if i % 5 == 0: r.echt.deel.strooi("stof", Vector2(158, 226), 1, 8.0)
		if i % 24 == 0: r.hoor("brom", -20.0)
		await r.get_tree().create_timer(0.14).timeout

# ------------------------------------------------------------------ 2 want dan

## Hij typt: de wagen schuift op, tik voor tik, en na de bel vanzelf terug. `uit` = waar het blad komt te liggen.
func _typt(uit: Vector2) -> void:
	for n in 2:
		for i in 9:
			if not r.op_plek(): return
			if r.echt.dingen.has("machine"): r.echt.wissel("machine", "machine#%d" % (i / 3))
			else:
				r.echt.schuif("i_wagen", Vector2(-1.5 * i, -0.75 * i))
				r.echt.schuif("zeil", Vector2(i % 2, 0))
			r.hoor("tik", -4.0)
			await r.pauze(0.07)
		r.hoor("ting", -2.0)
		for i in 3:
			if not r.op_plek(): return
			if r.echt.dingen.has("machine"): r.echt.wissel("machine", "machine#%d" % (2 - i))
			else: r.echt.schuif("i_wagen", Vector2(-12 + 6 * i, -6 + 3 * i))
			await r.pauze(0.05)
	if not r.op_plek(): return
	r.echt.schuif("zeil", Vector2.ZERO)
	r.hoor("schuif", -4.0)
	var van := Vector2(112, 284) if r.echt.dingen.has("zeil") else Vector2(134, 196)
	r.echt.zet_ding("nieuw", Plein2.VEL, "blad", uit, 3000)
	if Hoofd.rust: return
	for i in 13:
		if not r.op_plek(): return
		var g := i / 12.0
		r.echt.schuif("nieuw", (van - uit) * (1.0 - g) - Vector2(0, sin(g * PI) * (34.0 if r.echt.dingen.has("machine") else 0.0)))
		await r.pauze(0.035)

func _pak_blad(vel: String) -> void:
	await r.tik("nieuw", [func() -> void:
		r.hoor("papier", -6.0)
		for i in 10:
			if r.op_plek(): r.echt.schuif("nieuw", Vector2(sin(i * 1.7) * 2.0, 0))
			await r.pauze(0.05)])
	if r.gestopt: return
	r.echt.weg_ding("nieuw")
	await r.lees_vel(vel)

func _hoe_het_afloopt() -> void:
	if r.gestopt: return
	r.stap("want_dan")
	r.haak_naar(HAAK)
	await r.doek.kijk_op(Plein2.C + Vector2(0, -4), 1.5, 0.5, 0.6)
	await _typt(Vector2(108, 306))
	await _pak_blad("blad_zes_af")
	if r.gestopt: return
	await r.zeg("dat_was_alles")
	r.doek.kijk_op()
	for k in [3, 0]:                                           # hij kijkt naar de kring bewoners, die vier dagen ruzie hebben gehad
		if r.op_plek() and r.haak != null: r.haak.draai(k)
		await r.pauze(0.5)
	await r.zeg("hij_had_wel_gelijk")

# ------------------------------------------------------------------ 3 het zeil

class Strik extends Node2D:                                    ## het eind van het rode touw, met een strik
	var _t := 0.0
	func _process(d: float) -> void:
		_t += d
		queue_redraw()
	func _draw() -> void:
		var w := sin(_t * 3.0) * 1.5
		for q: Array in [[Color("6b2a2a"), 5.0], [Color("d9534a"), 3.0]]:
			draw_polyline(PackedVector2Array([Vector2(0, 0), Vector2(-9, -6), Vector2(-11, 1), Vector2(0, 0), Vector2(9, -5), Vector2(11, 2), Vector2(0, 0)]), q[0], q[1])
			draw_line(Vector2.ZERO, Vector2(-5 + w, 15), q[0], q[1])
			draw_line(Vector2.ZERO, Vector2(5 + w, 18), q[0], q[1])

func _het_zeil() -> void:
	if r.gestopt: return
	r.stap("zeil")
	await _typt(Vector2(108, 306))
	await _pak_blad("uitleg_zeil")
	if r.gestopt or not r.op_plek(): return
	var strik := Strik.new()                                   # tussen de tekeningen komt een eind van het touw tevoorschijn
	strik.position = Vector2(88, 262)
	strik.z_index = 1640
	r.echt.add_child(strik)
	r.hoor("plop", -6.0)
	r.vak("rode_touw", Rect2(68, 248, 42, 40))
	await r.haak_naar(Vector2(122, 322))
	await r.tik("rode_touw", [func() -> void:
		r.hoor("rekt", -6.0)
		r.echt.deel.strooi("ster", Vector2(88, 262), 5, 10.0)
		await r.pauze(0.5)])
	if r.gestopt or not r.op_plek(): return
	strik.queue_free()
	await _valt()
	await r.pauze(0.6)
	await r.zeg("stap_drie_niet_gelezen")
	await _haak_eruit()
	await r.zeg(["bakker_wel_een_rooster", "wolf_en_een_lint", "specht_rol", "meeuw_toetsen", "meeuw_van_ons", "meeuw_vier_rijen", "schildpad_schuift_terug", "schildpad_dat_stond_er"])

## De knoop glijdt los, en het zeil valt in een keer naar beneden, boven op Haak.
func _valt() -> void:
	r.hoor("zwiep")
	await r.pauze(0.25)
	if not r.op_plek(): return
	_leeft = ""
	r.echt.zet_ding("machine", Plein2.VEL, "machine#0", Plein2.C, Plein2.LAAG - 1)
	var doek: Array = ["zeil", "slinger"] + Plein2.DELEN.map(func(q: String) -> String: return "i_" + q)
	r.hoor("doek")
	if not Hoofd.rust: for i in 11:
		if not r.op_plek(): return
		var g := i / 10.0
		for d: String in doek: if r.echt.dingen.has(d):
			var s: Sprite2D = r.echt.dingen[d]["s"]
			s.scale = Vector2(1.0 - 0.25 * g, 1.0 - 0.56 * g * g)
			r.echt.schuif(d, Vector2(-4.0 * g, 60.0 * g * g))
			s.z_index = 1660 + (1 if d != "zeil" else 0)
			if d != "zeil": s.modulate.a = 1.0 - g
		await r.pauze(0.04)
	if not r.op_plek(): return
	for d: String in doek: if d != "zeil": r.echt.weg_ding(d)
	if r.haak != null: r.haak.hide()
	r.hoor("plof")
	r.echt.deel.strooi("stof", Vector2(110, 306), 20, 70.0)
	r.echt.deel.strooi("ster", Plein2.C + Vector2(0, -40), 24, 70.0)
	r.hoor("gelukt", -4.0)
	for id: String in WIE: if id != "luiaard": r.doe(id, "juich", 900)

## Onder het zeil zit een bult, en die praat.
func _haak_eruit() -> void:
	if not r.op_plek(): return
	if not Hoofd.rust: for i in 14:
		if not r.op_plek(): return
		r.echt.schuif("zeil", Vector2(-4 + sin(i * 1.9) * 3.0, 60 - absf(sin(i * 1.1)) * 4.0))
		if i % 4 == 0: r.hoor("ritsel", -8.0)
		await r.pauze(0.05)
	if r.haak != null:
		r.haak.show()
		r.haak.position = Vector2(112, 316)
	r.hoor("plop_los")
	r.haak_naar(HAAK)
	r.doe("haak", "schudt", 900)
	if r.op_plek():
		r.echt.weg_ding("zeil")
		_machine()
	_zoemt()
	await r.pauze(0.5)

# ------------------------------------------------------------------ 4 uitleg bij Praatum

func _praatum() -> void:
	if r.gestopt: return
	r.stap("praatum")
	await _typt(Vector2(150, 300))
	await _pak_blad("uitleg_praatum")
	if r.gestopt: return
	await r.zeg("stap_vier_is_van_mij")
	r.houding("bever", "tikt")
	await r.zeg("bever_het_mooiste")
	r.houding("bever", "")

# ------------------------------------------------------------------ 5 voor iedereen een

func _voor_iedereen() -> void:
	if r.gestopt: return
	r.stap("voor_iedereen")
	var voor := {"luiaard": ["uitleg_snoer", "luiaard_dinsdag_moeten_lezen"], "geit": ["uitleg_uitleg", "geit_te_laat"], "reiger": ["uitleg_sok", "reiger_niet_weggemaakt"]}
	for id: String in voor:
		if r.gestopt or not r.op_plek(): return
		await _typt(r.echt.vlak_van(id).get_center() + Vector2(0, 6))
		r.echt.dingen["nieuw"]["s"].z_index = 3950
		r.echt.dier(id).zet_wolk(true)
		if id == "geit": r.houding("geit", "kauwt")
		await r.tik([id, "nieuw"], [func() -> void:
			r.hoor("papier", -6.0)
			r.doe(id, "blij", 700)
			await r.pauze(0.6)])
		if r.gestopt: return
		r.echt.dier(id).zet_wolk(false)
		r.echt.weg_ding("nieuw")
		await r.lees_vel(voor[id][0])
		await r.zeg(voor[id][1])
		if id == "geit": r.hoor("hap")
	r.houding("geit", "")
	# voor Schildpad: alleen een kop
	r.stap("een_lege_bladzij")
	await _typt(r.echt.vlak_van("schildpad").get_center() + Vector2(0, 8))
	if r.op_plek() and r.echt.dingen.has("nieuw"): r.echt.dingen["nieuw"]["s"].z_index = 3950
	await r.tik(["schildpad", "nieuw"], [func() -> void:
		r.hoor("papier", -6.0)
		r.wijs("schildpad")
		await r.pauze(0.6)])
	if r.gestopt: return
	r.echt.weg_ding("nieuw")
	await r.lees_vel("uitleg_tram")
	for i in 2:                                               # de machine tikt een keer, en nog een keer, en houdt op
		r.hoor("tik")
		await r.pauze(0.7)
	r.houding("schildpad", "stil")
	await r.pauze(1.2)
	r.houding("schildpad", "")
	r.hoor("papier", -8.0)
	r.doe("schildpad", "pet", 1100)                            # dubbelgevouwen, onder haar pet
	await r.pauze(1.2)

# ------------------------------------------------------------------ 6 de toetsen: nu jij

func _typen() -> void:
	if r.gestopt: return
	r.stap("typen")
	await r.doek.kijk_op(Plein2.C + Vector2(-4, -10), 1.5, 0.5, 0.6)
	await r.tik("toetsen", [func() -> void:
		r.hoor("tik")
		r.echt.deel.strooi("ster", r.vlak_van("toetsen").get_center(), 8, 30.0)
		await r.pauze(0.5)])
	if r.gestopt: return
	var t := await r.typ()
	if t != "":
		Staat.gegevens["eigen"] = t
		Staat.pak("vel/eigen")
		r.hoor("tas_in")
	await r.doek.kijk_op()
	await r.zeg("bever_kom_kijken")

# ------------------------------------------------------------------ het haakje: de tram van kwart over zes

func _avond() -> void:
	if r.gestopt: return
	r.stap("avond")
	_leeft = ""
	await r.begin("praatplein", {"avond": true}, func() -> void:
		Plein2.zet(r, WIE, 18, 15.0)
		for d: String in ["stof", "zeil", "slinger"]: r.echt.weg_ding(d)
		r.echt.zet_ding("snoer", Plein2.VEL, "snoer", Plein2.C, 1200)
		r.echt.zet_ding("machine", Plein2.VEL, "machine#0", Plein2.C, Plein2.LAAG)
		for m in 3:
			r.echt.dier("meeuw%d" % (m + 1)).zet_schaduw(false)
			r.echt.dier("meeuw%d" % (m + 1)).z_index = 3900
		r.zet_haak(HAAK))
	if r.gestopt: return
	r.hoor("brom", -14.0)
	await r.pauze(1.2)
	r.echt.loop("schildpad", [r.px(52, 334), r.px(-30, 346)])
	await r.pauze(0.7)
	await r.zeg("schildpad_kwart_over_zes")
	await r.pauze(1.0)
	r.echt.haal_weg("schildpad")
	await r.zeg("ze_zeggen_niets")
	for id: String in ["hamster", "bever", "specht", "geit", "meeuw1", "meeuw2", "meeuw3", "reiger", "wolf"]:      # dan kijken ze, een voor een, dezelfde kant op: naar het steegje naast het cafe
		if r.op_plek() and r.echt.dier(id) != null:
			r.houding(id, "")
			r.echt.dier(id).draai(2)
		await r.pauze(0.28)
	if r.haak != null and r.op_plek(): r.haak.draai(2)
	await r.doek.kijk_op(Vector2(70, 210), 1.6, 0.5, 1.4)
	await r.pauze(1.4)
