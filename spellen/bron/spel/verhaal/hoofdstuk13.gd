# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Verhaal 3, hoofdstukje 3: Knippen. Je oude kranten liggen naast de valse: elke zin is van jou. In de marge staat hoe het moet. En drie stempels vragen wat er nooit bij stond.
## De tekst staat in verhalen/uitgeschreven/bron-3.md. ?vanaf=2 begint bij de lamp, ?vanaf=3 bij de stempels, ?vanaf=4 bij het prikbord, ?vanaf=5 aan het bureau.
const KNIPSELS := [
	{"id": "poot", "soort": "bon", "van": "de krantenjongen", "tekst": "Drie streepjes, als van een poot."}, {"id": "marge", "soort": "groen", "van": "de marge, groene inkt", "tekst": "oude zin + nieuwe naam + nieuwe datum = nieuws"},
	{"id": "kruimels", "soort": "groen", "van": "het vel van de trap", "tekst": "Ik heb twee zonen en nul kruimels."}, {"id": "moeder", "soort": "moeder", "van": "het huishoudboek", "tekst": "Ik heb twee zonen en nul gesprekken."},
	{"id": "stempel", "soort": "stempel", "van": "de stempels", "tekst": "WIE ZAG HET?"}, {"id": "vroeg", "soort": "schrift", "van": "de school", "tekst": "Jij schrijft anders nooit zo vroeg."}]
const PAREN := [{"a": "poot", "b": "marge", "vraag": "Wie schrijft er met een poot?"}, {"a": "kruimels", "b": "moeder", "vraag": "Wie heeft dit allemaal gelezen?"}]
var r: Regie
var k: Redactie2
var _vals: Sprite2D

func speel(regie: Regie) -> void:
	r = regie
	k = Redactie2.new(r)
	var van := r.van()                                           # de delen: 1 naast elkaar, 2 de achterkant, 3 de stempels en de krantenjongen, 4 het prikbord, 5 het bureau, 6 de ochtend
	var h11: GDScript = load("res://verhaal/hoofdstuk11.gd")
	h11.maak_vals()
	_maak_toen()
	var beste: Dictionary = h11.beste()
	if van <= 3:
		r.deel(van)
		await _zet()
		if van <= 1: await _naast_elkaar(beste)
		if van <= 2:
			r.deel(2)
			await _achterkant(beste)
		r.deel(3)
		await _stempels()
		await _klop()
	if van <= 4:
		r.deel(4)
		await _prikbord()
	var krant := await r.krant_van(5, "13", _bureau)
	if r.gestopt or krant.is_empty(): return
	r.stap("ochtend")
	await r.ochtend(krant, "verder")
	await _luik()
	await r.klaar()

## Je krant van toen (Pont vaart weer) ligt er ook bij, om uit te knippen.
func _maak_toen() -> void:
	var l := Vel.los()
	var eigen: Dictionary = Staat.weet("eigen_stukken", {})
	eigen["toen"] = {"soort": "krant", "tab": "toen", "hoofdstuk": 13, "kop": str(l["pont_kop"]), "tekst": [l["pont"]] + (l["oude_kranten"] as Array).map(func(t: String) -> String: return t + ".")}
	Staat.onthoud("eigen_stukken", eigen)

func _zet() -> void:
	r.stap("stapel")
	await k.begin(true)
	if not r.op_plek(): return
	for p: Vector2 in [Vector2(112, 206), Vector2(196, 208), Vector2(120, 216), Vector2(190, 218)]: r.spul("spul_krantje", p, 60.0)      # alles wat jij gedrukt hebt, op volgorde; de valse in het midden
	_vals = r.spul("krant_mat#los", Vector2(154, 218), 62.0)
	_vals.scale = Vector2(0.72, 0.72)

func _naast_elkaar(beste: Dictionary) -> void:
	if not r.op_plek(): return
	await r.pauze(0.5)
	await r.pak("stapel", Rect2(120, 184, 68, 40), ["stapel_oude"], _vals)
	if r.gestopt: return
	r._wacht = {"soort": "lees", "wat": "herkomst"}
	r.hoor("blaadjes")
	await Hoofd.nu.vraag("herkomst", {"kop": beste["kop"], "dag": beste.get("dag", "donderdag")})
	r._wacht = {"soort": "", "wat": ""}

func _achterkant(beste: Dictionary) -> void:
	if not r.op_plek(): return
	r.stap("achterkant")
	await r.pak("krant", Rect2(120, 184, 68, 40), [], _vals)
	if r.gestopt: return
	r._wacht = {"soort": "lees", "wat": "tegenlicht"}
	await Hoofd.nu.vraag("tegenlicht", {"krant": beste["kop"], "oud": beste["kop"], "tekst": str(Vel.stukken()["marge"]["tekst"][0])})
	r._wacht = {"soort": "", "wat": ""}
	Staat.heeft_gelezen("marge")

func _stempels() -> void:
	if not r.op_plek(): return
	r.stap("stempels")
	if is_instance_valid(_vals): _vals.queue_free()
	var s: Array = []
	for i in 3: s.append(r.spul(["stempel_wie", "stempel_laat", "stempel_waar"][i], Vector2(140 + i * 20, 212), 62.0))
	r.hoor("klots_1", -6.0)
	await r.pak("stempels", Rect2(128, 184, 66, 36), [], s[1])
	if r.gestopt: return
	r._wacht = {"soort": "lees", "wat": "stempels"}
	await Hoofd.nu.vraag("stempels")
	r._wacht = {"soort": "", "wat": ""}
	Staat.heeft_gelezen("stempels")

## Er wordt geklopt: de krantenjongen, die je alleen als een pet in de deuropening ziet.
func _klop() -> void:
	if not r.op_plek(): return
	r.stap("klop")
	for i in 3:
		r.hoor("klop", -4.0)
		await r.pauze(0.25)
	if not r.op_plek(): return
	r.hoor("deur", -8.0)
	r.zet("krantenjongen", Vector2(25, 318), 0, "geeft")
	r.vrij("krantenjongen", "de_bron_gewoon")
	for id: String in ["jongen", "trapvel"]:
		if not r.op_plek(): return
		var p := r.spul("spul_briefje", Vector2(66, 326), 40.0)
		r.hoor("papier", -8.0)
		await r.pak("post", Rect2(46, 300, 42, 34), [], p)
		if is_instance_valid(p): p.queue_free()
		await r.lees(id)
	if not r.op_plek(): return
	r.haal_weg("krantenjongen")
	await r.zeg("klinkt_bekend")

func _prikbord() -> void:
	r.stap("draad")
	await r.draad({"knipsels": KNIPSELS, "paren": PAREN, "nodig": ["Wie schrijft er met een poot?", "Wie heeft dit allemaal gelezen?"]})

func _bureau() -> Dictionary:
	r.stap("bureau")
	var b := await r.bureau({"dag": "donderdag", "stukken": Regie.stukken_tot(13), "foto": "bult", "nu": "krant"})
	if not r.op_bureau(): return {}
	for f: String in ["zee", "lantaarn"]: b.geef_foto(f)
	b.zeg("morgen")
	return await r.druk("13", [[16.0, "schaar"], [16.0, "knip_veeg"], [16.0, "trek_maar"]])

## Boven kraakt een stok. Enzo vliegt naar het luik en hangt eraan.
func _luik() -> void:
	if r.gestopt: return
	r.stap("luik")
	var l: Sprite2D
	await k.begin(true)
	if not r.op_plek(): return
	l = r.spul("luik_plafond#dicht", Vector2.ZERO)
	l.z_index = 2500
	r.punt("luik", Vector2(236, 34))
	await r.pauze(0.7)
	r.hoor("hout", -4.0)
	await r.pauze(0.5)
	if not r.op_plek(): return
	r.wissel(l, "luik_plafond#kier")
	r.haal_weg("enzo")
	await r.vlieg_in("enzo", Vector2(236, 48), Vector2(-72, 94), 0.9, 3)
	r.houding("enzo", "luistert")
	await r.zeg("ik_hoorde_boven")
	if r.gestopt: return
	r.verborgen = ["aanhaal"]
	await r.zeg("bijna_gevallen")
	r.verborgen = []
	if not r.op_plek(): return
	var e: Node2D = r.wereld.dier("enzo")                         # Enzo laat van schrik los
	r.hoor("plof", -4.0)
	r.hoor("vleugels", -6.0)
	if e != null and not Hoofd.rust:
		e.houding = "schrik"
		var t := e.create_tween()
		t.tween_property(e, "position", e.position + Vector2(-20, 210), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await t.finished
	await r.pauze(0.6)
