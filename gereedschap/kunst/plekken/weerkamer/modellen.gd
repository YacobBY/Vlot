# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van het weerkamertje: de windwijzer op zijn zuil, de barometer, het weerboek, de kaart van de haven, de rij boeken, het bureau, de lamp en de weerballon.
## Wat rond of plat is staat in pixels (dan blijft het scherp), de meubels in voxels.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")
const Markt := preload("res://plekken/marktplein/modellen.gd")
const WIT: Array = Palet.WITHOUT
const INKT := Color("#454C66")
const MAHONIE := [Color("#D39A78"), Color("#B87860"), Color("#9A5F50"), Color("#7C4A45"), Color("#5F393B")]
const KOPER := [Color("#FFE9AE"), Color("#F3CB77"), Color("#D9A654"), Color("#B58046"), Color("#8C613D")]
const ROOM := Color("#FFF8E6")
const ZEE := [Color("#C9E2E2"), Color("#A9CFD4"), Color("#86B6C3"), Color("#6A9DB0")]
const RUG := [Color("#4B7A70"), Color("#3F6A63"), Color("#345A56")]

static func tabel() -> Dictionary:
	return {"windwijzer": windwijzer, "zuil": zuil, "glas": glas, "boekdicht": boekdicht, "boekopen": boekopen, "kaart": kaart, "kaartentafel": kaartentafel, "boekenrij": boekenrij,
		"bureau": bureau, "lamp_": lamp, "barograaf": barograaf, "weerballon": weerballon,  "hek_": hek, "regenmeter": regenmeter, "plant_": plant, "boekje_": boekje}

static func _zet(img: Image, x: int, y: int, k: Color) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height(): img.set_pixel(x, y, k)

static func _vlak(img: Image, x: int, y: int, b: int, h: int, k: Color) -> void: img.fill_rect(Rect2i(x, y, b, h), k)

static func _lijn(img: Image, a: Vector2, b: Vector2, k: Color, dik := 1) -> void:
	var n := int(maxf(absf(b.x - a.x), absf(b.y - a.y))) + 1
	for i in n + 1:
		var q := a.lerp(b, i / float(n))
		for d in dik: _zet(img, roundi(q.x) + d, roundi(q.y), k)

## Een plaatje plat op een tafel gelegd: links-boven van het plaatje komt in de achterste hoek, de bovenrand loopt langs x. `b` en `d` in voxels.
static func _plat(bron: Image, b: float, d: float) -> Art.Plaat:
	var img := Image.create_empty(int((b + d) * 2) + 4, int(b + d) + 4, false, Image.FORMAT_RGBA8)
	var x0 := int(d * 2) + 2
	for py in img.get_height():
		for px in img.get_width():
			var s := py - 1.0
			var q := (px - x0) / 2.0
			var x := (s + q) / 2.0
			var z := (s - q) / 2.0
			if x < 0.0 or z < 0.0 or x >= b or z >= d: continue
			var c := bron.get_pixel(clampi(int(x / b * bron.get_width()), 0, bron.get_width() - 1), clampi(int(z / d * bron.get_height()), 0, bron.get_height() - 1))
			if c.a > 0.0: img.set_pixel(px, py, c)
	return Art.Plaat.new(img, -x0, -1)

# ------------------------------------------------------------------ de windwijzer

const WH := 17                     ## zo hoog ligt de schijf
const WR := 30                     ## halve breedte van de schijf, in pixels

## De zuil onder de schijf, voor de schaduw en voor wat je niet in kunt lopen.
static func zuil(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 6.2, 1, MAHONIE[3])
	Vorm.cil(v, 0, 1, 0, 5.0, 1, MAHONIE[2])
	Vorm.cil(v, 0, 2, 0, 3.4, 3, MAHONIE[2], 2.4)
	Vorm.cil(v, 0, 5, 0, 1.9, 8, MAHONIE[2])
	Vorm.cil(v, 0, 9, 0, 2.5, 1, KOPER[2])
	Vorm.cil(v, 0, 13, 0, 2.6, 2, MAHONIE[2], 5.0)
	return v

## De windwijzer: een schijf met een windroos op een zuil, en een stang naar de vaan op het dak. De rode wijzer draait mee met de wind.
## beeld 0 tot 3: hij zwaait een beetje heen en weer. Met "hoek" (graden, 0 = op het scherm naar rechts) staat hij stil in een richting.
static func windwijzer(p := {}) -> Art.Plaat:
	var hoek := deg_to_rad(float(p["hoek"]) if p.has("hoek") else 205.0 + [0.0, 11.0, 2.0, -9.0][p.get("beeld", 0)])
	const HOOG := 210
	var img := Image.create_empty(WR * 2 + 8, HOOG + 30, false, Image.FORMAT_RGBA8)
	var m := Vector2(WR + 4, HOOG)
	var schijf := func(dy: float, rx: float, f: Callable) -> void:
		for y in range(-WR, WR + 1): for x in range(-WR - 2, WR + 3):
			var u := Vector2(x / rx, (y - dy) * 2.0 / rx)
			if u.length() <= 1.0:
				var k = f.call(u)
				if k != null: _zet(img, int(m.x) + x, int(m.y) + y, k)
	for i in 5: schijf.call(5.0 - i, WR, func(u: Vector2) -> Color: return KOPER[3] if u.x < 0.3 else KOPER[2])                # de dikke rand
	schijf.call(0.0, WR, func(u: Vector2) -> Color:
		var r := u.length()
		if r > 0.90: return KOPER[1] if u.x > -0.2 else KOPER[2]
		if r > 0.86: return KOPER[4]
		var a := fposmod(u.angle(), TAU)
		if r > 0.74: return INKT if fposmod(a, TAU / 32.0) < 0.05 + 0.05 * float(fposmod(a + 0.05, TAU / 8.0) < 0.12) else ROOM
		if r > 0.72: return Color("#B9B2AE")
		var s := a / (PI / 4.0)
		var d := (s - roundf(s)) * PI / 4.0
		var lang := 0.70 if roundi(s) % 2 == 0 else 0.48
		var keel := Vector2.from_angle(PI / 8.0) * 0.20
		if (keel - Vector2(lang, 0)).cross(Vector2.from_angle(absf(d)) * r - Vector2(lang, 0)) > 0.0: return (Color("#7F9DB0") if roundi(s) % 2 == 0 else Color("#D9A654")) if d > 0.0 else (INKT if roundi(s) % 2 == 0 else Color("#B58046"))
		return ROOM if r < 0.5 or Ruis.punt(int(u.x * 20.0), int(u.y * 20.0), 3) > 0.06 else Color("#EFE2C6"))
	# de stang naar het dak
	for y in range(0, int(m.y) - 1):
		_zet(img, int(m.x), y, KOPER[2])
		_zet(img, int(m.x) + 1, y, KOPER[1] if y % 23 else KOPER[3])
		_zet(img, int(m.x) - 1, y, KOPER[4])
	# de wijzer: een pijl met een staart
	var punt := func(r: float, opzij: float, hoogte := 3.0) -> Vector2:
		var v := Vector2.from_angle(hoek) * r + Vector2.from_angle(hoek + PI / 2.0) * opzij
		return m + Vector2(v.x * WR, v.y * WR / 2.0 - hoogte)
	for hg: float in [0.0, 3.0]:
		var k: Color = Color("#C9BBA8") if hg == 0.0 else Color("#C8504A")
		for i in 60:
			var t := i / 59.0
			for w in range(-4, 5):
				var b := 0.045
				if t > 0.72: b = 0.17 * (1.0 - t) / 0.28
				elif t < 0.16: b = 0.13
				elif t < 0.42: b = 0.04
				var q: Vector2 = punt.call(lerpf(-0.52, 0.70, t), b * w / 4.0, hg)
				_zet(img, roundi(q.x), roundi(q.y), k if hg == 0.0 or t > 0.16 else Color("#4B6A8E"))
				if hg > 0.0 and w < 0 and t > 0.72: _zet(img, roundi(q.x), roundi(q.y), Color("#E8837A"))
	for y in range(-3, 4): for x in range(-4, 5): if Vector2(x / 4.4, y / 2.6).length() < 1.0: _zet(img, int(m.x) + x, int(m.y) + y - 3, KOPER[0] if x > 0 and y < 0 else KOPER[2])
	return Markt.samen([[Art.bak(zuil()), Vector2i.ZERO], [Art.Plaat.new(img, -int(m.x), -int(m.y)), Vector2i(0, -WH * 2)]])

# ------------------------------------------------------------------ de barometer

## "Het glas", recht van voren, tegen het smalle schot in de hoek: een houten banjo met een thermometer en een grote wijzerplaat.
## stand: "mooi" (de wijzer bij de zon), "wissel" (bij de wolk) of "storm" (bij de regen). Er staan plaatjes op, geen woorden. Voetpunt: het midden van de wijzerplaat.
static func glas(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "wissel")
	const B := 36
	const H := 96
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	var m := Vector2(18, 70)
	for y in H:                                                             # de houten vorm
		for x in B:
			var d := Vector2(x + 0.5 - m.x, y + 0.5 - m.y)
			var in_: bool = d.length() < 17.2
			var half := 0.0
			if y < 62: half = 5.0 + 1.5 * sin(y * 0.11) + (2.2 if y in range(10, 14) else 0.0) - (maxf(0.0, 8.0 - y) * 0.7)
			if y > 84: half = maxf(0.0, (95.0 - y) * 0.6)
			if not in_ and absf(d.x) > half: continue
			var k: Color = MAHONIE[2] if d.x < 2.0 else MAHONIE[1]
			if (in_ and d.length() > 16.0) or (not in_ and absf(d.x) > half - 1.1): k = MAHONIE[4] if d.x < 0.0 else MAHONIE[3]
			elif Ruis.punt(x >> 1, y >> 3, 5) < 0.16: k = MAHONIE[3] if d.x < 2.0 else MAHONIE[2]
			_zet(img, x, y, k)
	# de thermometer
	_vlak(img, 15, 16, 6, 32, ROOM)
	_vlak(img, 15, 16, 1, 32, KOPER[2]); _vlak(img, 20, 16, 1, 32, KOPER[1])
	_vlak(img, 17, 19, 2, 26, Color("#D7DEE2"))
	_vlak(img, 17, {"mooi": 27, "wissel": 34, "storm": 38}[stand], 2, 20, Color("#D2564E"))
	_vlak(img, 16, 44, 4, 3, Color("#D2564E"))
	for y in range(20, 44, 3): _zet(img, 19, y, INKT)
	# de wijzerplaat
	for y in range(-15, 16): for x in range(-15, 16):
		var d := Vector2(x, y)
		var r := d.length()
		if r > 14.6: continue
		var k: Color = ROOM
		if r > 13.2: k = KOPER[1] if x - y > 0 else KOPER[3]
		elif r > 12.4: k = KOPER[4]
		else:
			var a := rad_to_deg(d.angle())                                   # -180 links, -90 boven, 0 rechts
			if r > 10.4 and a < 35.0 or r > 10.4 and a > 145.0: k = Color("#F2C46A") if a > -50.0 and a < 35.0 else (Color("#6C88A8") if a < -130.0 or a > 145.0 else Color("#C3CCD2"))
		_zet(img, int(m.x) + x, int(m.y) + y, k)
	# een buitje links, een wolk boven, een zon rechts
	for q: Array in [[-9, -3], [-8, -4], [-7, -4], [-6, -3], [-9, -2], [-8, -2], [-7, -2], [-6, -2], [-8, -3], [-7, -3]]: _zet(img, int(m.x) + q[0], int(m.y) + q[1], Color("#7D8FA8"))
	for q: Array in [[-9, 0], [-7, 1], [-8, 2]]: _zet(img, int(m.x) + q[0], int(m.y) + q[1], Color("#5F92BE"))
	for q: Array in [[-2, -8], [-1, -9], [0, -9], [1, -8], [-2, -7], [-1, -7], [0, -7], [1, -7], [-1, -8], [0, -8], [2, -7]]: _zet(img, int(m.x) + q[0], int(m.y) + q[1], Color("#AEB9C6"))
	for y in range(-5, 1): for x in range(5, 11): if Vector2(x - 7.5, y + 2.5).length() < 2.3: _zet(img, int(m.x) + x, int(m.y) + y, Color("#F0AE4E"))
	for q: Array in [[7, -6], [4, -3], [11, -3], [7, 1], [5, -5], [10, -5], [5, 0], [10, 0]]: _zet(img, int(m.x) + q[0], int(m.y) + q[1], Color("#F2C46A"))
	# de wijzer
	var a: float = {"storm": -158.0, "wissel": -90.0, "mooi": -22.0}[stand]
	var v := Vector2.from_angle(deg_to_rad(a))
	_lijn(img, m - v * 4.0, m + v * 10.0, INKT, 1)
	_lijn(img, m - v * 4.0 + Vector2(0, 1), m + v * 6.0 + Vector2(0, 1), INKT, 1)
	for y in range(-2, 3): for x in range(-2, 3): if Vector2(x, y).length() < 2.3: _zet(img, int(m.x) + x, int(m.y) + y, KOPER[1] if x > y else KOPER[3])
	for q: Array in [[18, 4], [17, 5], [18, 6]]: _zet(img, q[0], q[1], KOPER[1])
	_vlak(img, 16, 90, 4, 2, KOPER[2])
	return Art.Plaat.new(img, -18, -70)

# ------------------------------------------------------------------ boeken en kaart

static func _bladzijde(img: Image, x0: int, links: bool) -> void:
	const B := 30
	const H := 42
	_vlak(img, x0, 0, B, H, ROOM)
	for y in H: _zet(img, x0 + (B - 1 if links else 0), y, Color("#DCCBB0")); _zet(img, x0 + (B - 2 if links else 1), y, Color("#EEDFC6"))
	for i in 7:                                                            # een regel per dag: een plaatje, en streepjes
		var y := 3 + i * 5
		var soort := Ruis.heel(i, 1 if links else 2, 8) % 3
		if links and i < 5 or not links and i > 4: soort = 0
		if not links and i == 2: soort = 2
		match soort:
			0: _vlak(img, x0 + 4, y, 3, 3, Color("#F0B858"))                     # zon
			1: _vlak(img, x0 + 3, y + 1, 5, 2, Color("#AAB7C6")); _vlak(img, x0 + 4, y, 3, 1, Color("#AAB7C6"))
			2: _vlak(img, x0 + 3, y, 5, 1, Color("#7C90AC")); _zet(img, x0 + 4, y + 2, Color("#5F92BE")); _zet(img, x0 + 6, y + 2, Color("#5F92BE")); _zet(img, x0 + 5, y + 3, Color("#5F92BE"))
		var lang := 10 + Ruis.heel(i, 5 if links else 6, 3) % 8
		for x in lang: if x % 5 != 4: _zet(img, x0 + 10 + x, y + 1, Color("#8C8796"))
		if i % 2 == 0: for x in 6: _zet(img, x0 + 10 + x, y + 3, Color("#B9B2B4"))
	for x in B: if x > 1 and x < B - 2: _zet(img, x0 + x, 39, Color("#E3D4BC"))

## Het weerboek, open: elke regel een dag, met een zonnetje, een wolk of een bui. Voetpunt: de achterste hoek van het boek op het bureau.
static func boekopen(_p := {}) -> Art.Plaat:
	var v: Array = []
	Vorm.bx(v, 0, 0, 0, 18, 1, 13, RUG[1])
	Vorm.bx(v, 1, 1, 1, 16, 1, 11, WIT[2])
	var bron := Image.create_empty(60, 42, false, Image.FORMAT_RGBA8)
	_bladzijde(bron, 0, true)
	_bladzijde(bron, 30, false)
	for y in range(20, 42): _zet(bron, 41, y, Color("#C8504A")); _zet(bron, 42, y, Color("#B04444"))              # een lint
	return Markt.samen([[Art.bak(v), Vector2i.ZERO], [_plat(bron, 16.0, 11.0), Vector2i(0, 2 - 4)]])

## Hetzelfde boek, dicht: dik, groen, met gouden hoeken en een lint.
static func boekdicht(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 3, 0, 1, 11, 1, 13, RUG[1])
	Vorm.bx(v, 4, 1, 2, 10, 4, 11, Color("#EADCC2"))
	for y in range(1, 5): if y % 2: Vorm.bx(v, 4, y, 12, 10, 1, 1, Color("#D5C3A6"))
	Vorm.bx(v, 3, 1, 1, 1, 4, 13, RUG[2])
	Vorm.bx(v, 3, 5, 1, 11, 1, 13, RUG[0])
	for q: Array in [[3, 1], [12, 1], [3, 12], [12, 12]]: Vorm.bx(v, q[0], 5, q[1], 2, 1, 2, KOPER[1])
	Vorm.bx(v, 6, 5, 5, 5, 1, 5, KOPER[2])
	Vorm.bx(v, 7, 5, 6, 3, 1, 3, Color("#8FB6C4"))
	Vorm.bx(v, 9, 2, 13, 1, 3, 2, Color("#C8504A"))
	return v

const KAST := 8                    ## zo hoog is de lage kast onder de ramen
const LOS_BOEK := 5                ## het boek dat uit de rij kan schuiven (`boekje`: zolang het erin staat is dat leeg)

static func _rug(v: Array, x: int, z: int, hoog: int, rood: bool) -> void:
	var rij: Array = RUG if not rood else [Color("#C0705F"), Color("#A4594F"), Color("#864845")]
	Vorm.bx(v, x, KAST + 1, z, 7, hoog, 4, rij[1])
	Vorm.bx(v, x + 7, KAST + 1, z + 1, 1, hoog, 2, rij[0])                          # een bolle rug
	Vorm.bx(v, x, KAST + hoog, z + 1, 6, 1, 2, Color("#EADCC2"))
	for y: int in [3, hoog - 1]: Vorm.bx(v, x + 6, KAST + y, z, 1, 1, 4, KOPER[1]); Vorm.bx(v, x + 7, KAST + y, z + 1, 1, 1, 2, KOPER[1])
	Vorm.bx(v, x + 7, KAST + 6, z + 1, 1, 2, 2, ROOM)                                # een leeg etiket

## De rij dikke weerboeken, een voor elk jaar, boven op een lage kast onder de ramen. Eentje ontbreekt: dat ligt op het bureau. Voorkant naar +x, lang langs z.
static func boekenrij(p := {}) -> Array:
	var v: Array = []
	var lang: int = p.get("lang", 56)
	Vorm.bx(v, 0, 0, 0, 10, KAST, lang, MAHONIE[3])
	Vorm.bx(v, 0, KAST, -1, 11, 1, lang + 2, MAHONIE[1])
	for i in 4:                                                              # deurtjes met een knop
		Vorm.bx(v, 10, 1, 1 + i * 14, 1, KAST - 2, 12, MAHONIE[2])
		Vorm.bx(v, 11, 4, 2 + i * 14 + (9 if i % 2 == 0 else 0), 1, 1, 1, KOPER[1])
	for nr in 11:
		if nr == 8: continue                                                    # boek 8 is weg
		_rug(v, 1, 2 + nr * 4, 12 if nr % 4 != 2 else 11, nr % 5 == 3)
	return v

const MUIS := {"open": [".SS.....SS.", "SrrS...SrrS", "SrrSSSSSrrS", ".SssssssssS", ".SskksskksS", ".SskksskksS", ".SssssssssS", "..SwwprwwS.", "...SwwwwS.."],
	"dicht": [".SS.....SS.", "SrrS...SrrS", "SrrSSSSSrrS", ".SssssssssS", ".SssssssssS", ".SskksskksS", ".SssssssssS", "..SwwprwwS.", "...SwwwwS.."]}

## Een van de weerboeken schuift uit de rij. beeld 0 staat op zijn plek, 1 half, 2 helemaal, met een rood kaartje ertussen, 3 er zit een muis op, 4 ze knippert. Voetpunt: dat van de boekenrij.
static func boekje(p := {}) -> Art.Plaat:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var uit: int = [0, 3, 5, 3, 3][k]
	_rug(v, 1 + uit, 2 + LOS_BOEK * 4, 12, false)
	if k == 2: Vorm.bx(v, 3 + uit, KAST + 13, 3 + LOS_BOEK * 4, 3, 3, 1, Color("#C8504A"))
	var pl := Art.bak(v)
	if k < 3: return pl
	var m := Vector2i((5 + uit - 4 - LOS_BOEK * 4) * 2, 5 + uit + 4 + LOS_BOEK * 4 - 2 * (KAST + 13))
	var muis: Art.Plaat = Teken.vel(MUIS["open" if k == 3 else "dicht"], {"s": Color("#C9C0CC"), "S": Color("#8D8398"), "r": Color("#EDB5B8"), "k": INKT, "p": Color("#D77F8A"), "w": Color("#F3EEF2")})
	return Markt.samen([[pl, Vector2i.ZERO], [muis, m + Vector2i(0, 1)]])

const KB := 84
const KH := 60
## De kaart van de haven, zonder letters: de rivier die in zee loopt, de havenhoofden met de vuurtoren, de pont als een rode stippellijn, dieptes als stipjes. Voetpunt: de achterste hoek.
static func kaart(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(KB, KH, false, Image.FORMAT_RGBA8)
	for y in KH:
		for x in KB:
			var k: Color = ROOM
			if x in range(3, KB - 3) and y in range(3, KH - 3):
				var kust := 27.0 + sin(x * 0.13) * 3.5 + Ruis.vlek(x, 2.0, 11.0, 4) * 6.0                # zee boven, land onder
				var rivier := 46.0 + sin(y * 0.16) * 7.0
				var breed := 5.0 + maxf(0.0, 34.0 - y) * 0.7 - maxf(0.0, y - 44.0) * 0.12
				var water := minf(kust - y, 99.0)
				if absf(x - rivier) < breed: water = maxf(water, breed - absf(x - rivier))
				if water > 0.0: k = ZEE[0] if water < 2.5 else (ZEE[1] if water < 8.0 else ZEE[2])
				else: k = Color("#EBD9AE") if water > -2.2 else (Color("#DDCF9F") if Ruis.vlek(x, y, 9.0, 6) > 0.4 else Color("#CFC792"))
				if water > -1.0 and water <= 0.0: k = Color("#9A8468")
				if water > 9.0 and x % 7 == 3 and y % 6 == 2: k = Color("#5E8CA0")
			elif x in [1, KB - 2] or y in [1, KH - 2]: k = Color("#B9A58C") if (x + y) % 6 < 3 else ROOM
			_zet(img, x, y, k)
	for s: int in [-1, 1]:                                                    # de havenhoofden
		_lijn(img, Vector2(46 + s * 20, 26), Vector2(46 + s * 9, 13), Color("#7E7480"), 2)
	_vlak(img, 35, 10, 3, 3, Color("#C8504A")); _vlak(img, 54, 11, 3, 2, INKT)
	for q: Array in [[31, 40, 9, 4], [26, 46, 7, 5], [34, 48, 6, 4], [60, 42, 8, 4], [64, 50, 6, 3], [20, 39, 5, 4]]:          # blokjes huizen, met de gracht ertussen
		_vlak(img, q[0], q[1], q[2], q[3], Color("#B87868")); _vlak(img, q[0], q[1], q[2], 1, Color("#D39A84"))
	for x in range(38, 58, 3): _vlak(img, x, 36 + (x - 38) / 12, 2, 1, Color("#C8504A"))
	for q: Array in [[0, -6], [0, 6], [-6, 0], [6, 0]]: _lijn(img, Vector2(15, 14), Vector2(15 + q[0], 14 + q[1]), INKT)       # een windroosje
	for q: Array in [[-3, -3], [3, 3], [-3, 3], [3, -3]]: _lijn(img, Vector2(15, 14), Vector2(15 + q[0], 14 + q[1]), Color("#C79A54"))
	_vlak(img, 15, 6, 1, 3, Color("#C8504A"))
	for i in 40:                                                            # een kring van een theeglas
		var a := TAU * i / 40.0
		if i % 9 > 1: _zet(img, 70 + roundi(cos(a) * 6.0), 15 + roundi(sin(a) * 6.0), img.get_pixel(clampi(70 + roundi(cos(a) * 6.0), 0, KB - 1), 15 + roundi(sin(a) * 6.0)).lerp(Color("#A9774E"), 0.35))
	for x: int in [KB / 3, KB * 2 / 3]: for y in KH: _zet(img, x, y, img.get_pixel(x, y).darkened(0.07)); _zet(img, x + 1, y, img.get_pixel(x + 1, y).lightened(0.25))      # de vouwen
	return _plat(img, 23.0, 16.0)

static func kaartentafel(_p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, 0, 13, 0, 27, 1, 20, MAHONIE[1])
	Vorm.bx(v, 1, 11, 1, 25, 2, 18, MAHONIE[2])
	for x in range(2, 25, 8): Vorm.bx(v, x, 11, 19, 6, 2, 1, MAHONIE[1]); Vorm.bx(v, x + 2, 11, 20, 2, 1, 1, KOPER[1])
	for x: int in [1, 24]: for z: int in [1, 17]: Vorm.bx(v, x, 0, z, 2, 11, 2, MAHONIE[3])
	Vorm.bx(v, 2, 3, 2, 23, 1, 16, MAHONIE[3])
	for i in 4: Vorm.bx(v, 4, 4 + int(i > 2) * 3, 4 + (i % 3) * 4, 19, 3, 3, [ROOM, WIT[2], Color("#DDE6E4"), ROOM][i])            # opgerolde kaarten eronder
	return v

# ------------------------------------------------------------------ het bureau en wat erop staat

## Het bureau onder de rechterramen, langs x. Laden met knoppen aan de voorkant.
static func bureau(p := {}) -> Array:
	var v: Array = []
	var b: int = p.get("breed", 52)
	Vorm.bx(v, 0, 12, 0, b, 1, 14, MAHONIE[1])
	Vorm.bx(v, 0, 11, 13, b, 1, 1, MAHONIE[3])
	for x: int in [0, b - 15]:
		Vorm.bx(v, x + 1, 0, 1, 13, 11, 12, MAHONIE[3])
		for y: int in [1, 5, 9]:
			Vorm.bx(v, x + 2, y, 13, 11, 3 if y < 9 else 2, 1, MAHONIE[2])
			Vorm.bx(v, x + 6, y + 1, 14, 3, 1, 1, KOPER[1])
	Vorm.bx(v, 15, 4, 1, b - 30, 7, 1, MAHONIE[4])
	return v

## De bureaulamp: koper met een kap van groen glas. stand: "aan" of "uit"; aan hoort er een warme schijn bij, half doorzichtig.
static func lamp(p := {}) -> Art.Plaat:
	var aan: bool = p.get("stand", "aan") == "aan"
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.6, 1, KOPER[2])
	Vorm.bx(v, 0, 1, 0, 1, 9, 1, KOPER[2])
	for z in range(-5, 6):
		for x in range(-2, 4):
			var y := 12 - absi(x * 2 - 1) / 2
			Vorm.bx(v, x, y, z, 1, 1, 1, (Color("#8FD0A8") if aan else Color("#6FA48F")) if absi(z) < 5 else KOPER[2])
			if x in [-2, 3]: Vorm.bx(v, x, y - 1, z, 1, 1, 1, (Color("#B9E6BE") if aan else Color("#4F8375")) if absi(z) < 5 else KOPER[2])
	if aan: for z in range(-4, 5): for x in range(-1, 3): Vorm.bx(v, x, 9, z, 1, 1, 1, Palet.LICHT)
	var pl := Art.bak(v)
	if not aan or not p.get("gloed", true): return pl
	var img := Image.create_empty(132, 84, false, Image.FORMAT_RGBA8)
	for y in 84: for x in 132:
		var t := 1.0 - Vector2((x - 66) / 66.0, (y - 42) / 42.0).length()
		if t > 0.0:
			var trap := minf(4.0, floorf(t * 5.0 + ((x + y) % 2) * 0.5))
			if trap > 0.0: img.set_pixel(x, y, Color(Color("#FFDF96"), [0.0, 0.07, 0.13, 0.19, 0.26][int(trap)]))
	return Markt.samen([[Art.Plaat.new(img, -66, -38), Vector2i.ZERO], [pl, Vector2i.ZERO]])

## De barograaf: een trommel met papier, en een pen aan een arm die er een rode lijn op trekt. beeld 0 tot 3: de trommel draait.
static func barograaf(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.bx(v, 0, 0, 0, 17, 2, 9, MAHONIE[2])
	Vorm.bx(v, 0, 1, 0, 17, 1, 9, MAHONIE[1])
	Vorm.cil(v, 4, 2, 4, 3.9, 1, KOPER[2])
	for y in range(3, 11): Vorm.cil(v, 4, y, 4, 3.6, 1, ROOM if y != 6 else Color("#EBDDC4"))
	Vorm.cil(v, 4, 11, 4, 3.9, 1, KOPER[1])
	Vorm.cil(v, 4, 12, 4, 0.8, 2, KOPER[2])
	for q in v:                                                              # de lijn: de luchtdruk van deze week
		var x: int = q["x"]
		var z: int = q["z"]
		if x > 8 or Vector2(x - 4, z - 4).length() < 2.9 or q["y"] < 3 or q["y"] > 10: continue
		if q["y"] == 6 + [0, 1, 2, 2, 1, 0, -1, -1][posmod(x - z + k * 2, 8)]: q["k"] = Color("#C8504A")
	for y in range(2, 9): Vorm.cil(v, 13, y, 4, 2.3 if y % 2 else 1.8, 1, KOPER[1] if y % 2 else KOPER[3])           # de doosjes die krimpen en uitzetten
	Vorm.tak(v, Vector3(13, 10, 5), Vector3(8, 7, 6), 0.0, INKT)
	Vorm.bx(v, 13, 9, 4, 1, 2, 1, INKT)
	return v

## Een regenmeter: een glazen buis met een trechter. Met `vol` voxels water erin.
static func regenmeter(p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.2, 1, KOPER[2])
	Vorm.cil(v, 0, 1, 0, 1.2, 9, Color("#DCEBEC"))
	Vorm.cil(v, 0, 1, 0, 1.2, p.get("vol", 4), Color("#7FB2C6"))
	Vorm.cil(v, 0, 10, 0, 1.4, 3, KOPER[1], 2.8)
	return v

static func plant(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 2.4, 4, Color("#C9835F"), 3.0)
	for q: Array in [[-4, 9, 1], [4, 10, -1], [0, 12, 3], [2, 11, 4], [-2, 12, -2], [5, 7, 3], [-3, 7, 4]]: Vorm.tak(v, Vector3(0, 4, 0), Vector3(q[0], q[1], q[2]), 0.5, Color("#7FA873") if int(q[0]) % 2 else Color("#5E8B66"))
	return v

static func hek(_p := {}) -> Array:
	var v: Array = []
	for x in range(0, 23): Vorm.bx(v, x, 11, 0, 1, 1, 1, KOPER[1])
	for x in range(0, 23, 11): Vorm.bx(v, x, 0, 0, 1, 11, 1, KOPER[2])
	for z in range(0, 17): Vorm.bx(v, 22, 11, z, 1, 1, 1, KOPER[1])
	Vorm.bx(v, 22, 0, 16, 1, 12, 1, KOPER[2]); Vorm.bx(v, 22, 0, 8, 1, 11, 1, KOPER[2])
	for x in range(0, 22, 11): Vorm.bx(v, x, 6, 0, 11, 1, 1, KOPER[3])
	return v

## De weerballon, rood met wit, met een kastje aan een touwtje. Hij hangt tegen het plafond. Voetpunt: het midden van de bal.
static func weerballon(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(44, 84, false, Image.FORMAT_RGBA8)
	var m := Vector2(22, 21)
	for y in 44: for x in 44:
		var d := Vector2(x + 0.5 - m.x, y + 0.5 - m.y)
		var r := Vector2(d.x / 19.5, d.y / 20.0).length()
		if r > 1.0: continue
		var baan := int(floorf(asin(clampf(d.x / (19.5 * sqrt(maxf(0.02, 1.0 - pow(d.y / 20.0, 2.0)))), -1.0, 1.0)) / 0.56 + 10.0))
		var licht := (d.x * 0.6 - d.y) / 20.0
		var k: Color = [Color("#F6ECDC"), Color("#D2665C")][baan % 2]
		if licht < -0.35: k = k.darkened(0.16)
		elif licht > 0.62: k = k.lightened(0.28)
		if r > 0.95: k = k.darkened(0.34)
		if Vector2(d.x - 7.0, d.y + 9.0).length() < 2.6: k = Color("#FFFDF6")
		_zet(img, x, y, k)
	_vlak(img, 20, 40, 5, 3, Color("#A64E4A"))
	for y in range(43, 68): _zet(img, 22 + int(y / 8 % 2), y, Color("#8A7F7C"))
	_vlak(img, 16, 68, 13, 10, WIT[1]); _vlak(img, 16, 68, 4, 10, WIT[3]); _vlak(img, 16, 77, 13, 1, WIT[4]); _vlak(img, 16, 68, 13, 1, WIT[0])
	_vlak(img, 22, 71, 4, 4, Color("#6C88A8")); _zet(img, 24, 72, Color("#DCEBEC"))
	_vlak(img, 28, 70, 4, 1, KOPER[2])
	return Art.Plaat.new(img, -22, -21)
