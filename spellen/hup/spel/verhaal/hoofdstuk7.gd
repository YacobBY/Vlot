# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 7 (verhaal 2, 2): Meer mmm. Alles wat eruit komt begint met mmm. Woord voor woord in verhalen/uitgeschreven/hup-2.md.
## Wat het kind doet: mee brommen met een vinger op het huisje, drie keer · maan plakken · de harmonica van Haas · op Krul tikken · het rijm: zwaar plakken
const KRUL := Vector2(74, 300)
const EEND := Vector2(206, 332)
const MUTS := Vector2(40, 336)
const MAND := Vector2(112, 338)
const DAK := Vector2(234, 236)
const PUT := Vector2(204, 300)           ## hier loopt Eend tegenaan
var r: Regie
var h: Huisje
var poes: Sprite2D
var keer := 0

func speel(regie: Regie) -> void:
	r = regie
	h = Huisje.new(r)
	var delen: Array[Callable] = [_terug, _muts, _mand, _maan, _haas, _vast, _versje, _hallo]
	var van := int(Brug.uit_adres("vanaf"))
	Weggetje.klaar([{"id": "dakpoes", "vlak": [212, 208, 48, 32], "doet": [{"wacht": 60}]}, {"id": "demand", "vlak": [88, 300, 50, 46], "doet": [{"wacht": 60}]}])
	await r.begin("beekweg", {}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	for d: String in ["plas", "spoor", "damp"]: r.wereld.toon_ding(d, false)
	r.zet("krul", KRUL, 0)
	r.zet("eend", EEND, 3)
	poes = Regie.beeld("dieren", "hup_poes/slaaptA/3")
	poes.position = DAK
	poes.z_index = 3000
	r.wereld.toneel().add_child(poes)
	h.steek("mat")
	if van > 0: h.steek("punt")
	if van > 1: _eend_met_muts()
	if van > 2:
		h.leg("mand", MAND)
		_zwaar()
	if van > 3: h.steek("maan")
	r.bij_tik = _klein

func _klein(id: String) -> void:
	if Weggetje.tik(r, id): return
	match id:
		"krul":
			if r._wacht["soort"] in ["plak", "trek"]:
				h.klop()
				h.brom(1)
		"eend": _tilt()
		"dakpoes":
			r.hoor("miauw", -8.0)
			Regie.wissel(poes, "dieren", "hup_poes/kijk/3")
			await r.pauze(1.2)
			if is_instance_valid(poes): Regie.wissel(poes, "dieren", "hup_poes/slaaptA/3")
		"demand": _in_de_mand()

## De muts op Eend: ze tilt hem op, ziet jou, en laat hem weer zakken. «Donker!»
func _tilt() -> void:
	if r.dier("eend") == null: return
	if not h.ligt.has("op"): return r.hoor("kwak", -5.0)
	r.doe("eend", "tilt", 1300)
	r.hoor("kwak", -8.0)
	if r._spreekt == "" and r._wacht["soort"] == "": return
	await r.pauze(1.2)
	if r._spreekt == "": await r.zeg("donker")

## Er zit niets in. Tik nog een keer: nu zit de poes erin. Hoe is ze daar gekomen?
func _in_de_mand() -> void:
	if not h.ligt.has("mand"): return
	keer += 1
	var s: Sprite2D = h.ligt["mand"]
	r.hoor("rek", -6.0)
	if not is_instance_valid(s): return
	if keer % 2 == 0:
		Regie.wissel(s, "hup_spul2", "mand_poes")
		r.hoor("miauw", -5.0)
		poes.hide()
	else:
		var q := Platen.ding("slakkenhuis", "mand#0")
		s.texture = q.tex
		s.offset = q.schuif
		poes.show()
	if not Hoofd.rust: s.create_tween().tween_property(s, "scale", Vector2.ONE, 0.2).from(Vector2(1.08, 0.9))

func _eend_met_muts() -> void:
	h.ligt["op"] = null
	r.kleed("eend", "eend@muts")
func _zwaar() -> void: r.kleed("krul", "krul@zwaar")

# ------------------------------------------------------------------ 1. ik zeg het terug

func _terug() -> void:
	r.stap("terug")
	await r.pauze(0.9)
	await h.brom(1)
	await r.pauze(0.4)
	await r.zeg("ik_zeg_het_terug")
	r.doe("eend", "juich", 1200)
	await r.zeg("eend_mmm")
	await h.brom(2)
	h.steek("punt")                                           # floep: naast het matje steekt een punt, met een bolletje eraan
	h.floep()
	r.doe("krul", "schrik", 900)
	await r.pauze(0.9)
	await r.zeg(["het_praat_terug", "nu_jij"])

## Het kind bromt mee. Het huisje zegt het terug, even lang.
func _mee(eerste := false) -> void:
	var s := await r.hou("krul", [func() -> void: await h.brom(1), func() -> void:
		await r.zeg("zeg_maar_mmm")
		await r.wijs_hou("krul"), func() -> void:
			await r.zeg("leg_je_vinger")
			await r.wijs_hou("krul")], 1.2 if eerste else 3.0)
	await r.pauze(0.25)
	await h.brom(1 if s < 0.6 else 2 if s < 1.4 else 3)

# ------------------------------------------------------------------ 2. de muts

func _muts() -> void:
	r.stap("muts")
	await _mee(true)
	h.weg("punt")
	h.steek("muts")
	h.floep()
	await r.pauze(0.5)
	h.weg("muts")
	if not r.op_plek(): return
	h.leg("muts", MUTS, r.dier("krul").voet() + Vector2(-16, -12))
	await r.pauze(0.7)
	await r.zeg(["een_muts", "een_kluts"])
	if not r.op_plek(): return
	await r.spring("eend", MUTS + Vector2(26, 2), 26.0)        # ze zet hem op. Hij zakt over haar ogen
	if h.ligt.get("muts") != null and is_instance_valid(h.ligt["muts"]): h.ligt["muts"].queue_free()
	h.ligt.erase("muts")
	_eend_met_muts()
	r.hoor("poef", -6.0)
	r.doe("eend", "juich", 800)
	await r.pauze(0.8)
	await r.loop("eend", [Vector2(120, 346), PUT], 0)           # en ze loopt tegen de put
	r.hoor("klonk", 2.0)
	if r.op_plek(): r.wereld.beef(Vector2(2, 1), 0.2)
	r.doe("eend", "schrik", 700)
	await r.pauze(0.8)
	await r.loop("eend", [EEND], 3)

# ------------------------------------------------------------------ 3. de mand

func _mand() -> void:
	r.stap("mand")
	await _mee()
	h.steek("mand")                                           # hij blijft halverwege steken
	h.floep()
	await r.pauze(1.0)
	r.hoor("rek")
	h.tril(1.4)
	await r.pauze(0.5)
	h.weg("mand")
	if not r.op_plek(): return
	h.leg("mand", MAND, r.dier("krul").voet() + Vector2(-16, -12))
	await r.pauze(0.8)
	await r.zeg(["een_mand", "zand_waar"])
	_zwaar()                                                  # Krul zakt een stukje door zijn lijf
	r.hoor("rek", -4.0)
	h.tril(0.6)
	await r.pauze(0.9)

# ------------------------------------------------------------------ 4. m · aa · n

func _maan() -> void:
	r.stap("maan")
	await _mee()
	r.hoor("glinster", -6.0)
	await r.bollen(["m", "aa", "n"], "krul", h.gat)
	await r.tot_geplakt(["maan"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("duw_ze_tegen_elkaar")
		await r.hint_handje()], func(w: String) -> bool:
			if w != "naam": return false
			await r.pauze(0.9)                                     # het is even stil. Dan, van binnen, een heel klein stemmetje
			await r.zeg("dat_zeg_ik_niet")
			r.doe("krul", "schrik", 900)
			r.doe("eend", "kijk", 1200)
			await r.pauze(0.9)
			return true)
	if not r.op_plek(): return
	await r.wordt("volle_maan", r.dier("krul").voet() + Vector2(-34, -44), 0.8)
	r.harm.hide()
	h.steek("maan")
	h.floep()
	await r.pauze(0.6)
	await r.zeg("een_maan_van_papier")

# ------------------------------------------------------------------ 5. Haas zwaait terug

func _haas() -> void:
	r.stap("haas")
	await r.haas_zegt("haas_huisje_zwaait", ["h_je_huisje|krul", "h_zwaait|zwaai", "h_naar_me|haas"],
		[func() -> void: await r.harm.zeg(), r.hint_handje, func() -> void:
			await r.zeg("trek_hem_maar_open")
			await r.hint_handje()], 342.0)
	await r.pauze(0.6)
	await r.harm.weg()
	r.harm.hide()
	if not r.op_plek(): return
	r.zet("haas", Vector2(150, 340), 3)
	r.hoor("zoef", -4.0)
	r.doe("haas", "wuif", 1500)                                # met twee poten, heel vlug
	await r.pauze(1.5)
	if r.op_plek(): r.wereld.haal_weg("haas")
	await r.ren_langs(342.0, true)

# ------------------------------------------------------------------ 6. hup. Maar het huisje blijft liggen

func _vast() -> void:
	r.stap("vast")
	await r.tik("krul", [func() -> void: r.doe("krul", "wijs", 1000), func() -> void: await r.wijs_tik("krul")])
	r.zeg("hup")
	var k := r.dier("krul")
	if k != null and not Hoofd.rust:
		k.vast(true)
		for q: Array in [["rekA", 0.3], ["rekM", 0.3], ["rekB", 0.8], ["rekM", 0.08], ["rekA", 0.08]]:
			if not is_instance_valid(k): return
			k.toon(q[0])
			if q[0] == "rekA" and q[1] > 0.2: r.hoor("rek")
			if q[0] == "rekB": r.hoor("slijm")
			await r.pauze(q[1])
		if not is_instance_valid(k): return
		k.vast(false)
		r.hoor("boing", 2.0)                                     # hij veert terug
		h.tril(1.8)
	await r.pauze(0.8)
	await r.zeg("ik_kom_niet_vooruit")

# ------------------------------------------------------------------ 7. het versje: z · w · aa · r

func _versje() -> void:
	r.stap("versje")
	await _zeg_versje()
	await r.bollen(["z", "w", "aa", "r"])
	r.doe("eend", "juich", 900)
	await r.zeg_los("licht", 1.5)
	await r.tot_geplakt(["zwaar"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_raar")
			await r.hint_handje()])
	await r.pauze(0.3)
	await r.harm.weg()
	r.harm.hide()
	var k := r.dier("krul")
	if k != null: k.houding = "plat"                          # pfff. Alleen zijn ogen steken nog omhoog
	r.hoor("plof", 3.0)
	if r.op_plek():
		r.wereld.beef(Vector2(0, 3), 0.35)
		r.wereld.deeltjes().strooi("stof", k.voet(), 14, 30.0)
	await r.pauze(1.5)

func _zeg_versje() -> void: await r.zeg(["mat_en_muts_en_mand", "mijn_huis_is_vol"])

# ------------------------------------------------------------------ het haakje: het is daar groot

func _hallo() -> void:
	if not r.op_plek(): return
	r.stap("hallo")
	r.doe("eend", "tilt", 1500)
	await r.spring("eend", r.dier("krul").voet() + Vector2(-30, 12), 20.0)
	if r.dier("eend") != null: r.dier("eend").draai(0)
	await r.zeg("hallo_eend")
	for i in 2:                                               # van heel diep komt het terug
		await r.pauze(0.25)
		await r.echo("hallo_eend", -3.0 - i * 3.0, -7.0 - i * 6.0)
	r.doe("eend", "schrik", 900)
	await r.zeg("het_is_daar_groot")
	r.doe("krul", "kijk", 1200)
	await r.zeg("ga_jij_kijken")
	await r.pauze(0.6)
