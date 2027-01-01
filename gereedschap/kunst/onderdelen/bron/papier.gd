# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er op het papier zelf staat (Bron): briefhoofden, stempels en sporen, zonder letters. Doorzichtig, om op een vel te leggen; (0, 0) = het midden, tenzij er iets anders staat.
##   kop_luifel (hotel, goud)  kop_werf (de scheepswerf)  kop_vis (het etiket van de viskist)  kop_friet (de folder)  behang (een tegel van 32 x 32, naadloos: de brief van weduwe Wulp)
##   stempel_stadhuis, stempel_tram (verbleekt) en stempel_tram_licht (tegen het licht: dan zie je het wel)   krabbel_zeehond krabbel_reiger krabbel_meeuw (handtekeningen)
##   knipsel_oud (*Roeiboot op drift*, vijftig jaar oud en vergeeld: een prentje van een lege roeiboot, en daaronder plaats voor de tekst, zie KNIPSEL)   touw_knopen (een eind touw met twee knopen)
##   inktpoot (drie groene streepjes, van dichtbij) en inktpoot_klein   natte_poot   koffiekring   vlek
const B := preload("res://onderdelen/bron/basis.gd")
const T7 := preload("res://onderdelen/tas7.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const BAYER := [0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5]
const GOUD := ["#FBD673", "#EDB952", "#D0964A", "#A97648"]
const BLAUW := ["#8FB0DC", "#6A92C8", "#4F78B0", "#3B5E93"]
const GROEN := ["#7FC08D", "#58A273", "#3E8560", "#2D684D"]

static func _uit(rij: Array, toon: float, x: int, y: int) -> Color:
	var d: float = (BAYER[posmod(y, 4) * 4 + posmod(x, 4)] + 0.5) / 16.0
	return Color(rij[clampi(floori(toon + d), 0, rij.size() - 1)])

static func _leeg(b: int, h: int) -> Image: return Image.create_empty(b, h, false, Image.FORMAT_RGBA8)
static func _midden(img: Image) -> Art.Plaat:
	var u := img.get_used_rect()
	return Art.Plaat.new(img.get_region(u), u.position.x - img.get_width() / 2, u.position.y - img.get_height() / 2)

## De luifel van het hotel in goud, met twee krullen ernaast.
static func kop_luifel() -> Art.Plaat:
	var img := _leeg(112, 30)
	for y in range(4, 24): for x in range(34, 78):
		var q := x - 56.0
		var half := 12.0 + (y - 4) * 0.62
		if y < 18 and absf(q) < half:
			var baan := posmod(floori(q / half * 4.5 + 9.0), 2)
			img.set_pixel(x, y, _uit(GOUD, 0.4 + baan * 1.3 + (1.2 if absf(q) > half - 1.0 or y == 4 else 0.0), x, y))
		elif y >= 17 and y < 18.0 + 4.5 * sqrt(maxf(0.0, 1.0 - pow((fposmod(q + 21.0, 6.0) - 3.0) / 3.0, 2))) and absf(q) < 21.0: img.set_pixel(x, y, _uit(GOUD, 1.6, x, y))
	for s: float in [-1.0, 1.0]:                                          # de krullen: een lijn die naar buiten loopt en zich oprolt
		for i in 130:
			var t := i / 129.0
			var p := Vector2(25.0 + t * 30.0, 14.0 + 3.0 * sin(t * 6.0)) if t < 0.55 else Vector2(41.5, 12.0) + Vector2.from_angle(1.2 - (t - 0.55) * 20.0) * (5.6 - (t - 0.55) * 11.0)
			for d in 2 if t > 0.12 and t < 0.66 else 1: img.set_pixel(56 + roundi(s * p.x), roundi(p.y) + d, _uit(GOUD, 1.0 + t, roundi(p.x), roundi(p.y)))
	for x in range(8, 104): img.set_pixel(x, 27, Color(GOUD[1 if x % 9 != 0 else 2]))
	return _midden(img)

static func _gestempeld(img: Image, x: int, y: int, rij: Array, slijt: float, zaad: int) -> void:
	if Ruis.vlek(x * 0.22, y * 0.22, 1.6, zaad) < slijt or Ruis.punt(x, y, zaad) < slijt * 0.25: return
	img.set_pixel(x, y, _uit(rij, 1.4 + (Ruis.vlek(x * 0.14, y * 0.14, 2.0, zaad + 3) - 0.5) * 2.2, x, y))

## Het stempel van het stadhuis: een reiger op een been, in een dubbele ring, een beetje scheef.
static func stempel_stadhuis() -> Art.Plaat:
	var img := _leeg(50, 50)
	var reiger := [".....bbb....", "...bbbbbb...", "bbbbb.bb....", "b...bbb.....", ".....bb.....", "....bb......", "....bb......", "....bbb.....", "...bbbbb....", "..bbbbbbb...", "..bbbbbbbb..", "..bbbbbbbbb.", "...bbbbbb.bb", "....bbbb...b", ".....bb.....", ".....bb.....", ".....bb.....", ".....bb.....", ".....bb.....", "....bbbb...."]
	for y in 50: for x in 50:
		var q := (Vector2(x + 0.5, y + 0.5) - Vector2(25, 25)).rotated(0.16)
		var l := q.length()
		var aan := absf(l - 21.5) < 1.3 or absf(l - 17.0) < 0.6
		if l > 18.2 and l < 20.0 and fposmod(q.angle() * 24.0 / TAU, 1.0) < 0.45: aan = true                   # streepjes waar de letters zouden staan
		var u := floori(q.x * 0.92 + 6.0)
		var w := floori(q.y * 0.80 + 10.5)
		if u >= 0 and w >= 0 and w < reiger.size() and u < 12 and reiger[w][u] == "b" and l < 16.0: aan = true
		if aan: _gestempeld(img, x, y, BLAUW, 0.17, 14)
	return _midden(img)

## Het stempel op het tramkaartje: een datum die je niet meer ziet. licht = tegen de lamp gehouden.
static func stempel_tram(licht: bool) -> Art.Plaat:
	var img := _leeg(58, 30)
	for y in 30: for x in 58:
		var q := (Vector2(x + 0.5, y + 0.5) - Vector2(29, 15)).rotated(-0.10)
		var aan := (absf(absf(q.x) - 25.0) < 0.9 and absf(q.y) < 10.5) or (absf(absf(q.y) - 10.0) < 0.9 and absf(q.x) < 25.5) or (absf(q.y) < 1.4 and absf(q.x) < 20.0 and fposmod(q.x + 30.0, 9.0) < 7.0) or (absf(absf(q.y) - 5.5) < 0.7 and absf(q.x) < 14.0)
		if not aan: continue
		if licht: _gestempeld(img, x, y, ["#A9769C", "#8E5C86", "#744772"], 0.10, 21)
		elif Ruis.vlek(x * 0.20, y * 0.20, 1.6, 21) > 0.66: img.set_pixel(x, y, Color("#D9C6CC"))
	return _midden(img)

static func _krabbel(punten: Array, k: String, zaad: int, b := 84, h := 30) -> Art.Plaat:
	var img := _leeg(b, h)
	var c := Curve2D.new()
	c.bake_interval = 0.7
	for i in punten.size():
		var p := Vector2(punten[i][0], punten[i][1])
		var v := Vector2(punten[maxi(0, i - 1)][0], punten[maxi(0, i - 1)][1])
		var n := Vector2(punten[mini(punten.size() - 1, i + 1)][0], punten[mini(punten.size() - 1, i + 1)][1])
		c.add_point(p, (v - n) / 5.0, (n - v) / 5.0)
	var l := c.get_baked_points()
	for i in l.size():
		var dik := 1 + int(Ruis.vlek(i * 0.012, zaad, 1.0, 3) > 0.52)
		for d in dik: img.set_pixel(clampi(roundi(l[i].x), 0, b - 1), clampi(roundi(l[i].y) + d, 0, h - 1), Color(k))
	return _midden(img)

static func kop_vis() -> Art.Plaat:
	var img := _leeg(60, 28)
	for y in 28: for x in 60:
		var q := Vector2(x - 27.5, y - 13.5)
		var lijf := pow(q.x / 20.0, 2) + pow(q.y / 8.6, 2) < 1.0
		var staart := q.x > 15.0 and q.x < 28.0 and absf(q.y) < (q.x - 13.0) * 0.72 and not (q.x > 23.0 and absf(q.y) < (q.x - 23.0) * 1.3)
		if not (lijf or staart): continue
		if q.distance_to(Vector2(-13, -2)) < 1.8: continue
		if absf(Vector2(q.x + 8.0, q.y).length() - 6.5) < 0.6 and q.x > -6.0: continue
		if lijf and q.x > -1.0 and posmod(x + y * 2, 7) == 0 and q.x < 13.0: continue
		_gestempeld(img, x, y, BLAUW, 0.08, 5)
	return _midden(img)

static func kop_friet() -> Art.Plaat:
	B.stoffen()
	var v := T7.Vat.new()
	v.maat = 1.05
	v.draai(Vector3.ZERO, [[0, 0.1], [3.8, 0.0], [5.6, 6.6], [6.0, 7.0], [5.2, 7.2], [0, 6.2]], "wit", "bak", {"rond": 0.2, "kl": func(q: Vector3, _n: Vector3) -> Variant: return ["monster_d", 3] if posmod(floori(atan2(q.z, q.x) * 3.2 + 30), 2) == 0 else 0})
	for i in 15:
		var a := i * 2.4
		var r := 0.9 + 0.27 * i
		v.staf(Vector3(cos(a) * r * 0.8, 5.4, sin(a) * r * 0.8), Vector3(cos(a) * r * 1.3, 11.0 + 2.2 * Ruis.punt(i, 3, 2), sin(a) * r * 1.3), 1.1, 1.0, "monster", "f%d" % i, {"toon": [0, -1, 1][i % 3]})
	for s: float in [-1.0, 1.0]:                                          # twee ogen op steeltjes: het is eng bedoeld
		v.staf(Vector3(0, 9, 0) + B.RECHTS * 2.0 * s, Vector3(0, 15.6, 0) + B.RECHTS * 3.4 * s + B.VOOR * 2.0, 0.7, 0.7, "monster", "steel%d" % int(s))
		v.bol(Vector3(0, 17.2, 0) + B.RECHTS * 3.4 * s + B.VOOR * 2.4, Vector3(2.5, 2.5, 2.5), "wit", "oog%d" % int(s))
		v.stempel(Vector3(0, 17.2, 0) + B.RECHTS * 3.2 * s + B.VOOR * 5.0, ["xx", "xx"], {"x": Color("#3F3843")}, {"diep": 4.0})
	return v.klaar()

static func kop_werf() -> Art.Plaat:
	var img := _leeg(70, 34)
	for y in 34: for x in 70:
		var q := Vector2(x - 35.0, y - 17.0)
		var romp := q.y > -3.0 and q.y < 7.0 and absf(q.x) < 20.0 - maxf(0.0, q.y) * 1.0 + (3.0 if q.y < 0.0 else 0.0)
		var helling := absf(q.y - 11.0 + q.x * 0.10) < 1.1 and absf(q.x) < 30.0
		var stut := (absf(absf(q.x) - 13.0) < 1.1) and q.y > 7.0 and q.y < 12.0
		var mast := absf(q.x + 2.0) < 1.0 and q.y > -15.0 and q.y < -3.0
		var hamer := Vector2(q.x - 10.0, q.y + 10.0).rotated(0.7)
		if romp and absf(q.y - 1.0) < 0.6: continue
		if romp or helling or stut or mast or (absf(hamer.x) < 0.9 and absf(hamer.y) < 5.5) or (absf(hamer.y + 5.0) < 1.7 and absf(hamer.x) < 3.6): _gestempeld(img, x, y, ["#8E7A72", "#6F5C58", "#564648"], 0.16, 9)
	return _midden(img)

## Behang: takjes met een blauw bloemetje, sluit aan alle kanten op zichzelf aan.
static func behang() -> Art.Plaat:
	var img := _leeg(32, 32)
	for y in 32: for x in 32: img.set_pixel(x, y, Color("#F4EAD6") if posmod(x, 16) > 1 else Color("#EFE2CB"))
	for m: Vector2i in [Vector2i(8, 8), Vector2i(24, 24)]:
		for t in 11: img.set_pixel(posmod(m.x - 4 + t, 32), posmod(m.y + 5 - t + int(sin(t * 0.8) * 1.4), 32), Color("#B9C5A6"))
		for q: Vector2i in [Vector2i(-3, 1), Vector2i(-2, 1), Vector2i(-2, 2), Vector2i(2, 2), Vector2i(3, 1), Vector2i(3, 2)]: img.set_pixel(posmod(m.x + q.x, 32), posmod(m.y + q.y, 32), Color("#C9D3B6"))
		for q: Vector2i in [Vector2i(5, -6), Vector2i(4, -5), Vector2i(6, -5), Vector2i(5, -4)]: img.set_pixel(posmod(m.x + q.x, 32), posmod(m.y + q.y, 32), Color("#A9BEDB"))
		img.set_pixel(posmod(m.x + 5, 32), posmod(m.y - 5, 32), Color("#F0CF86"))
	return Art.Plaat.new(img, 0, 0)

## Drie streepjes van een poot, in groene inkt: van dichtbij, en klein voor op een krant of een sport van de ladder.
static func inktpoot(groot: bool) -> Art.Plaat:
	var n := 46 if groot else 13
	var s := n / 46.0
	var img := _leeg(n, n)
	for y in n: for x in n:
		var q := (Vector2(x + 0.5, y + 0.5) - Vector2(n, n) * 0.5) / s
		for i in 3:
			var a := (i - 1) * 0.52
			var r := (q - Vector2(0, 15.0)).rotated(-a)
			var lang := 30.0 if i == 1 else 25.0
			if r.y > -lang and r.y < -5.0:
				var w := 2.9 * sin(clampf((-r.y - 3.0) / (lang - 3.0), 0.0, 1.0) * PI * 0.86 + 0.34)
				if absf(r.x) < maxf(w, 0.7 if not groot else 0.4): _gestempeld(img, x, y, GROEN, 0.24 if groot else 0.0, 17)
	return _midden(img)

static func natte_poot() -> Art.Plaat:
	var img := _leeg(40, 40)
	for y in 40: for x in 40:
		var q := Vector2(x - 19.5, y - 19.5)
		var aan := Vector2(q.x / 8.6, (q.y - 6.0) / 7.0).length() < 1.0
		for i in 4: if Vector2((q.x - (i - 1.5) * 7.0) / 3.1, (q.y + 6.5 - absf(i - 1.5) * 2.6) / 4.2).length() < 1.0: aan = true
		if aan: img.set_pixel(x, y, Color(0.45, 0.50, 0.60, 0.34) if Ruis.vlek(x * 0.3, y * 0.3, 1.6, 6) > 0.34 else Color(0.45, 0.50, 0.60, 0.20))
	return _midden(img)

static func koffiekring() -> Art.Plaat:
	var img := _leeg(48, 48)
	for y in 48: for x in 48:
		var q := Vector2(x - 23.5, y - 23.5)
		var r := 19.0 + 0.9 * sin(q.angle() * 3.0)
		var d := absf(q.length() - r)
		if d < 1.5 and Ruis.vlek(x * 0.16, y * 0.16, 2.0, 12) > 0.30: img.set_pixel(x, y, Color(0.58, 0.40, 0.28, 0.42 if d < 0.8 else 0.24))
	return _midden(img)

# ------------------------------------------------------------------ vijftig jaar oud

const OUD := ["#F6E7BE", "#EEDAA8", "#E0C78E", "#CBAC74", "#A98A5E"]
const DRUK := ["#8A7560", "#6E5B4C", "#54453D"]
## Waar de tekst past op knipsel_oud: [x, y, breed, hoog] vanaf het midden. Boven het prentje is er een strook voor de kop.
const KNIPSEL := {"kop": [-84, -74, 168, 22], "tekst": [-84, 4, 168, 66]}

## Een knipsel van vijftig jaar geleden: verkleurd, met een vouw, scheef uitgeknipt, en een prentje van een lege roeiboot die wegdrijft.
static func knipsel_oud() -> Art.Plaat:
	var img := _leeg(200, 170)
	for y in 170: for x in 200:
		var q := Vector2(x - 99.5, y - 84.5)
		var rand := minf(92.0 - absf(q.x) + q.y * 0.02 + 1.6 * (Ruis.vlek(y * 0.16, 3.0, 1.4, 4) - 0.5), 78.0 - absf(q.y) - q.x * 0.018 + 1.4 * (Ruis.vlek(x * 0.14, 7.0, 1.4, 6) - 0.5))
		if rand < 0.0: continue
		var t := 0.9 + (Ruis.vlek(x * 0.06, y * 0.06, 2.4, 11) - 0.5) * 1.3 + clampf(1.0 - rand / 16.0, 0.0, 1.0) * 1.3
		if absf(q.x + 4.0) < 0.8 or absf(q.y - 20.0) < 0.8: t += 0.9                          # de vouwen
		if rand < 1.2: t = 3.6
		img.set_pixel(x, y, _uit(OUD, t, x, y))
		# het prentje: water, een lege boot, een stuk brug
		var b := Vector2(q.x, q.y + 26.0)
		if absf(b.x) < 60.0 and absf(b.y) < 23.0:
			var kader := absf(b.x) > 58.6 or absf(b.y) > 21.6
			var z := (b - Vector2(10.0, 4.0)).rotated(0.10)
			var romp := z.y > -2.0 - pow(absf(z.x) / 24.0, 2) * 5.0 and z.y < 7.0 - pow(absf(z.x) / 24.0, 2) * 4.0 and absf(z.x) < 23.0 - maxf(0.0, z.y) * 0.8
			var binnen := z.y > -2.0 - pow(absf(z.x) / 24.0, 2) * 5.0 and z.y < 0.6 and absf(z.x) < 18.0
			var toon := -1.0
			if kader: toon = 1.8
			elif romp: toon = 1.9 if binnen else (0.3 if posmod(int(z.y), 3) != 0 else 1.3)
			elif b.x < -30.0 and b.y < -4.0 and b.y > -4.0 - 12.0 * sqrt(maxf(0.0, 1.0 - pow((b.x + 62.0) / 32.0, 2))): toon = 0.4 if posmod(x + y, 6) != 0 else 1.5
			elif b.y > -2.0 and (fposmod(b.y + 1.4 * sin(b.x * 0.16 + b.y), 5.0) < 1.0) and Ruis.punt(x / 7, y, 9) > 0.3: toon = 0.9
			elif b.y < -6.0 and posmod(x + y * 2, 9) == 0 and Ruis.punt(x / 5, y / 4, 3) > 0.5: toon = 0.2
			if z.x > -34.0 and z.x < -20.0 and absf(z.y + 3.0 - sin(z.x * 0.5) * 2.0) < 0.7: toon = 1.6     # het touw dat los hangt
			if toon >= 0.0: img.set_pixel(x, y, _uit(DRUK, toon, x, y))
	return _midden(img)

static func touw_knopen() -> Art.Plaat:
	B.stoffen()
	var v := T7.Vat.new()
	v.maat = 0.86
	v.draad([B.RECHTS * -13.0 + Vector3(0, 0.7, 0) + B.VOOR * 2.0, B.RECHTS * -8.0 + Vector3(0, 0.7, 0) - B.VOOR * 1.6, B.RECHTS * -4.0 + Vector3(0, 1.0, 0), Vector3(0, 0.8, 0) + B.VOOR * 1.4, B.RECHTS * 4.0 + Vector3(0, 1.0, 0), B.RECHTS * 8.6 + Vector3(0, 0.7, 0) - B.VOOR * 2.0, B.RECHTS * 13.0 + Vector3(0, 0.7, 0) + B.VOOR * 1.0], 0.85, "touw", "touw", {"kl": func(q: Vector3, _n: Vector3) -> Variant: return -1 if fposmod(q.dot(B.RECHTS) * 1.3 + q.y * 2.0 + 40.0, 1.4) < 0.5 else 0})
	for s: float in [-1.0, 1.0]:
		var m := B.RECHTS * 4.0 * s + Vector3(0, 1.3, 0)
		v.ring(m, 1.35, 0.85, "touw", "knoop%d" % int(s), {"hoek": Vector3(0.5, 0, 0.5 * s)})
		v.ring(m + Vector3(0, 0.6, 0), 1.1, 0.8, "touw", "knoop%d" % int(s), {"hoek": Vector3(-0.7, 0.4, -0.4 * s)})
	return B.op_grond(v.klaar(), -1.0, 0.6, 26.0, 4.0)

# ------------------------------------------------------------------ de ladder onder de lantaarn, en de bakjes

## De ladder tegen de lantaarn; n = 1: hij is een stukje verschoven, en dan zie je de onderste sport: drie groene streepjes.
static func ladder(n: int) -> Art.Plaat:
	var v := T7.Vat.new()
	v.maat = 0.88
	var o := B.RECHTS * (2.2 if n == 1 else 0.0)
	var van := o + B.VOOR * 4.0
	var naar := B.RECHTS * 1.0 + Vector3(0, 33.0, 0) - B.VOOR * 4.6
	for s: float in [-1.0, 1.0]: v.staf(van + B.RECHTS * 3.3 * s, naar + B.RECHTS * 2.7 * s, 0.75, 0.7, "hout", "boom%d" % int(s))
	for i in 9:
		var p := van.lerp(naar, (i + 0.7) / 9.4)
		v.staf(p - B.RECHTS * 3.1, p + B.RECHTS * 3.1, 0.6, 0.6, "hout", "sport%d" % i, {"toon": 1})
		if i == 0: for k in 3: v.stempel(p + B.RECHTS * (k - 1) * 1.1 + B.VOOR * 0.6, ["g", "g"], {"g": Color("#3E8560")}, {"diep": 3.0})
	return B.op_grond(v.klaar(), 1.0, 2.0, 11.0, 4.0)

## Een bakje van hout met een raampje erboven (*waar*, *niet waar*, *waar geworden*). Het raampje is open: daar zie je de plek. Het bordje onderaan is leeg.
static func bakje(k: String) -> Art.Plaat:
	var img := _leeg(86, 84)
	var HOUT := ["#E2C094", "#C99A6B", "#A67B56", "#7A5B45", "#5A4240"]
	for y in 84: for x in 86:
		var q := Vector2i(x, y)
		var raam := Rect2i(12, 7, 62, 34)
		if raam.has_point(q): continue
		var k2: Variant = null
		if y < 46 and x >= 7 and x < 79 and y >= 2: k2 = _uit(HOUT, 1.0 + (1.3 if x in [7, 78] or y in [2, 45] or raam.grow(1).has_point(q) else 0.0) + (0.5 if x < 12 else 0.0), x, y)
		elif y >= 46 and y < 82 and x >= 2 and x < 84:
			if y < 56: k2 = _uit(HOUT, 3.6 - (y - 46) * 0.06 + (0.8 if x in [2, 83] else 0.0), x, y)                       # de binnenkant
			else:
				k2 = _uit(HOUT, 0.9 + (1.5 if x in [2, 83] or y == 81 else 0.0) - (0.7 if y == 56 else 0.0) + (Ruis.vlek(x * 0.1, y * 0.8, 2.6, 7) - 0.5) * 0.9, x, y)
				if x > 14 and x < 72 and y > 61 and y < 77: k2 = Color(k) if x in [15, 71] or y in [62, 76] else Color("#FBF3DF")
		if k2 != null: img.set_pixel(x, y, k2)
	return _midden(img)

static func dingen() -> Dictionary:
	return {"kop_luifel": kop_luifel, "kop_werf": kop_werf, "kop_vis": kop_vis, "kop_friet": kop_friet, "behang": behang, "stempel_stadhuis": stempel_stadhuis, "stempel_tram": stempel_tram.bind(false), "stempel_tram_licht": stempel_tram.bind(true),
		"krabbel_zeehond": _krabbel.bind([[6, 20], [12, 8], [20, 8], [10, 22], [24, 20], [30, 14], [34, 20], [40, 13], [44, 20], [52, 9], [56, 21], [64, 15], [72, 18], [80, 12]], "#5C6FA0", 2),
		"krabbel_reiger": _krabbel.bind([[5, 24], [10, 4], [18, 5], [17, 13], [9, 14], [22, 24], [28, 16], [32, 22], [36, 15], [38, 22], [42, 8], [44, 22], [50, 17], [78, 17], [40, 27], [12, 27]], "#3F4C7A", 5),
		"krabbel_meeuw": _krabbel.bind([[4, 24], [8, 6], [14, 20], [20, 5], [24, 23], [30, 16], [36, 20], [42, 15], [60, 21], [52, 24], [30, 25]], "#5A4A50", 8),
		"knipsel_oud": knipsel_oud, "touw_knopen": touw_knopen, "inktpoot": inktpoot.bind(true), "inktpoot_klein": inktpoot.bind(false), "natte_poot": natte_poot, "koffiekring": koffiekring,
		"ladder#0": ladder.bind(0), "ladder#1": ladder.bind(1), "bakje_groen": bakje.bind("#5E9769"), "bakje_rood": bakje.bind("#C4615C"), "bakje_geel": bakje.bind("#D69C48")}
