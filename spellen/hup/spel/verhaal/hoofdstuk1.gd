# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 1: Soep. Wat er gezegd wordt en wat er gebeurt staat woord voor woord in verhalen/uitgeschreven/hup-1.md.
## Wat het kind doet: soep plakken · Krul laten huppen · het rijm: poes omdraaien tot soep · de harmonica van Haas opentrekken
const PAD := [Vector2(58, 293), Vector2(80, 303), Vector2(108, 299), Vector2(122, 284), Vector2(118, 264), Vector2(108, 250)]      ## Kruls weg, naar de stapstenen
const SCHOORSTEEN := Vector2(198, 70)
const MIDDEN := Vector2(148, 316)       ## hier zit de poes, midden op het weggetje
const EEND := Vector2(208, 331)         ## en hier staat Eend: laag genoeg dat haar ballon onder de bollen blijft
const DUWT := Vector2(138, 282)         ## hier springt ze om tegen de bollen te duwen
var r: Regie
var poes := false                       ## ze is er al

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_wakker, _soep, _erheen, _eend, _versje, _haas, _drup]
	var van := int(Brug.uit_adres("vanaf"))                 # voor proeven en foto's: ?vanaf=3 begint bij Eend
	Weggetje.klaar()
	await r.begin("beekweg", {}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	for d: String in ["plas", "spoor"]: r.wereld.toon_ding(d, false)
	r.wereld.toon_ding("damp", van > 1)
	r.zet("krul", PAD[0], 0, "binnenM" if van == 0 else "")
	r.zet_pad(PAD, 0.0 if van < 3 else 24.0)
	if van > 3:
		r.zet("eend", EEND, 3)
		_poes_er()
	r.bij_tik = _klein

## Een tik waar het verhaal niet op wacht: er gebeurt altijd iets kleins.
func _klein(id: String) -> void:
	if Weggetje.tik(r, id): return
	if id == "krul" and r._wacht["soort"] == "plak" and r._harm_er() and not r.harm.praat(): r.harm.zeg()
	elif id == "krul" and r._wacht["soort"] != "tik": r.doe("krul", "blij", 800)
	elif id == "eend": r.hoor("kwak", -6.0)
	elif id == "poes": r.hoor("miauw", -5.0)

# ------------------------------------------------------------------ 1. een druppel op zijn huisje

func _wakker() -> void:
	r.stap("wakker")
	await r.pauze(0.8)
	await _druppel(Vector2(60, 246), Vector2(55, 263))
	var k := r.dier("krul")
	if k == null: return
	r.hoor("druppel")
	k.opdracht("spring", true)
	await r.pauze(0.7)
	for q: Array in [["binnenB", 1.1], ["binnen_knipper", 0.2], ["binnenB", 0.7], ["binnenA", 0.5]]:      # een oog, op een steeltje. Dan het andere. Dan Krul
		if not is_instance_valid(k): return
		k.houding = q[0]
		if q[0] == "binnenB": r.hoor("plop", -12.0)
		await r.pauze(q[1])
	if not is_instance_valid(k): return
	k.houding = ""
	r.hoor("slijm", -4.0)
	await r.pauze(0.5)
	await r.zeg("hoi_krul")
	await r.pauze(0.5)
	await r.zeg("ik_ben_krul")

## Een dikke dauwdruppel: hij hangt aan het blad, wordt zwaar, en valt.
func _druppel(van: Vector2, naar: Vector2, hangt := 1.0) -> void:
	if Hoofd.rust or not r.op_plek(): return
	var n := Node2D.new()
	n.z_index = 3900
	n.position = van
	n.set_meta("g", 0.3)
	n.draw.connect(func() -> void:
		var g: float = n.get_meta("g")
		var h := roundf(6.0 * g)
		n.draw_rect(Rect2(-2, 0, 4, h), Color("5aa9dc"))
		n.draw_rect(Rect2(-3, h * 0.4, 6, h * 0.6), Color("5aa9dc"))
		n.draw_rect(Rect2(-2, h * 0.4, 4, h * 0.5), Color("a5dcf8"))
		n.draw_rect(Rect2(-1, h * 0.45, 1, 2), Color.WHITE))
	r.wereld.toneel().add_child(n)
	var t := n.create_tween()
	t.tween_method(func(g: float) -> void:
		n.set_meta("g", g)
		n.queue_redraw(), 0.3, 1.15, hangt)
	t.tween_property(n, "position", naar, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	if r.op_plek(): r.wereld.deeltjes().strooi("druppel", naar, 7, 6.0)
	if is_instance_valid(n): n.queue_free()

# ------------------------------------------------------------------ 2 en 3. s · oe · p

func _soep() -> void:
	r.stap("soep")
	r.doe("krul", "wijs", 1500)
	await r.zeg("daar_woont_das")
	await r.zeg("en_ik_wil")
	r.wil("soep")
	await r.pauze(0.7)
	await r.bollen(["s", "oe", "p"])
	await r.doe_voor()                                       # de allereerste keer: het handje plakt de eerste twee. De laatste is voor het kind
	await r.tot_geplakt(["soep"], [r.hint_handje, r.hint_klanken, func() -> void:
		await r.zeg("duw_ze_tegen_elkaar")
		await r.hint_handje()], _anders_dan_soep, 3.0)          # de allereerste keer: het handje doet het meteen voor
	await _het_is_soep()
	await r.zeg("soep_das_heeft_soep")

func _anders_dan_soep(w: String) -> bool:
	if w != "poes": return false
	await _poes_er()
	await r.zeg(["dat_is_een_poes", "ik_wil_soep"])
	return true

## Het woord wordt een kom soep, en die vliegt naar Das. Ver weg stijgt er damp op.
func _het_is_soep() -> void:
	if not r.op_plek(): return
	r.doe("krul", "schrik", 1100)
	await r.wordt("soep", SCHOORSTEEN)
	if not r.op_plek(): return
	r.harm.hide()
	r.wereld.toon_ding("damp", true)
	r.wereld.deeltjes().strooi("stof", SCHOORSTEEN, 9, 8.0)
	r.hoor("lepel", 4.0)
	r.wijs("damp")
	await r.pauze(0.9)

## Plop: midden op het weggetje zit een poes, die er niets van snapt. Was ze er al, dan springt ze van schrik op de rug van Eend.
func _poes_er() -> void:
	if not r.op_plek(): return
	if r.harm.visible and not r.harm.bollen.is_empty() and not Hoofd.rust: r.harm._spetter(r.op_laag(MIDDEN - Vector2(0, 20)), 12, Mondje.kleur("p"), Mondje.kleur("oe"), 1.3)
	if not poes:
		var d := r.zet("poes", MIDDEN, 3)
		r.hoor("poef")
		r.hoor("miauw", -3.0)
		r.wereld.deeltjes().strooi("stof", MIDDEN, 10, 14.0)
		r.wereld.deeltjes().strooi("ster", MIDDEN - Vector2(0, 20), 6, 14.0)
		if d != null: d.doe("schrik", 1300)
		await r.pauze(1.3)
		for k: int in [0, 3]:                                  # ze kijkt naar haar poten, naar links, naar rechts
			if is_instance_valid(d): d.draai(k)
			r.doe("poes", "kijk", 600)
			await r.pauze(0.55)
	else:
		r.doe("poes", "schrik", 900)
		r.hoor("miauw", -3.0)
		if r.dier("eend") != null:
			await r.spring("poes", EEND + Vector2(2, -12), 40.0)
			await r.pauze(0.7)
			await r.spring("poes", MIDDEN, 20.0)
	poes = true

# ------------------------------------------------------------------ 4. hup

func _erheen() -> void:
	r.stap("hup")
	r.harm.hide()
	await r.zeg("ik_ga_erheen")
	await r.pauze(1.4)                                       # er gebeurt niets
	await r.zeg("nu")
	for i in 3:
		await r.tik("krul", [func() -> void: await r.wijs_tik("krul"), func() -> void: r.doe("krul", "wuif", 1000), func() -> void:
			await r.zeg("tik_op_mijn_huisje")
			await r.wijs_tik("krul")], 3.0 if i == 0 else Regie.HINT_S)
		await _hup()
		if i == 0: await r.zeg("zo_even_rusten")
	await r.zeg("dat_gaat_hard")

func _hup() -> void:
	r.zeg("hup")
	await r.hup()
	await r.pauze(0.15)

# ------------------------------------------------------------------ 5 en 6. Eend helpt

func _eend() -> void:
	r.stap("eend")
	await _eend_komt()
	await r.zeg(["waar_ga_je_heen", "naar_de"])
	r.wil("soep")
	await r.pauze(0.5)
	await r.bollen(["s", "oe", "p"])
	await r.zeg("ik_hoor_het_al")
	if not r.op_plek(): return
	r.stap("om")
	await _eend_duwt()                                       # ze zet de achterste voorop: p · oe · s
	var was_er_al := poes
	await _poes_er()
	await r.zeg(["ik_heb_een_poes" if was_er_al else "kijk_een_poes", "dat_is_geen_soep"])

func _eend_komt() -> void:
	if not r.op_plek(): return
	var d := r.zet("eend", Vector2(170, 214), 3)
	r.hoor("blaadjes")
	if r.wereld.ding("riet1") != {}: r.wereld.speel_grapje("riet")
	if not Hoofd.rust:
		d.vast(true)
		var van: Vector2 = d.voxel
		var naar := r.voxel(Vector2(143, 242))
		var t := d.create_tween()
		t.tween_method(func(g: float) -> void:
			d.zet_neer(van.lerp(naar, g))
			d.toon("drijftA" if int(g * 9.0) % 2 else "drijftB"), 0.0, 1.0, 1.5)
		await r.pauze(0.5)
		r.hoor("kwak", -3.0)
		await r.pauze(1.0)
		if not is_instance_valid(d): return
		d.vast(false)
	await r.spring("eend", Vector2(146, 272), 16.0)
	await r.loop("eend", [Vector2(178, 312), EEND], 3)
	r.hoor("kwak", -3.0)

## Ze springt eronder en duwt met haar snavel: de achterste helemaal naar voren, de voorste naar achteren, en dan tegen elkaar.
func _eend_duwt() -> void:
	if not r.op_plek(): return
	var af := [false]
	r.harm.slot = true
	r.harm.geplakt.connect(func(_l: Array) -> void: af[0] = true, CONNECT_ONE_SHOT)
	await r.spring("eend", DUWT, 30.0)
	for i in 2:
		if r.dier("eend") != null: r.dier("eend").opdracht("spring")
		r.hoor("kwak", -4.0)
		await r.pauze(0.25)
		if i == 0: r.harm.verwissel()
		else: r.harm.schuif_samen()
		await r.tot(func() -> bool: return not r.harm.bezig, 3.0)
	await r.tot(func() -> bool: return af[0], 4.0)
	r.harm.slot = false
	await r.spring("eend", EEND, 24.0)

# ------------------------------------------------------------------ 7 en 8. het versje: wat Eend legde moet andersom

func _versje() -> void:
	r.stap("versje")
	if not r.op_plek(): return
	if r.harm.bollen.is_empty() or not r.harm.visible: await r.bollen(["p", "oe", "s"])      # begonnen bij dit stukje
	else: r.harm.los()                                       # de klont valt uit elkaar, en blijft hangen zoals Eend hem legde
	await r.pauze(0.7)
	await _zeg_versje()
	r.doe("eend", "juich", 900)
	await r.zeg_los("stoel", 1.5)                            # boven haar kop komt een stoel. Hij valt om. Niemand anders zag hem
	r.wil("soep")
	r.toon_volgorde("soep")                                  # hier moet het voor het eerst andersom: de mondjes in zijn denkballon laten zien hoe
	await r.tot_geplakt(["soep"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("de_s_moet_vooraan")
			await r.hint_handje(), func() -> void:
				await r.zeg("wat_rijmt_op_stoep")
				await r.hint_handje()], func(w: String) -> bool:
					if w != "poes": return false
					r.doe("poes", "kijk", 1100)                 # wie riep daar? Er komt geen tweede
					r.hoor("miauw", -4.0)
					await r.pauze(0.7)
					return true)
	r.allemaal_hup(["krul", "eend", "poes"])
	await _het_is_soep()
	r.doe("poes", "snuif", 900)
	await r.zeg("soep_dat_zei_ik")
	await _hup()
	if r.op_plek():                                          # de poes loopt mee: een stap, en dan wacht ze
		await r.loop("poes", [MIDDEN - Vector2(8, 1)], 3)
		await r.pauze(0.5)
		await r.loop("poes", [MIDDEN - Vector2(14, 1)], 3)

func _zeg_versje() -> void:
	await r.zeg(["stap_voor_stap", "ik_ga_naar_das"])

# ------------------------------------------------------------------ 9 en 10. Haas, veel te vlug

func _haas() -> void:
	r.stap("haas")
	r.harm.hide()
	await r.haas_zegt("haas_ik_ga_naar_das", ["h_ik|haas", "h_ga_naar_das|huis", "h_en_das|das", "h_heeft_soep|soep"],
		[func() -> void: await r.harm.zeg(), r.hint_handje, func() -> void:
			await r.zeg("trek_jij_ook")
			await r.hint_handje()])
	await r.pauze(1.6)
	await r.harm.weg()
	r.harm.hide()
	if not r.op_plek(): return
	await _haas_weer_weg()
	r.doe("krul", "wijs", 1500)
	await r.zeg("das_woont_daar")

func _haas_weer_weg() -> void:
	var d := r.zet("haas", Vector2(222, 322), 3, "hijg")
	r.hoor("zoef", -4.0)
	await r.pauze(0.7)
	await r.zeg("soep_ik_ben_al_weg")
	if r.op_plek() and is_instance_valid(d): r.wereld.haal_weg("haas")
	await r.ren_langs(322.0, false)                          # naar links. Het huis van Das staat rechts
	r.doe("krul", "kijk", 900)
	await r.pauze(1.2)

# ------------------------------------------------------------------ het haakje: een druppel

func _drup() -> void:
	if not r.op_plek(): return
	r.stap("drup")
	var k := r.dier("krul")
	for i in 2:
		await _druppel(k.voet() + Vector2(13, -150), k.voet() + Vector2(13, -34), 0.05)
		r.hoor("druppel")
		r.doe("krul", "schrik", 500)
		await r.pauze(0.6)
	var regen := Regen.new()
	r.wereld.toneel().add_child(regen)
	if not Hoofd.rust: r.wereld.create_tween().tween_property(r.wereld.toneel(), "modulate", Color(0.74, 0.79, 0.88), 2.5)
	regen.hard = 0.35
	await r.zeg("was_dat_een_drup")
	await r.zeg("een_rups_waar")
	regen.hard = 1.0
	Geluid.sfeer("regen")
	r.doe("eend", "juich", 1500)
	r.doe("poes", "schrik", 900)
	await r.pauze(2.4)
