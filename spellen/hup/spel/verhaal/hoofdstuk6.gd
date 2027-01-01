# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 6 (verhaal 2, 1): Mmm. Er bromt iets in het huisje van Krul. Wat er gezegd wordt en wat er gebeurt staat woord voor woord in verhalen/uitgeschreven/hup-2.md.
## Wat het kind doet: op het huisje kloppen (elke klop een mmm) · het rijm: mat plakken
const KRUL := Vector2(66, 297)
const EEND := Vector2(212, 332)
const PLAS := Vector2(168, 312)          ## de grote plas op het weggetje
const MAT := Vector2(112, 322)
const DAK := Vector2(234, 236)           ## op het dakje van de put ligt de poes
var r: Regie
var h: Huisje
var poes: Sprite2D
var plas: Sprite2D
var nies := 0

func speel(regie: Regie) -> void:
	r = regie
	h = Huisje.new(r)
	var delen: Array[Callable] = [_mmm, _klop, _eend, _versje, _kat, _floep]
	var van := int(Brug.uit_adres("vanaf"))
	Weggetje.klaar([{"id": "dakpoes", "vlak": [212, 208, 48, 32], "doet": [{"wacht": 60}]}, {"id": "groteplas", "vlak": [140, 300, 56, 24], "doet": [{"wacht": 60}]}, {"id": "matje", "vlak": [84, 306, 56, 30], "doet": [{"wacht": 60}]}])
	await r.begin("beekweg", {}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	for d: String in ["plas", "spoor", "damp"]: r.wereld.toon_ding(d, false)
	r.zet("krul", KRUL, 0, "binnenM" if van == 0 else "")
	for q: Array in [["regenplas1#0", PLAS], ["regenplas3#0", Vector2(112, 276)]]:      # nog een paar plassen van de regen
		var s := Regie.beeld("hup_weg", q[0])
		s.position = q[1]
		s.z_index = 2
		r.wereld.toneel().add_child(s)
		if plas == null: plas = s
	poes = Regie.beeld("dieren", "hup_poes/slaaptA/3")
	poes.position = DAK
	poes.z_index = 3000
	r.wereld.toneel().add_child(poes)
	if not Hoofd.rust:
		var t := poes.create_tween().set_loops()                # ze ademt
		t.tween_callback(func() -> void: if poes.get_meta("op", false) == false: Regie.wissel(poes, "dieren", "hup_poes/slaaptB/3")).set_delay(1.1)
		t.tween_callback(func() -> void: if poes.get_meta("op", false) == false: Regie.wissel(poes, "dieren", "hup_poes/slaaptA/3")).set_delay(1.1)
	if van > 2:
		r.zet("eend", EEND, 3)
		h.steek("mat")
	r.bij_tik = _klein

func _klein(id: String) -> void:
	if Weggetje.tik(r, id): return
	match id:
		"krul":
			if r._wacht["soort"] == "plak":                       # kloppen blijft werken, ook onder het versje door
				h.klop()
				h.brom(1)
		"eend": r.hoor("kwak", -5.0)
		"dakpoes": _poes_rekt()
		"groteplas": _spiegel()
		"matje": _stof()

## Ze rekt zich uit, en haar staart valt in de put. Ze doet alsof dat de bedoeling was.
func _poes_rekt() -> void:
	if poes.get_meta("op", false): return
	poes.set_meta("op", true)
	Regie.wissel(poes, "dieren", "hup_poes/strek/3")
	r.hoor("miauw", -8.0)
	await r.pauze(0.9)
	r.hoor("plons", -8.0)
	Regie.wissel(poes, "dieren", "hup_poes/kijk/3")
	await r.pauze(1.3)
	poes.set_meta("op", false)

## In de plas zie je Eend, ondersteboven. Dan kijkt de echte waar die andere gebleven is.
func _spiegel() -> void:
	if r.dier("eend") == null or not r.op_plek(): return
	r.hoor("plonsje", -4.0)
	Regie.wissel(plas, "hup_weg", "regenplas1#1")
	r.wereld.deeltjes().strooi("druppel", PLAS, 5, 12.0)
	r.doe("eend", "kijk", 1500)
	await r.pauze(0.35)
	if is_instance_valid(plas): Regie.wissel(plas, "hup_weg", "regenplas1#0")

func _stof() -> void:
	if not h.ligt.has("mat"): return
	nies += 1
	r.wereld.deeltjes().strooi("stof", MAT, 8, 20.0)
	r.hoor("poef", -10.0)
	if nies % 3: return
	await r.pauze(0.5)
	r.hoor("nies", -4.0)                                      # heel klein, van binnen
	h.tril(1.6)

# ------------------------------------------------------------------ 1. dat was ik weer niet

func _mmm() -> void:
	r.stap("mmm")
	await r.pauze(1.1)
	await h.brom(1)
	await r.pauze(0.7)
	var k := r.dier("krul")
	for q: Array in [["binnenB", 1.0], ["binnen_knipper", 0.2], ["binnenB", 0.6]]:      # een oog. Dan het andere
		if not is_instance_valid(k): return
		k.houding = q[0]
		if q[1] >= 1.0: r.hoor("plop", -12.0)
		await r.pauze(q[1])
	if not is_instance_valid(k): return
	k.houding = ""
	r.hoor("slijm", -4.0)
	await r.pauze(0.5)
	await r.zeg("mmm_vraag")
	await r.pauze(0.3)
	await h.brom(2)
	r.doe("krul", "kijk", 1500)                               # naar achteren, naar zijn eigen huisje
	await r.pauze(1.0)
	await r.zeg("dat_was_ik_weer_niet")

# ------------------------------------------------------------------ 2. klop

func _klop() -> void:
	r.stap("klop")
	for i in 3:
		await r.tik("krul", [func() -> void: await h.brom(1), func() -> void:
			await r.zeg("klop_op_mijn_huisje")
			await r.wijs_tik("krul")], 2.5 if i == 0 else Regie.HINT_S)
		h.klop()
		await r.pauze(0.3)
		await h.brom(mini(3, i + 1))
	r.doe("krul", "schrik", 1200)                             # zijn ogen vliegen een stukje omhoog
	r.hoor("boing", -8.0)
	await r.pauze(0.9)
	await r.zeg("er_zit_iets_in_mij")

# ------------------------------------------------------------------ 3 en 4. Eend, door alle plassen

func _eend() -> void:
	if not r.op_plek(): return
	r.stap("eend")
	r.zet("eend", Vector2(288, 346), 3)
	await r.loop("eend", [Vector2(232, 334)], 3)
	await r.spring("eend", PLAS, 24.0)
	if not r.op_plek(): return
	r.hoor("plons", -3.0)
	r.wereld.deeltjes().strooi("druppel", PLAS, 14, 22.0)
	r.hoor("kwak", -4.0)
	await r.pauze(0.4)
	await r.spring("eend", EEND, 20.0)
	if r.dier("eend") != null: r.dier("eend").draai(3)
	await r.zeg(["je_bromt", "ik_brom_niet"])
	await h.brom(2)
	r.doe("eend", "juich", 900)
	await r.zeg("nu_weer")
	h.steek("mat")                                            # onder de rand steekt iets uit. Het beweegt
	h.floep(-4.0)
	r.doe("krul", "kijk", 1600)
	r.doe("eend", "kijk", 1600)
	await r.pauze(1.6)

# ------------------------------------------------------------------ 5. het versje: m · a · t

func _versje() -> void:
	r.stap("versje")
	await _zeg_versje()
	r.hoor("slijm")
	await r.bollen(["m", "a", "t"], "krul", h.gat)            # langs het hoekje persen ze zich naar buiten
	r.doe("eend", "juich", 900)
	await r.zeg_los("kussen", 1.5)
	await r.tot_geplakt(["mat"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_glad")
			await r.hint_handje()], func(w: String) -> bool:
				if w != "tam": return false
				await r.zeg("tam_dat_ben_ik_al")                 # er komt niets
				return true)
	if not r.op_plek(): return
	h.weg("mat")
	h.floep()
	await r.wordt("mat", MAT - Vector2(0, 6))
	r.harm.hide()
	h.leg("mat", MAT)                                         # recht gelegd, door iemand die je niet ziet
	await r.pauze(0.5)
	await r.zeg(["een_mat", "ik_heb_geen_mat"])

func _zeg_versje() -> void: await r.zeg(["mijn_huis_is_klein", "wie_legt_er"])

# ------------------------------------------------------------------ 6. een kat? waar?

func _kat() -> void:
	r.stap("kat")
	r.doe("eend", "kijk", 1400)
	await r.zeg("een_kat_waar")
	if not r.op_plek(): return
	poes.set_meta("op", true)                                 # op de put tilt ze haar kop op, kijkt, en legt hem weer neer
	Regie.wissel(poes, "dieren", "hup_poes/kijk/3")
	await r.pauze(1.5)
	if not r.op_plek(): return
	Regie.wissel(poes, "dieren", "hup_poes/slaaptA/3")
	poes.set_meta("op", false)
	await r.pauze(0.6)

# ------------------------------------------------------------------ het haakje: floep

func _floep() -> void:
	r.stap("floep")
	if not h.ligt.has("mat"): h.leg("mat", MAT)
	r.doe("krul", "wijs", 1500)                               # hij wil er voorzichtig een oog op leggen
	await r.pauze(1.3)
	await h.trek_in("mat")
	r.doe("krul", "schrik", 900)
	await r.pauze(1.0)
	await r.zeg("hij_is_weer_weg")
	await h.brom(2)
	await r.pauze(0.8)
