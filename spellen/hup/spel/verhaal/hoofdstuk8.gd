# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 8 (verhaal 2, 3): Naar binnen. Binnen in het huisje van Krul; hij roept van buiten, en zijn woorden rollen als bollen de gang in. Woord voor woord in verhalen/uitgeschreven/hup-2.md.
## Wat het kind doet: lamp plakken, en het wordt licht · de natte voetstapjes achterna, de krul in · het rijm: mier plakken
const INGANG := Vector2(16, 334)         ## hier rollen de bollen naar binnen
const LAMPJE := Vector2(191, 66)
const DONKER := Vector2(159, 132)        ## hier glimmen twee oogjes
const SCHEMER := Color(0.56, 0.50, 0.68)
var r: Regie
var palm: Sprite2D
var hoedje := 0

func speel(regie: Regie) -> void:
	r = regie
	r.hol = true
	var delen: Array[Callable] = [_zie_je_iets, _lamp, _stapjes, _bocht, _donker, _versje, _mier]
	var van := int(Brug.uit_adres("vanaf"))
	_vlakken()
	if van < 3: await r.begin("slakkenhuis", {}, _zet_gang.bind(van))
	elif van == 3: await r.begin("slakkenbocht", {}, _zet_bocht)
	else: await r.begin("slakkenbocht", {"avond": true}, _zet_donker)
	for d in delen.slice(van): if not r.gestopt: await d.call()
	r.hol = false
	await r.klaar()

## De stapjes zijn groter om te raken dan ze eruitzien.
func _vlakken() -> void:
	var p := Platen.plek("slakkenhuis")
	if not p.get("hup", false):
		p["hup"] = true
		p["grapjes"].append({"id": "voetjes", "vlak": [96, 196, 84, 96], "doet": [{"wacht": 60}]})
		p["grapjes"].append({"id": "wand", "vlak": [196, 120, 70, 90], "doet": [{"wacht": 60}]})

func _zet_gang(van: int) -> void:
	r.vak = Rect2(0, 126, 270, 100)
	for d: String in ["koffer", "voetjes", "schilderijtje"]: r.wereld.toon_ding(d, false)
	var s := Regie.beeld("hup_spul2", "zeeschilderij#0")
	s.position = Vector2(75, 104)
	s.z_index = 2
	s.name = "zee"
	r.wereld.toneel().add_child(s)
	if van < 2: r.wereld.toneel().modulate = SCHEMER
	else: _licht(true)
	Geluid.sfeer("binnen")
	r.bij_tik = _klein

func _klein(id: String) -> void:
	match id:
		"schilderijtje": pass
		"kapstok": _hoedjes()
		"wand":
			Geluid.toon("ting", [0, 4, 7][hoedje % 3], -4.0)          # de wand geeft een toon, als een glas
			hoedje += 1
			if r.op_plek(): r.wereld.deeltjes().strooi("glans", Vector2(230, 160), 8, 26.0)
		"lampje": r.hoor("klik", -6.0)

## Onder het hoedje hangt een kleiner hoedje, en daaronder nog een. Het laatste is zo klein dat je alleen de tik hoort.
func _hoedjes() -> void:
	for i in 3:
		r.hoor("plop", -10.0 - i * 5.0)
		await r.pauze(0.24)
	r.hoor("klik", -14.0)

func _licht(vlug := false) -> void:
	if not r.op_plek(): return
	r.wereld.zet_beeld("lampje", "lampje#1")
	r.wereld.toon_ding("voetjes", true)
	if vlug or Hoofd.rust: r.wereld.toneel().modulate = Color.WHITE
	else: r.wereld.create_tween().tween_property(r.wereld.toneel(), "modulate", Color.WHITE, 0.7)

func _trippel(keer := 1) -> void:
	for i in keer:
		r.hoor("trippel", -2.0)
		await r.pauze(0.5)

# ------------------------------------------------------------------ 1. zie je iets?

func _zie_je_iets() -> void:
	r.stap("zie")
	await r.pauze(1.0)
	r.wereld.speel_grapje("kapstok")                           # de hoedjes trillen mee met zijn stem
	await r.zeg("zie_je_iets")
	await r.pauze(0.7)
	await r.zeg("is_daar_een")

# ------------------------------------------------------------------ 2. l · a · m · p

func _lamp() -> void:
	r.stap("lamp")
	r.hoor("schuif", -6.0)
	await r.bollen(["l", "a", "m", "p"], "krul", func() -> Vector2: return r.op_laag(INGANG))
	await r.tot_geplakt(["lamp"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("duw_ze_tegen_elkaar")
		await r.hint_handje()], func(w: String) -> bool:
			if w != "palm":
				r.wereld.speel_grapje("lampje")                       # het lampje knippert een keer
				return false
			if palm == null and r.op_plek():                         # een palm in een pot: hij is van iemand die naar zee wil, en hij blijft staan
				palm = Regie.beeld("hup_spul2", "palm#0")
				palm.position = Vector2(127, 173)
				palm.z_index = 3
				r.wereld.toneel().add_child(palm)
				r.hoor("poef")
				r.wereld.deeltjes().strooi("stof", Vector2(127, 173), 8, 14.0)
				if not Hoofd.rust:
					var t := palm.create_tween().set_loops()
					for p: String in ["palm#0", "palm#1"]: t.tween_callback(Regie.wissel.bind(palm, "hup_spul2", p)).set_delay(0.9)
			await r.zeg("ik_zie_nog_niks")
			return true)
	if not r.op_plek(): return
	await r.wordt("lamp", LAMPJE)
	r.harm.hide()
	r.hoor("klik", 2.0)
	r.hoor("lichtjes", -6.0)
	_licht()
	await r.pauze(1.3)
	await r.zeg("nu_zie_ik_licht")

# ------------------------------------------------------------------ 3. op de vloer: heel kleine natte voetstapjes

func _stapjes() -> void:
	r.stap("stapjes")
	r.wijs("voetjes")
	await r.tik("voetjes", [func() -> void: r.wijs("voetjes"), func() -> void:
		await r.zeg("kijk_op_de_grond")
		await r.wijs_tik("voetjes")], 2.5)
	await _trippel(2)
	if r.gestopt: return
	await r.begin("slakkenbocht", {}, _zet_bocht)

func _zet_bocht() -> void:
	r.vak = Rect2(0, 110, 270, 100)
	for d: String in ["oogjes", "stap2", "stap3", "stap4"]: r.wereld.toon_ding(d, false)
	Geluid.sfeer("binnen")
	r.bij_tik = Callable()

## De bocht om, en nog een bocht. Steeds staat het volgende groepje er pas als je het vorige had.
func _bocht() -> void:
	r.stap("bocht")
	for n in 3:
		var s := "stap%d" % (n + 1)
		r.wereld.toon_ding(s, true)
		if n > 0: r.hoor("trippel", -8.0)
		await r.pauze(0.4)
		await r.tik(s, [func() -> void: r.wijs(s), func() -> void:
			await r.zeg("kijk_op_de_grond")
			await r.wijs_tik(s)], 2.5)
		if r.gestopt: return
		r.wereld.zet_beeld(s, s + "#1")
		await _trippel()
		if n == 0: await r.zeg("ben_je_er_nog")
		if n == 1: await r.zeg("is_daar_soep")
	await r.pauze(0.3)
	if r.gestopt: return
	await r.begin("slakkenbocht", {"avond": true}, _zet_donker)

# ------------------------------------------------------------------ 4. bijna donker, en twee kleine ogen

func _zet_donker() -> void:
	r.vak = Rect2(0, 166, 270, 100)
	for d: String in ["oogjes", "stap1", "stap2", "stap3"]: r.wereld.toon_ding(d, false)
	r.wereld.toneel().modulate = Color(0.62, 0.56, 0.76)
	Geluid.sfeer("binnen")
	r.bij_tik = func(id: String) -> void: if id in ["oogjes", "stap4"]: _boos()

func _boos() -> void:
	if not r.op_plek(): return
	r.wereld.zet_beeld("oogjes", "oogjes#2")
	r.hoor("stap_hout", -12.0)
	await r.pauze(0.7)
	if r.op_plek(): r.wereld.zet_beeld("oogjes", "oogjes#0")

func _donker() -> void:
	r.stap("donker")
	await r.pauze(0.9)
	r.wereld.toon_ding("oogjes", true)
	r.hoor("plop", -14.0)
	await r.pauze(0.7)
	for i in 3:                                               # een voetje tikt op de vloer, vlug en ongeduldig
		r.hoor("stap_hout", -10.0)
		await r.pauze(0.16)
	await _boos()
	await r._klink("nl/mier_mmm2")
	await r.pauze(0.5)

# ------------------------------------------------------------------ 5. het versje: m · ie · r

func _versje() -> void:
	r.stap("versje")
	if r.op_plek(): r.wereld.toon_ding("oogjes", true)
	await _zeg_versje()
	await r.bollen(["m", "ie", "r"], "mier", func() -> Vector2: return r.op_laag(DONKER))
	await r.zeg("olifant")
	await r.tot_geplakt(["mier"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_hier")
			await r.hint_handje()], _riem)
	await r.pauze(0.2)
	await r.harm.weg()
	r.harm.hide()

func _zeg_versje() -> void:
	for i in 2:
		r.hoor("klop_huisje", 3.0)
		if r.op_plek(): r.wereld.beef(Vector2(2, 2), 0.25)         # alles schudt
		await r.pauze(0.35)
	await r.zeg(["klop_wie_woont_er_hier", "ik_ben_krul_en_jij_bent"])

## Er valt een riem uit het donker, en een pootje trekt hem weer weg.
func _riem(w: String) -> bool:
	if w != "riem" or not r.op_plek(): return false
	var s := Regie.beeld("hup_spul2", "riem#0")
	s.position = Vector2(150, 262)
	s.z_index = 900
	r.wereld.toneel().add_child(s)
	r.hoor("plof", -4.0)
	await r.pauze(0.25)
	if is_instance_valid(s): Regie.wissel(s, "hup_spul2", "riem#1")
	_boos()
	await r.zeg("dat_is_mijn_riem")
	if not is_instance_valid(s): return true
	Regie.wissel(s, "hup_spul2", "riem#2")
	r.hoor("zwiep", -4.0)
	if not Hoofd.rust: s.create_tween().tween_property(s, "position:x", 340.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await r.pauze(0.5)
	if is_instance_valid(s): s.queue_free()
	return true

# ------------------------------------------------------------------ het haakje: daar zit ze

func _mier() -> void:
	if r.gestopt: return
	await r.begin("mierkamer", {}, func() -> void:
		r.wereld.toon_ding("raampje", false)
		r.wereld.zet_dier({"id": "mier", "plaat": "mier@zit", "staplek": "mier", "houding": "boos"})
		Geluid.sfeer("binnen"))
	r.stap("mier")
	r.bij_tik = func(id: String) -> void: if id == "mier": r.doe("mier", "schrik", 500)
	r.hoor("lichtjes", -6.0)
	await r.pauze(1.4)
	var d := r.dier("mier")
	if d == null: return
	d.houding = ""
	r.doe("mier", "kijk", 1500)                                # ze bekijkt je, van boven naar beneden. Dat duurt even
	await r.pauze(1.6)
	await r.zeg("eindelijk")
	await r.pauze(0.6)
