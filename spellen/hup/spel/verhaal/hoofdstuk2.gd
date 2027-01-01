# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 2: Pet. Het regent. Wat er gezegd wordt en wat er gebeurt staat woord voor woord in verhalen/uitgeschreven/hup-1.md.
## Wat het kind doet: pen plakken (het eind is anders) · pan plakken (het midden is anders) · op de pan tikken · het rijm plakken · de harmonica van Haas opentrekken · en wie zoekt vindt de pet
const PAD := [Vector2(58, 293), Vector2(80, 303), Vector2(108, 299), Vector2(122, 284), Vector2(118, 264), Vector2(108, 250)]
const EEND := Vector2(206, 334)
const POES := Vector2(196, 297)         ## onder het dakje van de put, droog en boos
const BEEK := Vector2(160, 228)         ## hier plonst een bol
const PLASSEN := [Vector2(150, 320), Vector2(36, 334), Vector2(122, 344)]      ## Eend springt erin; bij de laatste glijdt ze uit
const GRIJS := Color(0.74, 0.79, 0.88)
const TING := [0, 4, 7, 12, 9, 5]
var r: Regie
var regen: Regen
var pan: Sprite2D
var pen: Sprite2D
var nap: Sprite2D
var tings := 0

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_nat, _pen, _pan, _ting, _versje, _haas, _meer]
	var van := int(Brug.uit_adres("vanaf"))
	Weggetje.klaar(PLASSEN.map(func(q: Vector2) -> Dictionary: return {"id": "plas%d" % PLASSEN.find(q), "vlak": [q.x - 20, q.y - 10, 40, 20], "doet": [{"wacht": 60}]}))
	await r.begin("beekweg", {}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	for d: String in ["plas", "spoor"]: r.wereld.toon_ding(d, false)
	r.zet("krul", PAD[0], 0)
	r.zet_pad(PAD, 44.0)
	_plas(EEND + Vector2(0, 2), Vector2(34, 9))
	for q: Vector2 in PLASSEN: _plas(q, Vector2(17, 5))
	r.zet("eend", EEND, 3)
	r.zet("poes", POES, 3, "sip")
	regen = Regen.new()
	r.wereld.toneel().add_child(regen)
	if van < 5:
		regen.hard = 1.0
		regen._nu = 1.0
		r.wereld.toneel().modulate = GRIJS
		Geluid.sfeer("regen")
	if van > 2: _pan_op()
	r.bij_tik = _klein

## Een plas op het weggetje: gewoon een plat vlekje water.
func _plas(waar: Vector2, maat: Vector2) -> void:
	var n := Node2D.new()
	n.z_index = 2
	n.position = waar
	n.draw.connect(func() -> void:
		for j in int(maat.y * 2.0):
			var y := j - maat.y + 0.5
			var b := roundf(maat.x * sqrt(maxf(0.0, 1.0 - (y / maat.y) ** 2)))
			n.draw_rect(Rect2(-b - 1, roundf(y), b * 2 + 2, 1), Color("5f93bd"))
			n.draw_rect(Rect2(-b, roundf(y), b * 2, 1), Color("8fc4e6") if j % 4 else Color("c2e4f6")))
	r.wereld.toneel().add_child(n)

var _sprong := false
func _spring_in(n: int) -> void:
	if _sprong or r.dier("eend") == null or not r.op_plek() or r._spreekt != "" or r._wacht["soort"] == "" : return
	_sprong = true
	await r.spring("eend", PLASSEN[n], 30.0)
	r.hoor("plons", -3.0)
	r.wereld.deeltjes().strooi("druppel", PLASSEN[n], 16, 24.0)
	if n == PLASSEN.size() - 1:                               # ze glijdt uit, en vindt dat ook leuk
		r.dier("eend").opdracht("val")
		await r.pauze(1.2)
	r.hoor("kwak", -2.0)
	r.doe("eend", "juich", 800)
	await r.pauze(0.8)
	await r.spring("eend", EEND, 22.0)
	r.hoor("plonsje")
	_sprong = false

func _klein(id: String) -> void:
	if Weggetje.tik(r, id): return
	if id.begins_with("plas") and id != "plas": _spring_in(int(id.right(1)))
	elif id == "krul" and pan != null and r._wacht["soort"] != "tik": _ting_een()
	elif id == "krul" and r._wacht["soort"] == "plak" and r._harm_er() and not r.harm.praat(): r.harm.zeg()
	elif id == "eend":
		r.hoor("plonsje", -3.0)
		r.hoor("kwak", -8.0)
		if r.op_plek(): r.wereld.deeltjes().strooi("druppel", EEND, 8, 18.0)
	elif id == "poes":
		r.hoor("miauw", -5.0)
		if r.op_plek(): r.wereld.deeltjes().strooi("druppel", r.dier("poes").voet() - Vector2(0, 16), 5, 10.0)

# ------------------------------------------------------------------ 1. nat

func _nat() -> void:
	r.stap("nat")
	var k := r.dier("krul")
	for i in 2:
		await r.pauze(0.5)
		if not is_instance_valid(k): return
		r.hoor("druppel")
		r.wereld.deeltjes().strooi("druppel", k.voet() + Vector2(8, -32), 5, 5.0)
		k.houding = "binnenB"
		await r.pauze(0.45)
		if is_instance_valid(k): k.houding = ""
	await r.zeg(["ik_word_nat"])
	r.doe("eend", "juich", 1300)
	r.hoor("plonsje")
	if r.op_plek(): r.wereld.deeltjes().strooi("druppel", EEND, 12, 22.0)
	await r.zeg("lekker_he")

# ------------------------------------------------------------------ 2 en 3. p · e · t, en dan p · e · n

func _pen() -> void:
	r.stap("pen")
	await r.zeg("ik_wil_een")
	r.wil("pet")
	await r.pauze(0.6)
	await r.bollen(["p", "e", "t"])
	if not r.op_plek(): return
	await r.pauze(0.5)
	r.hoor("druppel", 4.0)                                    # een dikke druppel, precies op de achterste
	await r.harm.valt_weg(2, r.op_laag(BEEK), Vector2(-112, 30))
	r.doe("krul", "kijk", 1500)
	await r.pauze(1.4)
	await r.zeg(["die_is_weg", "ik_heb_er_nog_een"])
	await _eend_duikt("n", 2)
	r.wil_van = "eend"
	await r.tot_geplakt(["pen"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("duw_ze_tegen_elkaar")
		await r.hint_handje()], func(w: String) -> bool:
			if w != "nep": return false
			_toon_pen(true)
			await r.zeg("nep_die_pen_is_nep")
			_weg(pen)
			return true)
	_toon_pen(false)
	r.doe("krul", "schrik", 900)
	await r.pauze(1.0)
	await r.zeg(["een_pen_nog_steeds_nat", "pen_dat_zei_je_toch", "ik_zei_pet"])
	r.doe("eend", "juich", 900)
	r.hoor("plonsje")
	await r.zeg("pret_ja_he")

## Kop onder, staart omhoog, en boven met een bol in haar snavel.
func _eend_duikt(k: String, plaats: int) -> void:
	if not r.op_plek(): return
	var d := r.dier("eend")
	if d != null and not Hoofd.rust:
		d.houding = "duik"
		r.hoor("plons", -4.0)
		r.wereld.deeltjes().strooi("druppel", EEND, 10, 18.0)
		await r.pauze(1.3)
		if not is_instance_valid(d): return
		d.houding = ""
		r.hoor("plonsje")
		r.wereld.deeltjes().strooi("druppel", EEND - Vector2(0, 12), 8, 12.0)
	await r.harm.komt_erbij(k, plaats, func() -> Vector2: return r.bek("eend"))

## Naast Krul, rechtop, zo groot als hijzelf. Is hij nep, dan hangt hij slap.
func _toon_pen(slap: bool) -> void:
	_weg(pen)
	if not r.op_plek(): return
	var bij: Vector2 = r.dier("krul").voet() + Vector2(36, -2)
	pen = _ding("pen", bij, 1.0)
	r.hoor("poef")
	r.wereld.deeltjes().strooi("ster", bij - Vector2(0, 20), 9, 12.0)
	if slap and not Hoofd.rust: pen.create_tween().tween_property(pen, "rotation", 1.35, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)

func _ding(naam: String, waar: Vector2, groot := 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Plaatje.tex(naam)
	s.centered = false
	s.offset = -s.texture.get_size() * Vector2(0.5, 1.0)
	s.position = waar
	s.scale = Vector2(groot, groot)
	s.z_index = r.wereld.laag(waar) + 1
	r.wereld.toneel().add_child(s)
	return s
func _weg(s: Variant) -> void: if is_instance_valid(s): s.queue_free()      # hij kan al weg zijn

# ------------------------------------------------------------------ 4. p · a · n

func _pan() -> void:
	r.stap("pan")
	await r.zeg("wacht_ik_heb_nog_een")
	if not r.op_plek(): return
	if r.harm.bollen.is_empty(): await r.bollen(["p", "e", "n"])      # begonnen bij dit stukje
	r.hoor("kwak", -3.0)
	if r.harm.vol(): r.harm.los()
	_weg(pen)
	await r.pauze(0.7)
	await r.harm.valt_weg(1, r.op_laag(BEEK), Vector2(-112, 30))      # de middelste rolt de beek in
	await _eend_duikt("a", 1)
	r.wil_van = "eend"
	await r.tot_geplakt(["pan"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("toe_maar_plak_maar")
		await r.hint_handje()], func(w: String) -> bool:
			if w != "nap": return false
			await _een_nap()
			return true)
	r.harm.weg()
	await _pan_valt()
	await r.zeg(["dat_klinkt_mooi", "en_hij_past"])

## Een nap op het weggetje: hij loopt vol regen, en de poes drinkt eruit.
func _een_nap() -> void:
	if not r.op_plek(): return
	_weg(nap)
	nap = _ding("nap", Vector2(152, 322), 0.9)
	r.hoor("poef")
	r.wereld.deeltjes().strooi("druppel", Vector2(152, 300), 8, 10.0)
	await r.zeg("dat_is_een_nap")
	await r.spring("poes", Vector2(176, 318), 16.0)
	if r.dier("poes") != null:
		r.dier("poes").draai(3)
		r.doe("poes", "snuif", 1600)
	await r.zeg("nu_drinkt_de_poes")

func _pan_valt() -> void:
	if not r.op_plek(): return
	_weg(nap)
	r.stap("pan_valt")
	if Hoofd.rust: return _pan_op()
	var k := r.dier("krul")
	var p := Regie.beeld("dieren", "krul@onder/slaaptA/0")
	p.z_index = 3800
	r.wereld.toneel().add_child(p)
	var naar: Vector2 = k.voet()
	p.position = naar - Vector2(0, 330)
	r.hoor("zwiep", -6.0)
	var t := p.create_tween()
	t.tween_property(p, "position", naar, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	if not r.op_plek(): return
	p.queue_free()
	_pan_op()
	r.hoor("boing", 2.0)
	Geluid.toon("ting", -5, 3.0)
	r.wereld.beef(Vector2(0, 2), 0.3)
	r.wereld.deeltjes().strooi("stof", k.voet(), 12, 26.0)
	r.doe("eend", "schrik", 900)
	r.doe("poes", "schrik", 900)
	await r.pauze(1.5)                                        # het is even stil
	for i in 3:
		_ting_een()
		await r.pauze(0.42)

## Krul zit eronder: je ziet de pan, en onder de rand twee ogen. Hij schuift vanzelf met hem mee.
func _pan_op(ogen := "pan_hoed") -> void:
	var k := r.dier("krul")
	if k == null: return
	k = r.kleed("krul", "krul@onder4" if ogen == "pan_hoed4" else "krul@onder")
	pan = k.lijf()

func _ting_een() -> void:
	tings += 1
	Geluid.toon("ting", TING[tings % TING.size()], -5.0)
	if pan == null or not is_instance_valid(pan) or Hoofd.rust: return
	var t := pan.create_tween()
	t.tween_property(pan, "scale", Vector2(1.08, 0.9), 0.06)
	t.tween_property(pan, "scale", Vector2(0.96, 1.05), 0.08)
	t.tween_property(pan, "scale", Vector2.ONE, 0.1)
	if tings % 3 == 2 and r.dier("eend") != null:              # Eend tikt mee, er net naast
		await r.pauze(0.13)
		r.hoor("kwak", -10.0)

# ------------------------------------------------------------------ 5. ting, en hup

func _ting() -> void:
	r.stap("ting")
	for i in 4:
		await r.tik("krul", [func() -> void: _ting_een(), func() -> void: await r.wijs_tik("krul")])
		_ting_een()
		r.zeg("hup")
		await r.hup(7.0)
		if i == 2 and r.op_plek():                             # de poes schuift erbij: nu kijken er vier ogen onder de rand uit
			await r.spring("poes", r.dier("krul").voet() + Vector2(16, 2), 18.0)
			if not r.op_plek(): return
			r.wereld.haal_weg("poes")
			_pan_op("pan_hoed4")
			r.hoor("miauw", -6.0)
			_ting_een()
	await r.pauze(0.5)

# ------------------------------------------------------------------ 6. het versje

func _versje() -> void:
	r.stap("versje")
	await _zeg_versje()
	await r.bollen(["p", "a", "n"])
	r.doe("eend", "juich", 900)
	await r.zeg_los("paraplu", 1.5)
	await r.tot_geplakt(["pan"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_kan")
			await r.hint_klanken()], func(w: String) -> bool:
				if w != "nap": return false
				r.hoor("miauw", -5.0)
				await r.pauze(0.7)
				return true)
	if not r.op_plek(): return
	await r.wordt("pan_om", r.dier("krul").voet() - Vector2(0, 30), 1.2)
	r.harm.hide()
	Geluid.toon("ting", -7, 6.0)                              # een laatste, heel grote
	r.wereld.beef(Vector2(0, 3), 0.4)
	_droog()
	await r.pauze(1.6)

func _zeg_versje() -> void: await r.zeg(["het_regent_hard", "ik_heb_geen_pet"])

## Alsof iemand de kraan dichtdeed.
func _droog() -> void:
	regen.hard = 0.0
	Geluid.sfeer("water")
	if not Hoofd.rust: r.wereld.create_tween().tween_property(r.wereld.toneel(), "modulate", Color.WHITE, 1.2)
	else: r.wereld.toneel().modulate = Color.WHITE
	r.doe("eend", "kijk", 1200)

# ------------------------------------------------------------------ 7. Haas, drijfnat

func _haas() -> void:
	r.stap("haas")
	r.harm.hide()
	await r.haas_zegt("haas_das_woont_daar_niet", ["h_das|das", "h_woont_daar|huis", "h_niet|geen:huis"],
		[func() -> void: await r.harm.zeg(), r.hint_handje, func() -> void:
			await r.zeg("trek_hem_maar_open")
			await r.hint_handje()])
	await r.zeg("nee")
	await r.harm.weg()
	r.harm.hide()
	if not r.op_plek(): return
	var d := r.zet("haas", Vector2(150, 338), 3, "hijg")       # hij schudt zich uit: iedereen is weer nat, behalve Krul
	r.hoor("zoef", -4.0)
	await r.pauze(0.6)
	for i in 3:
		if not r.op_plek() or not is_instance_valid(d): return
		d.opdracht("spring", true)
		r.hoor("plonsje", -2.0)
		r.wereld.deeltjes().strooi("druppel", d.voet() - Vector2(0, 24), 14, 20.0)
		await r.pauze(0.35)
	r.doe("eend", "juich", 800)
	_ting_een()
	await r.pauze(0.6)
	if r.op_plek(): r.wereld.haal_weg("haas")
	await r.ren_langs(338.0, true)

# ------------------------------------------------------------------ het haakje: waar is de weg?

func _meer() -> void:
	if not r.op_plek(): return
	r.stap("meer")
	await _pet()
	r.hoor("plons", -4.0)
	var s: Sprite2D = r.wereld.ding("plas")["s"]
	r.wereld.toon_ding("plas", true)
	if not Hoofd.rust:
		s.modulate.a = 0.0
		s.create_tween().tween_property(s, "modulate:a", 1.0, 1.6)
	await r.pauze(1.8)
	await r.zeg(["waar_is_de_weg", "weg_ik_ga_niet_weg"])
	await r.pauze(0.8)

## De weggedreven bol komt terug: nu is het droog, en nu is er een pet.
func _pet() -> void:
	await r.bollen(["p", "e", "t"], "eend")
	await r.tot_geplakt(["pet"], [r.hint_klanken, r.hint_handje])
	if not r.op_plek(): return
	await r.wordt("pet", r.dier("krul").voet() - Vector2(0, 52), 1.0)
	r.harm.hide()
	var p := Regie.beeld("hup_spul", "pet")                  # op de bodem van de pan: die ligt nu boven
	r.dier("krul").add_child(p)
	p.position = Platen.anker("dieren", "krul@onder/rust", "bodem", r.dier("krul").kijkt)
	p.z_index = 2
	r.hoor("plof")
	_ting_een()
	await r.zeg("nu_heb_ik_allebei")
