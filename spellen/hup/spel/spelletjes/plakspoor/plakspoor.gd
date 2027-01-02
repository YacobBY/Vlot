# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/veld.gd"
## Het plakspoor. Krul zoemt een klank ("mmm"); het kind trekt met een vinger een lijn door de tuin en hij kruipt hem na, zoemend. Alles wat met zijn klank begint blijft aan zijn
## spoor plakken en rijdt mee. De rest springt opzij en kijkt hem na. Is alles mee, dan gaat de hele sliert door het gat in de heg naar buiten, en komt er een nieuwe klank.
const KLANKEN := {"m": ["muts", "muis", "mat", "maan", "melk"], "s": ["sok", "soep", "ster", "slee"], "r": ["rok", "roos", "raket", "raam"], "z": ["zon", "zeep", "zak", "zaag", "zeef"], "v": ["vis", "vos", "veer", "vork"]}
const ANDERS := ["bal", "appel", "kaas", "tomaat", "koek", "hoed", "kroon", "bloem", "boek", "tas", "doek", "klok", "tak", "broek", "haan", "kat"]
const MEE := 4                                         ## zoveel gaan er mee in een sliert
const STAP := 3.0                                      ## zo ver liggen de punten van het spoor uit elkaar
const SNOET := preload("res://spelletjes/waslijn/waslijn.gd").SNOET

var fa := 1.333
var fd := 2.0
var tuin: Texture2D
var volgorde := ["m", "s", "r", "z", "v"]
var beurt := 0
var klank := "m"
var krul := {"p": Vector2(180, 560), "k": 0, "h": "rust", "druk": 0.0, "mond": 0.0}
var pad: Array[Vector2] = []                           ## waar de vinger was en Krul nog heen moet
var punten: Array[Vector2] = []                        ## waar hij al geweest is, elke STAP eenheden
var dingen: Array[Dictionary] = []                     ## {"naam", "p", "mee" (-1 = los), "v", "z", "mond", "wiebel", "raak", "pop"}
var sliert := 0
var bezig := true
var _img: Image
var _spoor: ImageTexture
var _stempel: Image
var _masker: Image
var _spoor_a := 1.0
var _vers := false
var _loopt := false
var _hints := 0
var voordoen: Array = []                               ## de lijn die de hand voordoet: van, tot
var _golf := 0.0

func begin() -> void:
	tuin = load("res://spelletjes/beeld/tuin.png")
	Geluid.sfeer("wind")
	_speel()

func leg() -> void:
	fa = heel(PX)
	if 450.0 * fa < size.x or 600.0 * fa < size.y: fa = heel(maxf(size.x / 450.0, size.y / 600.0), 1)
	fd = heel(2.0 if size.x < 470.0 else 2.667)
	_nieuw_spoor()
	for d in dingen: d["p"] = Vector2(clampf(d["p"].x, 40, size.x - 40), clampf(d["p"].y, 110, size.y - 50))

func _nieuw_spoor() -> void:
	_img = Image.create_empty(maxi(8, int(ceilf(size.x / fa))), maxi(8, int(ceilf(size.y / fa))), false, Image.FORMAT_RGBA8)
	_spoor = ImageTexture.create_from_image(_img)
	_spoor_a = 1.0
	_stempel = Image.create_empty(13, 9, false, Image.FORMAT_RGBA8)
	_masker = Image.create_empty(13, 9, false, Image.FORMAT_RGBA8)
	for y in 9: for x in 13:
		var d := Vector2((x - 6) / 6.4, (y - 4) / 4.4).length()
		if d <= 1.0: _masker.set_pixel(x, y, Color.WHITE)
		_stempel.set_pixel(x, y, Color(0.88, 0.96, 1.0, 0.62))

func gat() -> Vector2: return Vector2((size.x - 450.0 * fa) * 0.5 + 262.0 * fa, -60.0)
func begin_plek() -> Vector2: return Vector2(size.x * 0.5, size.y - 96.0)

# ------------------------------------------------------------------ het verloop

func _speel() -> void:
	await wacht(0.3)
	while true:
		klank = volgorde[beurt % volgorde.size()]
		stem.lus("lang_" + klank)
		bezig = true
		sliert = 0
		punten.clear()
		_zet_neer()
		for d in dingen:
			glijd(d, "pop", 1.0, 0.22)
			Geluid.toon("plop", randi_range(-3, 5), -12.0)
			await wacht(0.07)
		# Krul komt van onderen de tuin in
		krul["p"] = Vector2(begin_plek().x - 30.0, size.y + 60.0)
		pad = [Vector2(begin_plek().x - 14.0, size.y), begin_plek()]
		while not pad.is_empty(): await get_tree().process_frame
		krul["k"] = 0
		bezig = false                                         # kruipen mag meteen; hij zoemt intussen zijn klank voor
		stil = 0.0
		_hints = 0
		_zoem_voor()
		while sliert < MEE:
			await get_tree().process_frame
			if stil > (5.6 if beurt == 0 and sliert == 0 else 6.5) and vinger < 0 and pad.is_empty(): await _hint()
		bezig = true
		await _naar_buiten()
		beurt += 1

## Twee keer zijn klank, en dan antwoordt het eerste ding dat erbij hoort. Kruipt het kind al, dan houdt dit op.
func _zoem_voor() -> void:
	var nu := beurt
	for i in 2:
		if _loopt or vinger >= 0: return
		_zoem()
		await wacht(1.15)
	if beurt != nu or _loopt or vinger >= 0 or sliert > 0: return
	if beurt < 2: await _antwoord(dingen.filter(func(q: Dictionary) -> bool: return hoort(q["naam"]))[0])
	if beurt == 0 and sliert == 0 and not _loopt: stem.zin("spoor_" + klank)

func hoort(w: String) -> bool: return w in KLANKEN[klank]

func _zet_neer() -> void:
	dingen.clear()
	var goed: Array = KLANKEN[klank].duplicate()
	goed.shuffle()
	if klank == "m" and not "muis" in goed.slice(0, MEE): goed[0] = "muis"            # de muis die het leuk vindt is er altijd bij
	var rest := ANDERS.duplicate()
	rest.shuffle()
	var namen: Array = goed.slice(0, MEE) + rest.slice(0, 4 if size.y < 740.0 and size.x < 470.0 else 5)
	var kol := 3 if size.x < 470.0 else 4
	var rij := 4
	var vakken: Array[Vector2i] = []
	for y in rij: for x in kol: vakken.append(Vector2i(x, y))
	vakken.shuffle()
	var maat := Vector2((size.x - 24.0) / kol, (size.y - 110.0 - 150.0) / rij)
	for i in namen.size():
		var c := Vector2(12, 104) + Vector2(vakken[i].x + 0.5, vakken[i].y + 0.5) * maat + Vector2(randf_range(-0.14, 0.14), randf_range(-0.12, 0.12)) * maat
		dingen.append({"naam": namen[i], "p": c, "mee": -1, "v": Vector2.ZERO, "z": 0.0, "mond": 0.0, "wiebel": 0.0, "raak": false, "pop": 0.0, "blij": 0.0})

func _zoem() -> void:
	krul["mond"] = 1.0
	_golf = 1.0
	if stem.bezig() < 0.12: stem.klank(klank)                   # niet dwars door een ding heen dat net zijn naam zegt

## Een ding zegt hoe het heet, met de klank vooraan nog eens lang: "mmm, muts".
func _antwoord(d: Dictionary) -> void:
	d["wiebel"] = 1.0
	d["mond"] = 0.9
	await wacht(stem.klank(klank, -4.0) * 0.62)
	stem.woord(d["naam"])
	d["mond"] = 0.5
	await wacht(0.8)

func _hint() -> void:
	_hints += 1
	_zoem()
	await wacht(1.1)
	for d in dingen:
		if vinger >= 0: return
		if d["mee"] >= 0 or not hoort(d["naam"]): continue
		await _antwoord(d)
		if _hints > 1 or beurt == 0:
			var van: Vector2 = krul["p"]
			var w := create_tween()
			w.tween_method(func(g: float) -> void:
				if vinger >= 0: return
				hand_naar(van.lerp(d["p"], g))
				voordoen = [van, van.lerp(d["p"], g)], 0.0, 1.0, 1.3).set_trans(Tween.TRANS_SINE)
			await w.finished
			await wacht(0.45)
			voordoen = []
			hand_weg()
			break
	stil = 0.0

func neer(p: Vector2) -> void:
	if bezig: return
	for d in dingen:
		if d["p"].distance_to(p) < 34.0 and d["mee"] >= 0:
			d["blij"] = 1.0
			stem.woord(d["naam"])
			return
		if d["p"].distance_to(p) < 30.0:
			d["wiebel"] = 1.0
			d["mond"] = 0.45
			stem.woord(d["naam"], 0.0, -2.0)
	pad = [_binnen(p)]
	if p.distance_to(krul["p"]) < 60.0: krul["druk"] = 0.6

func sleep(p: Vector2) -> void:
	if bezig or pad.is_empty() and p.distance_to(krul["p"]) < 8.0: return
	if pad.is_empty() or pad[-1].distance_to(p) > 7.0: pad.append(_binnen(p))

## Krul blijft helemaal in beeld.
func _binnen(p: Vector2) -> Vector2:
	var q := p.clamp(Vector2(30.0 * fd, 92), size - Vector2(30.0 * fd, 22))      # 24 was te krap: aan de rand stak zijn kop buiten beeld
	var h := huisje()
	if q.x < h.end.x + 20.0 * fd: q.y = maxf(q.y, h.end.y + 40.0 * fd)      # niet onder het huisje: daar zat hij half achter de knop, en wie dan op Krul tikt gaat het spelletje uit
	return q

func _naar_buiten() -> void:
	vinger = -1
	Geluid.speel("gelukt", -5.0)
	krul["h"] = "juich"
	for d in dingen: if d["mee"] >= 0: d["blij"] = 1.0
	await wacht(0.9)
	stem.zin("spoor_mee")
	krul["h"] = "rust"
	var g := gat()
	pad = []
	var van: Vector2 = krul["p"]
	var midden := Vector2(size.x * 0.5 + (70.0 if van.x < size.x * 0.5 else -70.0), (van.y + 60.0) * 0.5)
	for i in range(1, 13): pad.append(van.bezier_interpolate(midden, Vector2(g.x, 190), Vector2(g.x, 60), i / 12.0))
	pad.append(g)
	pad.append(g - Vector2(0, MEE * 62.0 * fd / 2.0 + 40.0))
	var mee := dingen.filter(func(d: Dictionary) -> bool: return d["mee"] >= 0)
	mee.sort_custom(func(p: Dictionary, q: Dictionary) -> bool: return p["mee"] < q["mee"])
	await wacht(maxf(0.0, stem.bezig() - 0.4))                   # Krul is eerst uitgepraat, dan zegt elk ding zijn naam
	var lang := 0.0
	for d: Dictionary in mee:
		await wacht(maxf(0.5, lang - 0.12))                       # elk woord mag uit voor het volgende komt
		d["mond"] = 0.5
		noot(d["p"] - Vector2(0, 30))
		lang = stem.woord(d["naam"], d["mee"] * 2.0)
	while not pad.is_empty(): await get_tree().process_frame
	for d in dingen: glijd(d, "pop", 0.0, 0.25)
	create_tween().tween_property(self, "_spoor_a", 0.0, 0.4)
	await wacht(0.45)
	_nieuw_spoor()

# ------------------------------------------------------------------ elk beeld

func loop(dt: float) -> void:
	_golf = maxf(0.0, _golf - dt * 0.9)
	krul["druk"] = maxf(0.0, krul["druk"] - dt * 4.0)
	krul["mond"] = maxf(0.0, krul["mond"] - dt)
	_kruip(dt)
	stem.lus_wil = 0.8 if _loopt else 0.0
	stem.lus_hoogte = 1.0 + 0.03 * sin(t * 5.0)
	for d in dingen:
		d["mond"] = maxf(0.0, d["mond"] - dt)
		d["wiebel"] = maxf(0.0, d["wiebel"] - dt * 1.3)
		d["blij"] = maxf(0.0, d["blij"] - dt * 0.8)
		if d["mee"] >= 0:
			var doel := achter_hem(d["mee"])
			d["p"] = d["p"].lerp(doel, 1.0 - exp(-dt * 12.0))
		elif d["v"] != Vector2.ZERO:
			d["p"] = (d["p"] + d["v"] * dt).clamp(Vector2(36, 100), size - Vector2(36, 40))
			d["v"] = d["v"].move_toward(Vector2.ZERO, dt * 320.0)
	if not bezig: _raak()
	if _vers and Engine.get_process_frames() % 2 == 0:
		_spoor.update(_img)
		_vers = false

func achter_hem(nr: int) -> Vector2:
	var terug := int(((nr + 1) * 52.0 + 8.0) * (fd / 2.0) / STAP)
	return punten[clampi(punten.size() - 1 - terug, 0, maxi(0, punten.size() - 1))] - Vector2(0, 8) if not punten.is_empty() else krul["p"]

func _kruip(dt: float) -> void:
	_loopt = not pad.is_empty()
	if not _loopt: return
	var rest := 0.0
	for i in mini(pad.size() - 1, 40): rest += pad[i].distance_to(pad[i + 1])
	var v := (150.0 + minf(rest * 0.5, 130.0)) * (1.25 if bezig else 1.0) * (size.x / 360.0) * dt
	while v > 0.0 and not pad.is_empty():
		var van: Vector2 = krul["p"]
		var d := van.distance_to(pad[0])
		if d < 0.5:
			pad.pop_front()
			continue
		var s := minf(minf(v, d), STAP)
		var naar := van.move_toward(pad[0], s)
		var r := pad[0] - van
		if d > 5.0: krul["k"] = 0 if r.x >= 0.0 and r.y >= -2.0 else 1 if r.x >= 0.0 else 2 if r.y < -2.0 else 3
		krul["p"] = naar
		v -= s
		if punten.is_empty() or punten[-1].distance_to(naar) >= STAP:
			punten.append(naar)
			_slijm(naar)

func _slijm(p: Vector2) -> void:
	var q := Vector2i((p / fa).round()) - Vector2i(6, 6)
	if q.x < -12 or q.y < -8 or q.x > _img.get_width() or q.y > _img.get_height(): return
	_img.blit_rect_mask(_stempel, _masker, Rect2i(0, 0, 13, 9), q)
	if punten.size() % 6 == 0:                            # hier en daar een glinstering
		var g := q + Vector2i(randi_range(3, 9), randi_range(2, 6))
		if g.x > 1 and g.y > 1 and g.x < _img.get_width() - 2 and g.y < _img.get_height() - 2: for o in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: _img.set_pixelv(g + o, Color(1, 1, 1, 0.95))
	_vers = true

func _raak() -> void:
	for d in dingen:
		if d["mee"] >= 0 or d["pop"] < 1.0: continue
		var af: float = d["p"].distance_to(krul["p"] - Vector2(0, 12.0 * fd * 0.5))
		if af > 74.0 * fd / 2.0: d["raak"] = false
		if af > 48.0 * fd / 2.0 or d["raak"] or not _loopt: continue
		d["raak"] = true
		if hoort(d["naam"]): _plak(d)
		else: _spring_weg(d)

func _plak(d: Dictionary) -> void:
	d["mee"] = sliert
	sliert += 1
	d["blij"] = 1.0
	krul["druk"] = 1.0
	Geluid.toon("plop", sliert * 2, -3.0)
	Geluid.speel("glinster", -14.0)
	spetter(d["p"], 8, Color("e2f6f4"), 110.0)
	noot(d["p"] - Vector2(0, 26))
	if d["naam"] == "muis": Geluid.speel("piep", -4.0)
	await _antwoord(d)

func _spring_weg(d: Dictionary) -> void:
	var weg: Vector2 = (d["p"] - krul["p"]).normalized()
	if weg == Vector2.ZERO: weg = Vector2.RIGHT
	d["v"] = weg * 190.0
	d["mond"] = 0.5
	Geluid.toon("boing", randi_range(0, 5), -9.0)
	stem.woord(d["naam"], 0.0, -3.0)
	var w := create_tween()
	w.tween_method(func(g: float) -> void: d["z"] = sin(g * PI) * 26.0, 0.0, 1.0, 0.42)

# ------------------------------------------------------------------ tekenen

func teken() -> void:
	if tuin == null: return
	draw_texture_rect(tuin, Rect2(heel_punt(Vector2((size.x - 450.0 * fa) * 0.5, 0)), tuin.get_size() * fa), false)
	draw_texture_rect(_spoor, Rect2(Vector2.ZERO, _spoor.get_size() * fa), false, Color(1, 1, 1, _spoor_a))
	if vinger >= 0 and not bezig:                         # waar de vinger al was: stippen waar Krul nog heen kruipt
		for i in pad.size(): if i % 2 == 0: draw_rect(Rect2(heel_punt(pad[i] - Vector2.ONE * fa), Vector2.ONE * fa * 3.0), Color(1, 1, 1, 0.75))
	if not voordoen.is_empty() and vinger < 0:
		var n := int(voordoen[0].distance_to(voordoen[1]) / 13.0)
		for i in range(1, n): draw_rect(Rect2(heel_punt(voordoen[0].lerp(voordoen[1], i / float(n)) - Vector2.ONE * fa * 1.5), Vector2.ONE * fa * 3.0), Color(1, 1, 1, 0.85))
	var wie: Array = dingen.map(func(d: Dictionary) -> Array: return [d["p"].y, d])
	wie.append([krul["p"].y + 4.0, null])
	wie.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for w: Array in wie:
		if w[1] == null: _teken_krul()
		else: _teken_een(w[1])
	if _golf > 0.0:                                       # zijn klank golft van hem af
		for i in 3:
			var g := 1.0 - _golf + i * 0.22
			if g < 1.0: _boog(krul["p"] + Vector2(18, -26) * fd, (16.0 + g * 54.0) * fd / 2.0, Color(1, 1, 1, (1.0 - g) * 0.9))

func _boog(m: Vector2, r: float, kl: Color) -> void:
	for i in 13:
		var h := -1.15 + i * 0.16
		draw_rect(Rect2(heel_punt(m + Vector2(cos(h), sin(h)) * r), Vector2.ONE * fa * 2.0), kl)

func _teken_een(d: Dictionary) -> void:
	if d["pop"] <= 0.02: return
	var p: Vector2 = d["p"] - Vector2(0, d["z"] + absf(sin(d["blij"] * PI * 3.0)) * 12.0)
	schaduw(d["p"] + Vector2(0, 15.0 * fd), 22.0 * fd, fd)
	var h: float = sin(t * 20.0) * 0.16 * d["wiebel"] + (sin(t * 8.0 + d["mee"]) * 0.07 if d["mee"] >= 0 and _loopt else 0.0)
	var rek: Vector2 = Vector2.ONE * d["pop"] if d["pop"] < 1.0 else Vector2.ONE
	var g := fd
	if is_dier(d["naam"]):
		var dier: String = Beeld.DIER[d["naam"]]
		var om := fmod(t, 0.3) < 0.15
		var b := Beeld.dier(dier, ("juichA" if om else "juichB") if d["blij"] > 0.0 else ("praatA" if om else "praatB") if d["mond"] > 0.0 else "rust", 0 if krul["p"].x >= d["p"].x else 3)
		var q := heel(fd * 32.0 / maxf(b.maat().x, b.maat().y) * 1.3)
		zet(b, p + Vector2(0, 16.0 * fd), q, h, rek)
		return
	teken_ding(d["naam"], p, g, h, rek)
	if d["pop"] >= 1.0: gezicht(p + (SNOET.get(d["naam"], Vector2(0, 1)) * g).rotated(h), heel(g * 0.72), krul["p"] - Vector2(0, 20), 0 if d["mond"] <= 0.0 and d["blij"] <= 0.0 else 2 if fmod(t, 0.3) < 0.15 else 3, false, h)

func _teken_krul() -> void:
	var om := fmod(t, 0.3) < 0.15
	var h: String = ["loopA", "loopM", "loopB", "loopM"][int(t * 9.0) % 4] if _loopt else ("praatA" if om else "praatB") if krul["mond"] > 0.0 else ("juichA" if om else "juichB") if krul["h"] == "juich" else "knipper" if fmod(t, 3.3) < 0.12 else "rust"
	var d: float = krul["druk"]
	var g: float = sin(d * PI * 2.0) * d
	zet(Beeld.dier("krul", h, krul["k"]), krul["p"], heel(fd * 1.25), 0.0, Vector2(1.0 + 0.14 * g, 1.0 - 0.14 * g))

func vlakken() -> Dictionary:
	var u := {"terug": huisje(), "krul": Rect2(krul["p"] - Vector2(40, 60), Vector2(80, 70))}
	for d in dingen: if d["mee"] < 0: u["hoort" if hoort(d["naam"]) else "rest"] = Rect2(d["p"] - Vector2(32, 32), Vector2(64, 64))
	return u
func stand() -> Dictionary: return {"klank": klank, "mee": sliert, "bezig": bezig, "los": dingen.filter(func(d: Dictionary) -> bool: return d["mee"] < 0).map(func(d: Dictionary) -> String: return d["naam"])}
