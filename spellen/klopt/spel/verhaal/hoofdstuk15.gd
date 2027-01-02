# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 3, hoofdstukje 5: Klopt. Woord voor woord naar verhalen/uitgeschreven/klopt-3.md.
## Een briefje aan Bever, een nacht werk, en 's ochtends vertrekt de tram van kwart over zes. Dan het rapport: er komt maar een zin in. Haak leest hem, doet zijn haakjes omhoog, en laat ze zakken.
const Plein3 := preload("res://verhaal/plein3.gd")
const Remise := preload("res://verhaal/remise.gd")
const Straat := preload("res://verhaal/hoofdstuk12.gd")
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_briefje, _bever_leest, _twaalf_uur, _binnen, _draad, _poetsen, _vegen, _ochtend, _rijden, _halte, _zondag, _rapport]
	var van := r.vanaf(delen.size())
	if van in [4, 5]: await r.begin("remise", {}, _nacht.bind(van))
	await r.speel_delen(delen, van)
	await r.klaar()

# ------------------------------------------------------------------ 1 het briefje

func _briefje() -> void:
	r.stap("briefje")
	for d: String in ["ladder", "niets"]: Staat.geef("plan/" + d)
	await r.begin("telefooncel", {"avond": true}, func() -> void:
		r.echt.toon("taart", false)
		r.zet_haak(Vector2(196, 226), 3)
		r.vak("raampje", Rect2(188, 72, 34, 54)))
	if r.gestopt: return
	await r.pauze(0.9)
	await r.zeg("schrijf_het_in_stappen")
	var uit: Array = await r.schrijf_briefje({"regels": 3, "stap": true, "knop": "Naar Bever", "hulp": ["uur", "ladder", "niets"], "stroken": [{"id": "uur", "t": "kom om twaalf uur naar de schuur", "regel": 0}, {"id": "niets", "t": "vraag niets", "regel": 1},
		{"id": "ladder", "t": "neem een ladder mee", "regel": 2}, {"id": "tram", "t": "het is voor de tram", "regel": 2}]}, func(id: String) -> bool:
		if id == "?tram": await r.bij_het_briefje(["als_het_er_staat"])
		return id != "tram", func(ids: Array) -> bool:
		if "uur" in ids: return true
		await r.bij_het_briefje(["wanneer"])
		return false, ["hint_wat_zij_moet_weten"])
	if r.gestopt: return
	for d: String in ["ladder", "niets"]: if d in uit: Staat.pak("plan/" + d)

# ------------------------------------------------------------------ 2 Bever leest het

func _bever_leest() -> void:
	if r.gestopt: return
	r.stap("bever_leest")
	await r.begin("beverwerk", {"avond": true}, func() -> void:
		r.echt.zet_dier("bever", "bever", "bever", 3)
		r.zet_haak(Vector2(60, 330), 0)
		r.vondst("machine", func() -> void: await r.zeg("bever_een_stokje"))
		r.vondst("rad", func() -> void: await r.zeg("bever_een_stokje")))
	if r.gestopt: return
	r.echt.beeld("lamp", "lamp#aan")
	await r.pauze(0.7)
	r.echt.dier("bever").zet_wolk(true)
	await r.tik("bever", [func() -> void:
		r.hoor("papier", -4.0)
		r.doe("bever", "kijk", 700)
		await r.pauze(0.7)])
	if r.gestopt: return
	r.echt.dier("bever").zet_wolk(false)
	var p := r.echt.vlak_van("bever").get_center()
	r.echt.zet_ding("brief", "klopt_ding", "briefje", p + Vector2(-8, 8), 3900)
	r.hoor("papier")
	await r.pauze(1.2)
	for i in 2:                                               # ze draait het om. De achterkant is leeg. Ze draait het terug
		r.hoor("blad", -4.0)
		if r.op_plek() and r.echt.dingen.has("brief"): r.echt.dingen["brief"]["s"].scale.x = -1.0 if i == 0 else 1.0
		await r.pauze(0.7)
	var n := 1 + int(Staat.heeft("plan/ladder")) + int(Staat.heeft("plan/niets"))
	await r.zeg(["bever_een_stap", "bever_twee_stappen", "bever_drie_stappen"][n - 1])
	for i in 3:                                               # haar staart tikt drie keer
		r.hoor("plof", -4.0)
		await r.pauze(0.28)
	if n == 2: await r.zeg("bever_twee_is_weinig")
	if r.op_plek(): r.echt.weg_ding("brief")                     # achter haar oor, bij het potlood
	r.hoor("klik", -8.0)
	r.doe("bever", "wijs", 800)
	await r.pauze(0.8)

# ------------------------------------------------------------------ 3 twaalf uur

func _twaalf_uur() -> void:
	if r.gestopt: return
	r.stap("twaalf_uur")
	await r.begin("schuur", {"avond": true}, func() -> void:
		r.echt.zet_dier("bever", "bever", r.px(64, 322), 0)
		var n := r.echt.zet_dier("nachtegaal", "nachtegaal", r.px(196, 52), 3)
		n.zet_schaduw(false)
		n.z_index = 3000
		r.vak("deur", Rect2(50, 56, 170, 206))
		r.zet_haak(Vector2(112, 336), 0)
		r.vondst("nachtegaal", func() -> void:
			r.houding("nachtegaal", "zingt")
			r.hoor("noot_1", -14.0)
			await r.zeg("nachtegaal_daar_rijmt_niets_op")
			r.houding("nachtegaal", "")
			if r.op_plek(): r.echt.dier("nachtegaal").draai(1)
			await r.zeg("zwijger_bedankt")))
	if r.gestopt: return
	await r.pauze(0.8)
	r.hoor("plof", -2.0)                                       # bof: de sok zit om de klepel
	await r.pauze(0.7)
	await r.zeg("dank_je_burgemeester")
	if not Staat.heeft("plan/niets"):                          # het stond niet op het briefje
		await r.zeg("bever_waarom")
		await r.haak_naar(Vector2(86, 308))
		r.houding("haak", "haakjes")
		await r.zeg("stap_twee_vraag_niets")
		r.houding("haak", "")
	await r.tik("emmer", ["hint_het_stond_in_haar_boek", func() -> void:
		r.hoor("klonk", -6.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("emmer", Vector2(sin(i * 2.0) * 2.0, 0))
			await r.pauze(0.05)])
	if r.gestopt: return
	r.hoor("klonk", -4.0)
	r.echt.beeld("emmer", "emmer#1")
	r.echt.toon("sleutel")
	r.echt.beeld("sleutel", "sleutel#0")
	await r.tik("sleutel", [func() -> void:
		r.hoor("tinkel", -6.0)
		r.echt.deel.strooi("ster", Vector2(244, 292), 4, 10.0)
		await r.pauze(0.5)])
	if r.gestopt: return
	r.echt.toon("sleutel", false)
	r.hoor("tas_in")
	await r.tik(["slot", "deur"], [func() -> void:
		r.hoor("ratel", -6.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("slot", Vector2(sin(i * 2.0) * 2.0, 0))
			await r.pauze(0.05)])
	if r.gestopt: return
	r.hoor("klik")
	r.echt.toon("slot", false)
	await r.pauze(0.4)
	r.hoor("piept", -8.0)

# ------------------------------------------------------------------ 4 binnen

func _nacht(van: int) -> void:
	Remise.zet(r)
	for d: String in ["pet", "stof"]: r.echt.toon(d, false)
	r.echt.zet_ding("petje", "klopt_tram", "pet", Vector2.ZERO, 1200)
	r.echt.zet_dier("bever", "bever", r.px(46, 326), 0)
	r.zet_haak(Vector2(96, 334), 0)
	if van == 0:
		r.echt.beeld("donker", "donker#0")
		r.echt.toon("donker")
		r.echt.beeld("lantaarn", "lantaarn#0")
	if van > 4: _hang(HANG_ALLES)

func _binnen() -> void:
	if r.gestopt: return
	r.stap("binnen")
	await r.begin("remise", {}, _nacht.bind(0))
	if r.gestopt: return
	r.doek.voor.modulate = Color(0.55, 0.55, 0.78)
	await r.pauze(0.7)
	await r.tik("lantaarn", [func() -> void:
		r.hoor("tinkel", -8.0)
		r.echt.deel.strooi("ster", Vector2(222, 92), 4, 8.0)
		await r.pauze(0.5)])
	if r.gestopt: return
	r.hoor("klik")
	r.echt.toon("donker", false)
	r.echt.beeld("lantaarn", "lantaarn#1")
	r.doek.voor.modulate = Color.WHITE
	r.hoor("lichtjes", -6.0)
	await r.zeg(["bever_kijken_zacht", "ik_fluister_altijd_al"])
	# de ladder tegen de tram, en Haak naar het dak
	r.vak("dak", Rect2(70, 44, 130, 60))
	await r.tik("ladder", [func() -> void:
		r.hoor("krak", -8.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("ladder", Vector2(sin(i * 1.6) * 2.0, 0))
			await r.pauze(0.05)])
	if r.gestopt: return
	r.hoor("schuif", -4.0)
	for i in 14:
		if not r.op_plek(): return
		r.echt.schuif("ladder", Vector2(-44.0 * smoothstep(0.0, 1.0, i / 13.0), 0))
		await r.pauze(0.04)
	r.hoor("bonk", -8.0)
	r.echt.zet_ding("draadrol", "klopt_tram", "draadrol", Vector2(150, 76), 1100)      # op het dak, achter de nok
	r.echt.loop("bever", r.px(206, 316))
	await r.haak_naar(Vector2(112, 66), 0.9)
	r.echt.deel.strooi("stof", Vector2(150, 64), 12, 34.0)
	r.hoor("plof", -6.0)
	await r.pauze(0.5)
	if not r.op_plek(): return
	await r.doek.kijk_op(Vector2(140, 92), 1.7, 0.5, 0.7)
	r.echt.dingen["draadrol"]["s"].z_index = 1500
	r.echt.zet_ding("draad_kaartje", "klopt_tram", "draad_kaartje", Vector2(172, 82), 1510)
	r.wijs("draadrol")
	await r.zeg("op_haar_eigen_dak")
	await r.tik(["draad_kaartje", "draadrol"], [func() -> void:
		r.hoor("papier", -8.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("draad_kaartje", Vector2(sin(i * 1.6) * 2.0, 0))
			await r.pauze(0.05)])
	if r.gestopt: return
	await r.lees_vel("kaartje_draad")
	await r.zeg("zeker_terugvind")
	await r.pauze(1.0)                                         # hij is even stil
	await r.zeg(["behalve_boven_haar_hoofd", "bever_kijkt_niet_omhoog"])
	await r.doek.kijk_op()

# ------------------------------------------------------------------ 5 de draad, van haak naar haak

const HANG_ALLES := 6
class Koper extends Node2D:                                    ## de draad: hij hangt een beetje door tussen de haken
	var punten: Array = []
	var eind := Vector2.INF:
		set(v):
			eind = v
			queue_redraw()
	func _draw() -> void:
		var alle: Array = punten + ([eind] if eind != Vector2.INF else [])
		for i in range(1, alle.size()):
			var a: Vector2 = alle[i - 1]
			var b: Vector2 = alle[i]
			var l := PackedVector2Array()
			for k in 13: l.append(a.lerp(b, k / 12.0) + Vector2(0, sin(k / 12.0 * PI) * minf(12.0, a.distance_to(b) * 0.14)))
			draw_polyline(l, Color("743f36"), 3.4)
			draw_polyline(l, Color("f0a868"), 1.6)
var _koper: Koper

func _plekken() -> Array: return [Vector2(132, 78)] + range(4, -1, -1).map(func(i: int) -> Vector2: return Remise.HAKEN[i] + Vector2(0, 14))

func _hang(n: int) -> void:
	_koper = Koper.new()
	_koper.z_index = 1520
	r.echt.add_child(_koper)
	_koper.punten = _plekken().slice(0, n)

func _draad() -> void:
	if r.gestopt: return
	r.stap("draad")
	r.zaak.praat.stil()
	if not r.echt.dingen.has("draadrol"): r.echt.zet_ding("draadrol", "klopt_tram", "draadrol", Vector2(150, 76), 1100)
	r.echt.weg_ding("draad_kaartje")
	_hang(1)
	await r.doek.kijk_op(Vector2(146, 78), 1.25, 0.42, 0.7)
	r.haak_naar(Vector2(206, 120))
	var p := _plekken()
	for i in range(1, p.size()):                              # van achter naar de deur, en bij elke haak draait Bever hem vast
		if r.gestopt or not r.op_plek(): return
		var begin: Vector2 = p[i - 1] + (Vector2(10, 12) if i > 1 else Vector2(-8, 4))
		r.echt.zet_ding("eind", "klopt_tram", "draadeind", begin, 1600)
		_koper.eind = begin
		r.vak("naar", Rect2((p[i] as Vector2) - Vector2(7, 7), Vector2(14, 14)))
		await r.sleep_ding("eind", "naar", ["hint_de_haken", func() -> void:
			r.hoor("zwiep", -10.0)
			r.wijs("naar")
			await r.pauze(0.5)], func(v: Vector2) -> void: if is_instance_valid(_koper): _koper.eind = begin + v)
		if r.gestopt or not r.op_plek(): return
		_koper.punten.append(p[i])
		_koper.eind = Vector2.INF
		r.echt.weg_ding("eind")
		r.hoor("past", -6.0)
		r.echt.deel.strooi("ster", p[i], 4, 8.0)
		r.hoor("ratel", -16.0)
		await r.pauze(0.25)
	r.echt.weg_ding("draadrol")
	r.echt.deel.strooi("ster", Vector2(146, 60), 14, 90.0)
	r.hoor("glinster", -4.0)
	await r.doek.kijk_op()

# ------------------------------------------------------------------ 6 poetsen

func _poetsen() -> void:
	if r.gestopt: return
	r.stap("poetsen")
	r.zaak.praat.stil()
	r.haak_naar(Vector2(60, 334))
	if r.echt.dier("bever") != null: r.echt.loop("bever", r.px(226, 330))
	r.echt.toon("ladder", false)
	r.echt.toon("tram_mooi")
	r.echt.beeld("tram_mooi", "tram_mooi#0")
	r.echt.dingen["tram_mooi"]["s"].z_index = r.echt.dingen["tram_oud"]["s"].z_index - 1
	var half := [false]
	await r.veeg_weg("tram_oud", 21.0, [func() -> void:
		r.hoor("ritsel", -8.0)
		r.echt.deel.strooi("ster", Vector2(135, 220), 6, 60.0)
		await r.pauze(0.6)], func(_v: float, deel: float, p: Vector2) -> void:
		if Time.get_ticks_msec() % 9 == 0: r.hoor("schuif", -18.0)
		if randf() < 0.2: r.echt.deel.strooi("ster", p, 1, 8.0)
		if deel > 0.4 and not half[0]:                           # de spin verhuist met haar web naar de werkbank
			half[0] = true
			r.hoor("plop", -8.0), 0.72)
	if r.gestopt: return
	r.hoor("gelukt", -8.0)
	r.echt.deel.strooi("ster", Vector2(135, 200), 22, 90.0)
	await r.pauze(0.6)
	await r.zeg("bever_waarom_doen_wij_d")
	r.houding("bever", "wijs")
	r.hoor("papier", -6.0)
	await r.pauze(1.0)                                         # ze leest het briefje nog eens
	r.houding("bever", "")
	await r.zeg("bever_stap_twee")

# ------------------------------------------------------------------ 7 de straat

var _schuurde := 0
func _vegen() -> void:
	if r.gestopt: return
	r.stap("vegen")
	await r.begin("praatstraat", {"avond": true}, func() -> void:
		r.echt.toon("kar", false)
		r.echt.zet_ding("rails", "klopt_tram", "rails", Straat.MIDDEN, 2)
		r.echt.zet_ding("zand", "klopt_tram", "zand", Straat.MIDDEN, 3)
		r.zet_haak(Vector2(176, 316)))
	if r.gestopt: return
	r.echt.zet_ding("bezem", "klopt_tram", "bezem", Vector2(206, 300), 3900)
	await r.pauze(0.6)
	var bezig := [false]
	var gezien := [false]
	await r.veeg_weg("zand", 15.0, [func() -> void:
		r.hoor("schuif", -14.0)
		r.wijs("zand")
		await r.pauze(0.6)], func(v: float, deel: float, p: Vector2) -> void:
		if r.echt.dingen.has("bezem"): r.echt.dingen["bezem"]["s"].position = p + Vector2(0, 4)
		if Time.get_ticks_msec() % 7 == 0: r.hoor("schuif", -20.0 if v < 380.0 else -9.0)
		if v > 620.0 and not bezig[0] and _schuurde < 3: _luik()      # te vlug: dat schuurt, en er gaat ergens een luik op een kier
		if deel > 0.42 and not gezien[0]:
			gezien[0] = true
			bezig[0] = true
			r._wis_stil = true
			await _wolf_kijkt()
			r._wis_stil = false
			bezig[0] = false, 0.78)
	while bezig[0] and not r.gestopt: await r.pauze(0.1)
	if r.gestopt: return
	if not gezien[0]: await _wolf_kijkt()
	r.echt.weg_ding("bezem")
	r.hoor("glinster", -8.0)
	r.echt.deel.strooi("ster", Vector2(150, 240), 14, 90.0)
	await r.pauze(0.9)

## Ogen achter een deur, en weer dicht.
func _luik() -> void:
	_schuurde += 1
	var d: String = ["deur3", "deur5", "deur1"][_schuurde % 3]
	r.hoor("piept", -12.0)
	if r.op_plek(): r.echt.beeld(d, d + "#ogen")
	await r.pauze(1.2)
	if r.op_plek(): r.echt.beeld(d, d + "#dicht")
	r.hoor("luikje_dicht", -12.0)

## De bezem tikt tegen het ijzer. Boven de winkel gaat een licht aan. Wolf ziet het kind, de bezem en de rails.
func _wolf_kijkt() -> void:
	r.hoor("ting", -2.0)
	await r.pauze(0.7)
	if not r.op_plek(): return
	var q := Raam.maak("wolf")
	r.zaak.boven.add_child(q)
	await q.open()
	await r.pauze(1.5)                                         # hij kijkt lang
	await r.zeg("wolf_niets_fluistert")
	if is_instance_valid(q): await q.dicht()
	await r.zeg("deze_keer_voor_ons")
	r.zaak.praat.stil()

# ------------------------------------------------------------------ 8 ochtend

func _ochtend() -> void:
	if r.gestopt: return
	r.stap("ochtend")
	await r.begin("remise", {}, func() -> void:
		Remise.zet(r)
		for d: String in ["pet", "stof", "tram_oud", "lantaarn", "ladder", "emmer"]: r.echt.toon(d, false)
		r.echt.beeld("deuren", "deuren#1")
		r.echt.toon("tram_mooi")
		r.echt.beeld("tram_mooi", "tram_mooi#0")
		r.echt.beeld("tram_binnen", "tram_binnen#1")
		r.echt.zet_ding("petje", "klopt_tram", "pet", Vector2.ZERO, 1200)
		_hang(HANG_ALLES)
		r.echt.zet_dier("bever", "bever", r.px(30, 352), 0, "slaapt")
		r.zet_haak(Vector2(74, 346), 0))
	if r.gestopt: return
	r.hoor("tjilp", -8.0)
	r.bordje("Zondag", 1.2, 0.02)
	await r.pauze(1.9)
	r.echt.zet_dier("schildpad", "schildpad@zonderpet", r.px(296, 334), 3)
	r.hoor("stap_steen", -6.0)
	await r.echt.loop("schildpad", r.px(214, 326))
	if not r.op_plek(): return
	r.echt.dier("schildpad").draai(2)
	await r.pauze(1.6)                                         # ze blijft staan voor de tram. Die glimt
	r.echt.deel.strooi("ster", Vector2(135, 200), 10, 70.0)
	await r.echt.loop("schildpad", [r.px(150, 342), r.px(56, 316)])
	if not r.op_plek(): return
	r.echt.weg_ding("petje")
	r.hoor("plop", -8.0)
	r.echt.zet_dier("schildpad", "schildpad@tram", r.px(56, 316), 0)
	await r.pauze(0.7)
	await r.echt.loop("schildpad", r.px(96, 308))
	if not r.op_plek(): return
	r.hoor("stap_hout")
	Remise.in_de_tram(r)
	r.doek.kijk_op(Vector2(135, 190), 1.3, 0.5, 1.2)
	await r.pauze(1.3)
	r.houding("schildpad", "zit_pet")
	await r.pauze(0.8)
	r.houding("schildpad", "zit")
	await r.zeg("schildpad_vertrekt_1")
	if r.op_plek(): r.echt.beeld("tram_mooi", "tram_mooi#1")      # de twee lampen gaan aan
	r.hoor("lichtjes")
	r.hoor("brom", -8.0)
	await r.pauze(2.0)                                         # ze zit heel stil
	r.houding("schildpad", "stuurt")
	await r.zeg("schildpad_vertrekt_2")
	r.zaak.praat.stil()
	r.hoor("ting")
	await r.pauze(0.3)
	r.hoor("ting")
	r.doek.kijk_op()
	await _rijdt_weg()

## De tram rijdt de schuur uit, de straat in: kleiner en kleiner, naar het licht.
func _rijdt_weg() -> void:
	if not r.op_plek() or Hoofd.rust: return
	r.echt.beeld("deuren", "deuren#2")
	r.echt.toon("tram_binnen", false)
	var s: Sprite2D = r.echt.dingen["tram_mooi"]["s"]
	var d := r.echt.dier("schildpad")
	s.z_index = 2
	var van := s.position
	var oog := Vector2(135, 150)
	for i in 46:
		if not r.op_plek(): return
		var g := pow(i / 45.0, 1.35)
		var k := 1.0 / (1.0 + g * 9.0)
		s.scale = Vector2(k, k)
		s.position = oog + (van - oog) * k
		if d != null and is_instance_valid(d):
			d.scale = Vector2(k, k)
			d.position = oog + (Remise.STUUR - oog) * k
			d.z_index = 1
			d.visible = k > 0.3
		if i % 9 == 0: r.hoor("ratel", -12.0 - i * 0.3)
		await r.pauze(0.06)
	r.echt.toon("tram_mooi", false)
	r.echt.haal_weg("schildpad")
	r.hoor("ting", -16.0)
	await r.pauze(0.5)

# ------------------------------------------------------------------ 9 langs de deuren

func _rijden() -> void:
	if r.gestopt: return
	r.stap("rijden")
	await r.begin("praatstraat", {}, func() -> void:
		r.echt.toon("kar", false)
		r.echt.zet_ding("rails", "klopt_tram", "rails", Straat.MIDDEN, 2)
		for q: Array in [["meeuw1", 110, 160], ["meeuw2", 130, 151], ["meeuw3", 150, 142]]:
			var m := r.echt.zet_dier(q[0], "meeuw", r.px(q[1], q[2]), 0)
			m.zet_schaduw(false)
			m.z_index = 3000
		r.echt.zet_dier("geit", "geit@cafe", r.px(228, 262), 3)
		r.echt.zet_dier("reiger", "reiger@kettingsok", r.px(256, 240), 3)
		r.zet_haak(Vector2(120, 336), 0))
	if r.gestopt: return
	await r.pauze(0.5)
	var s := r.echt.zet_ding("tram", "klopt_tram", "tram#0", Vector2(-120, 372), 1240)
	if s == null: return
	r.hoor("ting")
	var deuren := {"deur1": 40.0, "deur2": 84.0, "deur3": 128.0, "deur4": 176.0, "deur5": 214.0}
	var open := {}
	var stappen_ := 1 if Hoofd.rust else 96
	for i in stappen_ + 1:                                    # hij rijdt langs de vijf deuren, en ze gaan open, een voor een
		if not r.op_plek(): return
		var g := i / float(stappen_)
		var x := lerpf(-120.0, 186.0, 1.0 - pow(1.0 - g, 1.5))
		s.position = Vector2(x, 372.0 - (x + 120.0) * 0.5).round()
		r.echt.dingen["tram"]["px"] = s.position
		s.z_index = 1000 + int((s.position.y - 132.0) * 4.0) + 20
		r.echt.wissel("tram", "tram#%d" % (i / 3 % 2))
		if i % 12 == 0: r.hoor("ratel", -12.0)
		for d: String in deuren: if x + 40.0 > deuren[d] and not open.has(d):
			open[d] = true
			r.echt.beeld(d, d + "#open")
			r.hoor("deur", -10.0)
			if d == "deur2": r.echt.zet_dier("wolf", "wolf", r.px(98, 222), 0)
			if d == "deur4": r.echt.zet_dier("hamster", "hamster", r.px(214, 188), 0)
			if d == "deur3": for m in 3: r.doe("meeuw%d" % (m + 1), "schrik", 700)
		await r.pauze(0.05)
	r.hoor("ting")
	await r.pauze(1.2)
	for k in 2:                                               # niemand zegt iets. Ze kijken naar de tram, en dan naar elkaar, en dan heel vlug ergens anders heen
		for id: String in ["hamster", "wolf", "meeuw1", "meeuw2", "meeuw3", "geit", "reiger"]: if r.op_plek() and r.echt.dier(id) != null: r.echt.dier(id).draai(3 if k == 0 else 1)
		await r.pauze(0.9)
	for id: String in ["hamster", "wolf", "meeuw1", "meeuw2", "meeuw3", "geit", "reiger"]: if r.op_plek() and r.echt.dier(id) != null: r.echt.dier(id).draai(0)
	await r.zeg("schildpad_instappen")
	await r.tik("tram", [func() -> void:
		r.hoor("ting", -4.0)
		await r.pauze(0.6)])
	if r.gestopt: return
	for id: String in ["hamster", "meeuw1", "meeuw2", "meeuw3", "wolf", "geit", "reiger"]:      # allemaal met droge voeten
		if not r.op_plek(): return
		if id.begins_with("meeuw"): r.hoor("vleugels", -8.0)
		else: r.hoor("stap_steen", -6.0)
		_stapt_in(id)
		await r.pauze(0.34)
	await r.pauze(0.5)
	await r.zeg("geit_niets")
	await r.zeg(["reiger_niets_gewenst", "hij_ontkent_weer"])
	if r.gestopt or not r.op_plek(): return
	r.hoor("ting")
	r.haak_naar(Vector2(200, 150), 0.6)
	if not Hoofd.rust: for i in 34:
		if not r.op_plek(): return
		var x := 186.0 + i * i * 0.16
		s.position = Vector2(x, 372.0 - (x + 120.0) * 0.5).round()
		r.echt.wissel("tram", "tram#%d" % (i / 3 % 2))
		await r.pauze(0.045)

func _stapt_in(id: String) -> void:
	var d := r.echt.dier(id)
	if d == null: return
	if Hoofd.rust: r.echt.haal_weg(id); return
	var t := r.create_tween()
	t.tween_property(d, "position", Vector2(178, 226), 0.5).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(d, "modulate:a", 0.0, 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.tween_callback(func() -> void: if r.op_plek(): r.echt.haal_weg(id))

# ------------------------------------------------------------------ 10 de oude halte

func _halte() -> void:
	if r.gestopt: return
	r.stap("halte")
	await r.begin("fonteinhof", {}, func() -> void:
		for d: String in ["natspoor", "mos"]: r.echt.toon(d, false)
		r.echt.zet_dier("luiaard", "luiaard", r.px(106, 250), 0)
		r.vak("bord", Rect2(24, 104, 34, 70))
		r.zet_haak(Vector2(210, 300), 3))
	if r.gestopt: return
	r.hoor("plons", -14.0)
	r.echt.deel.strooi("druppel", Vector2(124, 226), 3, 8.0)
	await r.pauze(1.0)
	r.hoor("ting")
	await r.pauze(0.25)
	r.hoor("ting")
	await r.pauze(0.8)
	r.echt.dier("luiaard").draai(1)
	await r.pauze(0.7)
	await r.zeg("luiaard_o_tram")
	await r.pauze(1.1)                                         # hij denkt na
	await r.zeg("luiaard_dat_was_snel")
	await r.echt.loop("luiaard", r.px(66, 206))
	if not r.op_plek(): return
	r.doe("luiaard", "wuif", 900)                              # onderweg tilt hij een lange arm op, en veegt een woord van het bord
	r.hoor("ritsel", -4.0)
	r.echt.deel.strooi("stof", Vector2(42, 130), 8, 14.0)
	await r.pauze(1.0)
	await r.tik(["bord", "vast_2"], [func() -> void:
		r.hoor("ting", -10.0)
		r.wijs("bord")
		await r.pauze(0.6)])
	if r.gestopt: return
	await r.lees_vel("bord_tram")
	r.echt.loop("luiaard", [r.px(50, 290), r.px(-50, 340)])
	await r.pauze(1.4)
	r.hoor("ting")
	await r.zeg("schildpad_half_zeven")

# ------------------------------------------------------------------ 11 het dienstboek van vandaag

func _zondag() -> void:
	if r.gestopt: return
	r.stap("zondag")
	await r.begin("praatstraat", {}, func() -> void:
		r.echt.toon("kar", false)
		r.echt.zet_ding("rails", "klopt_tram", "rails", Straat.MIDDEN, 2)
		for m in 5: r.echt.beeld("deur%d" % (m + 1), "deur%d#open" % (m + 1))
		r.echt.zet_ding("tram", "klopt_tram", "tram#0", Vector2(134, 245), 1480)
		r.echt.zet_dier("schildpad", "schildpad@tram", r.px(196, 300), 3)
		r.echt.zet_ding("boek", "klopt_tram", "boek", Vector2(150, 312), 1760)
		r.zet_haak(Vector2(96, 322), 0))
	if r.gestopt: return
	await r.pauze(0.9)
	await r.tik("boek", [func() -> void:
		r.hoor("papier", -4.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("boek", Vector2(sin(i * 1.7) * 2.0, 0))
			await r.pauze(0.05)])
	if r.gestopt: return
	await r.lees_vel("dienstboek_zondag")
	await r.haak_naar(Vector2(124, 330))
	await r.zeg("dat_is_mijn_zin")
	await r.pauze(1.3)                                         # Schildpad kijkt recht voor zich uit. Ze vraagt niets

# ------------------------------------------------------------------ 12 het rapport

func _rapport() -> void:
	if r.gestopt: return
	r.stap("rapport")
	await r.begin("telefooncel", {}, func() -> void:
		r.echt.toon("taart", false)
		r.zet_haak(Vector2(120, 300), 3))
	if r.gestopt: return
	await r.pauze(1.0)
	var nr := [0]
	await r.schrijf_briefje({"kop": "Rapport. Zaak 3.", "regels": 1, "hulp": ["goed"], "stroken": [{"id": "links", "t": "Iedereen stond met links in de fontein.", "regel": 0}, {"id": "wens", "t": "Ze wensten allemaal hetzelfde.", "regel": 0},
		{"id": "wat", "t": "Ik weet wat.", "regel": 0}, {"id": "goed", "t": "Gisteren is er niets gebeurd.", "regel": 0}]}, func(id: String) -> bool:
		if id.begins_with("?"):
			await r.bij_het_briefje([["als_het_er_staat_2", "die_ook_niet", "niet_schrijven"][mini(nr[0], 2)]])
			nr[0] += 1
		return id == "goed", func(_ids: Array) -> bool: return true, ["hint_wat_schrijf_je_op"])
	if r.gestopt: return
	r.zaak.praat.stil()
	r.hoor("ting", -8.0)                                       # buiten rijdt de tram voorbij
	await r.pauze(0.25)
	r.hoor("ting", -8.0)
	await r.pauze(1.2)
	for k in [2, 3]:                                           # hij leest het, kijkt naar buiten, en dan naar het kind
		if r.op_plek() and r.haak != null: r.haak.draai(k)
		await r.pauze(1.0)
	await r.doek.kijk_op(Vector2(120, 286), 2.0, 0.5, 1.0)
	r.houding("haak", "haakjes")                               # twee haakjes om zijn kop, zoals altijd
	await r.pauze(1.7)
	r.houding("haak", "")                                      # hij laat ze zakken
	await r.pauze(1.1)
	await r.zeg("klopt")
	await r.pauze(2.6)                                         # en dan is het uit. Er komt niets achteraan
