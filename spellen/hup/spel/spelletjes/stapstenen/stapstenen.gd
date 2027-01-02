# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/veld.gd"
## Stapstenen: Krul wil over de beek. Je hoort een woord en ziet het ding in zijn denkwolk. Elke klop op zijn huisje is een kiezel; laat je los, dan gooit hij ze een voor een in het water
## en springt erachteraan, met bij elke sprong een stuk van het woord.
##   precies genoeg   hij staat droog, haalt het ding op, en het gaat op het picknickkleed
##   een te veel      die kiezel komt op Eend, en Krul ook; zij brengt hem terug
##   een te weinig    er was nog een stuk over; hij vaart op een blad achter de rabarber langs, en komt terug
## Het aantal stenen dat past hangt van het woord af, en dat zie je pas als hij springt: je moet dus naar het woord luisteren.
## Plaatsen staan in kunstpixels van de plek `beekweg`.
const BEGIN := Vector2(126, 266)           ## hier staat Krul te wachten
const OEVER := Vector2(106, 251)           ## de stenen liggen op een lijn van hier ...
const LAATST := Vector2(203, 199)          ## ... tot hier: de laatste ligt tegen de overkant
const OVER := Vector2(204, 181)            ## hier staat hij droog
const DING := Vector2(226, 163)            ## en hier ligt wat hij halen wil
const EEND := Vector2(249, 191)
const KLEED := Vector2(132, 318)
const EEND_KLEED := Vector2(182, 300)      ## Eend bij de picknick
const WACHT_KLOP := 1.15                   ## zo lang na de laatste klop gaat hij springen: een kind van vijf denkt na tussen twee stukken
const MEEST := 10                          ## meer kiezels heeft hij niet: wie heel lang doorklopt zit anders een halve minuut op Eend te stuiteren
const RONDEN := [["banaan", "kat", "tomaat", "pannenkoek", "olifant", "limonade"], ["koek", "wortel", "ananas", "kaas", "limonade", "tomaat"], ["kat", "pannenkoek", "banaan", "ananas", "olifant", "wortel"]]

var f := 2.667
var cam := Vector2.ZERO
var cam_doel := 0.0
var woord := ""
var fase := "begin"                        ## begin, klop (het kind mag), spring, feest
var kloppen := 0
var klop_t := 0.0
var ronde := 0
var mis := 0                               ## hoe vaak dit woord al op Eend of op het blad eindigde
var krul := {"p": BEGIN, "z": 0.0, "h": "rust", "k": 0, "druk": 0.0, "op": ""}
var eend := {"p": EEND, "h": "duik", "z": 0.0, "druk": 0.0}
var stenen: Array[Dictionary] = []         ## {"p", "op" (0 onder water, 1 boven), "nr", "licht", "schim"}
var kiezels: Array[Dictionary] = []        ## {"p" (op het scherm), "pop", "weg"}
var blad := {"p": Vector2.ZERO, "aan": 0.0}
var haal := {"naam": "", "p": DING, "z": 0.0, "aan": 0.0}
var kleed: Array[Dictionary] = []          ## wat er al op het kleed ligt: {"naam", "p", "pop"}
var wolk := 0.0
var praat := 0.0                           ## zo lang beweegt Kruls mond nog
var _hint_bezig := false
var _vis := 0.0

func begin() -> void:
	Geluid.sfeer("water")
	stem.haal_vast(["res://spelletjes/geluid/klop.ogg", "res://spelletjes/stem/woord/hup.ogg"])
	_speel()

func leg() -> void:
	f = heel(8.0 / 3.0 if size.x < 470.0 else 3.2)
	var v := size / f
	cam.y = clampf(maxf(BEGIN.y - v.y * 0.665, KLEED.y + 21.0 - v.y), -120.0, 360.0 - v.y)      # het hele kleed in beeld, ook op een tablet
	if krul["p"] == BEGIN: cam.x = _cam_bij(BEGIN.x)
	cam_doel = _cam_bij(krul["p"].x)

func _cam_bij(x: float) -> float: return clampf(x - size.x / f * 0.42, 0.0, 270.0 - size.x / f)
func op_scherm(p: Vector2) -> Vector2: return (p - cam) * f

# ------------------------------------------------------------------ het verloop

func _speel() -> void:
	await wacht(0.4)
	praat = stem.zin("stap_over")
	await wacht(maxf(0.7, praat + 0.2))                       # eerst zegt Krul wat hij wil, dan pas het eerste woord
	while true:
		kleed.clear()
		for w: String in RONDEN[ronde % RONDEN.size()]: await _woord(w)
		await _picknick()
		ronde += 1

func _woord(w: String) -> void:
	woord = w
	mis = 0
	haal = {"naam": w, "p": DING, "z": 0.0, "aan": 1.0}
	create_tween().tween_property(self, "wolk", 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Geluid.speel("plop", -6.0)
	await wacht(0.3)
	while true:
		kloppen = 0
		kiezels.clear()
		fase = "klop"                                 # kloppen mag meteen, ook terwijl hij het woord nog zegt
		stil = 0.0
		zeg_woord()
		while not (kloppen > 0 and klop_t > WACHT_KLOP and vinger < 0):
			await get_tree().process_frame
			if kloppen == 0 and not _hint_bezig and stil > (2.4 if kleed.is_empty() or mis > 0 else 5.0): _hint()
		fase = "spring"
		hand_weg()
		create_tween().tween_property(self, "wolk", 0.0, 0.2)
		if await _spring(kloppen): break
		mis += 1
		create_tween().tween_property(self, "wolk", 1.0, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await _thuis_met_ding()

func zeg_woord() -> void:
	praat = stem.woord(woord)
	krul["h"] = "praat"

## De hand doet het voor: bij elk stuk van het woord een klop op het huisje.
func _hint() -> void:
	_hint_bezig = true
	hand_naar(huis())
	await wacht(0.5)
	for i in stem.stukken(woord):
		if kloppen > 0 or fase != "klop": break
		hand_naar(huis())
		hand_tik()
		krul["druk"] = 0.7
		stem.geluid("klop", i * 3.0, -8.0)
		praat = stem.stuk(woord, i + 1, 0.0, -2.0)
		await wacht(maxf(0.62, praat - 0.1))                  # op de maat van de stukjes: de hand klopt pas weer als het vorige gezegd is
	hand_weg()
	stil = 0.0
	_hint_bezig = false

func huis() -> Vector2: return op_scherm(krul["p"] + Vector2(-9, -14))
func krul_vak() -> Rect2: return Rect2(op_scherm(krul["p"] + Vector2(-25, -31)), Vector2(50, 37) * f).grow(18.0)
func wolk_vak() -> Rect2:
	var m := wolk_plek()
	return Rect2(m - Vector2(36, 28) * heel(2.667), Vector2(72, 56) * heel(2.667))
func wolk_plek() -> Vector2: return Vector2(clampf(size.x * 0.56, 150.0, size.x - 110.0), maxf(86.0 + Hoofd.randen[1], op_scherm(BEGIN).y - 268.0))

func neer(p: Vector2) -> void:
	if krul_vak().has_point(p) and fase == "klop": _klop()
	elif krul_vak().has_point(p): krul["druk"] = 0.6; stem.geluid("klop", -5.0, -6.0)
	elif wolk > 0.5 and wolk_vak().has_point(p) and fase == "klop":
		Geluid.speel("plop", -12.0)
		zeg_woord()
	elif Rect2(op_scherm(eend["p"]) - Vector2(20, 36) * f, Vector2(40, 40) * f).has_point(p):
		Geluid.speel("kwaak", -4.0)
		eend["druk"] = 1.0
	else: _plaag(p)

## Ergens anders: water spettert, gras ritselt.
func _plaag(p: Vector2) -> void:
	var q := p / f + cam
	var lijn := Geometry2D.get_closest_point_to_segment(q, OEVER, EEND)
	if q.distance_to(lijn) < 17.0:
		spetter(p, 8)
		Geluid.speel("plonsje", -6.0)
	elif q.y > 180.0:
		spetter(p, 5, Color("abd48c"), 70.0)
		Geluid.speel("ritsel", -10.0)

func _klop() -> void:
	klop_t = 0.0
	krul["druk"] = 1.0
	if kloppen >= MEEST:                              # zijn huisje is leeg: het klinkt nog wel, maar er komt niets meer uit
		stem.geluid("klop", -5.0)
		return
	kloppen += 1
	var trap: Array = [0, 4, 7, 12, 16, 19, 24]
	stem.geluid("klop", trap[mini(kloppen - 1, 6)])
	stem.woord("hup", mini(kloppen - 1, 6) * 1.5, -5.0)
	kiezels.append({"p": huis() + Vector2(0, -20), "pop": 0.0, "weg": false})

## Hij gooit de kiezels een voor een en springt erachteraan. true = precies goed.
func _spring(k: int) -> bool:
	var n := stem.stukken(woord)
	krul["h"] = "kijk"
	await wacht(0.15)
	for i in mini(k, n):
		var s := {"p": OEVER.lerp(LAATST, (i + 1.0) / n), "op": 0.0, "nr": i % 5 + 1, "licht": 0.0}
		await _gooi(i, op_scherm(s["p"]))
		stenen.append(s)
		glijd(s, "op", 1.0, 0.16)
		spetter(op_scherm(s["p"]), 9)
		Geluid.speel("plonsje", -4.0)
		praat = stem.stuk(woord, i + 1)
		cam_doel = _cam_bij(s["p"].x + 10.0)
		await _hup(s["p"] + Vector2(0, -8))
		s["licht"] = 1.0
	if k == n: return await _droog(n)
	if k > n: await _op_eend(k, n)
	else: await _op_blad(k, n)
	return false

func _gooi(i: int, naar: Vector2) -> void:
	if i >= kiezels.size(): return
	var s := kiezels[i]
	var van: Vector2 = s["p"]
	s["weg"] = true
	krul["druk"] = 0.5
	var w := create_tween()
	w.tween_method(func(g: float) -> void: s["p"] = van.lerp(naar, g) + Vector2(0, -sin(g * PI) * 46.0), 0.0, 1.0, 0.24)
	await w.finished
	s["pop"] = -1.0

## Een hupje in een boog naar `naar`, en plat neerkomen.
func _hup(naar: Vector2, hoog := 20.0, duur := 0.4) -> void:
	var van: Vector2 = krul["p"]
	krul["h"] = "juich"
	var w := create_tween()
	w.tween_method(func(g: float) -> void:
		krul["p"] = van.lerp(naar, g)
		krul["z"] = sin(g * PI) * hoog, 0.0, 1.0, duur)
	await w.finished
	krul["z"] = 0.0
	krul["druk"] = 1.0
	krul["h"] = "blij"

func _droog(n: int) -> bool:
	await wacht(0.12)
	# het woord nog eens in stukken: elke steen springt op bij zijn stuk
	for i in n:
		stenen[i]["licht"] = 1.0
		Geluid.toon("tinkel", i * 4, -10.0)
		praat = stem.stuk(woord, i + 1)
		await wacht(maxf(0.42, praat + 0.08))
	cam_doel = _cam_bij(OVER.x + 16.0)
	await _schuif_naar(OVER, 0.45)
	krul["h"] = "juich"
	Geluid.speel("gelukt", -4.0)
	praat = stem.woord(woord)
	haal["z"] = 1.0
	await wacht(1.0)
	return true

func _schuif_naar(naar: Vector2, duur: float) -> void:
	krul["h"] = "loop"
	glijd(krul, "p", naar, duur)
	await wacht(duur)

## Op het blad terug, met het ding erbij; dat gaat op het kleed.
func _thuis_met_ding() -> void:
	blad["p"] = LAATST + Vector2(0, 2)
	glijd(blad, "aan", 1.0, 0.2)
	Geluid.speel("plonsje", -6.0)
	for s in stenen: glijd(s, "op", 0.0, 0.3)
	await _hup(blad["p"] + Vector2(-6, -2), 12.0, 0.3)
	stenen.clear()
	krul["op"] = "blad"
	haal["op"] = "blad"
	Geluid.speel("zwiep", -10.0)
	await _vaar([LAATST, Vector2(188, 212), Vector2(160, 224), Vector2(136, 242), Vector2(124, 250)], 1.9)
	haal.erase("op")
	krul["op"] = ""
	var plek: Vector2 = KLEED + [Vector2(-31, -7), Vector2(1, -7), Vector2(32, -7), Vector2(-33, 11), Vector2(-2, 11), Vector2(29, 11)][kleed.size() % 6]
	var van: Vector2 = haal["p"]
	var w := create_tween()
	w.tween_method(func(g: float) -> void:
		haal["p"] = van.lerp(plek, g)
		haal["z"] = sin(g * PI) * 1.6, 0.0, 1.0, 0.45)
	_hup(BEGIN, 12.0, 0.36)
	await w.finished
	kleed.append({"naam": woord, "p": plek, "pop": 1.0})
	haal["aan"] = 0.0
	blad["aan"] = 0.0
	Geluid.speel("plof", -8.0)
	stem.woord(woord, 0.0, -4.0)
	cam_doel = _cam_bij(BEGIN.x)
	await wacht(0.8)

func _vaar(punten: Array, duur: float) -> void:
	var c := Curve2D.new()
	for i in punten.size():
		var a: Vector2 = punten[maxi(0, i - 1)]
		var b: Vector2 = punten[mini(punten.size() - 1, i + 1)]
		c.add_point(punten[i], (a - b) / 6.0, (b - a) / 6.0)
	var w := create_tween()
	w.tween_method(func(g: float) -> void:
		blad["p"] = c.sample_baked(g * c.get_baked_length())
		cam_doel = _cam_bij(maxf(blad["p"].x, BEGIN.x)), 0.0, 1.0, duur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await w.finished

## Te veel: de kiezel stuitert op Eend, en Krul ook. Elke kiezel die over is, is een sprong op haar rug.
func _op_eend(k: int, n: int) -> void:
	cam_doel = _cam_bij(EEND.x)
	await wacht(0.1)
	for i in range(n, k):
		await _gooi(i, op_scherm(eend["p"] + Vector2(0, -22)))
		eend["h"] = "schrik"
		eend["druk"] = 1.0
		Geluid.toon("kwaak_1" if i % 2 else "kwaak_2", (i - n) * 2, -2.0)
		stem.geluid("klop", 12.0 + (i - n) * 2.0, -4.0)
		await _hup(eend["p"] + Vector2(-4, -22), 22.0, 0.36)
		Geluid.speel("boing", -6.0)
		eend["druk"] = 1.0
	krul["op"] = "eend"
	eend["h"] = "praat"
	await wacht(stem.zin("stap_eend") * 0.7)
	for s in stenen: glijd(s, "op", 0.0, 0.3)
	eend["h"] = "drijft"
	await wacht(0.25)
	stenen.clear()
	var w := create_tween()
	w.tween_method(func(g: float) -> void:
		eend["p"] = EEND.bezier_interpolate(Vector2(206, 200), Vector2(150, 226), Vector2(124, 252), g)
		cam_doel = _cam_bij(maxf(eend["p"].x, BEGIN.x)), 0.0, 1.0, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await w.finished
	krul["op"] = ""
	await _hup(BEGIN, 14.0, 0.36)
	_eend_terug()

func _eend_terug() -> void:
	Geluid.speel("kwaak", -8.0)
	var w := create_tween()
	w.tween_method(func(g: float) -> void: eend["p"] = Vector2(124, 252).bezier_interpolate(Vector2(150, 226), Vector2(206, 200), EEND, g), 0.0, 1.0, 2.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	w.tween_callback(func() -> void: eend["h"] = "duik")

## Te weinig: er was nog een stuk van het woord. Dat klinkt nog, en waar de steen had moeten liggen komt even een schim boven. Daar landt hij; het is een blad.
func _op_blad(k: int, n: int) -> void:
	krul["h"] = "kijk"
	await wacht(0.3)
	var schimmen: Array[Dictionary] = []
	for i in range(k, n):
		var s := {"p": OEVER.lerp(LAATST, (i + 1.0) / n), "op": 0.0, "nr": i % 5 + 1, "licht": 0.0, "schim": true}
		stenen.append(s)
		schimmen.append(s)
		var w := create_tween()
		w.tween_method(func(g: float) -> void: s["op"] = sin(g * PI) * 0.8, 0.0, 1.0, 0.75)
		praat = stem.stuk(woord, i + 1, 0.0, -3.0)
		cam_doel = _cam_bij(s["p"].x)
		await wacht(maxf(0.5, praat + 0.1))
	await wacht(0.2)
	var hier: Vector2 = schimmen[0]["p"] + Vector2(0, 2)
	blad["p"] = hier
	krul["h"] = "schrik"
	glijd(blad, "aan", 1.0, 0.25)
	await _hup(hier + Vector2(0, -3), 16.0, 0.4)
	krul["op"] = "blad"
	krul["h"] = "schrik"
	spetter(op_scherm(hier), 12)
	Geluid.speel("plons", -8.0)
	for s in stenen: glijd(s, "op", 0.0, 0.3)
	await wacht(stem.zin("stap_blad") * 0.6)
	krul["h"] = "blij"
	stenen.clear()
	Geluid.speel("zwiep", -10.0)
	await _vaar([hier, hier + Vector2(-14, 12), Vector2(112, 250), Vector2(74, 262), Vector2(40, 268)], 1.5)      # achter het grote blad ...
	await wacht(0.35)
	Geluid.speel("blaadjes", -8.0)
	await _vaar([Vector2(40, 268), Vector2(74, 262), Vector2(108, 255)], 0.8)                                 # ... en daar is hij weer
	krul["op"] = ""
	await _hup(BEGIN, 12.0, 0.34)
	glijd(blad, "aan", 0.0, 0.3)

## Alles ligt op het kleed: eten.
func _picknick() -> void:
	fase = "feest"
	krul["h"] = "juich"
	Geluid.speel("juich", -4.0)
	praat = stem.zin("stap_picknick")
	await _eend_erbij()
	await wacht(stem.bezig())                                  # Krul is eerst uitgepraat
	for d in kleed:
		d["pop"] = 1.0
		var lang := stem.woord(d["naam"], 2.0, -3.0)
		noot(op_scherm(d["p"] + Vector2(0, -16)))
		await wacht(maxf(0.62, lang - 0.12))      # elk woord mag uit voor het volgende komt
	fase = "opnieuw"
	stil = 0.0
	while fase == "opnieuw":
		await get_tree().process_frame
		if stil > 2.0: hand_naar(huis())
		if vinger >= 0 and krul_vak().has_point(waar): fase = "begin"
	for d in kleed:
		if not is_dier(d["naam"]):
			kruimels(op_scherm(d["p"]), Color("f0aa69"))
			d["weg"] = true
			Geluid.speel("hap", -5.0)
			await wacht(0.25)
			eend["druk"] = 1.0
	Geluid.speel("kwaak", -6.0)
	await wacht(0.5)
	_eend_zwemt_weg()

## Eend eet mee: ze zwemt naar de kant en wipt naast het kleed.
func _eend_erbij() -> void:
	eend["h"] = "drijft"
	Geluid.speel("kwaak", -6.0)
	var w := create_tween()
	w.tween_method(func(g: float) -> void: eend["p"] = EEND.bezier_interpolate(Vector2(206, 206), Vector2(170, 226), Vector2(158, 244), g), 0.0, 1.0, 1.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await w.finished
	eend["h"] = "sta"
	spetter(op_scherm(eend["p"]), 8)
	await _eend_hup(EEND_KLEED)

func _eend_hup(naar: Vector2) -> void:
	var van: Vector2 = eend["p"]
	var w := create_tween()
	w.tween_method(func(g: float) -> void: eend["p"] = van.lerp(naar, g) - Vector2(0, sin(g * PI) * 22.0), 0.0, 1.0, 0.45)
	await w.finished
	eend["druk"] = 1.0
	Geluid.speel("plof", -12.0)

func _eend_zwemt_weg() -> void:
	await _eend_hup(Vector2(158, 244))
	eend["h"] = "drijft"
	Geluid.speel("plonsje", -6.0)
	var w := create_tween()
	w.tween_method(func(g: float) -> void: eend["p"] = Vector2(158, 244).bezier_interpolate(Vector2(170, 226), Vector2(206, 206), EEND, g), 0.0, 1.0, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	w.tween_callback(func() -> void: eend["h"] = "duik")

# ------------------------------------------------------------------ elk beeld

func loop(dt: float) -> void:
	klop_t += dt
	praat = maxf(0.0, praat - dt)
	cam.x = lerpf(cam.x, cam_doel, 1.0 - exp(-dt * 5.0))
	krul["druk"] = maxf(0.0, krul["druk"] - dt * 4.5)
	eend["druk"] = maxf(0.0, eend["druk"] - dt * 4.0)
	for s in stenen: s["licht"] = maxf(0.0, s["licht"] - dt * 1.8)
	for d in kleed: d["pop"] = maxf(0.0, d["pop"] - dt * 2.5)
	_vis += dt
	if krul["op"] == "blad": krul["p"] = blad["p"] + Vector2(-5 if haal.get("op", "") == "blad" else 0, -3)
	elif krul["op"] == "eend": krul["p"] = eend["p"] + Vector2(-5, -22)
	if haal.get("op", "") == "blad": haal["p"] = blad["p"] + Vector2(15, -14)
	# de kiezels zweven in een boogje boven het huisje
	var over := kiezels.filter(func(s: Dictionary) -> bool: return not s["weg"])
	for i in over.size():
		var s: Dictionary = over[i]
		s["pop"] = minf(1.0, s["pop"] + dt * 5.0)
		var b := minf(34.0, (size.x * 0.62) / maxf(1.0, over.size()))
		var h := (i - (over.size() - 1) * 0.5)
		var naar: Vector2 = op_scherm(krul["p"] + Vector2(-13, -42)) + Vector2(h * b + maxf(0.0, over.size() - 3.0) * 9.0, absf(h) * 5.0 + sin(t * 3.0 + i) * 3.0)
		s["p"] = s["p"].lerp(naar, 1.0 - exp(-dt * 12.0))

func _krul_plaat() -> Beeld.Plaat:
	var h: String = krul["h"]
	var om := fmod(t, 0.3) < 0.15
	if praat > 0.0 and h in ["rust", "praat", "kijk", "blij"]: return Beeld.dier("krul", "praatA" if om else "praatB", krul["k"])
	match h:
		"praat", "rust": h = "knipper" if fmod(t, 3.1) < 0.12 else "rust"
		"kijk": h = "kijk"
		"blij": h = "blijA" if fmod(t, 0.5) < 0.25 else "blijB"
		"juich": h = "juichA" if om else "juichB"
		"schrik": h = "schrikA" if om else "schrikB"
		"loop": h = ["loopA", "loopM", "loopB", "loopM"][int(t * 8.0) % 4]
	return Beeld.dier("krul", h, krul["k"])

func _eend_plaat() -> Beeld.Plaat:
	var om := fmod(t, 0.44) < 0.22
	match eend["h"]:
		"duik": return Beeld.dier("eend", "duikA" if om else "duikB")
		"schrik": return Beeld.dier("eend", "drijft_praatB")
		"sta": return Beeld.dier("eend", "blijA" if fmod(t, 0.5) < 0.25 else "blijB", 3)
		"praat": return Beeld.dier("eend", "drijft_praatA" if om else "drijft_praatB")
	return Beeld.dier("eend", "drijftA" if om else "drijftB")

func _platgedrukt(d: float) -> Vector2:
	var g := sin(d * PI * 2.2) * d
	return Vector2(1.0 + 0.16 * g, 1.0 - 0.16 * g)

func teken() -> void:
	var a := Beeld.achter("beekweg")
	if a == null: return
	var nul := heel_punt(op_scherm(Vector2.ZERO))
	var lucht := Beeld.achter("beekweg", "boven")
	if lucht != null and nul.y > 0.0: draw_texture_rect(lucht, Rect2(nul - Vector2(0, lucht.get_height() * f), lucht.get_size() * f), false)
	draw_texture_rect(a, Rect2(nul, a.get_size() * f), false)
	var m := func(p: Vector2, naam: String) -> void: zet(Beeld.plek("beekweg", naam), op_scherm(p), f)
	m.call(Vector2(135, 96), "water_beweegt#%d" % (int(t * 2.4) % 4))
	m.call(Vector2(203, 95), "damp#%d" % (int(t * 2.4) % 4))
	m.call(Vector2(159, 196), "riet1#%d" % (int(t * 3.0) % 4))
	for s in stenen: _teken_steen(s)
	# wat er staat, van achter naar voor
	var dingen: Array = []
	if haal["aan"] > 0.0: dingen.append([haal["p"].y + (1.0 if haal.get("op", "") == "blad" else 0.0), _teken_haal])
	if blad["aan"] > 0.0: dingen.append([blad["p"].y - 4.0, func() -> void:
		zet(Beeld.ding("lelieblad"), op_scherm(blad["p"] + Vector2(0, sin(t * 3.0) * 0.8)), f, 0.0, Vector2.ONE, Color(1, 1, 1, blad["aan"]))])
	dingen.append([eend["p"].y, func() -> void:
		zet(_eend_plaat(), op_scherm(eend["p"] + Vector2(0, sin(t * 2.6) * 0.8)), f, 0.0, _platgedrukt(eend["druk"]))])
	dingen.append([krul["p"].y + (30.0 if krul["op"] == "eend" else 2.0), _teken_krul])
	dingen.append([268.0, func() -> void: zet(Beeld.plek("beekweg", "rabarber#0"), op_scherm(Vector2(27, 268)), f)])
	dingen.append([290.0, func() -> void: zet(Beeld.plek("beekweg", "busje#0"), op_scherm(Vector2(99, 290)), f)])
	dingen.append([291.0, func() -> void: zet(Beeld.plek("beekweg", "put#0"), op_scherm(Vector2(229, 291)), f)])
	dingen.sort_custom(func(p: Array, q: Array) -> bool: return p[0] < q[0])
	for d: Array in dingen: d[1].call()
	zet(Beeld.ding("kleed"), op_scherm(KLEED), f)
	for d in kleed: if not d.has("weg"):
		var g := heel(f * (0.95 if is_dier(d["naam"]) else 0.78))
		teken_ding(d["naam"], op_scherm(d["p"]) + Vector2(0, -12.0 * g - absf(sin(d["pop"] * PI)) * 14.0), g, 0.0, Vector2.ONE, d["pop"] > 0.0)
	if haal["aan"] > 0.0 and haal["p"].y > 275.0: _teken_haal()
	var voor := Beeld.achter("beekweg", "voor")
	if voor != null: draw_texture_rect(voor, Rect2(nul, voor.get_size() * f), false)
	for s in kiezels: if s["pop"] > 0.0: zet(Beeld.ding("kiezel"), s["p"], f, 0.0, Vector2.ONE * (0.4 + 0.6 * s["pop"]) if s["pop"] < 1.0 else Vector2.ONE)
	_teken_wolk()

func _teken_krul() -> void:
	var p := op_scherm(krul["p"])
	if krul["op"] == "" and krul["z"] <= 0.0 and krul["p"].y > 255.0: schaduw(p + Vector2(0, -f), 44.0 * f, f)
	zet(_krul_plaat(), p - Vector2(0, krul["z"] * f), f, 0.0, _platgedrukt(krul["druk"]))

func _teken_haal() -> void:
	var g := f
	var p := op_scherm(haal["p"]) - Vector2(0, (absf(sin(t * 7.0)) * 8.0 if haal["z"] > 0.5 and haal.get("op", "") == "" else 0.0) + haal["z"] * 16.0)
	if haal["p"] == DING: schaduw(op_scherm(DING) + Vector2(0, 14.0 * g), 26.0 * g, g)
	teken_ding(haal["naam"], p, g, 0.0, Vector2.ONE, haal["z"] > 0.5)

func _teken_steen(s: Dictionary) -> void:
	var p := Beeld.plek("beekweg", "steen%d#0" % s["nr"])
	if p == null or s["op"] <= 0.02: return
	var hoog: float = roundf(p.vak.size.y * s["op"])
	var b := sin(s["licht"] * PI) * 5.0
	var q := op_scherm(s["p"] + Vector2(0, -b))
	var kl := Color(1, 1, 1, 0.5) if s.has("schim") else Color.WHITE.lerp(Color(1.25, 1.2, 0.95), s["licht"])
	draw_texture_rect_region(p.tex, Rect2(heel_punt(q + Vector2(p.schuif.x, p.schuif.y + p.vak.size.y - hoog) * f), Vector2(p.vak.size.x, hoog) * f), Rect2(p.vak.position, Vector2(p.vak.size.x, hoog)), kl)
	if s["op"] < 1.0 or s["licht"] > 0.0 or fmod(t + s["p"].x, 2.0) < 1.0:          # een kringetje op het water
		var w := (17.0 + fmod(t * 6.0 + s["p"].x, 5.0)) * f
		for k: float in [-1.0, 1.0]: draw_rect(Rect2(heel_punt(op_scherm(s["p"]) + Vector2(k * w - 4.0 * f, 8.0 * f)), Vector2(8.0 * f, f)), Color(1, 1, 1, 0.5))

func _teken_wolk() -> void:
	if wolk <= 0.01: return
	var g := heel(2.667)
	var m := wolk_plek() + Vector2(0, sin(t * 1.6) * 3.0)
	var k := op_scherm(krul["p"] + Vector2(25, -33))
	zet(Beeld.ding("wolkje1"), Vector2(k.x + 12.0, lerpf(m.y + 74.0, k.y, 0.3)), g, 0.0, Vector2.ONE * wolk)
	zet(Beeld.ding("wolkje2"), Vector2(k.x + 4.0, lerpf(m.y + 74.0, k.y, 0.8)), g, 0.0, Vector2.ONE * wolk)
	zet(Beeld.ding("wolk"), m, g, 0.0, Vector2.ONE * wolk)
	if wolk > 0.6: teken_ding(woord, m - Vector2(0, 10), heel(3.0), 0.0, Vector2.ONE, praat > 0.0)
	# zoveel stukken heeft het woord: een kuiltje voor elke klop, en elke klop legt er een kiezel in. Zo zie je ook zonder geluid hoeveel het er zijn
	if wolk > 0.6:
		var n: int = stem.stukken(woord)
		var k2 := heel(2.0)
		for i in n:
			var p := m + Vector2((i - (n - 1) * 0.5) * 30.0, 44.0)
			for h in 14: draw_rect(Rect2(heel_punt(p + Vector2.from_angle(TAU * h / 14.0) * 11.5 - Vector2.ONE * 1.5), Vector2.ONE * 3.0), Color(0.42, 0.35, 0.46, 0.85))
			if i < kloppen: zet(Beeld.ding("kiezel"), p + Vector2(0, 4), k2, 0.0, Vector2.ONE * (1.0 + 0.25 * maxf(0.0, sin(t * 9.0)) if i == kloppen - 1 else 1.0))

func vlakken() -> Dictionary: return {"krul": krul_vak(), "wolk": wolk_vak(), "terug": huisje()}
func stand() -> Dictionary: return {"fase": fase, "woord": woord, "stukken": stem.stukken(woord) if woord != "" else 0, "kloppen": kloppen, "kleed": kleed.size(), "cam": cam.x}
