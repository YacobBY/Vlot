# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://spelletjes/gemeen/veld.gd"
## De waslijn van Geit. Aan de lijn hangt een ding dat zijn eigen naam zingt ("sok"). In de mand liggen drie dingen; pak je er een, dan zegt het hoe het heet.
## Hang je iets op dat rijmt, dan schommelt de lijn en zingt alles om de beurt. Rijmt het niet, dan glijdt het van de lijn en eet Geit het op, met smaak.
## Is de lijn vol, dan zingt hij het hele rijtje, Geit danst, en er komt een nieuwe was.
const RIJTJES := {
	"ok": ["sok", "rok", "klok", "blok", "stok"], "aan": ["maan", "haan", "kraan", "banaan"], "oek": ["boek", "broek", "koek", "doek", "pannenkoek"], "ant": ["want", "tand", "krant", "olifant"],
	"oot": ["boot", "noot", "brood", "poot"], "ak": ["tak", "zak", "bak", "slak"], "as": ["jas", "tas", "das", "ananas"], "aart": ["taart", "kaart", "staart", "baard"]}
const ANDERS := ["bal", "appel", "vis", "kaas", "tomaat", "muts", "ster", "zon", "zeep", "roos", "raket", "bloem", "hoed", "melk", "soep", "veer"]
const WIJS := [0.0, 4.0, 7.0, 12.0, 9.0]                ## de halve tonen waarop ze zingen

var fa := 1.333                                       ## de wei, ver weg
var fi := 2.5                                         ## de was aan de lijn
var fd := 2.667                                       ## dichtbij: Geit, en wat in de mand ligt
var wei := Vector2.ZERO
var links := Vector2.ZERO
var rechts := Vector2.ZERO
var mand_y := 470.0
var rijtje := "ok"
var volgorde: Array = ["ok", "aan", "oek", "ant", "oot", "ak", "as", "aart"]
var beurt := 0
var lijn: Array[Dictionary] = []                      ## wat er hangt: {"naam", "mond", "nr", "schuif"}
var mand: Array = [null, null, null]                  ## {"naam", "p", "wiebel", "mond"}
var hand_heeft := -1                                  ## welk vak van de mand het kind vasthoudt
var hangt := {}                                       ## wat net opgehangen is of valt: {"naam", "p", "draai", "maat"}
var schommel := 0.0
var trek := 0.0                                       ## 0 = de lijn hangt stil, 1 = alles is rechts uit beeld getrokken
var geit := {"h": "kauwt", "druk": 0.0, "praat": 0.0}
var bezig := true
var ophangen := false                                 ## er gaat net iets aan de lijn, of naar Geit
var op_: Array = []                                   ## wat Geit net opat: dat komt niet meteen terug
var schim := {}                                       ## wat de hand voordoet: het ding gaat half doorzichtig mee naar de lijn
var _hints := 0

func begin() -> void:
	Geluid.sfeer("wind")
	_speel()

func leg() -> void:
	var boven: float = Hoofd.randen[1]
	fa = heel(size.x / 270.0, 1)
	fd = heel(8.0 / 3.0 if size.x < 470.0 else 3.4)
	mand_y = size.y - clampf(size.y * 0.205, 132.0, 170.0)
	var y := boven + clampf(size.y * 0.205, 128.0, 176.0)
	wei = Vector2((size.x - 270.0 * fa) * 0.5, y - 103.0 * fa)
	links = wei + Vector2(24, 104) * fa
	rechts = wei + Vector2(249, 98) * fa
	fi = heel(minf(8.0 / 3.0 if size.x < 470.0 else 3.4, (rechts.x - links.x) / _plekken() / 29.0), -1)

func _plekken() -> int: return RIJTJES[rijtje].size()
func rijmt(w: String) -> bool: return w in RIJTJES[rijtje]

# ------------------------------------------------------------------ het verloop

func _speel() -> void:
	leg()
	await wacht(0.3)
	await wacht(stem.zin("was_zing") + 0.1)                   # eerst Geit, dan zingt de was
	while true:
		rijtje = volgorde[beurt % volgorde.size()]
		leg()
		lijn.clear()
		lijn.append({"naam": RIJTJES[rijtje][0], "mond": 0.0, "nr": 0})
		trek = -1.0
		Geluid.speel("wapper", -6.0)
		create_tween().tween_property(self, "trek", 0.0, 0.7).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		await wacht(0.6)
		schommel = 0.6
		for i in 3: _vul(i, i * 0.12)
		bezig = false                                         # pakken mag meteen; het eerste ding zingt intussen gewoon voor
		stil = 0.0
		_hints = 0
		_zing_voor()
		while lijn.size() < _plekken() or ophangen:            # ook het laatste liedje mag eerst uit zijn
			await get_tree().process_frame
			if not bezig and vinger < 0 and stil > (3.2 if beurt == 0 and lijn.size() == 1 else 5.5): await _hint()
		bezig = true
		await _vol()
		beurt += 1

func _zing_voor() -> void:
	for k in 2:
		if ophangen: return
		zing(0)
		await wacht(0.8)
	if beurt == 0 and not ophangen and hand_heeft < 0: stem.zin("was_hang")

func _vul(vak: int, na := 0.0) -> void:
	var er := []
	for m: Variant in mand: if m != null: er.append(m["naam"])
	var over: Array = RIJTJES[rijtje].filter(func(w: String) -> bool: return not w in er and not lijn.any(func(d: Dictionary) -> bool: return d["naam"] == w) and hangt.get("naam", "") != w)
	var anders: Array = ANDERS.filter(func(w: String) -> bool: return not w in er and not w in op_)
	var rijmt_al := er.any(rijmt)
	var w: String
	if not over.is_empty() and (not rijmt_al or randf() < 0.3): w = over.pick_random()
	else: w = anders.pick_random()
	mand[vak] = {"naam": w, "p": mand_plek(vak) + Vector2(0, 130), "wiebel": 0.0, "mond": 0.0, "na": na}

func mand_plek(vak: int) -> Vector2: return Vector2(size.x * (vak * 2 + 1) / 6.0, mand_y + 22.0)

## Een plek aan de lijn: waar het touw daar hangt.
func touw(u: float) -> Vector2:
	var zak := 13.0 + lijn.size() * 2.5
	return links.lerp(rechts, u) + Vector2(0, zak * 4.0 * u * (1.0 - u) + sin(t * 4.6 + u * 5.0) * schommel * 7.0)
func plek_u(nr: int) -> float: return (nr + 0.5) / _plekken() * 0.96 + 0.02
func draai_van(nr: int) -> float: return sin(t * 4.6 + nr * 0.7) * schommel * 0.24 + sin(t * 1.3 + nr) * 0.025

func zing(nr: int, hoogte := -99.0) -> float:
	if nr >= lijn.size(): return 0.0
	var d := lijn[nr]
	d["mond"] = 0.42
	noot(touw(plek_u(nr)) + Vector2(randf_range(-12, 12), 4))
	return stem.woord(d["naam"], WIJS[nr % 5] if hoogte < -50.0 else hoogte)

func _vol() -> void:
	_lied += 1
	schommel = 1.0
	Geluid.speel("gelukt", -5.0)
	await wacht(0.5)
	for keer in 2:
		for i in lijn.size():
			zing(i)
			schommel = 1.0
			geit["druk"] = 0.8
			geit["h"] = "juich" if i % 2 else "blij"
			stem.geluid("klop", WIJS[i % 5] - 5.0, -10.0)
			await wacht(0.5 if keer == 0 else 0.34)
		await wacht(0.22)
	for i in lijn.size(): zing(i)
	Geluid.speel("juich", -5.0)
	geit["h"] = "juich"
	await wacht(1.1)
	stem.zin("was_vol")
	await wacht(1.1)
	geit["h"] = "kauwt"
	Geluid.speel("wapper", -6.0)
	for m: Variant in mand: if m != null: m["weg"] = true
	create_tween().tween_property(self, "trek", 1.0, 0.8).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await wacht(0.9)
	mand = [null, null, null]
	op_.clear()

## Eerst zingt de lijn, en zeggen de dingen in de mand om de beurt hoe ze heten. Helpt dat niet, dan doet de hand voor wat erbij kan.
func _hint() -> void:
	_hints += 1
	zing(0)
	schommel = maxf(schommel, 0.5)
	await wacht(0.9)
	for i in 3:
		if vinger >= 0 or bezig: return
		if mand[i] == null: continue
		if (_hints > 1 or beurt == 0) and not rijmt(mand[i]["naam"]): continue
		_zeg(i)
		await wacht(0.8)
		if (_hints > 1 or beurt == 0) and vinger < 0 and not bezig:
			var van := mand_plek(i)
			var w := create_tween()
			w.tween_method(func(g: float) -> void:
				if vinger >= 0: return
				var q := van.lerp(touw(plek_u(lijn.size())) + Vector2(0, 40), g)
				hand_naar(q)
				schim = {"naam": mand[i]["naam"], "p": q - Vector2(0, 14)} if mand[i] != null else {}, 0.0, 1.0, 1.2).set_trans(Tween.TRANS_SINE)
			await w.finished
			await wacht(0.45)
			schim = {}
			hand_weg()
			break
	stil = 0.0

func _zeg(vak: int) -> void:
	var m: Dictionary = mand[vak]
	m["wiebel"] = 1.0
	m["mond"] = 0.4
	stem.woord(m["naam"])

func neer(p: Vector2) -> void:
	for i in 3:
		if mand[i] != null and Rect2(mand_plek(i) - Vector2(size.x / 6.0, 62), Vector2(size.x / 3.0, size.y - mand_y + 40.0)).has_point(p):
			_zeg(i)
			Geluid.speel("plop", -12.0)
			if not bezig: hand_heeft = i
			return
	for i in lijn.size():
		if p.distance_to(touw(plek_u(i)) + Vector2(0, 14 * fi)) < 17.0 * fi:
			zing(i)
			schommel = maxf(schommel, 0.5)
			return
	if geit_vak().has_point(p):
		stem.geluid("mee", randf_range(-1, 1), -3.0)
		geit["druk"] = 1.0
		geit["praat"] = 0.9
	elif p.y > wei.y + 200.0 * fa:
		spetter(p, 5, Color("abd48c"), 70.0)
		Geluid.speel("ritsel", -10.0)

func geit_plek() -> Vector2: return Vector2(size.x * (0.64 if size.x < 470.0 else 0.6), mand_y - 12.0)
func geit_vak() -> Rect2: return Rect2(geit_plek() + Vector2(-34, -54) * fd, Vector2(64, 58) * fd)
func bek() -> Vector2: return geit_plek() + Vector2(-25, -17) * fd

func op(p: Vector2) -> void:
	if hand_heeft < 0: return
	var vak := hand_heeft
	hand_heeft = -1
	if p.y > mand_y - 50.0 and not geit_vak().has_point(p): return                      # terug in de mand
	if bezig or lijn.size() >= _plekken(): return
	bezig = true
	ophangen = true
	var m: Dictionary = mand[vak]
	hangt = {"naam": m["naam"], "p": m["p"], "draai": 0.0, "maat": 1.0, "aan": false}
	mand[vak] = null
	if geit_vak().has_point(p) and p.y > touw(0.5).y + 46.0 * fi: await _eet(vak)
	else: await _hang(vak)
	hangt = {}
	stil = 0.0
	_hints = 0
	bezig = false
	ophangen = false

func _naar(doel: Callable, duur: float, hoog := 0.0) -> void:
	var van: Vector2 = hangt["p"]
	var w := create_tween()
	w.tween_method(func(g: float) -> void: hangt["p"] = van.lerp(doel.call(), g) - Vector2(0, sin(g * PI) * hoog), 0.0, 1.0, duur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await w.finished

var _lied := 0
## Alles wat hangt zingt om de beurt. Komt er iets bij terwijl ze zingen, dan begint het lied opnieuw.
func _zing_rij() -> void:
	_lied += 1
	var mijn := _lied
	for i in lijn.size():
		if mijn != _lied or i >= lijn.size(): return
		zing(i)
		await wacht(0.44)

func _hang(vak: int) -> void:
	var nr := lijn.size()
	var w: String = hangt["naam"]
	await _naar(func() -> Vector2: return touw(plek_u(nr)) + Vector2(0, 14 * fi), 0.22)
	hangt["aan"] = true
	Geluid.speel("klik", -3.0)
	schommel = maxf(schommel, 0.55)
	await wacht(0.18)
	if rijmt(w):
		lijn.append({"naam": w, "mond": 0.0, "nr": nr})
		hangt = {}
		schommel = 1.0
		Geluid.speel("glinster", -10.0)
		if lijn.size() < _plekken():
			_vul(vak)
			_zing_rij()                                       # daar hoeft een kind niet op te wachten: het mag het volgende al pakken
		else: await wacht(0.4)
		return
	_lied += 1                                                # wat er nog zong houdt op
	# het rijmt niet: de lijn zingt, dan het ding, en iedereen kijkt ernaar. Dan glijdt het eraf, en Geit staat klaar
	zing(0)
	await wacht(0.55)
	hangt["mond"] = 0.5
	stem.woord(w)
	geit["h"] = "kijk"
	await wacht(0.75)
	hangt["aan"] = false
	Geluid.toon("zwiep", 5, -8.0)
	await _eet(vak)

func _eet(vak: int) -> void:
	geit["h"] = "schrik"
	hangt["f"] = fi
	await _naar(bek, 0.42, 26.0)
	for i in 3:
		geit["h"] = "eet"
		geit["druk"] = 0.6
		hangt["maat"] = [0.74, 0.46, 0.0][i]
		kruimels(bek(), Color("e2c094") if i % 2 else Color("fbd673"))
		Geluid.speel("hap", -3.0)
		await wacht(0.3)
	op_.append(hangt["naam"])
	if op_.size() > 6: op_.pop_front()
	hangt = {}
	geit["h"] = "kauwt"
	await wacht(0.45)
	geit["h"] = "blij"
	geit["druk"] = 1.0
	stem.geluid("boertje", 0.0, -2.0)
	_vul(vak)
	await wacht(0.5)
	stem.zin("was_lekker")
	geit["h"] = "kauwt"

# ------------------------------------------------------------------ elk beeld

func loop(dt: float) -> void:
	schommel = maxf(0.0, schommel - dt * 0.34)
	geit["druk"] = maxf(0.0, geit["druk"] - dt * 3.5)
	geit["praat"] = maxf(0.0, geit["praat"] - dt)
	for d in lijn: d["mond"] = maxf(0.0, d["mond"] - dt)
	if not hangt.is_empty(): hangt["mond"] = maxf(0.0, hangt.get("mond", 0.0) - dt)
	for i in 3:
		var m: Variant = mand[i]
		if m == null: continue
		m["wiebel"] = maxf(0.0, m["wiebel"] - dt * 1.6)
		m["mond"] = maxf(0.0, m["mond"] - dt)
		if m.get("na", 0.0) > 0.0:
			m["na"] -= dt
			continue
		var doel := mand_plek(i) + (Vector2(0, 150) if m.has("weg") else Vector2.ZERO)
		if hand_heeft == i: doel = waar + Vector2(0, -34)
		m["p"] = m["p"].lerp(doel, 1.0 - exp(-dt * (26.0 if hand_heeft == i else 11.0)))

func _mond(s: float) -> int: return 0 if s <= 0.0 else 3 if s > 0.24 else 2 if s > 0.1 else 1

## Waar alle ogen naar kijken: naar wat het kind vasthoudt, of naar wat er net bij hangt.
func _kijk() -> Vector2:
	if hand_heeft >= 0 and mand[hand_heeft] != null: return mand[hand_heeft]["p"]
	if not hangt.is_empty(): return hangt["p"]
	return Vector2.INF

func teken() -> void:
	var a := Beeld.achter("geitwei")
	var lucht := Beeld.achter("geitwei", "boven")
	draw_rect(Rect2(Vector2.ZERO, size), Color("abd48c"))
	var nul := heel_punt(wei)
	if lucht != null and nul.y > 0.0: draw_texture_rect(lucht, Rect2(nul - Vector2(0, 120) * fa, lucht.get_size() * fa), false)
	if a != null: draw_texture_rect(a, Rect2(nul, a.get_size() * fa), false)
	var m := func(x: float, y: float, naam: String) -> void: zet(Beeld.plek("geitwei", naam), nul + Vector2(x, y) * fa, fa)
	m.call(135, 96, "hek_#0")
	m.call(55, 290, "hok#0")
	m.call(231, 306, "hooi#0")
	m.call(255, 96, "vogel#%d" % (1 if fmod(t, 4.0) < 0.3 else 0))
	zet(Beeld.plek("geitwei", "vlinder#%d" % (int(t * 7.0) % 4)), nul + Vector2(119 + sin(t * 0.7) * 40.0, 200 + sin(t * 1.9) * 12.0) * fa, fa)
	_teken_touw()
	_teken_geit()
	_teken_mand()
	if not schim.is_empty() and vinger < 0: teken_ding(schim["naam"], schim["p"], fd, 0.0, Vector2.ONE, false, Color(1, 1, 1, 0.62))
	if not hangt.is_empty() and not hangt["aan"]: _teken_los(hangt["naam"], hangt["p"], hangt.get("f", fd) * hangt["maat"], 0.0, hangt.get("mond", 0.0))
	if hand_heeft >= 0 and mand[hand_heeft] != null: _teken_los(mand[hand_heeft]["naam"], mand[hand_heeft]["p"], fd, sin(t * 9.0) * 0.06, mand[hand_heeft]["mond"])

func _teken_touw() -> void:
	var schuif := trek * (size.x + 60.0)
	var vorige := touw(0.0)
	for i in range(1, 25):
		var q := touw(i / 24.0)
		draw_line(heel_punt(vorige), heel_punt(q), Color("7a5b45"), 2.0 * fa)
		draw_line(heel_punt(vorige - Vector2(0, fa)), heel_punt(q - Vector2(0, fa)), Color("d0a87a"), fa)
		vorige = q
	for i in _plekken():
		var q := touw(plek_u(i)) + Vector2(schuif, 0)
		var d := draai_van(i)
		var heeft := i < lijn.size()
		var vers: bool = not hangt.is_empty() and hangt["aan"] and i == lijn.size()
		if heeft: _teken_was(lijn[i]["naam"], q, d, lijn[i]["mond"])
		elif vers: _teken_was(hangt["naam"], q, d + sin(t * 20.0) * 0.06, hangt["mond"])
		for k: float in [-1.0, 1.0]:
			var los := 0.0 if heeft or vers else absf(sin(t * 3.0)) * 4.0 if i == lijn.size() else 0.0        # de knijpers van de volgende plek wippen: hier kan iets
			zet(Beeld.ding("knijper"), q + Vector2(k * 7.0 * fi, -1.0 * fi - los).rotated(d * 0.5), heel(fi * 0.75), d * 0.5)

func _teken_was(naam: String, q: Vector2, d: float, mond: float) -> void:
	var p := q + Vector2(0, 14.5 * fi).rotated(d)
	var rek := Vector2(1.0, 1.0 + 0.07 * sin(mond * 24.0)) if mond > 0.0 else Vector2.ONE
	teken_ding(naam, p, fi, d, rek, mond > 0.0)
	if not is_dier(naam): gezicht(p + _snoet(naam, fi).rotated(d), heel(fi * 0.72), _kijk(), _mond(mond), false, d)

## Waar het gezicht op een ding hoort, in kunstpixels vanaf het midden: op een sok in de schacht, op een maan in de buik van de sikkel.
const SNOET := {"sok": Vector2(-2, -4), "maan": Vector2(-7, 2), "banaan": Vector2(2, 4), "kraan": Vector2(-3, 0), "stok": Vector2(-1, 2), "boot": Vector2(0, 8), "tak": Vector2(0, 1), "vis": Vector2(-2, 1), "baard": Vector2(0, -5), "staart": Vector2(4, -2), "broek": Vector2(0, -6),
	"bloem": Vector2(0, -7), "roos": Vector2(0, -5), "muts": Vector2(0, 3), "tand": Vector2(0, -4), "zeep": Vector2(-1, 4), "soep": Vector2(0, 7), "hoed": Vector2(-2, -3), "taart": Vector2(0, 4), "brood": Vector2(0, 2), "veer": Vector2(1, 1), "pannenkoek": Vector2(0, 5), "das": Vector2(0, 2), "jas": Vector2(0, 3), "want": Vector2(-2, -2),
	"rok": Vector2(0, 2), "tas": Vector2(0, 3), "bak": Vector2(0, 4), "zak": Vector2(0, 5), "melk": Vector2(0, 5), "raket": Vector2(0, -1), "ananas": Vector2(0, 5), "appel": Vector2(0, 3), "tomaat": Vector2(0, 4), "kaart": Vector2(0, 2), "boek": Vector2(1, 0), "poot": Vector2(0, -7), "slee": Vector2(-1, 2), "mat": Vector2(0, 1), "raam": Vector2(0, -2), "zeef": Vector2(-4, 5), "zaag": Vector2(5, -3), "vork": Vector2(0, 2), "ster": Vector2(0, 1)}
func _snoet(naam: String, f: float) -> Vector2: return SNOET.get(naam, Vector2(0, 1)) * f

func _teken_los(naam: String, p: Vector2, f: float, d: float, mond: float) -> void:
	if f < 0.2: return
	teken_ding(naam, p, f if f == fd or f == fi else maxf(0.5, f), d, Vector2.ONE, mond > 0.0)
	if not is_dier(naam) and f >= minf(fd, fi) * 0.9: gezicht(p + _snoet(naam, f).rotated(d), heel(f * 0.72), touw(0.5) if hand_heeft >= 0 else Vector2.INF, _mond(mond), false, d)

func _teken_geit() -> void:
	var h: String = geit["h"]
	var om := fmod(t, 0.36) < 0.18
	if geit["praat"] > 0.0: h = "praatA" if om else "praatB"
	elif h == "kauwt": h = "knipper" if fmod(t, 4.3) < 0.14 else "kauwtA" if fmod(t, 0.7) < 0.35 else "kauwtB"
	elif h in ["blij", "juich"]: h += "A" if om else "B"
	elif h == "schrik": h = "praatB"
	elif h == "eet": h = "praatB" if fmod(t, 0.2) < 0.1 else "kauwtA"
	var p := geit_plek()
	schaduw(p + Vector2(0, -2), 46.0 * fd, fd)
	var d: float = geit["druk"]
	var g := sin(d * PI * 2.0) * d
	zet(Beeld.dier("geit", h, 3), p - Vector2(0, absf(sin(d * PI)) * 16.0), fd, 0.0, Vector2(1.0 + 0.07 * g, 1.0 - 0.09 * g))

func _teken_mand() -> void:
	var f := heel(8.0 / 3.0)
	var tegel := Beeld.ding("vlecht")
	var y := heel_punt(Vector2(0, mand_y + 6.0)).y
	draw_rect(Rect2(0, y, size.x, size.y - y), Color("5f473d"))                          # het donker in de mand
	for i in 3: if mand[i] != null and hand_heeft != i:
		var m: Dictionary = mand[i]
		var d: float = sin(t * 22.0) * 0.12 * m["wiebel"]
		_teken_los(m["naam"], m["p"] + Vector2(0, -absf(sin(m["wiebel"] * PI)) * 12.0), fd, d, m["mond"])
	var rand := y + 62.0
	for rij in range(0, int(ceilf((size.y - rand) / (10.0 * f))) + 1):
		for i in int(ceilf(size.x / (16.0 * f))) + 1: draw_texture_rect_region(tegel.tex, Rect2(heel_punt(Vector2(i * 16.0 * f, rand + rij * 10.0 * f)), tegel.vak.size * f), tegel.vak)
	# de rand: een dikke gedraaide streng
	draw_rect(Rect2(0, rand - 5.0 * f, size.x, 7.0 * f), Color("7a5b45"))
	draw_rect(Rect2(0, rand - 4.0 * f, size.x, 5.0 * f), Color("d0a87a"))
	for i in int(ceilf(size.x / (9.0 * f))) + 1:
		var x := i * 9.0 * f
		for k in 5: draw_rect(Rect2(heel_punt(Vector2(x + k * f, rand - (4.0 - k) * f)), Vector2(2.0 * f, f)), Color("b98f62"))
		draw_rect(Rect2(heel_punt(Vector2(x + 3.0 * f, rand - 4.0 * f)), Vector2(4.0 * f, f)), Color("f1d6aa"))

func vlakken() -> Dictionary:
	var u := {"terug": huisje(), "geit": geit_vak(), "lijn": Rect2(touw(plek_u(mini(lijn.size(), _plekken() - 1))) - Vector2(20, 0), Vector2(40, 60))}
	for i in 3: if mand[i] != null: u["mand%d" % i] = Rect2(mand_plek(i) - Vector2(32, 32), Vector2(64, 64))
	for i in 3: if mand[i] != null: u["rijmt" if rijmt(mand[i]["naam"]) else "anders"] = Rect2(mand_plek(i) - Vector2(32, 32), Vector2(64, 64))
	return u
func stand() -> Dictionary: return {"rijtje": rijtje, "hangt": lijn.size(), "plekken": _plekken(), "bezig": bezig, "mand": mand.map(func(m: Variant) -> String: return m["naam"] if m != null else "-")}
