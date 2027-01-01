# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3 (De race met driehonderd regels), hoofdstukje 3: Klem. Woord voor woord naar verhalen/uitgeschreven/tenzij-3.md.
## Regel 88: een boot met een natte vlag vertrekt niet eerder dan de boot naast hem. Raaf maakt jouw vlag nat, regel 212 maakt de zijne nat, en dan wachten jullie op elkaar.
## Er is geen lijst met goede antwoorden: weg mag je als je vlag nooit nat was, als je geen vlag hebt, als er niemand naast je ligt, of als jullie tegelijk gaan.
const TAS_ALTIJD := ["emmer"]
var r: Regie
var k: Start
var _vlag := "droog"                    ## "droog", "nat", "gedroogd" (ooit nat), "zakdoek" (nooit nat), of "" (hij staat op de kade)
var _dicht := false                     ## er zit iets boven je vlag
var _naast := true                      ## Raaf ligt binnen een armlengte
var _touw := false
var _weg := ""                          ## hoe je wegkwam
var _bezig := false
var _pakje := false
var _o_weg := false
var _gezegd := {}

func speel(regie: Regie) -> void:
	r = regie
	k = Start.new(r)
	await r.begin("startsteiger", {"staplek": "speler", "dicht": ["stad"], "blijf": true}, _zet_klaar)
	for d: Callable in [_twee_bordjes, _raaf_spat, _de_start, _klem, _door_de_sluis].slice(mini(Hoofd.begin_bij(), 4)): if not r.gestopt: await d.call()
	await r.klaar(14)

func _zet_klaar() -> void:
	var van := Hoofd.begin_bij()
	k.klaar()
	k.zet_schildpad(Vector2(208, 204))
	k.zet("bever", "bever@sluis", Start.KADE_BEVER, 3)
	if k.rijmde("advocaat"): k.zet("meeuw", "meeuw@toga", Vector2(44, 334), 0)
	var l: Array = TAS_ALTIJD.duplicate()
	for q: String in ["pet", "trompet", "raket", "krijt", "geit"]: if k.rijmde(q): l.append({"geit": "geitenbel"}.get(q, q))
	r.vul_tas(l + ["touw"])
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.handen.vind = ["bootraaf_voor", "soldaatje", "tomaat"]
	r.bij_tik = _tik
	if van >= 2:
		_vlag = "nat"
		k.vlag("nat")
		r.wereld.zet_beeld("vlagraaf", "vlagraaf#nat", true)
	if van >= 3:
		r.wereld.toon_ding("streep", false)
		r.wereld.toon_ding("boototter", false)
		r.wereld.haal_weg("otter")
	if van == 4:
		_weg = "touw"
		_leg_touw()

# ------------------------------------------------------------------ 1: twee bordjes, en even de tijd

func _twee_bordjes() -> void:
	r.stap("bordjes")
	await r.pauze(0.8)
	await r.tik("bord2")
	await r.lees_regel("race88")
	await r.zeg("achtentachtig")
	await r.tik("bord3")
	await r.lees_regel("race212")
	if r.gestopt: return
	r.stap("tijd")
	# wie zijn vlag beschermt is Raaf voor: leg er iets overheen, of hou het er zelf boven
	r.handen.mag_slepen = true
	r.handen.los = {"vlag": "vlag"}
	r.handen.doelen["vlag"] = r._doel.bind("vlag")
	r.handen.gelegd.connect(_gelegd)
	r._wacht = {"soort": "eigen", "wat": "tijd"}
	await r.tot(func() -> bool: return _dicht or _beschermt(), 12.0 if not Hoofd.vlug else 3.0)
	r._wacht = {"soort": "", "wat": ""}
	if not _dicht and not _beschermt(): await r.pauze(0.4)

## De vlag in je hand, en iets boven je hoofd: dan valt de spat daarop.
func _beschermt() -> bool: return r.op_plek() and r.figuur.t["hand"] in ["vlag", "vlag_nat"] and r.figuur.t["boven"] != ""

func _gelegd(id: String, waar: String) -> void:
	if waar == "vlag":                                                 # over de vlag heen
		if id in ["zakdoek", "pakje"] and r._stap == "klem": return _nieuwe_vlag()
		r.handen.terug_naar(id)
		if r._stap != "tijd" or id in ["vlag", "touw"]: return
		_dicht = true
		var s := k.plaatje_van_ding(id, Vector2(181, 196), r.wereld.ding("vlag")["s"].z_index + 2)
		s.set_meta("dak", true)
		k.erbij["jij"].append(s)
		r.tas.weg[id] = true
		r.hoor("plof")
		return
	match id:
		"vlag":
			if waar == "kade": _vlag_naar_de_kade()
			else:
				k._vlagnaam.hide()
				if waar == "boven" and r._stap == "klem": _drogen()
		"touw":
			if waar == "bootraaf":
				_leg_touw()
				return
			if waar == "kade": r.handen.terug_naar(id)
		"zakdoek", "pakje": if waar in Regels.PLEKKEN:
			r.figuur.haal(waar, false)
			r.handen.terug_naar(id)
		_: if waar in ["bootraaf", "kade"]: r.handen.terug_naar(id)

# ------------------------------------------------------------------ 2: de spat, en de spat terug

func _raaf_spat() -> void:
	if r.gestopt: return
	r.stap("spat")
	r.handen.mag_slepen = false
	r.wereld.dier("raaf").houding = ""
	r.hoor("klapper", -8.0)
	await r.pauze(0.5)
	var droog := _dicht or _beschermt()
	await k.spat()
	if r.gestopt: return
	if droog:
		r.hoor("tik")
		r.deeltjes("druppel", Vector2(181, 176), 10, 16.0)
	else:
		_vlag = "nat"
		if r.figuur.t["hand"] == "vlag": r.figuur.haal("hand")
		r.handen.terug_naar("vlag")
		k.vlag("nat")
		r.hoor("plonsje")
	if k.rijmde("advocaat"):
		r.wereld.dier("meeuw").houding = "krijst"
		await r.zeg("bezwaar")
		if not r.gestopt: r.wereld.dier("meeuw").houding = ""
	else: await r.pauze(0.4)
	if droog: await r.zeg("hm_2")
	await k.golf()
	if r.gestopt: return
	r.doe("raaf", "kijk", 900)
	await r.pauze(0.5)
	await r.zeg("ik_hoef_nergens_heen")
	r.handen_leeg()
	_dicht = false
	for q: Variant in k.erbij["jij"].duplicate(): if is_instance_valid(q) and q.has_meta("dak"): q.queue_free()
	if r.op_plek(): for id: String in r.tas.weg.keys(): r.tas.weg.erase(id)

# ------------------------------------------------------------------ 3: de start

func _de_start() -> void:
	if r.gestopt: return
	r.stap("start")
	r.wereld.dier("raaf").houding = "leest"
	var s := k.plaatje("r_startvlag#0", Vector2(226, 166), 3000)
	r.hoor("doek")
	await r.zeg("op_uw_plaatsen")
	if k.rijmde("soldaat") and r.op_plek():                             # hij salueert, en valt in het water
		r.wereld.zet_beeld("soldaatje", "soldaatje#groet")
		r.dan(func() -> void:
			await r.pauze(1.1)
			if not r.op_plek(): return
			r.wereld.zet_beeld("soldaatje", "soldaatje#valt")
			await r.pauze(0.3)
			r.hoor("plonsje")
			if r.op_plek(): r.wereld.zet_beeld("soldaatje", "niets"))
	await r.zeg("een_open")
	if r.gestopt: return
	Race.wissel(s, "r_startvlag#1")
	r.hoor("toeter")
	r.hoor("sluisdeur")
	r.wereld.toon_ding("streep", false)
	r.hoor("water")
	r.dan(func() -> void: await k.vaar(["otter"], 1.0, 0.0, 2.6))          # Otter schiet weg
	r.hoor("zwiep")
	await r.pauze(0.9)
	_schildpad_drijft()
	r.hoor("juich", -6.0)
	r.wereld.speel_grapje("tribune")
	await r.pauze(0.9)
	if is_instance_valid(s): s.queue_free()
	if r.gestopt: return
	if _vlag == "droog":
		_weg = "droog"
		return
	r.doe("speler", "schrik", 500)
	r.hoor("roeispaan")
	await k.schuif_boot("jij", Vector2(0, -3), 0.2)                       # geen duim vooruit
	await k.schuif_boot("jij", Vector2(0, 3), 0.2)
	await r.zeg("wij_wachten_op_hem")

var _dobbert := false
func _schildpad_drijft() -> void:
	if _dobbert or not is_instance_valid(k.schildpad): return
	_dobbert = true
	r.dan(func() -> void:
		var n := k.schildpad
		for i in 60:
			if r.gestopt or not is_instance_valid(n): return
			n.position += Vector2(-0.4, -0.7)
			n.scale = Vector2.ONE * (1.0 - i * 0.007)
			await r.pauze(1.0))

# ------------------------------------------------------------------ 4: klem

func _klem() -> void:
	if r.gestopt: return
	if _weg != "": return
	r.stap("klem")
	r.handen.mag_slepen = true
	r.handen.wil = ""
	r.handen.los = {"vlag": "vlag"}
	r.handen.vind = ["bootraaf_voor", "badkuip", "soldaatje", "tomaat", "bord2"]
	r.handen.doelen["vlag"] = r._doel.bind("vlag")
	r.handen.doelen["bootraaf"] = func() -> Rect2: return r.handen._scherm(Rect2(6, 214, 82, 40))
	r.handen.doelen["kade"] = func() -> Rect2: return r.handen._scherm(Rect2(66, 300, 132, 44))
	if not r.handen.gelegd.is_connected(_gelegd): r.handen.gelegd.connect(_gelegd)
	r.handen.veeg = _veeg
	r.handen.vangt = _vangt
	r._wacht = {"soort": "eigen", "wat": "klem"}
	await r.wacht_op(func() -> bool: return _weg != "", ["niet_eerder_dan_hij", ["er_ligt_een_touw", func() -> void: if _weg == "" and "touw" in r.tas.spullen: r.handen.doe_voor(r.tas.global_position + r.tas.vak("touw").get_center(), r.handen._scherm(Rect2(6, 214, 82, 40)).get_center(), "touw")]])
	r._wacht = {"soort": "", "wat": ""}
	r.handen.veeg = Callable()
	r.handen.vangt = Callable()
	r.handen.mag_slepen = false
	for d: String in ["vlag", "bootraaf", "kade"]: r.handen.doelen.erase(d)

## Mag je nu weg? Dat zegt regel 88, en niemand anders.
func _mag() -> bool: return _vlag in ["droog", "zakdoek", ""] or not _naast

## Drogen: hij wordt droog. Maar nat is wat ooit nat was.
func _drogen() -> void:
	if _bezig: return
	_bezig = true
	r.hoor("doek")
	for i in 3:
		r.deeltjes("druppel", r.figuur.position - Vector2(0, 70), 3, 14.0)
		await r.pauze(0.4)
	if r.gestopt: return
	_vlag = "gedroogd"
	r.figuur.haal("boven")
	r.handen.terug_naar("vlag")
	k.vlag("droog")
	r.hoor("glinster", -6.0)
	await r.zeg("droog_maar_ooit_nat")
	_bezig = false

## Je vlag van de badkuip af, op de kade: jouw boot heeft er geen meer.
func _vlag_naar_de_kade() -> void:
	if _bezig or r._stap != "klem": return
	_bezig = true
	r.handen._herkomst.erase("vlag")
	r.handen.los = {}
	k.vlag("")
	var s := k.plaatje("r_vlag_nat" if _vlag == "nat" else "r_vlag", Vector2(176, 332))
	r.hoor("klop")
	_vlag = ""
	k.vlag_eraf = true
	await r.pauze(0.3)
	await r.zeg("geen_vlag_geen_natte")
	_bezig = false
	if is_instance_valid(s): s.set_meta("vlag", true)
	_weg = "geen"

## Puntkomma voelt in zijn binnenzak: een doek die nog nooit nat was.
func _pak_zakdoek() -> void:
	if _pakje or _bezig: return
	_pakje = true
	_bezig = true
	r.doe("puntkomma", "friemelt", 900)
	r.hoor("papier")
	await r.pauze(0.6)
	await r.zeg("dit_is_een_doek")
	if not r.gestopt:
		r.tas.erbij("zakdoek")
		r.hoor("tas_in")
	_bezig = false
func _nieuwe_vlag() -> void:
	if _bezig: return
	_bezig = true
	r.tas.vul(r.tas.spullen.filter(func(q: String) -> bool: return q != "zakdoek"))
	r.hoor("doek")
	_vlag = "zakdoek"
	k.vlag("zakdoek")
	r.deeltjes("ster", Vector2(181, 190), 5, 12.0)
	await r.pauze(0.5)
	r.wereld.dier("raaf").houding = "wijs"                             # hij tilt zijn vleugel op voor een tweede spat ... en laat hem weer zakken
	await r.pauze(0.7)
	r.hoor("plonsje", -8.0)
	r.deeltjes("druppel", Vector2(40, 246), 4, 10.0)
	await r.pauze(0.5)
	if r.op_plek(): r.wereld.dier("raaf").houding = "leest"
	_bezig = false
	_weg = "zakdoek"

## Je duwt zijn band weg: nu ligt er niemand naast je, een tel of twee. Dan peddelt hij terug.
func _duw() -> void:
	if _bezig or _touw: return
	_bezig = true
	r.hoor("boing")
	await k.schuif_boot("raaf", Vector2(-44, 4), 0.5)
	_naast = false
	_bezig = false
	await r.tot(func() -> bool: return _weg != "", 2.6)
	if r.gestopt or _weg != "": return
	_bezig = true
	r.hoor("roeispaan")
	await k.schuif_boot("raaf", Vector2(44, -4), 0.7)
	_naast = true
	await r.zeg("ik_blijf")
	_bezig = false

## De naam eraf, met een natte vinger. Zonder naam is het geen boot ...
var _gewreven := 0.0
func _veeg(p: Vector2, ver: float) -> void:
	if _o_weg or _bezig or not Rect2(24, 226, 44, 30).has_point(r.wereld.van_scherm(p)): return
	_gewreven += minf(ver, 20.0)
	if int(_gewreven) % 30 < 10: r.hoor("veeg", -8.0)
	if _gewreven < 90.0: return
	_o_weg = true
	_bezig = true
	var v := O_weg.new()
	v.z_index = r.wereld.ding("bootraaf_voor")["s"].z_index + 1
	r.wereld.toneel().add_child(v)
	k.erbij["raaf"].append(v)
	r.hoor("glinster", -6.0)
	await r.zeg("hij_blijft_een_o")
	_bezig = false
class O_weg extends Node2D:
	func _draw() -> void: draw_rect(Rect2(35, 235, 18, 15), Color("3c3a52"))

func _leg_touw() -> void:
	_touw = true
	r.tas.vul(r.tas.spullen.filter(func(q: String) -> bool: return q != "touw"))
	r.wereld.zet_beeld("knoop", "knoop")
	k.erbij["jij"].append(r.wereld.ding("knoop")["s"])
	r.hoor("touw")
	_weg = "touw"

## Een tik op het water voor je boot: wegvaren, als het mag.
func _vangt(p: Vector2) -> bool:
	if r.gesprek.visible or r.tas.get_global_rect().has_point(p): return false
	var q: Vector2 = r.wereld.van_scherm(p)
	if Rect2(84, 140, 110, 88).has_point(q) and r.wereld.dier("speler").vlak().has_point(q) == false and not r.wereld.dier("puntkomma").vlak().has_point(q):
		_vertrek()
		return true
	return false
func _vertrek() -> void:
	if _bezig: return
	if _mag():
		_weg = "duw" if not _naast else "droog" if _vlag == "droog" else _vlag
		return
	_bezig = true
	r.hoor("roeispaan")
	await k.schuif_boot("jij", Vector2(0, -4), 0.2)
	r.hoor("boing", -6.0)
	await k.schuif_boot("jij", Vector2(0, 4), 0.25)
	_bezig = false

func _tik(wat: String) -> void:
	if r.gesprek.visible: return
	match wat:
		"raaf", "bootraaf_voor", "bootraaf":
			if r._stap == "tijd":
				if not _gezegd.has("lees"):
					_gezegd["lees"] = true
					await r.zeg("jij_zou_ook_wat_moeten_doen")
			elif r._stap == "klem": await _duw()
			elif wat != "raaf" and r._stap in ["bordjes", "tijd"]: await k.zijpad(func() -> void: await r.lees([{"t": "O", "kop": true}, {"t": "drijft vermoedelijk", "klein": true}]))
		"puntkomma": if r._stap == "klem": await _pak_zakdoek()
		"schildpad": if not _gezegd.has("schildpad"):
			_gezegd["schildpad"] = true
			await r.zeg("als_boot_en_als_schipper")
		"bord2": if r._stap == "klem":                                   # de regel nog eens lezen
			await k.zijpad(func() -> void: await r.lees_regel("race88"))
		"tomaat":
			r.hoor("plof", -8.0)
		"meeuw":
			r.wereld.dier("meeuw").doe("krijst", 700)
			r.hoor("meeuw")

# ------------------------------------------------------------------ 5 en 6: samen weg

func _door_de_sluis() -> void:
	if r.gestopt: return
	k.onthoud("weg", _weg)
	if _weg == "touw":
		r.stap("touw")
		r.wereld.dier("raaf").houding = ""
		r.hoor("touw")
		await r.pauze(0.5)
		await r.zeg(["niet_hetzelfde_als_nooit", "wie_heeft_jou_dat_geleerd"])
		if r.gestopt: return
		r.doe("puntkomma", "blij", 700)
		await r.pauze(0.6)
		await r.zeg("ik_tel")
		await _tellen()
	elif _weg == "droog":
		r.stap("droog")
		r._wacht = {"soort": "eigen", "wat": "water"}
		r.handen.vangt = _vangt_weg
		var wijs := func() -> void: r.handen.wijs_tik(r.wereld.op_scherm(Vector2(140, 190)))
		wijs.call()
		await r.wacht_op(func() -> bool: return _gaat, [wijs])
		r.handen.vangt = Callable()
		r._wacht = {"soort": "", "wat": ""}
	if r.gestopt: return
	r.stap("weg")
	var samen := ["jij", "raaf"]
	r.wereld.dier("raaf").houding = "leest"
	r.hoor("gelukt")
	r.hoor("water")
	r.dan(_flits)
	r.dan(func() -> void: await k.vaar(samen, 1.0, 0.16, 5.5))
	await r.pauze(1.2)
	await r.zeg("nog_nooit_gezien")
	await r.zeg("honderdveertien")
	if _weg in ["zakdoek", "geen"] and not r.gestopt:                     # dat gat is ook weer dicht
		r.doe("reiger", "krast", 900)
		r.hoor("plakken")
		r.bord.toon_zin(Kade.zonder(Regels.regel("race88")["tekst"]), Color("#B8453C"), "Een vlag is de doek die de vlaggenmaker gaf." if _weg == "zakdoek" else "Een boot vaart met zijn vlag.")
		r._leg()
		await r.lees_bord()
	await r.pauze(0.8)

var _gaat := false
func _vangt_weg(p: Vector2) -> bool:
	if r.tas.get_global_rect().has_point(p): return false
	_gaat = true
	return true

## Raaf telt af. Tik precies na "een" op het water; te vroeg, en hij telt opnieuw, langzamer.
func _tellen() -> void:
	r.stap("tellen")
	while not r.gestopt:
		_gaat = false
		var vroeg := [false]
		r.handen.vangt = func(p: Vector2) -> bool:
			if r.tas.get_global_rect().has_point(p): return false
			vroeg[0] = true
			return true
		await r.zeg("drie_twee_een")
		if r.gestopt: return
		if vroeg[0]:
			r.hoor("boing", -4.0)
			await r.pauze(0.6)
			continue
		r._wacht = {"soort": "eigen", "wat": "water"}
		r.handen.vangt = _vangt_weg
		r.handen.wijs_tik(r.wereld.op_scherm(Vector2(140, 190)))
		await r.wacht_op(func() -> bool: return _gaat, [func() -> void: r.handen.wijs_tik(r.wereld.op_scherm(Vector2(140, 190)))])
		r._wacht = {"soort": "", "wat": ""}
		r.handen.vangt = Callable()
		return

## Bordjes flitsen voorbij, veel te snel om te lezen.
func _flits() -> void:
	for i in 26:
		if not r.op_plek(): return
		k.letters("bord2", str(89 + i * 2))
		k.letters("bord3", str(213 + i * 3))
		r.hoor("klik", -14.0)
		await r.pauze(0.16)

func vlakken() -> Dictionary:
	var w := r.wereld
	return {"water": r.handen._scherm(Rect2(132, 176, 16, 14)), "band": r.handen._scherm(Rect2(34, 236, 20, 12)), "kring:vlag": r.handen._scherm(Rect2(174, 186, 12, 12)), "kring:band": r.handen._scherm(Rect2(40, 232, 10, 10)), "kring:kade": r.handen._scherm(Rect2(126, 318, 10, 10)),
		"o": r.handen._scherm(Rect2(28, 228, 36, 24))} if w != null else {}

var _poging := 0
func kind() -> Array:
	match str(r._wacht["wat"]):
		"tijd": return [["sleep", "tas:emmer", "kring:vlag"]] if _poging % 2 == 1 else [["tik", "dier:raaf"]]
		"water": return [["tik", "water"]]
		"klem": return [["tik", "water"], ["tik", "band"], ["veeg", "o"], ["tik", "dier:puntkomma"], ["sleep", "los:vlag", "kring:boven"], ["sleep", "tas:touw", "kring:band"]]
	return []
