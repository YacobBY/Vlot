# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 5: Das. De voordeur bij nacht, en dan de keuken. Wat er gezegd wordt en wat er gebeurt staat woord voor woord in verhalen/uitgeschreven/hup-1.md.
## Wat het kind doet: das plakken, en het woord belt aan · de zin van Das opentrekken tot hij zo langzaam praat als Krul · wat iedereen bij zich heeft aan Das geven · soep, voor het laatst
const KRUL := Vector2(128, 290)
const BEL := Vector2(46, 196)
const STOEP := Vector2(91, 262)          ## hier staat Das, voor zijn deur
const KOMEN := {"haas": Vector2(196, 296), "eend": Vector2(172, 322), "poes": Vector2(214, 326), "geit": Vector2(240, 300)}
const KEUKEN := {"das": Vector2(112, 236), "haas": Vector2(150, 296), "eend": Vector2(184, 334), "poes": Vector2(122, 330), "geit": Vector2(226, 306), "krul": Vector2(64, 268)}
const PAN := Vector2(72, 126)            ## de pan op het vuur
var r: Regie
var open_ := false
var spullen := {}                        ## wie -> het ding dat hij bij zich heeft

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_hoog, _das, _vroeg, _allemaal, _keuken, _versje, _slapen]
	var van := int(Brug.uit_adres("vanaf"))
	if van < 4:
		await r.begin("dashal", {"avond": true}, _zet_deur)
		if van > 1: _deur_open()
	else: await _naar_keuken()
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_deur() -> void:
	r.zet("krul", KRUL, 3)
	r.zet_pad([KRUL, Vector2(112, 282), Vector2(100, 272)], 0.0)
	r.spoor.hide()                                            # hier ligt het grote spoor al
	_pan_op_krul()
	Geluid.sfeer("nacht")
	r.bij_tik = _klein

func _pan_op_krul() -> void:
	if r.dier("krul") == null: return
	r.kleed("krul", "krul@deur")

## De lepels aan de muur: elke lepel een toon. Tik je ze alle vijf op een rij, dan tikt Geit er eentje mee. Met haar tanden (verhalen/uitgeschreven/hup-1.md).
var _lepel := 0
var _lepel_ms := 0
func _lepels() -> void:
	var nu := Time.get_ticks_msec()
	_lepel = _lepel + 1 if nu - _lepel_ms < 2600 else 1
	_lepel_ms = nu
	Geluid.toon("lepel", [0, 2, 4, 7, 9][(_lepel - 1) % 5], 2.0)
	if _lepel % 5 != 0 or r.dier("geit") == null: return
	await r.pauze(0.45)
	if not r.op_plek() or r.dier("geit") == null: return
	r.dier("geit").opdracht("spring")
	r.hoor("hap", -5.0)
	Geluid.toon("lepel", 12, 3.0)

## Het raam: buiten ligt het spoor in het maanlicht. Tik je erop, dan zie je heel ver weg iemand aankomen: de pissebed uit het brievenbusje. Hij is er morgen.
const RAAM := Vector2(157, 112)          ## in het raam, bij het spoor: daar komt hij aan
var _ver: Sprite2D
func _raam() -> void:
	if not r.op_plek() or (_ver != null and is_instance_valid(_ver)): return
	var i := Image.create_empty(7, 4, false, Image.FORMAT_RGBA8)      # zo ver weg is hij maar een paar stipjes: een grijs ruggetje op pootjes
	for x in range(1, 6): i.set_pixel(x, 0, Color("c9cee0"))
	for x in 7: i.set_pixel(x, 1, Color("9aa0b8"))
	for x in 7: i.set_pixel(x, 2, Color("7a8099") if x % 2 == 0 else Color("9aa0b8"))
	for x in [1, 3, 5]: i.set_pixel(x, 3, Color("3a3f55"))
	i.set_pixel(6, 1, Color("2a2d40"))
	_ver = Sprite2D.new()
	_ver.texture = ImageTexture.create_from_image(i)
	_ver.position = RAAM
	_ver.z_index = 2
	r.wereld.toneel().add_child(_ver)
	Geluid.toon("ting", 7, -10.0)
	var weg := _ver
	var t := weg.create_tween()
	t.tween_property(weg, "position", RAAM + Vector2(4, 6), 2.8).from(RAAM + Vector2(10, -3))      # over het spoor, naar ons toe
	t.parallel().tween_property(weg, "scale", Vector2.ONE, 2.8).from(Vector2.ONE * 0.6)
	t.parallel().tween_property(weg, "modulate:a", 1.0, 0.4).from(0.0)
	t.tween_property(weg, "modulate:a", 0.0, 0.5)
	await t.finished
	if is_instance_valid(weg): weg.queue_free()

func _klein(id: String) -> void:
	if r._wacht["soort"] == "tik": return
	match id:
		"krul":
			if r._wacht["soort"] == "plak" and r._harm_er() and not r.harm.praat(): r.harm.zeg()
			else: Geluid.toon("ting", 3, -8.0)
		"eend": r.hoor("kwak", -6.0)
		"poes": r.hoor("miauw", -6.0)
		"haas": r.hoor("praat_haas")
		"geit": r.hoor("hap", -6.0)
		"das": r.hoor("praat_das")
		"lepels": _lepels()
		"raam": _raam()

# ------------------------------------------------------------------ 1. te hoog

func _hoog() -> void:
	r.stap("hoog")
	await r.pauze(0.8)
	r.doe("krul", "rek", 1500)
	await r.pauze(1.2)
	await r.zeg("te_hoog")
	await r.tik("krul", [func() -> void: r.doe("krul", "wuif", 1000), func() -> void: await r.wijs_tik("krul")])
	r.zeg("hup")
	await r.hup(12.0)
	r.hoor("klik", 2.0)                                       # tok. Heel zacht. Er gebeurt niets
	await r.pauze(1.0)

# ------------------------------------------------------------------ 2 en 3. d · a · s

func _das() -> void:
	r.stap("das")
	await r.zeg("dan_roep_ik")
	await r.bollen(["d", "a", "s"])
	await r.tot_geplakt(["das"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("duw_ze_tegen_elkaar")
		await r.hint_handje()], func(w: String) -> bool:
			if w != "sad": return false
			Geluid.toon("belletje", -5)                         # dong-ding, achterstevoren. Er gaat geen licht aan
			await r.pauze(0.35)
			Geluid.toon("belletje", 0)
			await r.pauze(0.8)
			r.harm.los()
			await r.pauze(0.4)
			return true)
	if not r.op_plek(): return
	await r.wordt("muziek", BEL)                              # het woord schiet omhoog, tegen de bel
	r.harm.hide()
	r.wereld.speel_grapje("bel")
	Geluid.toon("belletje", 0, 2.0)
	await r.pauze(0.35)
	Geluid.toon("belletje", -5, 2.0)
	await r.pauze(1.1)
	if not r.op_plek(): return
	r.wereld.zet_beeld("lamp", "lamp#1")
	r.hoor("klik")
	await r.pauze(0.9)
	for i in 4:                                                # voetstappen
		r.hoor("stap_hout", -4.0 + i)
		await r.pauze(0.28)
	_deur_open()
	r.hoor("deur")
	await r.pauze(0.6)
	r.doe("das", "kijk", 1400)
	await r.zeg(["hallo_wie_belt_daar", "hier_beneden"])
	r.doe("das", "schrik", 900)
	await r.zeg("krul_een_dag_te_vroeg")

func _deur_open() -> void:
	if not r.op_plek() or open_: return
	open_ = true
	r.wereld.zet_beeld("deur", "deur#1")
	r.wereld.zet_beeld("lamp", "lamp#1")
	r.zet("das", STOEP, 0)
	r.kleed("das", "das@pyjama")

# ------------------------------------------------------------------ 4. te... vroeg?

func _vroeg() -> void:
	r.stap("vroeg")
	await r.pauze(1.2)                                        # een hele tijd niets
	await r.zeg("te_vroeg")
	await r.haas_zegt("een_dag_te_vroeg_langzaam", ["d_een_dag|zon", "d_te|i", "d_vroeg|krul"],
		[func() -> void: await r.harm.zeg(), r.hint_handje, func() -> void:
			await r.zeg("kan_het_langzamer")
			await r.hint_handje()], 322.0, true, false, "das")
	r.doe("das", "praat", 1500)
	await r.pauze(0.8)
	await r.harm.weg()
	r.harm.hide()
	r.doe("krul", "schrik", 1200)
	await r.pauze(0.9)
	if r.op_plek() and r.dier("krul") != null: r.wereld.deeltjes().strooi("ster", r.dier("krul").voet() - Vector2(0, 24), 12, 18.0)
	r.hoor("glinster")
	await r.zeg("nog_nooit_gebeurd")

# ------------------------------------------------------------------ 5. daar komen ze allemaal

func _allemaal() -> void:
	r.stap("allemaal")
	await r.zeg(["soep_nog_niet_af", "geen_zeef", "en_geen_kom"])
	if not r.op_plek(): return
	for id: String in ["haas", "eend", "poes", "geit"]:
		if r.op_plek(): r.zet(id, Vector2(286, 300 + randi() % 20), 3)
		r.loop(id, [KOMEN[id]], 3)
		r.hoor({"haas": "zoef", "eend": "kwak", "poes": "miauw", "geit": "hap"}[id], -5.0)
		await r.pauze(0.8 if id != "poes" else 1.3)
	await r.pauze(1.0)
	r.kleed("haas", "haas@hoed")
	if r.dier("geit") != null: r.dier("geit").houding = "hapA"
	await r.zeg(["allemaal_te_vroeg", "geit_honger"])
	for id: String in ["haas", "eend", "poes", "geit"]:
		if r.op_plek() and r.dier(id) != null: _naar_binnen(id)
		await r.pauze(0.45)
	await r.pauze(1.2)
	await r.tik("krul", [func() -> void: r.doe("krul", "wuif", 1000), func() -> void: await r.wijs_tik("krul")])
	r.zeg("hup")
	await r.hup(14.0)
	await _naar_keuken()

func _naar_binnen(id: String) -> void:
	await r.loop(id, [Vector2(118, 292), STOEP + Vector2(6, 4)])
	if r.op_plek(): r.wereld.haal_weg(id)

## Iets wat een dier bij zich heeft: het hangt aan hem vast.
func _ding_bij(id: String, naam: String, waar: Vector2, groot := 1.0) -> void:
	if r.dier(id) == null: return
	var s := Sprite2D.new()
	s.texture = Plaatje.tex(naam)
	s.position = waar
	s.scale = Vector2(groot, groot)
	s.z_index = 2
	r.dier(id).add_child(s)
	spullen[id] = s

# ------------------------------------------------------------------ 6. de keuken

func _naar_keuken() -> void:
	if r.gestopt: return
	r.stap("keuken")
	spullen.clear()
	var p := Platen.plek("dashuis")
	if not p.get("hup_raam", false):                           # het raam is iets om te vinden
		p["hup_raam"] = true
		p["grapjes"].append({"id": "raam", "vlak": [142, 68, 40, 54], "doet": [{"wacht": 60}]})
	await r.begin("dashuis", {"avond": true}, func() -> void:
		for d: String in ["pen", "wafel"]: r.wereld.toon_ding(d, false)
		for id: String in KEUKEN: r.zet(id, KEUKEN[id], 0 if id in ["das", "krul", "poes"] else 3)
		r.kleed("das", "das@lepel")
		r.kleed("haas", "haas@hoed")
		r.kleed("krul", "krul@pan")
		if r.dier("geit") != null: r.dier("geit").houding = "hapA"
		var raam := Regie.beeld("hup_weg", "raam_nacht#0")
		raam.z_index = 1
		r.wereld.toneel().add_child(raam)
		for id: String in ["geit", "haas", "krul"]: spullen[id] = null
		if r.dier("krul") != null: r.dier("krul").z_index += 60      # hij zit op tafel
		Geluid.sfeer("vuur")
		r.bij_tik = _klein)
	await r.pauze(0.7)

## Wat iedereen bij zich heeft is precies wat Das nog miste. In welke volgorde het kind maar wil.
func _keuken() -> void:
	if spullen.is_empty(): return
	var over: Array = ["geit", "krul", "haas"]
	await r.zeg("wat_heb_jij_daar")
	while not over.is_empty() and not r.gestopt:
		var wie := await r.tik_een(over, [func() -> void:
			for id: String in over:                                # wat nog niet gebruikt is wiebelt
				if r.dier(id) != null: r.dier(id).opdracht("spring", true)
				r.hoor("boing", -12.0)
				await r.pauze(0.4)
			, func() -> void:
				await r.zeg("wat_heb_jij_daar")
				await r.wijs_tik(over[0])], 0)
		if r.gestopt: return
		over.erase(wie)
		match wie:
			"geit":
				await r.zeg("sok_is_een_zeef")
				for i in 3:                                       # Geit laat niet los. Das trekt
					if r.dier("geit") != null: r.dier("geit").opdracht("buk", true)
					r.hoor("papier", -6.0)
					await r.pauze(0.35)
				await _vlieg("geit", PAN + Vector2(0, -8))
				r.hoor("plonsje")
				await r.zeg("bijna_schoon")
			"krul":
				await r.zeg("nog_een_pan")
				await _vlieg("krul", PAN + Vector2(44, 2))
				Geluid.toon("ting", -3)
				r.doe("krul", "knipper", 700)
			"haas":
				await r.zeg(["die_is_voor_de_soep", "boot_is_een_kom"])
				await _vlieg("haas", Vector2(40, 262), true)
				r.hoor("papier")
	r.hoor("pruttel")
	await r.pauze(0.6)

func _vlieg(wie: String, naar: Vector2, blijft := false) -> void:
	if not spullen.has(wie) or not r.op_plek() or r.dier(wie) == null: return
	spullen.erase(wie)
	var d := r.dier(wie)
	var van: Vector2 = d.voet() + Vector2(0, -38)
	if wie == "geit":                                         # wat hij bij zich had is nu van Das: hij draagt het zelf niet meer
		d.houding = ""
		van = d.voet() + Vector2(-18, -18)
	elif wie == "haas": r.kleed("haas", "haas")
	else:
		var z := d.z_index
		d = r.kleed("krul", "krul")
		if d != null: d.z_index = z                          # hij zit nog op tafel
	if Hoofd.rust: return
	var s := Sprite2D.new()
	s.texture = Plaatje.tex({"geit": "sok", "haas": "papierboot", "krul": "pan_om"}[wie])
	s.position = van
	s.z_index = 3000
	r.wereld.toneel().add_child(s)
	r.hoor("zwiep", -6.0)
	var t := s.create_tween()
	t.tween_method(func(g: float) -> void: s.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 44.0), 0.0, 1.0, 0.7)
	await t.finished
	if not r.op_plek(): return
	r.wereld.deeltjes().strooi("druppel" if not blijft else "ster", naar, 9, 14.0)
	if not blijft: s.queue_free()
	else: s.z_index = r.wereld.laag(Vector2(40, 276)) + 2

# ------------------------------------------------------------------ 7. het versje, nog een keer

func _versje() -> void:
	r.stap("versje")
	if not r.op_plek(): return
	await _zeg_versje()
	await r.bollen(["s", "oe", "p"])
	if r.dier("eend") != null:                                # en nu zit ze erop
		var s := Sprite2D.new()
		Regie.wissel(s, "hup_spul", "stoel#1")
		s.centered = false
		r.dier("eend").hoogte = 6.0
		r.dier("eend").zet_neer(r.dier("eend").voxel)
		s.position = KEUKEN["eend"]
		s.z_index = r.dier("eend").z_index - 2
		r.wereld.toneel().add_child(s)
	r.doe("eend", "juich", 1000)
	r.hoor("kwak", -3.0)
	await r.zeg("stoel")
	await r.tot_geplakt(["soep"], [func() -> void:
		await _zeg_versje()
		await r.hint_klanken(), r.hint_handje, func() -> void:
			await r.zeg("wat_rijmt_op_stoep")
			await r.hint_handje()], func(w: String) -> bool:
				if w != "poes": return false
				await r.spring("poes", Vector2(52, 292), 30.0)
				r.hoor("miauw")
				await r.zeg("de_poes_eerst_dan")
				return true)
	if not r.op_plek(): return
	await r.wordt("soep", Vector2(46, 244))
	r.harm.hide()
	for id: String in ["haas", "das", "eend", "geit", "poes", "krul"]:      # voor iedereen een volle kom
		if not r.op_plek() or r.dier(id) == null: continue
		var s := Regie.beeld("hup_spul", "kom#1")
		s.position = r.dier(id).voet() + Vector2((30 if id == "krul" else 15) * (1 if r.dier(id).kijkt == 0 else -1), 2)      # bij Krul verder weg, anders staat hij voor zijn neus
		s.z_index = r.dier(id).z_index + 3
		r.wereld.toneel().add_child(s)
		r.hoor("plop", -6.0)
		r.doe(id, "hap", 2400)
		await r.pauze(0.22)
	for i in 5:
		Geluid.toon("hap", [7, 0, 3, -4, -9][i], -4.0)
		await r.pauze(0.42)

func _zeg_versje() -> void: await r.zeg(["stap_voor_stap", "ik_ben_bij_das"])

# ------------------------------------------------------------------ 8. een slok, en dan in zijn huisje

func _slapen() -> void:
	if not r.op_plek(): return
	r.stap("slapen")
	await r.zeg("mmm_krul")
	var k := r.dier("krul")
	if k != null: k.houding = "binnenB"                       # er blijft een oog uitkijken
	r.hoor("slijm", -4.0)
	await r.pauze(0.8)
	await r.zeg(["morgen_kom_ik_weer", "dan_ben_je_op_tijd"])
	if is_instance_valid(k): k.houding = "binnenM"
	r.hoor("plop", -12.0)
	if not Hoofd.rust and r.op_plek(): r.wereld.create_tween().tween_property(r.wereld.toneel(), "modulate", Color(0.62, 0.58, 0.72), 1.8)
	await r.pauze(2.4)
	r.stap("mmm")                                             # het is stil. Dan, uit het huisje van Krul, heel zacht
	Geluid.stem("klank/m", -9.0)
	await r.pauze(1.3)
	if is_instance_valid(k): k.houding = "binnenB"
	await r.pauze(1.0)
	await r.zeg("dat_was_ik_niet")
	await r.pauze(1.0)
