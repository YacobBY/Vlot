# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/veld.gd"
## Aftellen met je vinger. Elke tik op een dier is een klop van het versje, en laat een dikke druppel in de beek vallen: zo zie je, ook zonder geluid, dat elke tik telt en hoeveel er nog komen. Bij de laatste valt er
## geen druppel maar springt het dier zelf, en dat vindt het prachtig. De eerste ronde doet het handje echt voor. Een ronde is de laatste regel van het versje: vijf kloppen (zeventien was te lang om te blijven snappen). Dan begint het versje opnieuw met wie er nog staat, tot iedereen zwemt.
##   Een voor Krul en een voor Haas, / een voor Geit, die lust wel kaas. / Een voor Eend, en wat een pech: / hup, hup, hup, en jij bent weg!
const KLOPPEN := 5
const VERS := 17                       ## zoveel kloppen heeft het hele versje; een ronde is het eind ervan
const WIJS := [0, 4, 7, 7, 0, 4, 7, 7, 5, 5, 9, 9, 7, 7, 7, 11, 12]          ## een wijsje van vier regels, in halve tonen
const WIE := [
	{"wie": "geit", "x": 0.16, "y": 0.825, "k": 0}, {"wie": "haas", "x": 0.50, "y": 0.80, "k": 0}, {"wie": "kat", "x": 0.84, "y": 0.825, "k": 3},
	{"wie": "krul", "x": 0.20, "y": 0.965, "k": 0}, {"wie": "haan", "x": 0.51, "y": 0.955, "k": 3}, {"wie": "eend", "x": 0.82, "y": 0.965, "k": 3}]

var fa := 1.778
var f := 2.0
var tel := 0
var bezig := true
var dieren: Array[Dictionary] = []          ## {"nr", "in" (in het water), "p", "z", "spring", "blij"}
var _laatst := -1
var _voorgedaan := false
var _valt: Array[Dictionary] = []          ## druppels op weg naar de beek: {van, naar, t}

func begin() -> void:
	Geluid.sfeer("water")
	_opnieuw()
	_speel()

func leg() -> void:
	fa = heel(maxf(size.x / 270.0, size.y / 360.0), 1)
	f = heel(minf(2.667, size.x / 190.0))
	for d in dieren: d["p"] = water(d["nr"]) if d["in"] else plek(d["nr"])

func plek(i: int) -> Vector2: return Vector2(size.x * WIE[i]["x"], size.y * WIE[i]["y"])
## Het beeld van de plek ligt onderaan vast; de beek loopt er schuin doorheen.
func nul() -> Vector2: return Vector2((size.x - 270.0 * fa) * 0.34, size.y - 360.0 * fa)
func water(i: int) -> Vector2:
	var q: Vector2 = [Vector2(62, 252), Vector2(104, 246), Vector2(182, 222), Vector2(84, 264), Vector2(140, 246), Vector2(160, 212)][i]
	return nul() + q * fa
func vak(i: int) -> Rect2:
	var p := Beeld.dier(WIE[i]["wie"], "rust", WIE[i]["k"])
	return Rect2(plek(i) + p.schuif * f, p.maat() * f).grow(5.0)

func _opnieuw() -> void:
	dieren.clear()
	for i in WIE.size(): dieren.append({"nr": i, "in": false, "p": plek(i), "z": 0.0, "spring": 0.0, "blij": 0.0})

func _speel() -> void:
	await wacht(0.5)
	while true:
		# Krul klopt de eerste vier voor: zo gaat het
		tel = 0
		bezig = false
		stil = 0.0
		while tel < KLOPPEN:
			await get_tree().process_frame
			if stil > (1.2 if not _voorgedaan else 4.0) and vinger < 0: await _hint()
		bezig = true
		if not Hoofd.rust: await wacht(maxf(0.0, stem.vers_bezig() - 1.0))      # wie vlug tikte hoort eerst het versje uit: bij "weg!" springt hij
		await _spring(_laatst)
		if dieren.all(func(d: Dictionary) -> bool: return d["in"]): await _feest()

## Het handje klopt echt: de eerste keer een hele ronde, tot er iemand springt. Daarna een klop, en dan is het kind weer.
func _hint() -> void:
	var keer := KLOPPEN - tel if not _voorgedaan else 1
	for k in keer:
		var staan := dieren.filter(func(d: Dictionary) -> bool: return not d["in"])
		if staan.is_empty() or vinger >= 0 or tel >= KLOPPEN: break
		var d: Dictionary = staan[(tel * 2 + 1) % staan.size()]
		hand_naar(vak(d["nr"]).get_center())
		await wacht(0.34)
		if vinger >= 0 or tel >= KLOPPEN: break
		hand_tik()
		_klop(d["nr"])
		await wacht(maxf(0.42, stem.vers_bezig() - 0.34))      # het handje klopt op de maat van het versje, niet erdoorheen
	_voorgedaan = true
	hand_weg()
	stil = 0.0

func neer(p: Vector2) -> void:
	for i in [5, 4, 3, 2, 1, 0]:
		var d := dieren[i]
		if d["in"]:
			if p.distance_to(d["p"] - Vector2(0, 20.0 * f)) < 26.0 * f:
				d["blij"] = 1.0
				spetter(d["p"], 10)
				Geluid.speel("plonsje", -5.0)
				return
		elif vak(i).has_point(p):
			if not bezig and tel < KLOPPEN: _klop(i)
			return
	spetter(p, 5, Color("c2e9ee") if p.y < size.y * 0.74 and p.y > size.y * 0.5 else Color("abd48c"), 70.0)

func _klop(i: int) -> void:
	_laatst = i
	_voorgedaan = true
	if tel < KLOPPEN - 1: _valt.append({"van": klop_plek(tel), "naar": water(tel % 6) + Vector2(randf_range(-14, 14), 0), "t": 0.0})
	tel += 1
	dieren[i]["spring"] = 1.0
	stem.geluid("klop", WIJS[VERS - KLOPPEN + tel - 1], -2.0)
	stem.vers("aftel", VERS - KLOPPEN + tel, 0.0, 1.0)
	noot(plek(i) - Vector2(0, 46.0 * f))

func _spring(i: int) -> void:
	var d := dieren[i]
	d["blij"] = 1.0
	Geluid.speel("zwiep", -6.0)
	await wacht(0.3)
	var van: Vector2 = d["p"]
	var naar := water(i)
	var w := create_tween()
	w.tween_method(func(g: float) -> void:
		d["p"] = van.lerp(naar, g)
		d["z"] = sin(g * PI) * 120.0, 0.0, 1.0, 0.7)
	await w.finished
	d["z"] = 0.0
	d["in"] = true
	d["blij"] = 2.4
	Geluid.speel("plons", -2.0)
	spetter(naar, 34, Color("c2e9ee"), 260.0)
	for e in dieren: if not e["in"]: e["spring"] = randf_range(0.5, 1.0)
	await wacht(0.45)
	Geluid.speel("gelukt", -6.0)
	var roep: Dictionary = {"geit": "mee", "krul": "", "haas": "ratel"}
	var wie: String = WIE[i]["wie"]
	if roep.get(wie, "") != "": stem.geluid(roep[wie], 2.0, -4.0)
	elif wie == "krul": stem.woord("hup", 2.0)
	else: Geluid.speel({"eend": "kwaak", "kat": "miauw", "haan": "haan_kraait"}[wie], -5.0)
	await wacht(0.9)

## Iedereen zwemt: spetteren, en dan klimmen ze er weer uit.
func _feest() -> void:
	for k in 7:
		var d: Dictionary = dieren.pick_random()
		d["blij"] = 1.0
		spetter(d["p"], 16, Color("c2e9ee"), 200.0)
		Geluid.speel("plonsje", -4.0)
		stem.geluid("klop", WIJS[k * 2], -6.0)
		await wacht(0.24)
	Geluid.speel("juich", -3.0)
	await wacht(1.4)
	for d in dieren:
		var van: Vector2 = d["p"]
		var naar := plek(d["nr"])
		d["in"] = false
		var w := create_tween()
		w.tween_method(func(g: float) -> void:
			d["p"] = van.lerp(naar, g)
			d["z"] = sin(g * PI) * 60.0, 0.0, 1.0, 0.5)
		Geluid.toon("plop", d["nr"], -8.0)
		await wacht(0.12)
	await wacht(0.6)

func loop(dt: float) -> void:
	for q in _valt:
		q["t"] += dt / 0.5
		if q["t"] >= 1.0:
			spetter(q["naar"], 16, Color("c2e9ee"), 170.0)
			Geluid.speel("plonsje", -3.0)
	_valt = _valt.filter(func(q: Dictionary) -> bool: return q["t"] < 1.0)
	for d in dieren:
		d["spring"] = maxf(0.0, d["spring"] - dt * 3.4)
		d["blij"] = maxf(0.0, d["blij"] - dt)

func teken() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("abd48c"))
	var a := Beeld.achter("beekweg")
	if a != null: draw_texture_rect(a, Rect2(heel_punt(nul()), a.get_size() * fa), false)
	zet(Beeld.plek("beekweg", "water_beweegt#%d" % (int(t * 2.4) % 4)), nul() + Vector2(135, 96) * fa, fa)
	zet(Beeld.plek("beekweg", "riet1#%d" % (int(t * 3.0) % 4)), nul() + Vector2(159, 196) * fa, fa)
	var rij := dieren.duplicate()
	rij.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return p["p"].y < q["p"].y)
	for d: Dictionary in rij: if d["in"] or d["z"] <= 0.0: _teken_dier(d)
	_teken_kloppen()
	for d: Dictionary in rij: if not d["in"] and d["z"] > 0.0: _teken_dier(d)

func _teken_dier(d: Dictionary) -> void:
	var w: Dictionary = WIE[d["nr"]]
	var om := fmod(t + d["nr"] * 0.1, 0.34) < 0.17
	var h := "knipper" if fmod(t + d["nr"] * 0.77, 3.6) < 0.12 else "rust"
	if d["blij"] > 0.0 or d["z"] > 0.0: h = "juichA" if om else "juichB"
	elif d["spring"] > 0.25: h = "blijA"
	if not d["in"]:
		var q: Vector2 = d["p"]
		if d["z"] <= 0.0: schaduw(q, 32.0 * f, f)
		zet(Beeld.dier(w["wie"], h, w["k"]), q - Vector2(0, d["z"] + sin(d["spring"] * PI) * 24.0), f)
		return
	# in het water: alleen wat erboven uitsteekt, met een kring eromheen
	var b := sin(t * 2.6 + d["nr"]) * 2.0
	if w["wie"] == "eend" and d["blij"] <= 0.0: h = "drijftA" if om else "drijftB"
	var p := Beeld.dier(w["wie"], h, w["k"])
	var deel := 1.0 if h.begins_with("drijft") else 0.66
	var g := heel(f * 0.85)
	var hoog := floorf(p.vak.size.y * deel)
	var m: Vector2 = d["p"] + Vector2(0, b)
	draw_texture_rect_region(p.tex, Rect2(heel_punt(m + Vector2(p.schuif.x * g, -hoog * g)), Vector2(p.vak.size.x, hoog) * g), Rect2(p.vak.position, Vector2(p.vak.size.x, hoog)))
	var r := (15.0 + fmod(t * 5.0 + d["nr"] * 2.0, 6.0)) * g
	for i in 18:
		var u := PI * i / 17.0
		draw_rect(Rect2(heel_punt(m + Vector2(cos(u) * r, sin(u) * r * 0.24 - g)), Vector2(3.0, 1.0) * g), Color(1, 1, 1, 0.75))

## Wat er nog te kloppen is: vijf dikke druppels boven de beek. Bij elke klop valt er een in het water. In de laatste zit een pootje: dat is wie er springt.
func klop_plek(i: int) -> Vector2: return Vector2(size.x * (0.5 + (i - (KLOPPEN - 1) * 0.5) * 0.15), size.y * 0.30)
func _teken_kloppen() -> void:
	var g := heel(f * 1.15)
	for i in range(tel, KLOPPEN):
		var p := klop_plek(i) + Vector2(0, absf(sin(t * 5.0)) * -9.0 if i == tel else sin(t * 2.0 + i) * 2.0)
		if i < KLOPPEN - 1: zet(Beeld.ding("druppel"), p, g)
		else:                                              # de laatste: een ring met een springend dier erin
			var wie: Dictionary = WIE[_laatst if _laatst >= 0 else 5]
			for k in 26: draw_rect(Rect2(heel_punt(p + Vector2.from_angle(TAU * k / 26.0 + t * 0.6) * 21.0 * f * 0.9 - Vector2(0, 8.0 * f)), Vector2.ONE * f * 1.6), Color("fff6cc"))
			zet(Beeld.dier(wie["wie"], "juichA" if fmod(t, 0.5) < 0.25 else "juichB", wie["k"]), p + Vector2(0, 8.0 * f), heel(f * 0.62))
	for q in _valt:
		var h: float = q["t"]
		zet(Beeld.ding("druppel"), (q["van"] as Vector2).lerp(q["naar"], h * h) - Vector2(0, sin(h * PI) * 16.0 * f), g)

func vlakken() -> Dictionary:
	var u := {"terug": huisje()}
	for d in dieren: if not d["in"]: u[WIE[d["nr"]]["wie"]] = vak(d["nr"])
	return u
func stand() -> Dictionary: return {"tel": tel, "bezig": bezig, "zwemt": dieren.filter(func(d: Dictionary) -> bool: return d["in"]).size()}
