# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3 (De race met driehonderd regels), hoofdstukje 5: Regel 1. Woord voor woord naar verhalen/uitgeschreven/tenzij-3.md.
## De oudste regel voer de hele dag mee, onder de badkuip: we doen dit voor de lol. Is het niet leuk, dan gelden de andere niet. En hoe die regel afloopt schrijft het kind.
const REGEL := "We doen dit voor de lol. Is het niet leuk, dan gelden regel 2 tot en met 300 niet"
const GOUD := Color("#B5713A")
const PLEK := {"raaf": Vector2(160, 322), "otter": Vector2(52, 342), "schildpad": Vector2(178, 348), "bever": Vector2(242, 350)}
const WATER := {"raaf": Vector2(118, 204), "otter": Vector2(174, 200), "bever": Vector2(200, 248), "schildpad": Vector2(146, 172), "speler": Vector2(104, 244), "puntkomma": Vector2(150, 228), "reiger": Vector2(70, 284)}
const DIEP := {"raaf": 15.0, "otter": 18.0, "bever": 20.0, "schildpad": 7.0, "speler": 18.0, "puntkomma": 16.0, "reiger": 9.0}      ## zoveel zit er onder water
var r: Regie
var k: Start
var _ja := 0
var _einde := ""                        ## wat er onder regel 1 geplakt is

func speel(regie: Regie) -> void:
	r = regie
	k = Start.new(r)
	await r.begin("startsteiger", {"staplek": "speler", "avond": true, "dicht": ["stad"], "blijf": true}, _zet_klaar)
	for d: Callable in [_onder_het_bad, _is_dit_leuk, _in_het_water, _laatste_strookje, _slot].slice(mini(Hoofd.begin_bij(), 4)): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar() -> void:
	var van := Hoofd.begin_bij()
	var w := r.wereld
	k.klaar(false, true)
	k.vlag("")
	w.zet_beeld("vlagraaf", "vlagraaf#nat", true)
	w.haal_weg("maatje")
	w.haal_weg("raaf")
	w.haal_weg("otter")
	k.zet("puntkomma", "wezel@open", Start.KADE_MAATJE, 0)
	k.zet("reiger", "reiger@sok", Start.KADE_REIGER, 3)
	for id: String in PLEK: k.zet(id, {"bever": "bever@sluis"}.get(id, id), PLEK[id], 0 if PLEK[id].x < 130.0 else 3)
	w.toon_ding("boototter", false)
	k.hang_borden()
	r.vul_tas([])
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.handen.vind = []
	if van >= 1: _om()
	if van >= 2: k.klap("achter", 9.0)
	if van >= 3: for id: String in ["raaf", "otter", "bever", "schildpad", "speler"]: _in(id)

func _in(id: String) -> void:
	var n: Node2D = r.figuur if id == "speler" else k.dier(id)
	if id == "raaf": n = _zonder_bril()
	if n == null: return
	n.zet_neer(k.px(WATER[id]))
	n.scale = Vector2.ONE * k.ver_weg(WATER[id].y)
	k.drijft(n, id == "bever", DIEP[id])

## Het bad ligt ondersteboven in het water, met regel 1 naar de lucht.
func _om() -> void:
	if not r.op_plek(): return
	r.wereld.toon_ding("badkuip", true)
	r.wereld.zet_beeld("badkuip", "badkuip#om", true)
	k.naambord.hide()

# ------------------------------------------------------------------ 1 en 2: eronder

func _onder_het_bad() -> void:
	r.stap("bad")
	await r.pauze(0.8)
	await r.zeg("iets_wits_op_pootjes")
	r.handen.los = {"badkuip": "badkuip"}
	await r.leg_op("boven", ["badkuip"], ["er_is_nog_een_kant", "til_hem_boven_uw_hoofd"])
	if r.gestopt: return
	r.stap("onder")
	r.handen.los = {}
	r.handen._herkomst.erase("badkuip")
	r.handen.mag_slepen = false
	r.wereld.toon_ding("badkuip", false)
	k.naambord.hide()
	if r.figuur._ding.has("boven"): r.figuur._ding["boven"].modulate.a = 0.0
	var boven: Vector2 = r.figuur.position + Vector2(0, -44)
	var s := k.plaatje_van("startsteiger", "badkuip#onder0", boven, 3200)
	r.hoor("plons")
	r.hoor("badkuip")
	r.dan(func() -> void:
		var i := 0
		while is_instance_valid(s) and not r.gestopt:
			var q := Platen.ding("startsteiger", "badkuip#onder%d" % (i % 2))
			s.texture = q.tex
			s.offset = Vector2(-42, -q.maat().y + 8)
			if i < 9: r.deeltjes("druppel", Start.KADE_MAATJE - Vector2(0, 46), 5, 16.0)      # het water loopt eruit, over Puntkomma
			i += 1
			await r.pauze(0.35))
	r.doe("puntkomma", "schrik", 900)
	await r.pauze(1.0)
	r.hoor("druppel")
	await r.zeg("een_paraplu_u_gaat_voor_2")
	if r.gestopt: return
	r.doe("reiger", "kijk", 1200)                                       # er is geen rij
	await r.pauze(1.0)
	await r.lees([{"t": "1. We doen dit voor de lol.", "kop": true}, {"t": "Is het niet leuk, dan gelden regel 2 tot en met 300 niet."}, {"t": "De oprichters", "klein": true}], [func() -> void: r.handen.wijs_tik(r.wereld.op_scherm(boven))], true)
	r.hoor("golf", -12.0)                                               # heel stil; je hoort het water tegen de stenen
	await r.pauze(1.4)
	if r.gestopt: return
	r.wereld.dier("reiger").houding = "sip"
	await r.zeg("al_een_regel_voor")
	if r.gestopt: return
	r.wereld.dier("reiger").houding = ""
	r.figuur.haal("boven")
	if is_instance_valid(s):
		await k.gooi(s, Vector2(136, 272), 0.5, 20.0)
		if is_instance_valid(s): s.queue_free()
	if r.gestopt: return
	_om()
	r.dan(func() -> void: await k.plons(Vector2(136, 276), -4.0))
	await r.pauze(0.6)

# ------------------------------------------------------------------ 3: is dit leuk?

func _is_dit_leuk() -> void:
	if r.gestopt: return
	r.stap("leuk")
	for kant: int in [0, 3, 1, 3]:
		r.dier_kijkt("raaf", kant)
		await r.pauze(0.35)
	await r.zeg("is_dit_leuk")
	while not r.gestopt:
		var nr := await r.kies(["Ja.", "Nee."])
		if r.gestopt: return
		if nr == 1: break
		_ja += 1
		if _ja >= 3:
			await r.zeg("ik_vind_er_niks_meer_aan")
			break
		await r.zeg("dan_gelden_ze")
		for i in 3:                                                       # en het geruzie begint opnieuw, harder
			for id: String in ["otter", "schildpad", "bever", "reiger"]:
				r.doe(id, "praat", 600)
				if k.dier(id) != null: r.deeltjes("ster", k.dier(id).position - Vector2(0, 50), 1, 8.0)
			r.hoor(["brom", "kwaak", "krijs"][i], -10.0 + _ja * 3.0)
			await r.pauze(0.4)
		await r.zeg("en_nu")
	await k.klap("achter")

# ------------------------------------------------------------------ 4 en 5: erin

func _zonder_bril() -> Node2D:
	var p: Vector2 = k.dier("raaf").position if k.dier("raaf") != null else PLEK["raaf"]
	return k.zet("raaf", "raaf@zonderbril", p, 3)

func _in_het_water() -> void:
	if r.gestopt: return
	r.stap("stil")
	await r.pauze(1.4)                                                 # er geldt niets meer, en niemand weet hoe dat moet
	var n := _zonder_bril()
	r.hoor("klik", -6.0)
	k.plaatje("r_boekje_klein", Vector2(172, 334))
	_bril = k.plaatje("r_brilletje_klein", Vector2(172, 324), r.wereld.laag(Vector2(172, 340)))
	await r.pauze(0.9)
	if r.gestopt: return
	n.draai(1)
	await r.pauze(0.5)
	await k.spring_erin(n, WATER["raaf"], false, DIEP["raaf"])
	if r.gestopt: return
	r.hoor("plons", 2.0)
	r.wereld.beef(Vector2(1, 2), 0.3)
	await r.pauze(0.5)
	r.hoor("juich")
	await k.spring_erin(k.dier("otter"), WATER["otter"], false, DIEP["otter"])
	r.dan(func() -> void: await k.spring_erin(k.dier("bever"), WATER["bever"], true, DIEP["bever"]))
	await r.pauze(0.5)
	r.dan(func() -> void: await k.spring_erin(k.dier("schildpad"), WATER["schildpad"], false, DIEP["schildpad"]))
	await r.pauze(0.7)
	if r.gestopt: return
	_spetter()
	r.stap("spring")
	r._wacht = {"soort": "eigen", "wat": "water"}
	var erin := [false]
	r.handen.vangt = func(p: Vector2) -> bool:
		if r.tas.get_global_rect().has_point(p) or r.gesprek.visible: return false
		var q: Vector2 = r.wereld.van_scherm(p)
		if q.y > 296.0 and not r.figuur.vlak().has_point(q): return _raap(q)
		erin[0] = true
		return true
	var wijs := func() -> void: r.handen.wijs_tik(r.wereld.op_scherm(Vector2(112, 236)))
	r.dan(func() -> void:
		await r.pauze(1.6)
		if not erin[0] and r.op_plek(): wijs.call())
	await r.wacht_op(func() -> bool: return erin[0], [wijs])
	r.handen.vangt = Callable()
	r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	await k.spring_erin(r.figuur, WATER["speler"], false, DIEP["speler"])
	r.doe("speler", "blij", 900)
	await r.pauze(0.8)
	r.stap("klapper")
	r.wereld.dier("puntkomma").houding = ""
	await r.zeg("nu_is_het_leuk")
	await _stil_staan(true)
	await r.zeg("dan_is_het_niet_leuk_meer")
	for i in 3:
		await _stil_staan(false)
		await r.pauze(0.5)
		await _stil_staan(true)
		await r.pauze(0.3)
	await r.zeg("ik_had_niets_moeten_zeggen")
	await _stil_staan(false)

## Ze spetteren zolang het mag.
var _bril: Sprite2D
var _mag := true
var _loopt := false
func _spetter() -> void:
	if _loopt: return
	_loopt = true
	r.dan(func() -> void:
		while r.op_plek() and _loopt:
			await r.pauze(randf_range(0.5, 1.0))
			if not r.op_plek() or not _mag or Hoofd.rust: 
				if Hoofd.rust: return
				continue
			var id: String = ["raaf", "otter", "bever", "schildpad"].pick_random()
			var n := k.dier(id)
			if n == null: continue
			n.doe("blij", 500)
			r.deeltjes("druppel", n.position - Vector2(0, 16), 5, 16.0)
			r.hoor("plonsje", -10.0))
## De bordjes klappen terug, en iedereen verstijft midden in een plons. Of ze klappen om, en het mag weer.
func _stil_staan(ja: bool) -> void:
	if r.gestopt: return
	_mag = not ja
	await k.klap("voor" if ja else "achter", 2.4)
	for id: String in ["raaf", "otter", "bever", "schildpad"]:
		var n := k.dier(id)
		if n == null: continue
		n.houding = "schrik" if ja else ""
		if not ja: r.deeltjes("druppel", n.position - Vector2(0, 14), 6, 16.0)
	if not ja: r.hoor("plons", -8.0)

# ------------------------------------------------------------------ 6: het laatste strookje

func _laatste_strookje() -> void:
	if r.gestopt: return
	r.stap("strookje")
	_spetter()
	var n := k.dier("puntkomma")
	r.hoor("doek")
	n.houding = "wijs"
	r.bord.toon_zin("1. " + REGEL + ".", GOUD)
	r._leg()
	r.dan(func() -> void:                                              # tot er een strookje op zit blijven de bordjes klapperen
		while r.op_plek() and _einde == "" and not Hoofd.rust:
			await k.klap("voor" if k.kant != "voor" else "achter", 1.6)
			await r.pauze(0.8))
	var l := ["En anders ook niet.", "Desalniettemin.", "Tenzij"]
	var desal := false
	while not r.gestopt:
		var nr := await r.kies(l)
		if r.gestopt: return
		var w: String = l[nr]
		r.hoor("plakken")
		if w == "Desalniettemin.":                                         # er verandert niets
			desal = true
			l.erase(w)
			r.bord.toon_zin("1. We doen dit voor de lol. Desalniettemin.", GOUD)
			r._leg()
			n.houding = ""
			await r.zeg("hij_past")
			n.houding = "wijs"
			continue
		_einde = w
		if w == "Tenzij":
			await _tenzij()
			break
		r.bord.toon_zin("1. " + REGEL + ". En anders ook niet.", GOUD)
		r._leg()
		k.onthoud("regel1", REGEL + ". En anders ook niet.")
		await r.pauze(0.5)
		await k.klap("achter", 1.0)
		await r.zeg("dat_gat_is_dicht_3")
		break
	if r.gestopt: return
	n.houding = ""
	await r.pauze(0.6)
	r.bord.weg()

## De zin houdt op bij dat woord, en de bordjes blijven halverwege hangen. Hoe hij afloopt mag het kind bedenken.
func _tenzij() -> void:
	r.stap("tenzij")
	r.bord.toon_zin("1. " + REGEL + ", tenzij ...", GOUD)
	r._leg()
	_mag = false
	await k.klap("scheef", 1.0)
	await r.zeg(["tenzij_wat", "dat_mag_jij_bedenken"])
	if r.gestopt: return
	r.bord.weg()
	r.toon_blad([{"t": "Regel 1", "kop": true}, {"t": REGEL + ", tenzij"}], true)
	var t := await k.typ(1, 36, false, "het regent")
	if r.gestopt: return
	r.blad_weg()
	k.onthoud("regel1", "%s, tenzij %s." % [REGEL, t])
	r.bord.toon_zin("1. %s, tenzij %s." % [REGEL, t], GOUD)
	r._leg()
	r.hoor("pen")
	await r.pauze(1.2)
	await r.zeg("zo_staat_het_er_2")
	_mag = true
	await k.klap("achter", 1.4)

# ------------------------------------------------------------------ 7: en Reiger ook

func _slot() -> void:
	if r.gestopt: return
	r.stap("slot")
	_einde = "ja" if _einde == "" else _einde
	_mag = true
	_spetter()
	r.hoor("plons", -6.0)
	r.wereld.haal_weg("puntkomma")
	var n := k.zet("puntkomma", "wezel", Vector2(128, 302), 1)
	r.hoor("klik", -6.0)                                                # hij doet de knoop dicht
	await r.pauze(0.9)
	if r.gestopt: return
	if not Hoofd.rust and n != null:                                     # hij laat zich voorover vallen, kaarsrecht
		n.set_process(false)
		var t := n.create_tween()
		var van := n.position
		t.tween_method(func(g: float) -> void:
			n.lijf().rotation = g * PI * 0.5
			n.position = van.lerp(WATER["puntkomma"] - Vector2(10, 0), g * g), 0.0, 1.0, 0.8)
		await t.finished
		if r.gestopt: return
		n.lijf().rotation = 0.0
		n.set_process(true)
	r.hoor("plonsje")
	n.zet_neer(k.px(WATER["puntkomma"]))
	n.scale = Vector2.ONE * k.ver_weg(WATER["puntkomma"].y)
	k.drijft(n, false, DIEP["puntkomma"])
	n.draai(0)
	r.deeltjes("druppel", WATER["puntkomma"] - Vector2(0, 8), 3, 6.0)      # de kleinste plons van allemaal
	await r.pauze(1.0)
	if r.gestopt: return
	# Reiger staat als laatste op de kade
	r.stap("reiger")
	r.doe("reiger", "kijk", 900)
	await r.pauze(0.7)
	await k.ga("reiger", Vector2(70, 314))
	if r.gestopt: return
	_pet = k.plaatje("r_petje_klein", Vector2(92, 268), 3100)
	r.hoor("plof", -8.0)
	r.wereld.haal_weg("reiger")
	var q := k.zet("reiger", "reiger@tweebenen", Vector2(70, 314), 1, "stapt")
	await r.pauze(0.9)
	if r.gestopt: return
	r.hoor("plonsje")
	await k.schuif(q, WATER["reiger"], 1.4, 3.0, 2)
	if r.gestopt: return
	k.drijft(q, false, DIEP["reiger"])
	r.dier_kijkt("reiger", 0)
	q.houding = ""
	await r.pauze(0.8)                                                 # en dan, heel langzaam, het andere been. Met sok
	await r.zeg(["nat_is_wat_ooit_nat_was", "die_geldt_niet"])
	if r.gestopt: return
	q.houding = "geniet"
	r.wereld.zet_beeld("fles", "fles", true)                             # er drijft iets voorbij, naar zee
	r.stap("maan")
	if not Hoofd.rust:
		var b: Sprite2D = r.wereld.ding("badkuip")["s"]
		r.wereld.create_tween().tween_property(b, "position:x", b.position.x - 40.0, 6.0)
		var f: Sprite2D = r.wereld.ding("fles")["s"]
		r.wereld.create_tween().tween_property(f, "position", f.position + Vector2(60, 40), 7.0)
	r.hoor("water", -6.0)
	r._wacht = {"soort": "eigen", "wat": "maan"}
	var klaar := [false]
	r.handen.vangt = func(p: Vector2) -> bool:
		var v: Vector2 = r.wereld.van_scherm(p)
		if Rect2(70, 232, 44, 42).has_point(v): return _petje()
		if _raap(v): return true
		return false
	await r.tot(func() -> bool: return klaar[0], 7.0 if not Hoofd.vlug else 1.5)
	r.handen.vangt = Callable()
	r._wacht = {"soort": "", "wat": ""}

# ------------------------------------------------------------------ kleine dingen om te vinden

## De bril van Raaf: je kijkt erdoor, en het allerlaatste bordje wordt scherp.
var _pet: Sprite2D
func _raap(q: Vector2) -> bool:
	if not is_instance_valid(_bril) or not Rect2(150, 300, 44, 40).has_point(q) or r.blad.visible: return false
	r.hoor("tinkel")
	k.zijpad(func() -> void: await r.lees([{"t": "299.", "kop": true}, {"t": "Regel 1 wordt goed bewaard.", "klein": true}]))
	return true
func _petje() -> bool:
	if not is_instance_valid(_pet): return false
	_pet.queue_free()
	r.hoor("plof")
	r.zeg("volgende_otter")
	return true

func vlakken() -> Dictionary: return {"water": r.handen._scherm(Rect2(104, 226, 16, 12)), "maan": r.handen._scherm(Rect2(140, 150, 10, 10))}
func kind() -> Array:
	match str(r._wacht["wat"]):
		"water": return [["tik", "water"]]
	return []
