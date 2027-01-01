# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3 (De race met driehonderd regels), hoofdstukje 4: De streep. Woord voor woord naar verhalen/uitgeschreven/tenzij-3.md.
## Wie het eerst over de streep gaat wint, en er is geen streep. Maar er staat wel wat een streep is: iets wat veel langer is dan breed. Dus legt iedereen er zelf een neer, en het kind ook.
var r: Regie
var k: Start
var _strepen: Strepen
var _ligt := false                      ## er ligt een streep voor je voeten
var _over := false
var _trekt := false
var _gezegd := {}
var _bezig := false

func speel(regie: Regie) -> void:
	r = regie
	k = Start.new(r)
	await r.begin("startsteiger", {"staplek": "speler", "avond": true, "dicht": ["stad"], "blijf": true}, _zet_klaar)
	for d: Callable in [_aankomst, _zeven_strepen, _jouw_streep, _tegelijk, _ruzie].slice(mini(Hoofd.begin_bij(), 4)): if not r.gestopt: await d.call()
	await r.klaar(15)

func _zet_klaar() -> void:
	var van := Hoofd.begin_bij()
	var w := r.wereld
	k.klaar(van == 0, true)
	k.vlag("droog" if van == 0 and str(k.weet("weg", "")) != "geen" else "")
	w.zet_beeld("vlagraaf", "vlagraaf#nat", true)
	if k.weet("weg", "") == "touw" and van == 0:
		w.zet_beeld("knoop", "knoop")
		k.erbij["jij"].append(w.ding("knoop")["s"])
	_strepen = Strepen.new()
	_strepen.z_index = 2
	_strepen.material = w.licht_voor(false)
	w.toneel().add_child(_strepen)
	k.zet_schildpad(Vector2(206, 206))
	var l: Array = ["touw", "emmer"]
	for q: String in ["pet", "krijt", "raket", "tomaat"]: if k.rijmde(q): l.append(q)
	w.zet_beeld("tomaat", "niets")
	r.vul_tas(l + ["vlag"])
	r.handen.mag_slepen = false
	r.handen.mag_lopen = false
	r.bij_tik = _tik
	if van == 0: await k.vaar(["jij", "raaf"], 0.16, 0.16, 0.0)
	else: _aan_wal()
	if van >= 2: _otter_op_de_kade()

## Iedereen stapt uit: jij en Puntkomma op de kade, Reiger van zijn stoel.
func _aan_wal() -> void:
	var w := r.wereld
	k.aan_wal = {"speler": true, "puntkomma": true}
	r.figuur.hoogte = 0.0
	r.figuur.diep = 0.0
	r.figuur.zet_neer(k.px(Start.KADE_JIJ))
	w.haal_weg("maatje")
	w.haal_weg("puntkomma")
	k.zet("puntkomma", "wezel", Start.KADE_MAATJE, 0)
	k.zet("reiger", "reiger@sok", Start.KADE_REIGER, 3)

func _otter_op_de_kade() -> void:
	k.zet("otter", "otter", Vector2(52, 340), 0)
	k.plaatje("r_trui", Vector2(66, 350))

# ------------------------------------------------------------------ 1: er is geen streep

func _aankomst() -> void:
	r.stap("aankomst")
	r.hoor("water")
	await r.pauze(0.5)
	r.hoor("juich", -6.0)
	r.wereld.speel_grapje("tribune")
	await k.vaar(["jij", "raaf"], 0.16, 1.0, 4.2)
	if r.gestopt: return
	r.hoor("bonk")
	r.wereld.beef(Vector2(0, 1), 0.2)
	var f: Node2D = r.figuur
	var m := k.dier("puntkomma")
	k.aan_wal = {"speler": true, "puntkomma": true}
	r.dan(func() -> void:
		if m == null: return
		m.hoogte = 0.0
		m.diep = 0.0
		await k.schuif(m, Start.KADE_MAATJE, 0.6, 40.0))
	f.hoogte = 0.0
	f.diep = 0.0
	await k.schuif(f, Start.KADE_JIJ, 0.7, 44.0)
	if r.gestopt: return
	k.vlag("")
	k.zet("reiger", "reiger@sok", Start.KADE_REIGER, 3)
	r.hoor("vleugels")
	r.hoor("klop")
	await r.tik("bord3")
	await r.lees_regel("race300")
	await r.zeg("waar_is_de_streep")
	if r.gestopt: return
	r.dier_kijkt("reiger", 1)
	await r.pauze(0.5)
	r.dier_kijkt("reiger", 3)
	r.hoor("papier")
	await r.zeg(["niet_aangeleverd", "toen_won_de_burgemeester"])

# ------------------------------------------------------------------ 2: Otter zijn trui, en de sok van Reiger

func _zeven_strepen() -> void:
	if r.gestopt: return
	r.stap("trui")
	var o := k.dier("otter")
	if o == null: return
	o.houding = ""
	o.hoogte = 0.0
	o.diep = 0.0
	r.hoor("zwiep")
	await k.schuif(o, Vector2(206, 346), 0.6, 30.0)
	await k.schuif(o, Vector2(44, 346), 0.9, 10.0, 3)
	if r.gestopt: return
	r.hoor("doek")
	var s := k.plaatje("r_trui", o.position - Vector2(0, 26), 3000)
	await k.gooi(s, Vector2(66, 350), 0.4, 20.0)
	if r.gestopt: return
	s.z_index = r.wereld.laag(Vector2(66, 340))
	o.draai(0)
	await k.schuif(o, Vector2(92, 344), 0.5, 30.0)
	r.hoor("plof")
	await r.zeg("over_zeven_strepen")
	if r.gestopt: return
	await k.ga("reiger", Vector2(126, 342))
	r.doe("reiger", "buigt", 900)
	await r.zeg("u_heeft_gewonnen_2")
	if r.gestopt: return
	r.dan(func() -> void: await k.ga("otter", Vector2(52, 340)))
	await k.ga("reiger", Start.KADE_REIGER)
	r.dier_kijkt("reiger", 3)
	if r.gestopt: return
	r.stap("sok")
	var n := k.schildpad
	if is_instance_valid(n):
		k.uit_het_water(n)
		n.scale = Vector2.ONE
		r.hoor("plonsje")
		await k.schuif(n, Vector2(238, 340), 0.8, 24.0)
		if r.gestopt: return
		n.draai(3)
	r.wijs("reiger")
	await r.zeg("die_had_u_vroeger_niet")
	if r.gestopt: return
	r.wereld.dier("reiger").houding = "betrapt"
	if is_instance_valid(n): await k.schuif(n, Vector2(192, 350), 1.8, 7.0, 2)      # eroverheen; het duurt
	if r.gestopt: return
	r.wereld.dier("reiger").houding = ""
	await r.zeg("u_heeft_ook_gewonnen")

# ------------------------------------------------------------------ 3: jouw streep

func _jouw_streep() -> void:
	if r.gestopt: return
	r.stap("streep")
	r.handen.mag_slepen = true
	r.handen.los = {"dier:puntkomma": "puntkomma"}
	r.handen.wil = "voet"
	r.handen.gelegd.connect(_gelegd)
	r.handen.veeg = _veeg
	r.handen.vangt = _vangt
	r._wacht = {"soort": "eigen", "wat": "streep"}
	var doe := func() -> void:
		if not r.op_plek(): return
		if _ligt: r.handen.wijs_tik(r.handen._scherm(r.figuur.vlak()).get_center())
		elif "touw" in r.tas.spullen: r.handen.doe_voor(r.tas.global_position + r.tas.vak("touw").get_center(), r.handen._kring("voet"), "touw")
	await r.wacht_op(func() -> bool: return _over, ["er_staat_wat_een_streep_is", ["wat_u_bij_u_heeft", doe], doe])
	r._wacht = {"soort": "", "wat": ""}
	r.handen.gelegd.disconnect(_gelegd)
	r.handen.veeg = Callable()
	r.handen.vangt = Callable()
	r.handen.figuur_tik = Callable()
	r.handen.mag_slepen = false
	r.handen.los = {}

func _voor() -> Vector2: return r.figuur.position + Vector2(0, 11)
func _klaar() -> void:
	if _ligt: return
	_ligt = true
	r.hoor("glinster", -4.0)
	r.handen.figuur_tik = _stap_erover
	r.handen.wijs_tik(r.handen._scherm(r.figuur.vlak()).get_center())

## Alles wat veel langer is dan breed telt, en dat staat bij het ding zelf; er is geen lijst.
func _gelegd(id: String, waar: String) -> void:
	if not waar in Regels.PLEKKEN or _over: return
	if waar != "voet" and not "streep" in Regels.ding(id)["is"] and not "lang" in Regels.ding(id)["is"] and not id in ["puntkomma", "tomaat", "raket"]: return
	r.figuur.haal(waar, false)
	if id == "raket": return _schiet()
	if id == "puntkomma":                                              # hij gaat liggen, kaarsrecht
		r.handen._herkomst.erase(id)
		r.handen.los = {}
		var n := k.zet("puntkomma", "wezel", _voor() + Vector2(0, 3), 0, "lig")
		if n != null: n.z_index = r.figuur.z_index + 2
		r.hoor("plof", -6.0)
		_klaar()
		await r.zeg("ik_ben_een_streep")
		return
	if id == "tomaat":                                                 # hij rolt, en laat een rode streep na
		r.tas.vul(r.tas.spullen.filter(func(q: String) -> bool: return q != "tomaat"))
		var s := k.plaatje("r_tomaat", _voor() + Vector2(-34, 2), 3000)
		_strepen.begin("tomaat", s.position)
		r.hoor("plof")
		for i in 18:
			if r.gestopt or not is_instance_valid(s): return
			s.position += Vector2(4, 0)
			_strepen.verder(s.position)
			await r.pauze(0.04)
		_klaar()
		return
	var d: Array = Regels.ding(id)["is"]
	if "lang" in d or "streep" in d:
		r.tas.vul(r.tas.spullen.filter(func(q: String) -> bool: return q != id))
		if id == "touw": _leg_touw()
		else:
			var s := k.plaatje_van_ding(id, _voor() + Vector2(0, 4), 3)
			s.rotation = PI * 0.5
			s.position += Vector2(-20, 0)
		r.hoor("klop", -6.0)
		_klaar()
		return
	r.handen.terug_naar(id)
	if not _gezegd.has("vlek"):
		_gezegd["vlek"] = true
		await r.zeg("dat_is_een_vlek")
	else: r.hoor("boing", -6.0)

## De raket sist, stijgt een meter op, en valt in het water.
func _schiet() -> void:
	r.tas.vul(r.tas.spullen.filter(func(q: String) -> bool: return q != "raket"))
	r.wereld.zet_beeld("raket", "raket#staat")
	await r.pauze(0.3)
	if not r.op_plek(): return
	r.wereld.zet_beeld("raket", "raket#sist")
	r.hoor("bubbel", -4.0)
	await r.pauze(0.8)
	if not r.op_plek(): return
	r.wereld.zet_beeld("raket", "raket#vliegt")
	r.hoor("zwiep")
	var s: Sprite2D = r.wereld.ding("raket")["s"]
	await k.gooi(s, Vector2(176, 236), 1.1, 90.0)
	if r.gestopt: return
	r.wereld.zet_beeld("raket", "niets")
	r.dan(func() -> void: await k.plons(Vector2(176, 238), -6.0))
	await r.zeg("die_was_eerst")

## Een tik op het water: Puntkomma kijkt de rivier af, zo ver als hij kan.
func _vangt(p: Vector2) -> bool:
	if r.gesprek.visible or _gezegd.has("rivier") or not Rect2(70, 132, 134, 84).has_point(r.wereld.van_scherm(p)): return false
	_gezegd["rivier"] = true
	r.dier_kijkt("puntkomma", 1)
	r.zeg("de_rivier_is_een_streep")
	return true

## Het touw, uitgerold.
func _leg_touw() -> void:
	var t := Touw.new()
	t.position = _voor()
	t.z_index = 3
	t.material = r.wereld.licht_voor(false)
	r.wereld.toneel().add_child(t)
class Touw extends Node2D:
	func _draw() -> void:
		for x in range(-44, 44, 2):
			var y := roundf(sin(x * 0.12) * 1.4)
			draw_rect(Rect2(x, y, 3, 4), Color("7d5a38"))
			draw_rect(Rect2(x, y, 3, 3), Color("e2c48c") if (x / 2) % 2 == 0 else Color("c9a468"))

## Met krijt, of anders met een natte vinger: een donkere streep op de planken, tot hij opdroogt.
func _veeg(p: Vector2, ver: float) -> void:
	if _over or _ligt and not _strepen.lijnen.is_empty() or r.gesprek.visible or r.tas.get_global_rect().has_point(p): return
	var q: Vector2 = r.wereld.van_scherm(p)
	if q.y < 296.0: return
	if ver > 30.0 or not _trekt:
		_trekt = true
		_strepen.begin("krijt" if "krijt" in r.tas.spullen else "nat", q)
		r.hoor("krijt" if "krijt" in r.tas.spullen else "druppel", -6.0)
	else: _strepen.verder(q)
	r._stil = 0.0
	if _strepen.lang() > 42.0: _klaar()

func _stap_erover() -> void:
	if _over: return
	r.handen.figuur_tik = Callable()
	_over = true

# ------------------------------------------------------------------ 4: tegelijk

func _tegelijk() -> void:
	if r.gestopt: return
	r.stap("tegelijk")
	r.handen_leeg()
	r.figuur.stand(1)
	var hier := r.figuur.position
	var n := k.dier("raaf")
	if n != null:                                                      # op het moment dat je je voet optilt landt Raaf naast je, met zijn eigen streep
		r.wereld.haal_weg("raaf")
		n = k.zet("raaf", "raaf", Vector2(hier.x + 36, hier.y - 2), 3)
		n.vlieg_in(Vector2(-60, -130), 0.5)
		r.hoor("vleugels")
		await r.pauze(0.55)
		if r.gestopt: return
	_veer = k.plaatje("r_veer", hier + Vector2(38, 12), 3)
	r.hoor("klop", -6.0)
	await r.pauze(0.4)
	if r.gestopt: return
	r.figuur.stand(2)
	r.dan(func() -> void: await k.schuif(n, hier + Vector2(36, 18), 0.5, 14.0))
	await k.schuif(r.figuur, hier + Vector2(0, 20), 0.5, 14.0)
	if r.gestopt: return
	r.hoor("gelukt")
	r.wereld.dier("reiger").houding = "wuif"
	await r.zeg("tegelijk")
	if r.gestopt: return
	r.wereld.dier("reiger").houding = ""
	r.hoor("papier")
	await r.zeg(["dat_is_er_een", "ik_dus", "nog_overheen_aan_het_gaan", "wie_was_het_eerst"])
	if bool(k.weet("won", false)):                                        # je won woensdag al, in de hal
		await r.zeg(["u_ging_woensdag_al", "dat_was_voor_de_start", "staat_er_na_de_start"])
		for i in 3:
			if r.gestopt: return
			r.hoor("blad")
			r.doe("reiger", "kijk", 300)
			await r.pauze(0.4)
	else: await r.pauze(1.2)                                            # hij wacht op antwoord; er komt er geen
var _veer: Sprite2D

# ------------------------------------------------------------------ 5: ruzie

func _ruzie() -> void:
	if r.gestopt: return
	r.stap("ruzie")
	k.zet("bever", "bever@sluis", Vector2(300, 352), 3)
	r.dan(func() -> void: await k.ga("bever", Vector2(244, 350)))
	for i in 4:
		for id: String in ["otter", "schildpad", "raaf", "reiger"]:
			if r.gestopt: return
			r.doe(id, "praat", 700)
			if k.dier(id) != null: r.deeltjes("ster", k.dier(id).position - Vector2(0, 50), 1, 8.0)
		r.hoor(["brom", "kwaak", "meeuw", "krijs"][i], -12.0 + i * 2.0)
		r.wereld.dier("puntkomma").houding = "sip"
		await r.pauze(0.45)
	await r.zeg("ik_heb_toch_gelijk")
	for i in 3:
		r.hoor("klop", 0.0)
		r.wereld.beef(Vector2(0, 2), 0.15)
		await r.pauze(0.22)
	await r.pauze(0.5)
	await r.zeg("bij_twijfel_regel_een")
	r.hoor("blad")
	await r.pauze(0.6)
	await r.zeg(["regel_een_is_zoek_2", "die_voer_mee"])
	if r.gestopt: return
	r.wereld.dier("puntkomma").houding = ""
	for id: String in ["otter", "schildpad", "raaf", "reiger", "bever", "puntkomma"]:      # iedereen kijkt naar je badkuip
		if k.dier(id) != null: r.dier_kijkt(id, 1 if k.dier(id).position.x < 136.0 else 2)
	r.figuur.draai(0)
	r.wijs("badkuip")
	r.hoor("glinster")
	await r.pauze(1.8)

# ------------------------------------------------------------------ kleine dingen om te vinden

func _tik(wat: String) -> void:
	if r.gesprek.visible or _bezig: return
	_bezig = true
	match wat:
		"reiger": if r._stap in ["streep", "trui"]:                          # de sok schiet een stukje uit de veren
			r.wereld.dier("reiger").doe("betrapt", 900)
			r.hoor("plop")
			if not _gezegd.has("sok"):
				_gezegd["sok"] = true
				await r.zeg("die_is_van_mij")
	_bezig = false

func vlakken() -> Dictionary:
	return {"kade": r.handen._scherm(Rect2(108, 338, 70, 8))}
var _poging := 0
func kind() -> Array:
	if str(r._wacht["wat"]) != "streep": return []
	return [["tik", "dier:reiger"], ["sleep", "tas:emmer", "kring:voet"], ["sleep", "tas:touw", "kring:voet"], ["tik", "figuur"]] if not _ligt else [["tik", "figuur"]]
