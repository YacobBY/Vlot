# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 1, hoofdstukje 4: Luiaard en de dichter. Woord voor woord naar verhalen/uitgeschreven/klopt-1.md.
## Een getuige die niet liegt: zijn vel scheurt niet, wat je ook kiest. Wat hij hoorde is het spoor: tik, stil, tik, stil. En een gedicht: waar het rijm stopt, begint de leugen.
const Plein := preload("res://verhaal/plein.gd")
const Trap := preload("res://verhaal/trap.gd")
const OMHOOG := [[Vector2(64, 316), 0], [Vector2(184, 242), 0], [Vector2(178, 222), 3], [Vector2(92, 168), 3], [Vector2(98, 146), 0], [Vector2(192, 90), 0], [Vector2(214, 72), 0]]
const KLEPEL := Vector2(113, 76)         ## in de bogen boven in de toren
var r: Regie
var _loopt := false
var _rondes := 0

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_vertelt, _vel, _heel, _knip, _dichter, _gedicht, _rijm, _verzweeg, _haakje]
	var van := r.vanaf(delen.size())
	if van > 0 and van < 5:
		await _trap(Color(0.62, 0.64, 0.95))
		if van in [2, 3]:
			await r.leg_versie("luiaard")
			_rondje()
	if van > 4:
		await _plein()
		if van > 5 and van < 7:
			await r.leg_versie("nachtegaal", _zet_gedicht)
	await r.speel_delen(delen, van)
	await r.klaar()

func _trap(licht: Color) -> void:
	await r.begin("torentrap", {}, func() -> void:
		Trap.zet(r)
		r.houding("luiaard", "hangt_kijk")
		r.echt.zet_dier("bever", "bever", r.px(206, 316), 3, "")
		r.echt.modulate = licht
		r.zet_haak(Vector2(112, 322))
		r.vak("rugzak", Rect2(132, 172, 30, 20))
		r.vondst("rugzak", _trommels)
		r.vondst("bever", func() -> void:
			r.hoor("pen", -4.0)
			r.doe("bever", "tikt", 900)))

# ------------------------------------------------------------------ 1 Luiaard vertelt, en het wordt avond

func _vertelt() -> void:
	r.stap("vertelt")
	await _trap(Color(1.0, 0.86, 0.72))
	if r.gestopt: return
	await r.pauze(0.7)
	r.wijs("luiaard")
	await r.tik("luiaard", ["hint_tik_hem_wakker", func() -> void: await Trap.oog(r, true)])
	if r.gestopt: return
	r.houding("luiaard", "hangt")
	await r.zeg(["luiaard_vorige_week_dinsdag", "nee_nee_nee", "bever_het_wordt_avond"])
	if not r.op_plek(): return
	r.zaak.praat.stil()
	r.houding("luiaard", "hangt_praat")
	r.houding("bever", "tikt")
	var t := r.create_tween()
	t.tween_property(r.echt, "modulate", Color(0.95, 0.56, 0.46), 0.01 if Hoofd.rust else 2.4)
	t.tween_property(r.echt, "modulate", Color(0.46, 0.50, 0.84), 0.01 if Hoofd.rust else 2.0)
	for i in 5:
		r.hoor("brom" if i % 2 == 0 else "pen", -9.0)
		await r.pauze(0.85)
	r.hoor("noot_1", -12.0)
	await r.pauze(0.4)
	r.houding("luiaard", "hangt")
	r.houding("bever", "")
	if r.op_plek(): r.echt.toon("straal", false)

## In zijn rugzak zitten vijf broodtrommels, met een dag erop. Vier zijn leeg.
func _trommels() -> void:
	r.hoor("plop_los")
	var t := Trommels.new()
	t.position = Vector2(66, 150)
	r.doek.voor.add_child(t)
	await r.pauze(1.5)
	await r.zeg("luiaard_maandag_is_voor_boven")
	await r.pauze(0.4)
	if is_instance_valid(t): t.queue_free()

class Trommels extends Node2D:
	const DAGEN: Array[String] = ["do", "vr", "za", "zo", "ma"]
	var _t := 0.0
	func _process(d: float) -> void:
		_t += d
		queue_redraw()
	func _draw() -> void:
		for i in 5:
			var g := clampf((_t - i * 0.14) / 0.2, 0.0, 1.0)
			if g <= 0.0: continue
			var p := Vector2(i * 31.0, 8.0 * (1.0 - g))
			var vol := i == 4
			if not vol: draw_rect(Rect2(p + Vector2(1, -13), Vector2(26, 4)), Color("5a4250"))      # het deksel staat open
			if not vol: draw_rect(Rect2(p + Vector2(2, -12), Vector2(24, 2)), Color("e07a5f"))
			draw_rect(Rect2(p + Vector2(0, -7), Vector2(28, 22)), Color("5a4250"))
			draw_rect(Rect2(p + Vector2(1, -6), Vector2(26, 20)), Color("e07a5f") if vol else Color("c9b9a6"))
			if vol: draw_rect(Rect2(p + Vector2(1, -6), Vector2(26, 4)), Color("f2a48c"))
			else: draw_rect(Rect2(p + Vector2(3, -5), Vector2(22, 3)), Color("5a4250", 0.5))
			draw_string(Stijl.LEES_VET, p + Vector2(7, 10), DAGEN[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("fff6e4") if vol else Color("5a4250"))

# ------------------------------------------------------------------ 2 zijn versie, die steeds opnieuw speelt

func _vel() -> void:
	r.stap("vel")
	if r.gestopt: return
	r.echt.zet_ding("vel_luiaard", "klopt", "vel", Vector2(178, 300), 2400)
	r.wijs("vel_luiaard")
	r.doe("bever", "wijs", 900)
	await r.tik(["vel_luiaard", "bever"], [func() -> void: r.doe("bever", "wuif", 1000)])
	if r.gestopt: return
	r.echt.weg_ding("vel_luiaard")
	await r.in_versie("luiaard")
	_rondje()

## Steeds opnieuw: iemand gaat naar boven en je hoort niets; de klok slaat; iemand komt naar beneden, en een van de twee voeten tikt.
func _rondje() -> void:
	_loopt = true
	while _loopt and r.op_plek() and r.versie.gaten.has("gat") and not r.versie.gaten["gat"]["uit"]:
		var l: Node2D = r.versie.dier("luiaard_papier")
		if l != null: l.houding = "hangt_slaapt"
		await _wandel(OMHOOG, 96.0, false)
		if not _mag(): return
		r.hoor("boink", -16.0)
		if l != null: l.houding = "hangt"
		r.doek.tril = 2.0
		await _tel(0.5)
		if not r.op_plek(): return
		r.doek.tril = 0.0
		await _tel(0.9)
		if l != null and is_instance_valid(l): l.houding = "hangt_slaapt"
		var terug := OMHOOG.duplicate()
		terug.reverse()
		for i in terug.size(): terug[i] = [terug[i][0], 3 - int(OMHOOG[mini(OMHOOG.size() - i, OMHOOG.size() - 1)][1])]
		await _wandel(terug, 74.0, true)
		if not _mag(): return
		if l != null and is_instance_valid(l): l.houding = "hangt_kijk"
		_rondes += 1
		await _tel(1.4)

func _mag() -> bool: return _loopt and r.op_plek() and r.versie.gaten.has("gat") and not r.versie.gaten["gat"]["uit"]
func _tel(s: float) -> void: await r.get_tree().create_timer(0.02 if Hoofd.rust else s).timeout

## Het gat loopt langs deze punten, met een sprong over Luiaard heen. Naar beneden tikt de blote voet; de voet met de sok hoor je niet.
func _wandel(weg: Array, v: float, hoorbaar: bool) -> void:
	var s: Sprite2D = r.versie.gaten["gat"]["s"]
	var ver := 0.0
	for i in weg.size() - 1:
		var a: Vector2 = weg[i][0]
		var b: Vector2 = weg[i + 1][0]
		var k: int = weg[i + 1][1]
		var t := 0.0
		while t < 1.0:
			if not _mag() or not is_instance_valid(s): return
			if r.gat_stil and not Hoofd.rust:                     # het kind heeft hem: hij staat stil
				await r.get_tree().process_frame
				continue
			var d := 1.0 if Hoofd.rust else minf(0.05, r.get_process_delta_time())
			t = minf(1.0, t + v * d / maxf(4.0, a.distance_to(b)))
			var was := int(ver / 15.0)
			ver += v * d
			var p := a.lerp(b, t)
			var bij := absf(p.x - Trap.WAAR.x) if absf(p.y - Trap.WAAR.y) < 22.0 and i in [2, 3] else 99.0
			s.position = (p - Vector2(0, 30.0 * sqrt(maxf(0.0, 1.0 - pow(bij / 46.0, 2.0))) if bij < 46.0 else 0.0)).round()
			var n := int(ver / 15.0)
			var q := Platen.dier("reiger", ["sluipA", "sluipM", "sluipB", "sluipM"][n % 4], k, "kettingsok")
			s.texture = q.tex
			s.offset = q.schuif
			r.versie.gaten["gat"]["plaat"] = q
			if hoorbaar and n != was and n % 2 == 0:
				if n % 4 == 0:
					r.hoor("klok_tik", -2.0)
					_woordje("tik", s.position)
				else: _woordje("...", s.position)
			await r.get_tree().process_frame

## "tik" bij de ene voet, en puntjes bij de andere: zo zie je het ook als het geluid uit staat.
func _woordje(w: String, p: Vector2) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var l := Label.new()
	l.text = w
	l.add_theme_font_override("font", Stijl.LEES_VET)
	l.add_theme_font_size_override("font_size", 15 if w == "tik" else 17)
	l.add_theme_color_override("font_color", Color("3d2b23"))
	l.add_theme_color_override("font_outline_color", Color("fff3d6"))
	l.add_theme_constant_override("outline_size", 5)
	l.position = p + Vector2(10, -12)
	r.doek.voor.add_child(l)
	var t := l.create_tween().set_parallel()
	t.tween_property(l, "position:y", l.position.y - 13.0, 0.8)
	t.tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	t.chain().tween_callback(l.queue_free)

# ------------------------------------------------------------------ 3 het scheurt niet, en 4 luisteren

func _heel() -> void:
	r.stap("heel")
	await r.pauze(1.6)
	r.doe("haak", "schrik", 800)
	await r.zeg("wit_hij_zegt_iets_niet")
	await r.tik("gat", ["wit_hij_zegt_iets_niet"])
	if r.gestopt: return
	await r.probeer("luiaard", Trap.WAAR + Vector2(6, -14), ["hij_weet_het_gewoon_niet", "luiaard_ogen_dicht"])
	r.stap("luisteren")
	var was := _rondes
	await r.tot(func() -> bool: return _rondes > was, 15.0)      # een keer helemaal: naar boven niets, naar beneden tik, stil
	await r.pauze(0.6)
	await r.zeg("ik_snap_er_niets_van")

# ------------------------------------------------------------------ 5 uitknippen

func _knip() -> void:
	r.stap("uitknippen")
	if r.gestopt: return
	await r.knip("gat", ["hint_knip_het_uit", func() -> void: r.hoor("schuif")])
	_loopt = false
	Staat.pak("knipsel/lang")
	await r.pauze(0.4)
	if r.op_plek(): await r.doek.haal_vel_weg(0.8)

# ------------------------------------------------------------------ 6 de dichter

func _dichter() -> void:
	r.stap("dichter")
	if r.gestopt: return
	for i in 5:
		r.hoor("noot_%d" % (1 + i % 2), -8.0)
		await r.pauze(0.22)
	await r.zeg("de_dichter_is_wakker")
	await r.tik("torendeur", [func() -> void: r.hoor("piept")])
	r.hoor("deur")
	await _plein()

func _plein() -> void:
	await r.begin("praatplein", {"avond": true}, func() -> void:
		Plein.zet(r, 24.0, ["reiger"])
		r.echt.zet_klok(8, 20.0, Versie.KLOK, Versie.KLOK_LAAG)
		r.echt.zet_dier("geit", "geit@cafe", r.px(92, 244), 3, "kauwt")
		r.echt.zet_dier("nachtegaal", "nachtegaal", r.px(53, 98), 0, "zingt")
		r.echt.dier("nachtegaal").zet_schaduw(false)
		r.zet_haak(Plein.VOOR)
		r.vondst("reiger", func() -> void: await r.zeg("reiger_ik_sta_hier_gewoon"))
		r.vondst("poot", func() -> void: await r.zeg("reiger_ik_sta_hier_gewoon")))

func _gedicht() -> void:
	r.stap("gedicht")
	if r.gestopt: return
	await r.pauze(0.5)
	r.wijs("nachtegaal")
	await r.tik("nachtegaal", ["hint_dat_kleine_bruine_ding", func() -> void:
		for i in 4:
			r.hoor("noot_%d" % (1 + i % 2), -5.0)
			r.echt.deel.strooi("noot", Vector2(62, 52), 1, 4.0)
			await r.pauze(0.3)])
	if r.gestopt: return
	r.houding("nachtegaal", "")
	await r.in_versie("nachtegaal", _zet_gedicht)
	_steekt_over()
	await r.pauze(1.2)
	r.haak_naar(Vector2(150, 120))
	r.wijs("theedoek")
	r.doe("haak", "schudt", 1200)
	await r.zeg("au_klok_doek")

func _zet_gedicht() -> void:
	r.vak("klepel", Rect2(92, 56, 46, 40))
	r.knipsel_vondst = func(_id: String, p: Vector2) -> void:      # het knipsel van de trap past ook op het gat van de dichter
		if not r.versie.gaten.has("gat"): return
		var s: Sprite2D = r.versie.gaten["gat"]["s"]
		if p.distance_to(s.position + s.offset + s.texture.get_size() * 0.5) > 36.0: return
		r.hoor("past")
		r.versie.deel.strooi("ster", s.position + Vector2(0, -40), 12, 26.0)
		await r.zeg("twee_getuigen_een_gat")

## Het witte gat steekt het plein over, naar de torendeur.
func _steekt_over() -> void:
	var s: Sprite2D = r.versie.gaten["gat"]["s"]
	var van := s.position
	var t := 0.0
	while t < 1.0 and r.op_plek() and is_instance_valid(s) and r.versie.gaten.has("gat"):
		t += r.get_process_delta_time() / 3.4 if not Hoofd.rust else 1.0
		var n := int(t * 18.0)
		var q := Platen.dier("reiger", ["sluipA", "sluipM", "sluipB", "sluipM"][n % 4], 3, "kettingsok")
		s.texture = q.tex
		s.offset = q.schuif
		s.position = van.lerp(Vector2(150, 204), minf(1.0, t)).round()
		await r.get_tree().process_frame

# ------------------------------------------------------------------ 8 waar het rijm stopt

func _rijm() -> void:
	r.stap("rijm")
	if r.gestopt: return
	r.vak("bogen", Rect2(78, 54, 70, 32))
	var hulp := [0]
	await r.tik(["theedoek", "klepel", "nachtegaal_papier", "bogen"], ["hint_behalve_een_regel", "hint_kwam_een", func() -> void:
		hulp[0] += 1
		if hulp[0] > 0: r._raak("theedoek")])                 # dan gaat het blad vanzelf open: het leuke is zelf het woord vinden
	if r.gestopt: return
	await r.rijm("Toen boog hij over naar de klok,", "en om de klepel kwam een", "doek", "sok", KLEPEL, ["hint_behalve_een_regel", "hint_kwam_een"], func(w: String, blad: Control) -> void:
		r.versie.toon("theedoek", false)
		if w == "jok": await r._even_zeggen(blad, ["nachtegaal_ik_jok_niet", "potdicht"])
		elif w.ends_with("ok"):
			if Platen.heeft("klopt", w): r.versie.zet_ding("hangt", "klopt", w, KLEPEL - Vector2(0, 8), 1401)
			r.hoor("boing", -5.0)
			await r.pauze(0.7)
			await r._even_zeggen(blad, ["geit_ik_niet", "nachtegaal_zo_was_het_niet"] if w == "bok" else ["nachtegaal_zo_was_het_niet"])
			r.hoor("plof", -6.0)
			r.versie.weg_ding("hangt")
		else: await r._even_zeggen(blad, ["dat_rijmt_niet_op_klok"])
		r.versie.toon("theedoek", true))
	if r.gestopt: return
	r.versie.toon("theedoek", false)
	r.versie.zet_ding("sok", "klopt", "sok", KLEPEL - Vector2(0, 8), 1402)
	r.hoor("belletje")
	r.versie.deel.strooi("ster", KLEPEL, 14, 26.0)
	await r.pauze(1.1)
	await r.doek.scheur_kapot(KLEPEL)

# ------------------------------------------------------------------ 9 wat hij verzweeg

func _verzweeg() -> void:
	r.stap("verzweeg")
	if r.gestopt: return
	Staat.pak("strook/nachtegaal")
	r.houding("nachtegaal", "dicht")
	await r.pauze(0.5)
	await r.zeg("nachtegaal_een_sok_is_van_iemand")
	await r.haak_naar(Vector2(96, 120))
	await r.zeg(["van_wie_dan", "nachtegaal_rijmt_nergens_op"])
	await r.zeg("zwijger")
	if not r.op_plek(): return
	r.hoor("vleugels")
	r.echt.dier("nachtegaal").vlieg_weg(Vector2(-90, -60), 0.9)
	r.echt.dieren.erase("nachtegaal")
	await r.pauze(1.0)

# ------------------------------------------------------------------ het haakje

func _haakje() -> void:
	r.stap("haakje")
	if r.gestopt: return
	await r.haak_naar(Plein.VOOR)
	r.doek.kijk_op(Vector2(113, 84), 1.9, 0.45, 1.2)
	await r.pauze(1.0)
	await r.zeg("luiaard_ik_ben_boven")
	await r.pauze(1.6)
	await r.zeg("luiaard_o")
	await r.pauze(0.5)
	r.doek.kijk_op(Vector2.INF, 1.0, 0.5, 0.8)
	await r.zeg("o_wat_o")
	await r.pauze(0.6)
