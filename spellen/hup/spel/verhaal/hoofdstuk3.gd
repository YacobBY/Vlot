# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 3: Boot. Het weggetje is een meer. Wat er gezegd wordt en wat er gebeurt staat woord voor woord in verhalen/uitgeschreven/hup-1.md.
## Wat het kind doet: twee keer Haas opentrekken · boot plakken · Krul in de boot tikken · het aftelversje, elke tik een klop · weg plakken. Wie de laatste klop kreeg gaat eruit
const PAD := [Vector2(40, 322), Vector2(62, 319), Vector2(84, 312)]
const BOOT := Vector2(160, 212)          ## de onderkant van de boot, in het water voor het weggetje
const POES := Vector2(190, 326)
const TELLEN: Array[String] = ["tel_een_voor", "tel_krul_en", "tel_een_voor", "tel_haas", "tel_een_voor", "tel_poes_want", "tel_poes_is", "tel_baas", "tel_een_voor", "tel_eend_en", "tel_wat_een", "tel_pech", "tel_hup", "tel_hup", "tel_hup_en", "tel_jij_bent"]
const ZIT := {"haas": Vector2(-48, -9), "eend": Vector2(42, -11), "poes": Vector2(-18, -6), "krul": Vector2(16, -3)}
var r: Regie
var boot: Node2D
var diep := 0.0                          ## zoveel zakt hij
var erin: Array[String] = []

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_water, _zwemmen, _boot, _instappen, _tellen, _varen]
	var van := int(Brug.uit_adres("vanaf"))
	Weggetje.klaar([], true)
	await r.begin("beekweg", {}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	r.wereld.toon_ding("spoor", false)
	r.wereld.toon_ding("plas", true)
	for i in 5: r.wereld.toon_ding("steen%d" % (i + 1), false)
	r.zet("krul", PAD[0], 0)
	r.zet_pad(PAD, 8.0)
	_pan_als_hoed()
	r.zet("poes", POES, 3)
	r.zet("eend", Vector2(172, 246), 3, "drijft")
	r.bij_tik = _klein
	_zet_kikker()
	if van > 2: r.zet("haas", Vector2(112, 334), 3)
	if van > 2: _maak_boot()

func _pan_als_hoed() -> void:
	r.kleed("krul", "krul@pan")

## De put is vol. De kikker zit nu boven op het dakje en zegt kwaak; de derde keer springt hij in het meer: het is nu allemaal van hem (verhalen/uitgeschreven/hup-1.md).
const DAK := Vector2(227, 232)
var kikker: Sprite2D
var _kwaak := 0
func _kikker_beeld(houding: String) -> void:
	var p: Variant = load("res://spelletjes/gemeen/beeld.gd").dier("kikker", houding, 3)
	if p == null or kikker == null: return
	var a := AtlasTexture.new()
	a.atlas = p.tex
	a.region = p.vak
	kikker.texture = a
	kikker.offset = p.schuif
func _zet_kikker() -> void:
	if not ResourceLoader.exists("res://spelletjes/gemeen/beeld.gd") or not r.op_plek(): return
	kikker = Sprite2D.new()
	kikker.centered = false
	kikker.position = DAK
	kikker.z_index = r.wereld.laag(DAK + Vector2(0, 70))
	r.wereld.toneel().add_child(kikker)
	_kikker_beeld("rust")
func _kikker_kwaakt() -> void:
	if kikker == null or not is_instance_valid(kikker) or kikker.has_meta("weg"): return
	_kwaak += 1
	r.hoor("kwaak", -3.0)
	_kikker_beeld("kwaak")
	await r.pauze(0.55)
	if not is_instance_valid(kikker): return
	if _kwaak < 3 or Hoofd.rust:
		_kikker_beeld("rust")
		return
	kikker.set_meta("weg", true)                                # de derde keer: met een boog het meer in
	_kikker_beeld("sprong")
	var van := kikker.position
	var naar := Vector2(176, 262)
	var t := kikker.create_tween()
	t.tween_method(func(g: float) -> void: kikker.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 44.0), 0.0, 1.0, 0.7)
	await t.finished
	if not r.op_plek() or not is_instance_valid(kikker): return
	r.hoor("plons", -4.0)
	r.wereld.deeltjes().strooi("druppel", naar, 8, 12.0)
	kikker.queue_free()

func _klein(id: String) -> void:
	if id == "put": _kikker_kwaakt()
	if Weggetje.tik(r, id) or r._wacht["soort"] == "tik": return
	match id:
		"eend": r.hoor("kwak", -6.0)
		"poes": r.hoor("miauw", -5.0)
		"krul":
			if r._wacht["soort"] == "plak" and r._harm_er() and not r.harm.praat(): r.harm.zeg()
			else: Geluid.toon("ting", 3, -6.0)
		"haas": r.hoor("praat_haas")

# ------------------------------------------------------------------ 1 en 2. kun je wel zwemmen?

func _water() -> void:
	r.stap("water")
	await r.pauze(0.7)
	r.doe("krul", "wijs", 900)
	await r.pauze(0.8)
	r.hoor("plonsje")
	r.doe("krul", "schrik", 700)
	await r.pauze(0.7)
	await r.zeg("dat_is_veel_water")

func _zwemmen() -> void:
	r.stap("zwemmen")
	r.hoor("plonsje")
	await r.haas_zegt("haas_kun_je_zwemmen", ["h_kun_je|krul", "h_wel_zwemmen|water"], _trek_hints(), 334.0)
	await r.pauze(0.6)
	await r.harm.weg()
	r.harm.hide()
	await _eend_drijft_langs()                                # Krul denkt na. Lang
	await r.zeg(["nee", "ik_zink"])

func _trek_hints() -> Array:
	return [func() -> void: await r.harm.zeg(), r.hint_handje, func() -> void:
		await r.zeg("trek_hem_maar_open")
		await r.hint_handje()]

func _eend_drijft_langs() -> void:
	var d := r.dier("eend")
	if d == null or Hoofd.rust: return
	var t := d.create_tween()
	var van: Vector2 = d.voxel
	var naar := r.voxel(Vector2(126, 262))
	t.tween_method(func(g: float) -> void: d.zet_neer(van.lerp(naar, g)), 0.0, 1.0, 2.6).set_trans(Tween.TRANS_SINE)
	await t.finished

# ------------------------------------------------------------------ 3 en 4. b · oo · t

func _boot() -> void:
	r.stap("boot")
	await r.haas_zegt("haas_boot_voor_je", ["h_ik_heb|haas", "h_een_boot|papierboot", "h_voor_je|krul"], _trek_hints(), 334.0)
	await r.pauze(0.5)
	await r.harm.weg()                                        # de andere woorden vervagen; boot valt nog verder uit elkaar
	if not r.op_plek(): return
	r.zet("haas", Vector2(118, 336), 3)
	r.hoor("zoef", -5.0)
	r.wil("papierboot", "haas")
	r.wil_van = "haas"
	await r.bollen(["b", "oo", "t"], "haas")
	await r.tot_geplakt(["boot"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("plak_ze_dan")
		await r.hint_handje()])
	if not r.op_plek(): return
	await r.wordt("papierboot", BOOT - Vector2(0, 24))
	r.harm.hide()
	await _vouw_open()
	await r.zeg(["die_is_van_papier", "hij_vaart_heel_goed", "goed"])

## Een boot van papier, zo groot als een badkuip: de achterkant, wie erin zit, en de voorkant.
func _maak_boot() -> void:
	boot = Node2D.new()
	boot.name = "boot"
	boot.position = BOOT
	boot.z_index = r.wereld.laag(BOOT + Vector2(0, 2))
	r.wereld.toneel().add_child(boot)
	for q: Array in [["boot_achter", 0], ["boot_voor", 12]]:
		var s := Regie.beeld("hup_spul", "papierboot_achter" if q[0] == "boot_achter" else "papierboot_voor#0")
		s.name = q[0]
		s.z_index = q[1]
		boot.add_child(s)
	var t := boot.create_tween().set_loops()
	t.tween_method(_dobber, 0.0, TAU, 3.0)

func _dobber(g: float) -> void:
	if not is_instance_valid(boot): return
	boot.get_node("boot_achter").position.y = roundf(sin(g) * 1.4 + diep)
	boot.get_node("boot_voor").position.y = roundf(sin(g) * 1.4 + diep)
	for id in erin: if r.op_plek() and r.dier(id) != null and not r.dier(id).get_meta("springt", false): r.dier(id).position = (boot.position + ZIT[id] + Vector2(0, sin(g) * 1.4 + diep)).round()

func _vouw_open() -> void:
	if not r.op_plek(): return
	if Hoofd.rust or r.dier("haas") == null: return _maak_boot()
	var haas := r.dier("haas")                                # een pakje in zijn poot, een strook, een groot vel, een hoed, en dan is het een boot
	haas.draai(0)
	r.doe("haas", "wijs", 1400)
	var p := Regie.beeld("hup_spul", "papier#0")
	p.z_index = r.wereld.laag(haas.voet() + Vector2(0, 8)) + 2
	r.wereld.toneel().add_child(p)
	for n in 4:
		Regie.wissel(p, "hup_spul", "papier#%d" % n)
		p.position = haas.voet() + (Vector2(23, -25) if n == 0 else Vector2(44, 4))
		r.hoor("papier")
		await r.pauze(0.7 if n == 0 else 0.5)
		if not r.op_plek(): return
	p.queue_free()
	_maak_boot()                                              # en hij zet hem op het water
	r.wereld.deeltjes().strooi("druppel", BOOT, 18, 34.0)
	r.hoor("plonsje")
	await r.pauze(0.4)

func _stap_in(id: String) -> void:
	var d := r.dier(id)
	if d == null or boot == null: return
	var naar: Vector2 = boot.position + ZIT[id]
	if not Hoofd.rust:
		r.hoor("boing", -5.0)
		d.houding = ""
		d.vast(true)
		d.toon("juichA" if d.heeft("juichA") else "rust")
		d.z_index = boot.z_index + 5
		var van: Vector2 = d.position
		var t := d.create_tween()
		t.tween_method(func(g: float) -> void: d.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 30.0), 0.0, 1.0, 0.45)
		await t.finished
		if not is_instance_valid(d) or not r.op_plek(): return
	d.zit_op(naar, "zit", 3 if id == "poes" else 0, boot.z_index + 5)
	erin.append(id)
	diep += 1.5
	r.hoor("plonsje", -2.0)
	r.wereld.deeltjes().strooi("druppel", naar + Vector2(0, 20), 7, 16.0)
	await r.pauze(0.4)

func _instappen() -> void:
	r.stap("instappen")
	for id: String in ["haas", "eend", "poes"]: await _stap_in(id)
	for i in 3:
		await r.tik("krul", [func() -> void: r.doe("krul", "wuif", 1000), func() -> void: await r.wijs_tik("krul")])
		r.zeg("hup")
		await r.hup(14.0)
	await _stap_in("krul")
	diep += 3.0
	r.hoor("plonsje")
	await r.zeg(["te_zwaar", "te_zwaar_krul"])
	r.hoor("miauw", -5.0)
	await r.pauze(0.5)

# ------------------------------------------------------------------ 6. aftellen: elke tik is een klop

func _tellen() -> void:
	r.stap("tellen")
	if erin.is_empty():                                       # begonnen bij dit stukje
		for id: String in ["haas", "eend", "poes", "krul"]: await _stap_in(id)
	await r.zeg("ik_weet_een_versje")
	var wie := "eend"
	for i in TELLEN.size():
		if r.gestopt: return
		wie = await r.tik_een(["krul", "haas", "poes", "eend"], [func() -> void:
			for id: String in ["haas", "eend", "poes", "krul"]:
				await _wip(id)
			, func() -> void:
				await r.zeg("tik_iemand_aan")
				await r.wijs_tik("eend")], i)
		Geluid.toon("tik", [0, 4, 0, 7][i % 4], 0.0)
		_wip(wie)
		if not (Hoofd.rust or Hoofd.vlug) and Geluid.stem_id().begins_with("nl/tel_"):      # het vorige stukje klinkt nog: dit komt erna. Wie vlugger tikte dan het versje hoorde van elk stukje alleen het begin, en nooit het woord dat rijmt
			await r.tot(func() -> bool: return Geluid.stem_duur() < 0.06, 2.6)
		r.zeg(TELLEN[i])
		if Hoofd.rust: await r.pauze(0.1)
	await r.pauze(0.9)
	r.vak = Rect2(0, 232, 270, 84)                            # onder de boot: dan blijft te zien wie erin zit
	r._leg()
	await r.bollen(["w", "e", "g"], "krul")
	r.zeg("nat")
	r.hoor("kwak", -4.0)
	await r.pauze(1.2)
	await r.tot_geplakt(["weg"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("wat_rijmt_op_pech")
		await r.hint_handje()])
	await r.harm.weg()
	r.vak = Regie.VAK
	r._leg()
	await _eruit(wie)

func _wip(id: String) -> void:
	var d := r.dier(id)
	if d == null or Hoofd.rust or d.get_meta("springt", false): return
	d.set_meta("springt", true)
	var van: Vector2 = d.position
	var t := d.create_tween()
	t.tween_method(func(g: float) -> void: d.position = van - Vector2(0, roundf(sin(g * PI) * 11.0)), 0.0, 1.0, 0.24)
	await t.finished
	if is_instance_valid(d): d.set_meta("springt", false)

## Wie de laatste tik had gaat eruit, en vindt dat prachtig. De poes niet: die duwt Eend.
func _eruit(wie: String) -> void:
	if not r.op_plek(): return
	r.stap("eruit")
	if wie == "poes":
		r.doe("poes", "kijk", 1200)
		await r.pauze(1.3)
		await _wip("poes")
		wie = "eend"
	if wie == "krul": await r.zeg("ik_goed")
	elif wie == "haas": r.zeg("ik_was_toch_al_nat")
	else: r.zeg("joepie")
	erin.erase(wie)
	diep = 1.0
	var d := r.dier(wie)
	var naar := Vector2(174, 264) if wie == "eend" else Vector2(126, 262) if wie == "haas" else Vector2(158, 266)
	if d != null and not Hoofd.rust:
		r.hoor("boing")
		var van: Vector2 = d.position
		var t := d.create_tween()
		t.tween_method(func(g: float) -> void: d.position = van.lerp(naar, g) - Vector2(0, sin(g * PI) * (46.0 if wie != "krul" else 8.0)), 0.0, 1.0, 0.6 if wie != "krul" else 1.5)
		await t.finished
	if not r.op_plek(): return
	r.hoor("plons")
	r.wereld.deeltjes().strooi("druppel", naar, 18, 26.0)
	if d != null and is_instance_valid(d):
		if wie == "haas":
			d.position = naar
			d = r.kleed("haas", "haas@water", "trekt")
		d.houding = "drijft" if wie == "eend" else "trekt" if wie == "haas" else ""
		d.vast(false)
		d.zet_schaduw(false)
		if wie == "krul":                                     # tok: hij zit in zijn pan, en de pan drijft
			d = r.kleed("krul", "krul@panboot")
			d.zet_schaduw(false)
			r.hoor("klik", 3.0)
			await r.zeg("ik_heb_een_eigen_boot")
	await r.pauze(0.8)

# ------------------------------------------------------------------ 7. varen, en dan wordt hij zacht

func _varen() -> void:
	if not r.op_plek(): return
	r.stap("varen")
	if boot == null: return
	if erin.is_empty(): for id: String in ["haas", "poes", "krul"]: await _stap_in(id)
	for id: String in ["eend", "haas", "krul"]: if not id in erin and r.dier(id) != null: r.doe(id, "blij", 900)
	r.harm.hide()
	if Hoofd.rust:
		await r.zeg(["hij_wordt_zacht", "zacht_lekker"])
		return
	var van := boot.position
	var t := boot.create_tween().set_parallel()
	t.tween_method(func(g: float) -> void: boot.position = (van + Vector2(6, -14) * g).round(), 0.0, 1.0, 6.0).set_trans(Tween.TRANS_SINE)
	t.tween_property(r.wereld.toneel(), "modulate", Color(1.0, 0.84, 0.70), 6.0)
	for i in 4:
		r.hoor("roeispaan", -6.0)
		await r.pauze(1.5)
		if not r.op_plek(): return
	r.hoor("plonsje")                                         # de punt zakt, een hoek vouwt om. Blub
	Regie.wissel(boot.get_node("boot_achter"), "hup_spul", "papierboot_zacht_achter")
	Regie.wissel(boot.get_node("boot_voor"), "hup_spul", "papierboot_zacht_voor#0")
	Geluid.toon("plop", -12)
	diep += 5.0
	await r.pauze(0.9)
	await r.zeg(["hij_wordt_zacht", "zacht_lekker"])
	r.doe("poes", "kijk", 1600)                               # niemand zegt meer iets. De poes kijkt naar jou
	await r.pauze(1.4)
	diep += 4.0
	r.hoor("plonsje")
	if r.op_plek(): r.wereld.create_tween().tween_property(r.wereld.toneel(), "modulate", Color(0.03, 0.03, 0.08), 1.8)
	await r.pauze(2.0)
