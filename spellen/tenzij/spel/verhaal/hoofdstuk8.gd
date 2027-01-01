# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 2 (Artikel 9), hoofdstukje 3: Tien stappen. Woord voor woord naar verhalen/uitgeschreven/tenzij-2.md.
## Bever hing ze op. Haar oudste bordje houdt iedereen bij de deur weg, zijzelf ook. Maar er staat alleen dat je de laatste tien stappen niet zet; en wie geen stap zet, overtreedt het niet.
const KIST := Vector2(66, 286)
var r: Regie
var k: Kade
var _bezig := false
var _over := ""                         ## hoe je over de lichte stenen kwam
var _gezegd := {}

func speel(regie: Regie) -> void:
	r = regie
	k = Kade.new(r)
	await r.begin("sluiskade", {"staplek": "speler", "dicht": ["straat"], "blijf": true}, _zet_klaar)
	for d: Callable in [_stappen_in_het_donker, _betrapt, _het_hangt_nog_niet, _dertig_jaar, _artikel_tien, _stippellijn, _tien_stappen, _bever_ook].slice(mini(Hoofd.begin_bij(), 6)): if not r.gestopt: await d.call()
	if not r.gestopt: await _van_dichtbij()
	await r.klaar(9)

func _zet_klaar() -> void:
	var van := Hoofd.begin_bij()
	k.klaarzetten(4 if van < 2 else 3, true)
	r.figuur.zet_neer(k.px(Kade.STREEP))
	r.figuur.draai(3)
	var m: Node2D = r.wereld.dier("maatje")
	m.zet_neer(k.px(Vector2(28, 300)))
	m.draai(0)
	k.emmer("maatje", true, "k_emmertje#boven", Vector2(0, 12))
	r.vul_tas([])
	k.wat_hangt(4 if van < 2 else 3)
	r.figuur.zet("hand", "emmer")
	r.handen.los = {}
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.bij_tik = _tik
	r.bij_verandering = k.kijk_door_emmer
	r.fluistert = van < 2
	if van >= 1:
		_licht()
		_zet_bever(Vector2(132, 312))

func _nu(wat: String) -> void: r._wacht = {"soort": "eigen", "wat": wat}
func _licht() -> void:
	r.wereld.zet_beeld("lantaarn", "lantaarn#aan")
	r.hoor("klik")
func _zet_bever(waar: Vector2) -> void:
	k.zet("bever", "bever@sluis", waar, 3)
	k.emmer("bever", true, "k_zuidwester#boven", Vector2(0, 15))      # haar zuidwester, tot over haar ogen: dan ziet ze de sluis niet

# ------------------------------------------------------------------ 1. wie er tikt

func _stappen_in_het_donker() -> void:
	r.stap("donker")
	await r.pauze(0.5)
	for i in 5:
		if r.gestopt: return
		r.hoor("stap_steen", -2.0 + i)
		await r.pauze(0.22)
		r.hoor("klop", -12.0 + i * 2.0)
		await r.pauze(0.3)
	await r.tik("lantaarn", ["lantaarn_is_uit", "dan_zien_wij_wie_er_tikt"])
	if r.gestopt: return
	_licht()
	_zet_bever(Vector2(132, 312))
	r.doe("speler", "schrik", 500)
	r.doe("maatje", "schrik", 500)
	r.deeltjes("ster", Vector2(132, 262), 5, 14.0)
	await r.pauze(0.7)

func _betrapt() -> void:
	r.stap("betrapt")
	await r.zeg(["een_betrapt", "twee_ik_hing_ze_op", "drie_alle_vier"])
	if r.gestopt: return
	await k.ga("bever", Vector2(66, 322))
	if r.gestopt: return
	r.hoor("krak")
	r.wereld.beef(Vector2(1, 0), 0.2)
	await _gooi_in_het_water()
	r.fluistert = false
	k.wat_hangt(3)
	await r.zeg("fluisteren_was_onzin")
	r.dan(func() -> void: await k.ga("bever", Vector2(132, 312)))

## Het vierde bordje gaat het water in.
func _gooi_in_het_water() -> void:
	var van: Vector2 = r.wereld.ding_vlak("bord3").get_center() if r.op_plek() else Vector2.ZERO
	var p: Vector2 = r.wereld.van_scherm(van) if r.op_plek() else Vector2.ZERO
	k.haal_bord(3)
	if r.gestopt: return
	r.zet_ding("bord_water", "k_bordje", Vector2(132, 264))
	var s: Sprite2D = r.wereld.ding("bord_water")["s"]
	var naar := s.position
	if not Hoofd.rust:
		var t := s.create_tween()
		t.tween_method(func(g: float) -> void:
			s.position = p.lerp(naar, g) - Vector2(0, sin(g * PI) * 60.0)
			s.rotation = g * TAU * 1.5, 0.0, 1.0, 0.7)
		await t.finished
	if r.gestopt: return
	r.hoor("plons")
	r.deeltjes("druppel", Vector2(132, 262), 12, 16.0)
	s.rotation = PI                                                   # het drijft ondersteboven
	s.flip_h = true
	r.handen.vind = ["bord_water", "zuidwester"]

# ------------------------------------------------------------------ 2. een bordje in een poot

func _het_hangt_nog_niet() -> void:
	if r.gestopt: return
	r.stap("nog_niet")
	r.dier_kijkt("bever", 3)
	r.bord.toon_zin("Wie de kade op komt, gaat meteen weer weg.", Color("#8A7A6A"))
	r._leg()
	await r.lees_bord()
	await r.pauze(0.5)
	await r.zeg(["het_hangt_nog_niet", "ze_werden_steeds_slechter"])

func _dertig_jaar() -> void:
	if r.gestopt: return
	r.stap("dertig")
	await r.tik("bever")
	await r.zeg(["die_oude_is_van_mij", "er_speelden_kinderen", "ik_vergat_iemand"])
	if r.gestopt: return
	await k.ga("bever", Vector2(104, 284))                            # een poot over de lichte stenen: hij blijft in de lucht hangen
	if r.gestopt: return
	k.dier("bever").houding = "stapA"
	await r.pauze(1.1)
	if r.gestopt: return
	k.dier("bever").houding = ""
	r.hoor("een_voet", -4.0)
	await r.zeg("vier_mezelf")
	r.dan(func() -> void: await k.ga("bever", Vector2(132, 312)))

# ------------------------------------------------------------------ 3. onder het mos

func _artikel_tien() -> void:
	if r.gestopt: return
	r.stap("artikel10")
	var m: Node2D = r.wereld.dier("maatje")
	r.hoor("zwiep")
	await k.ga("maatje", Vector2(38, 272))
	if r.gestopt: return
	m.doe("hap", 900)
	r.deeltjes("blad", Vector2(64, 112), 8, 16.0)
	r.hoor("veeg")
	await k.steen(true)
	if r.gestopt: return
	r.dan(func() -> void: await k.ga("maatje", Vector2(28, 302)))
	await r.zeg(["hij_hangt_op_de_deur", "daar_kom_ik_niet"])

func _stippellijn() -> void:
	if r.gestopt: return
	r.stap("stippellijn")
	r.handen.los = {"emmers": "emmer"}
	r.handen.mag_slepen = true
	r.handen.vind = ["bord_water", "bord4"]
	var om := [false]
	r.handen.figuur_tik = func() -> void:
		if r.figuur.t["boven"] == "emmer": om[0] = true
		else: r.hoor("zwiep", -6.0)
	_nu("gat")
	var doe := func() -> void:
		if not r.op_plek(): return
		if r.figuur.t["boven"] == "emmer": r.handen.wijs_tik(r.handen._scherm(r.figuur.vlak()).get_center())
		else: r.handen.doe_voor(r.handen._kring("hand"), r.handen._kring("boven"), "emmer")
	await r.wacht_op(func() -> bool: return om[0], [doe])
	r.handen.figuur_tik = Callable()
	r.handen.los = {}
	if r.gestopt: return
	r.handen.mag_slepen = false
	r.figuur.draai(0)
	await k.oud_bord("kade_stappen", ["het_woord_waar_het_om_gaat", "gaan_zonder_stappen"])
	if r.gestopt: return
	await r.zeg(["daar_zit_een_stippellijn", "al_dertig_jaar", "drie_stilte"])
	if r.gestopt: return
	await r.pauze(1.4)                                                # na drie komt er niets
	r.figuur.haal("boven")
	k.oud_bord_weg()
	r.figuur.zet("hand", "emmer")
	r.figuur.draai(3)
	r.doe("bever", "kijk", 1200)
	await r.pauze(0.8)

# ------------------------------------------------------------------ 4. de laatste tien stappen, zonder een stap

## Alles wat klopt met de letter werkt: plat, in de badkuip, in twee emmers, en op alles wat rolt, glijdt of drijft.
func _tien_stappen() -> void:
	if r.gestopt: return
	r.stap("tien")
	r.handen.mag_slepen = true
	r.vul_tas(["rolplank", "koekenpan", "kussen", "slee", "laars"])
	r.handen.los = {"badkuip": "badkuip", "emmers": "emmers"}
	r.handen.vind = ["bord4", "deur", "bord_water"]
	r.handen.wil = "voet"
	_nu("stenen")
	var doe := func() -> void:
		if not r.op_plek() or _bezig: return
		if int(r.figuur.t["benen"]) == 0 or Regels.mag("oud", r.figuur.t): r.handen.wijs_tik(r._vlak_van("bord4").get_center())
		else: r.handen.doe_voor(r.handen._vlak_los("badkuip").get_center(), r.handen._kring("voet"), "badkuip")
	await r.wacht_op(func() -> bool: return _over != "", [func() -> void: if not _bezig: r.handen.wijs_tik(r._vlak_van("bord4").get_center()),
		[func() -> void: if not _bezig: await r.zeg("wat_kunt_u_nog_meer"), doe], [func() -> void: if not _bezig: await r.zeg("u_kunt_plat"), doe], doe])
	r.handen.wil = ""
	r._wacht = {"soort": "", "wat": ""}

func _tik(wat: String) -> void:
	if _bezig or r._wacht["soort"] != "eigen": return
	_bezig = true
	var was: Dictionary = r._wacht
	match wat:
		"bord4", "deur": if was["wat"] == "stenen": await _probeer()
		"bord_water":                                                   # een eend zwemt erlangs en kwaakt, keihard
			r.wereld.speel_grapje("eenden")
			await r.pauze(0.8)
		"bever": if was["wat"] in ["stenen", "gat"]:
			k.emmer("bever", false)
			r.dier_kijkt("bever", 1)
			await r.pauze(0.4)
			r.hoor("zwiep", -4.0)
			r.dier_kijkt("bever", 3)
			k.emmer("bever", true, "k_zuidwester#boven", Vector2(0, 15))
			await r.zeg("een_daarom")
		"kraan": await r.zeg("daar_doe_ik_alles_mee")
	_bezig = false

func _probeer() -> void:
	var t: Dictionary = r.figuur.t.duplicate()
	r.handen.mag_slepen = false
	if Regels.mag("oud", t):
		_over = "plat" if int(t["benen"]) == 0 else str(t["voet"])
		r.handen.los = {}
		if _over == "plat":
			r.hoor("roeispaan")
			await k.rol(r.figuur, Kade.DEUR, 1.2, 2.0)
		elif "drijft" in Regels.ding(_over)["is"]:                      # langs de kade, over het water
			await k.schuif(r.figuur, Vector2(116, 268), 0.5, 20.0)
			if r.gestopt: return
			r.hoor("plons")
			r.deeltjes("druppel", Vector2(116, 266), 12, 18.0)
			r.dan(func() -> void:
				for i in 4:
					r.hoor("roeispaan", -8.0)
					await r.pauze(0.4))
			await k.schuif(r.figuur, Vector2(112, 242), 1.5, 2.0, 4)
			await k.schuif(r.figuur, Kade.DEUR, 0.5, 14.0)
		elif _over == "emmers":
			r.dan(func() -> void:
				for i in 6:
					r.hoor("klop", -4.0)
					await r.pauze(0.24))
			await k.schuif(r.figuur, Kade.DEUR, 1.5, 7.0, 6)
		else:
			r.hoor("zwiep")
			await k.schuif(r.figuur, Kade.DEUR, 1.1)
		if r.gestopt: return
		r.hoor("gelukt")
		r.doe("speler", "blij", 800)
		await r.pauze(0.7)
		return
	r.hoor("een_voet")
	await k.schuif(r.figuur, Kade.STREEP + Vector2(3, -12), 0.5, 12.0)  # hij hangt boven de stenen; verder gaat het niet
	await r.pauze(0.6)
	r.hoor("boing", -4.0)
	await k.schuif(r.figuur, Kade.STREEP, 0.3)
	if r.gestopt: return
	r.handen.mag_slepen = true                                          # wie nu al iets bedenkt, hoeft niet te wachten tot Puntkomma uitgepraat is
	if int(t["benen"]) == 1 and not _gezegd.has("been"):
		_gezegd["been"] = true
		r.dier_kijkt("maatje", 0)
		await k.schuif(r.wereld.dier("maatje"), Vector2(36, 286), 0.4, 10.0)      # Puntkomma probeert het ook, en valt om
		if r.gestopt: return
		r.hoor("plof")
		r.wereld.dier("maatje").houding = "lig"
		await r.zeg("dat_is_een_stap")
		if r.gestopt: return
		r.wereld.dier("maatje").houding = ""
		r.dan(func() -> void: await k.ga("maatje", Vector2(28, 302)))
	elif str(t["voet"]) != "": await r.zeg_zelf("puntkomma", "%s gaat nergens heen; en u dus ook niet." % Regels.hoofdletter(Regels.een(t["voet"])))
	elif not _gezegd.has("negen"):
		_gezegd["negen"] = true
		await r.zeg("negen_grote_stappen")
	else: await r.zeg("wat_kunt_u_nog_meer")

# ------------------------------------------------------------------ 5. en Bever

func _bever_ook() -> void:
	if r.gestopt: return
	r.stap("bever")
	r.handen_leeg()
	r.figuur.stand(2)
	r.figuur.draai(3)
	var b := k.dier("bever")
	if b == null: return
	await k.ga("bever", Vector2(124, 296))
	if r.gestopt: return
	await k.schuif(b, Vector2(132, 270), 0.4, 8.0)                      # zonder plons
	r.deeltjes("druppel", Vector2(132, 268), 4, 12.0)
	for p: Vector2 in [Vector2(150, 256), Vector2(128, 244)]:
		r.hoor("roeispaan", -10.0)
		await k.schuif(b, p, 0.7, 2.0, 2)
	if r.gestopt: return
	b.draai(1)
	r.hoor("klop", -10.0)
	await r.zeg("een_dertig_jaar")
	if r.gestopt: return
	r.dan(func() -> void:                                              # Puntkomma steekt over in jouw emmer
		await k.schuif(r.wereld.dier("maatje"), Vector2(52, 268), 0.8, 6.0, 4)
		r.hoor("klop", -6.0))
	var n := k.zet("raaf", "raaf", Vector2(196, 158), 3)               # hoog op de kraan zit iemand, en hij schrijft
	n.houding = "leest"
	n.z_index = 3000
	r.wijs("raaf")
	await r.pauze(1.6)

## Van dichtbij is de deur enorm.
func _van_dichtbij() -> void:
	r.stap("dichtbij")
	await r.begin("sluisdeur", {"staplek": "speler", "blijf": true, "dicht": ["kade"]}, func() -> void:
		var w := r.wereld
		w.zet_licht("avond")
		w.zet_beeld("lantaarn", "lantaarn#aan")
		for d: String in ["scheur", "straal", "emmer", "kijkgat"]: w.toon_ding(d, false)
		r.vul_tas([])
		r.handen.mag_slepen = false
		r.handen.mag_lopen = false
		r.bij_tik = Callable()
		r.bij_verandering = Callable()
		k.zet("bever", "bever@sluis", Vector2(182, 312), 1)
		k.emmer("maatje", true, "k_emmertje#boven", Vector2(0, 2))
		r.figuur.draai(0))
	if r.gestopt: return
	await r.pauze(0.8)
	r.hoor("druppel")
	await r.pauze(0.6)
	if r.gestopt: return
	r.wereld.toon_ding("scheur", true)
	r.hoor("krak", -6.0)
	await r.zeg("nou_zie_je_het")
	for i in 3:
		if r.gestopt: return
		r.deeltjes("druppel", Vector2(104, 180 + i * 30), 2, 2.0)
		r.hoor("druppel")
		await r.pauze(0.7)

func vlakken() -> Dictionary:
	var uit := {}
	if is_instance_valid(k._oud):
		uit["oud"] = Rect2(k._oud._midden() - Vector2(10, 10) + Vector2(0, 40), Vector2(20, 20))
		for w: String in ["kade_niemand", "kade_stappen"]: uit["oud:" + w] = k._oud.vlak(w)
	if is_instance_valid(k._steen): uit["steen"] = Rect2(k._steen.global_position + k._steen.size * Vector2(0.1, 0.6), k._steen.size * Vector2(0.8, 0.3))
	return uit

var _poging := 0
func kind() -> Array:
	match str(r._wacht["wat"]):
		"mos": return [["veeg", "steen"]]
		"gat": return [["tik", "figuur"]] if r.figuur.t["boven"] == "emmer" else [["sleep", "hand", "kring:boven"]]
		"oudbord": return [["tik", "oud"], ["tik", "oud:kade_stappen"]]
		"stenen": return [["tik", "ding:bord4"], ["tik", "figuur"], ["tik", "ding:bord4"], ["sleep", "los:badkuip", "kring:voet"], ["tik", "ding:bord4"]]
	return []
