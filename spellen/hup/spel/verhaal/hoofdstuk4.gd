# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Hoofdstukje 4: Maan. Het is bijna zwart. Wat er gezegd wordt en wat er gebeurt staat woord voor woord in verhalen/uitgeschreven/hup-1.md.
## Wat het kind doet: op de bulten tikken (wie slaapt daar?) · de m als lantaarn meenemen · maan plakken, en het wordt licht · over het spoor vegen, en het zingt · Haas opentrekken, die in zijn slaap praat
const BULT := {"krul": Vector2(60, 318), "eend": Vector2(112, 332), "poes": Vector2(160, 322), "haas": Vector2(208, 336)}
const MAAN := Vector2(236, 34)           ## hier staat ze in de tekening van de nacht
var r: Regie
var donker: Donker
var open_ := 0.0                         ## zover is het licht van de maan al
var gloeit := {}                         ## dier -> s tot hij weer donker is
var wakker := false

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_zwart, _bulten, _versje, _maan, _zingt, _wakker, _deur]
	var van := int(Brug.uit_adres("vanaf"))
	Weggetje.klaar([{"id": "natteboot", "vlak": [186, 134, 74, 62], "doet": [{"wacht": 60}]}])
	await r.begin("beekweg", {"avond": true}, _zet_klaar.bind(van))
	for d in delen.slice(van): if not r.gestopt: await d.call()
	await r.klaar()

func _zet_klaar(van: int) -> void:
	r.wereld.toon_ding("plas", false)
	r.wereld.toon_ding("spoor", van > 3)
	r.wereld.toon_ding("damp", false)
	for id: String in BULT: r.zet(id, BULT[id], 0 if id in ["krul", "eend"] else 3, "slaapt")
	Geluid.sfeer("nacht")
	donker = Donker.new()
	donker.bron = _lichten
	r._laag.add_child(donker)
	r._laag.move_child(donker, 0)
	donker.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hang_boot()
	if van <= 3:                                              # nog geen maan: een stuk nachtlucht eroverheen
		lucht = Regie.beeld("hup_weg", "maan_weg")
		lucht.z_index = 1
		r.wereld.toneel().add_child(lucht)
	if van == 0: donker.diep = 1.0
	if van > 3: open_ = 1.0
	r.bij_tik = _klein

## Waar het licht is: om elke bol, om wie net iets zei, om Kruls ogen, en straks de maan.
func _lichten() -> Array:
	var l: Array = []
	if not r.op_plek(): return l
	if open_ > 0.0: l.append([r.op_laag(maan_op), 30.0 + 560.0 * open_, 1.0])
	if r._harm_er(): for b in r.harm.bollen: if l.size() < 6: l.append([r.harm._zweef(b), (50.0 if r.harm.bollen.size() == 1 else 42.0) * b.groei + 7.0 * b.licht, 0.92])
	for id: String in gloeit:
		var s: float = gloeit[id] - r.harm._t
		if s > 0.0 and l.size() < 8 and r.dier(id) != null: l.append([r.op_laag(r.dier(id).voet() - Vector2(0, 16)), 38.0, minf(1.0, s * 1.5) * 0.8])
	if _oog != null and is_instance_valid(_oog) and _oog.visible and l.size() < 8: l.append([r.op_laag(_oog.position), 9.0, 1.0])      # het oog geeft zelf licht: anders is het weg zodra de bult dooft, en de derde keer blijft het juist open
	if wakker and open_ <= 0.0 and l.size() < 8 and r.dier("krul") != null: l.append([r.op_laag(r.dier("krul").voet() + Vector2(14, -27)), 16.0, 0.85])
	return l

## Aan de tak hangt de boot te drogen, plat en nat. Drup. Drup.
var natte: Sprite2D
var lucht: Sprite2D
var maan_op := MAAN
func _hang_boot() -> void:
	natte = Regie.beeld("hup_weg", "boot_tak#0")
	natte.position = Vector2(270, 140)                        # hij komt rechts het beeld in, boven Haas
	natte.z_index = 900
	r.wereld.toneel().add_child(natte)
	if Hoofd.rust: return
	var t := natte.create_tween().set_loops()
	t.tween_interval(2.3)
	t.tween_callback(func() -> void:
		if not r.op_plek(): return
		Geluid.speel("druppel", -15.0)
		r.wereld.deeltjes().strooi("druppel", natte.position + Vector2(-48, 52), 1, 1.0))

func _plens() -> void:
	r.hoor("plons", -3.0)
	r.wereld.deeltjes().strooi("druppel", natte.position + Vector2(-48, 52), 14, 10.0)
	natte.create_tween().tween_method(func(g: float) -> void: natte.rotation = sin(g * 14.0) * 0.06 * (1.0 - g), 0.0, 1.0, 0.9)
	await r.pauze(0.5)
	if r.dier("haas") == null or not r.op_plek(): return       # alles komt op Haas terecht: hij rent in zijn slaap een stukje harder
	r.wereld.deeltjes().strooi("druppel", r.dier("haas").voet() - Vector2(0, 30), 16, 14.0)
	r.hoor("plonsje")
	_gloei("haas", 2.0)
	r.dier("haas").opdracht("spring", true)
	_droomt("haas")

func _gloei(id: String, s := 1.6) -> void: gloeit[id] = r.harm._t + s

func _klein(id: String) -> void:
	if id == "natteboot" and natte != null:
		_plens()
		return
	if Weggetje.tik(r, id) or r._wacht["soort"] == "tik": return
	_gloei(id)
	_droomt(id)

func _droomt(id: String) -> void:
	match id:
		"eend": r.hoor("kwak", -6.0)
		"poes":
			r.hoor("miauw", -12.0)
			_oog_open()
		"haas":
			for i in 6:
				r.hoor("praat_haas", -6.0)
				await r.pauze(0.09)
		"krul": Geluid.toon("praat_krul_1", -3, -4.0)

## Het groene oog van de poes: het gaat open, en weer dicht. De derde keer blijft het open: ze sliep al die tijd niet (verhalen/uitgeschreven/hup-1.md).
const OOG := Vector2(-6, 4)              ## van waar ze ligt naar haar oog
var _oog: Sprite2D
var _pupil: Sprite2D
var _oog_keer := 0
## Zolang het oog open is kijkt de spleet naar waar je vinger het laatst was: links, midden of rechts (het oog is vijf puntjes breed, meer past er niet).
func _volg_vinger() -> void:
	var oog := _oog
	while is_instance_valid(oog) and oog.is_inside_tree() and not r.gestopt:
		if oog.visible: _pupil.position.x = clampf(roundf((r.wereld.toneel().get_local_mouse_position().x - oog.position.x) / 28.0), -1.0, 1.0)
		await oog.get_tree().process_frame

func _oog_open() -> void:
	if not r.op_plek() or wakker or open_ > 0.3 or r.dier("poes") == null: return      # alleen in het donker: in het maanlicht zie je haar gewoon
	_oog_keer += 1
	if _oog == null or not is_instance_valid(_oog):
		var i := Image.create_empty(5, 4, false, Image.FORMAT_RGBA8)
		for y in 4: for x in 5:
			if (x in [0, 4]) and (y in [0, 3]): continue
			i.set_pixel(x, y, Color("8cf06a") if y < 3 else Color("5fc552"))
		_oog = Sprite2D.new()
		_oog.texture = ImageTexture.create_from_image(i)
		_oog.position = BULT["poes"] + OOG
		_oog.z_index = r.wereld.laag(BULT["poes"] + Vector2(0, 40))
		r.wereld.toneel().add_child(_oog)
		var zwart := Image.create_empty(1, 4, false, Image.FORMAT_RGBA8)      # de spleet: die kijkt je vinger na
		zwart.fill(Color("1c2a1a"))
		_pupil = Sprite2D.new()
		_pupil.texture = ImageTexture.create_from_image(zwart)
		_oog.add_child(_pupil)
		_volg_vinger()
	_oog.show()
	_oog.scale = Vector2(1.0, 0.2)
	if not Hoofd.rust: _oog.create_tween().tween_property(_oog, "scale:y", 1.0, 0.12)
	else: _oog.scale = Vector2.ONE
	var keer := _oog_keer
	if keer >= 3: return
	await r.pauze(1.3)
	if keer == _oog_keer and is_instance_valid(_oog): _oog.hide()

# ------------------------------------------------------------------ 0. zwart, en je hoort hoe het afliep

func _zwart() -> void:
	r.stap("zwart")
	r.harm.show()                                             # de klok van de bollen loopt: daar gloeit alles op
	await r.pauze(0.6)
	Geluid.toon("plop", -12)
	await r.pauze(1.0)
	r.hoor("slijm")
	await r.pauze(0.8)
	for i in 3:
		r.hoor("plof", -3.0)
		await r.pauze(0.26)
	await r.pauze(1.9)                                        # de vierde, heel laat. Dat is Krul
	r.hoor("plof", -6.0)
	if Hoofd.rust or not is_instance_valid(donker): return
	donker.create_tween().tween_property(donker, "diep", 0.95, 1.6)
	await r.pauze(1.4)

# ------------------------------------------------------------------ 1. wie slaapt daar?

func _bulten() -> void:
	r.stap("bulten")
	r.harm.show()
	var nr := 0
	while not r.gestopt:
		var wie := await r.tik_een(["eend", "poes", "haas", "krul"], [func() -> void:
			for id: String in ["krul", "eend", "poes", "haas"]:      # ze ademen om de beurt: het zijn er vier
				_gloei(id, 1.0)
				r.hoor("snurk", -14.0)
				await r.pauze(0.8)
			, func() -> void:
				Geluid.stem("klank/m")
				_gloei("krul", 2.6)
				await r.pauze(1.2)
				await r.wijs_tik("krul")], nr)
		nr += 1
		if r.gestopt: return
		_gloei(wie, 2.2)
		if wie == "krul": break
		r.hoor("snurk", -8.0)
		await _droomt(wie)
		if wie == "eend": await r.zeg("stoel_slaap")
		else: await r.pauze(0.7)
	r.vak = Rect2(0, 112, 270, 232)                           # de m is een lantaarn: hij mag overal heen
	r._leg()
	await r.bollen(["m"], "krul")
	var pakte := [false]
	r.harm.gepakt.connect(func() -> void: pakte[0] = true, CONNECT_ONE_SHOT)
	await r.met_hints(func() -> bool: return pakte[0], [_wijs_lantaarn], 2.5)
	await r.pauze(3.0)
	wakker = true
	if r.dier("krul") != null: r.dier("krul").houding = ""
	r.hoor("plop", -10.0)
	await r.zeg(["mmm_soep", "o_het_is_donker"])

## Het handje neemt de bol mee naar beneden: daar ligt iemand.
func _wijs_lantaarn() -> void:
	if Hoofd.rust or not r._harm_er():
		await r.pauze(0.5)
		if r._harm_er(): r.harm.gepakt.emit()
		return
	await r.harm.neem_mee(r.op_laag(BULT["poes"] - Vector2(0, 26)))
	_wees += 1
	if _wees >= 2 and r._harm_er(): r.harm.gepakt.emit()      # twee keer voorgedaan: meenemen mag, maar hoeft niet. Het verhaal gaat door
var _wees := 0

# ------------------------------------------------------------------ 3. het versje tegen de lege lucht

func _versje() -> void:
	r.stap("versje")
	wakker = true
	if r.dier("krul") != null: r.dier("krul").houding = ""
	if r.harm.bollen.is_empty():
		r.harm.show()
		await r.bollen(["m"], "krul")
	r.doe("krul", "kijk", 1500)
	await r.zeg(["maan_maan", "lang_gewacht", "ik_kom_eraan", "morgen_of_bij_volle"])
	r.vak = Regie.VAK
	r._leg()
	await r.harm.komt_erbij("aa", 1, func() -> Vector2: return r.bek("krul"))
	await r.harm.komt_erbij("n", 2, func() -> Vector2: return r.bek("krul"))
	_gloei("eend", 2.5)
	await r.zeg_los("pannenkoek", 1.4)
	r.stap("maan")
	await r.tot_geplakt(["maan"], [r.hint_klanken, r.hint_handje, func() -> void:
		await r.zeg("duw_ze_tegen_elkaar")
		await r.hint_handje()], _namen)

## Achterstevoren zeggen ze allemaal hoe ze heten.
func _namen(w: String) -> bool:
	if w != "naam": return false
	for q: Array in [["eend", "naam_eend"], ["haas", "naam_haas"], ["poes", ""], ["krul", "naam_krul"]]:
		_gloei(q[0], 1.6)
		if q[1] == "": r.hoor("miauw", -4.0)
		else: await r.zeg(q[1])
		await r.pauze(0.3)
	r.wijs("dashuis")
	Geluid.speel("praat_das", -14.0)
	await r.pauze(0.7)
	await r.zeg(["dat_zijn_namen", "ik_wil_licht"])
	return true

# ------------------------------------------------------------------ 4. de maan, en het spoor

func _maan() -> void:
	if not r.op_plek(): return
	r.stap("licht")
	if _oog != null and is_instance_valid(_oog): _oog.queue_free()      # het wordt licht: nu zie je de hele poes
	await r.wordt("volle_maan", Vector2(212, 96))
	if not r.op_plek(): return
	r.harm.hide()
	r.hoor("lichtjes")
	r.wereld.toon_ding("spoor", true)
	if Hoofd.rust: open_ = 1.0
	else:
		r.harm.show()
		var t := donker.create_tween()
		var m := Regie.beeld("hup_weg", "maan_vol")
		var voor := Regie.beeld("hup_weg", "maan_voor")           # het huis van Das en de heuvel: daar komt ze achter vandaan
		m.z_index = 1
		voor.z_index = 1
		r.wereld.toneel().add_child(m)
		r.wereld.toneel().add_child(voor)
		t.tween_method(func(g: float) -> void:
			maan_op = Vector2(212, 100).lerp(MAAN, g).round()
			m.position = maan_op
			if g > 0.6: voor.hide()                            # ze is boven het dak: nu mag het spoor tot aan de deur te zien zijn
			open_ = maxf(0.02, g * g), 0.0, 1.0, 3.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t.finished
		if is_instance_valid(voor): voor.queue_free()
	if r.dier("krul") != null: r.dier("krul").houding = ""
	await r.pauze(0.6)
	r.hoor("glinster")
	r.doe("krul", "schrik", 1000)
	await r.pauze(0.9)
	await r.zeg("allemaal_gelopen")

# ------------------------------------------------------------------ 5. het spoor zingt

func _zingt() -> void:
	if not r.op_plek(): return
	r.stap("zingt")
	r.wereld.toon_ding("spoor", true)
	var z := Zingspoor.new()
	z.wereld = r.wereld
	r._laag.add_child(z)
	z.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r._wacht = {"soort": "veeg", "wat": "spoor"}
	if Hoofd.rust: z.ver = 1.0
	await r.met_hints(func() -> bool: return z.ver > 0.55 and z.stil > 1.2 or z.ver > 0.97, [func() -> void: await z.doe_voor(), func() -> void:
		await z.doe_voor()
		z.ver = 1.0], 2.5)
	r._wacht = {"soort": "", "wat": ""}
	z.queue_free()

# ------------------------------------------------------------------ 6. is het al morgen?

func _wakker() -> void:
	if not r.op_plek(): return
	r.stap("wakker")
	wakker = true
	if r.dier("eend") != null: r.dier("eend").houding = ""
	r.hoor("kwak", -4.0)
	await r.zeg(["is_het_al_morgen", "het_is_maan"])
	r.vak = Regie.VAK
	r._leg()
	await r.haas_zegt("haas_morgen", ["h_morgen|zon", "h_of_bij|ij", "h_volle_maan|volle_maan"],
		[func() -> void: await r.harm.zeg(), r.hint_handje], 322.0, true, false)
	await r.pauze(0.8)
	await r.harm.weg()
	r.hoor("snurk")
	await r.pauze(0.8)

# ------------------------------------------------------------------ het haakje: de deur van Das

func _deur() -> void:
	if not r.op_plek(): return
	r.stap("deur")
	await r.begin("dashal", {"avond": true}, func() -> void:
		r.wereld.zet_dier({"id": "krul", "plaat": "krul", "staplek": "krul"})
		Geluid.sfeer("nacht"))
	if not r.op_plek(): return
	r.bij_tik = func(id: String) -> void: if id == "krul": r.doe("krul", "blij", 700)
	await r.pauze(1.2)
	r.doe("krul", "kijk", 1600)
	await r.zeg(["daar_hangt_de_bel", "hoog"])
	await r.pauze(1.2)
