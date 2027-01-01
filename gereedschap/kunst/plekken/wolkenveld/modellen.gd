# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar het weer gemaakt wordt: de rol regenboog, de gieter voor de regen, de kist met onweer, het bed van de zon, de ladder tegen de maan, en het gat waar je het dorp door ziet.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const Vel := preload("res://plekken/onderwater/vel.gd")
const Wolk := preload("res://plekken/wolkenveld/wolk.gd")
const Beesten := preload("res://plekken/wolkenveld/beesten.gd")
const OOG := Color("#5F3B38")

static var HOUT: Array = K.rij(["#FFE9C4", "#F0CFA0", "#D9AE7E", "#BA8C66", "#967058", "#735A54"])
const BOOG := [Color("#F58C86"), Color("#FBB27C"), Color("#FDDD88"), Color("#A9DBA0"), Color("#8FCBEA"), Color("#9DA9E4"), Color("#CBA6E0")]

static func tabel() -> Dictionary:
	return {"toren": Wolk.toren, "kussen": Wolk.kussen, "regenboog": regenboog, "klos": klos, "ladder_": ladder_, "maan_": maan_, "gieter_": gieter_, "kist_": kist_, "zon_": zon_, "gat_": gat_, "ganzen": ganzen, "wolkenschaap": wolkenschaap, "niets": niets}

static func niets(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)
static func _vlak(_x: int, _y: int) -> float: return 0.0

# ------------------------------------------------------------------ de regenboog

const MIDDEN := Vector2(146, 204)
const STRAAL := 132.0
const BAND := 3.6

## De regenboog, in pixels van het beeld (voetpunt linksboven). `heel`: false = nog niet af, de banen houden halverwege op, elk ergens anders. `beeld` 0/1: een glans die verspringt.
static func regenboog(p := {}) -> Art.Plaat:
	var heel: bool = p.get("heel", false)
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 210, false, Image.FORMAT_RGBA8)
	for y in 210:
		for x in 270:
			var d := Vector2(x + 0.5, y + 0.5) - MIDDEN
			var i := floori((STRAAL - d.length()) / BAND)
			if i < 0 or i > 6 or d.y > 4.0 or (d.x > 0.0 and y > 150): continue
			var a := atan2(-d.y, -d.x)                         # 0 = links op de grond, PI = rechts
			var eind: float = 4.0 if heel else 1.52 + [0.10, 0.28, 0.02, 0.20, 0.36, 0.08, 0.24][i]
			if a > eind: continue
			if not heel and a > eind - 0.05 and (x + y) % 2: continue
			var c: Color = BOOG[i]
			var rest := (STRAAL - d.length()) / BAND - i
			if rest < 0.30: c = c.lerp(Color.WHITE, 0.30)
			elif rest > 0.80 and (x + y) % 2: c = c.lerp(BOOG[mini(6, i + 1)], 0.5)
			var glans := fposmod(a * 3.0 + i * 0.13 + k * 0.5, 1.0)
			if glans < 0.10: c = c.lerp(Color.WHITE, 0.35)
			var weg := 1.0 if a < 2.3 else clampf(1.0 - (a - 2.3) / 0.9, 0.35, 1.0)        # in de verte wordt hij ijler
			if d.x > 0.0 and y > 138 and (x + y) % 2: continue
			img.set_pixel(x, y, Color(c, 0.88 if weg > 0.8 else 0.72 if weg > 0.55 else 0.55))
	return Art.Plaat.new(img, 0, 0)

## De klos waar de regenboog op zit: zeven banen garen tussen twee houten schijven. `beeld` 0..3: hij draait.
static func klos(p := {}) -> Art.Plaat:
	var v := Vel.new(64, 74)
	var k: int = p.get("beeld", 0)
	var o := Vector2(32, 64)
	v.ov(o.x, o.y - 2, 24, 9.5, HOUT, 4)
	v.ov(o.x, o.y - 5, 24, 9.5, HOUT, 2)
	for i in 7:
		var y := o.y - 9.0 - (6 - i) * 3.6
		var r: Array = K.rij([BOOG[i].lerp(Color.WHITE, 0.45), BOOG[i], BOOG[i].darkened(0.16), BOOG[i].darkened(0.32).lerp(Color("#7C78B8"), 0.3)])
		v._vorm(Rect2(o.x - 18, y - 7, 36, 14), func(q: Vector2) -> bool:
			var d := Vector2((q.x - o.x) / 17.0, (q.y - y) / 6.4)
			return d.length() < 1.0 or (absf(d.x) < 1.0 and q.y > y and q.y < y + 3.6), r, func(x: int, yy: int) -> int:
				var u := (x + 0.5 - o.x) / 17.0
				var draad := posmod(yy + int(u * u * 4.0), 2)
				return clampi(roundi(3.4 - u * 3.0 + draad * 0.8 + (1.2 if posmod(x + k * 5 + i * 3, 20) < 2 else 0.0)), 0, 9), {"kant": false, "lijn": false})
	v.ov(o.x, o.y - 42, 23, 9.0, HOUT, 4)
	v.ov(o.x, o.y - 45, 23, 9.0, HOUT, 1)
	v.ov(o.x, o.y - 45, 6.0, 2.6, HOUT, 8, {"kant": false})
	for i in 4:                                                   # nerven op de schijf: daaraan zie je dat hij draait
		var a := TAU * (i / 4.0 + k / 16.0)
		v.st([[o.x + cos(a) * 9.0, o.y - 45 + sin(a) * 3.6], [o.x + cos(a) * 18.0, o.y - 45 + sin(a) * 7.0]], 1.0, HOUT, 4, {"kant": false, "lijn": false})
	v.omlijn(8)
	return v.plaat(Vector2i(o), _vlak)

# ------------------------------------------------------------------ de ladder en de maan

const LADDER_ONDER := Vector2(98, 222)
const LADDER_BOVEN := Vector2(133, 44)

## De ladder leunt tegen de maan. In pixels van het beeld (voetpunt linksboven).
static func ladder_(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 240)
	var a := LADDER_ONDER
	var b := LADDER_BOVEN
	var d := (b - a).normalized()
	for s: float in [-1.0, 1.0]: v.st([[a.x + s * 8.6, a.y + s * 1.5], [b.x + s * 5.0, b.y + s * 0.5]], 3.2, HOUT, 3 if s < 0.0 else 1)
	var n := 17
	for i in n:
		var t := (i + 0.6) / n
		t = 1.0 - pow(1.0 - t, 1.12)
		var m := a.lerp(b, t)
		var w := lerpf(8.6, 5.0, t)
		v.st([[m.x - w, m.y - 1.0], [m.x + w, m.y + 1.0]], 2.4 if t < 0.5 else 1.8, HOUT, 1)
	v.omlijn(8)
	return v.plaat(Vector2i(0, 0), _vlak)

## De maan van vanochtend: bleek en dun, en een beetje scheef van de ladder. `doet`: slaapt, kijkt.
static func maan_(p := {}) -> Art.Plaat:
	var v := Vel.new(60, 60)
	var rij: Array = K.rij(["#FFFFFF", "#FFFBEA", "#FFF0D2", "#F0DCCB", "#D9C6CF", "#BDB2D2"])
	var o := Vector2(30, 30)
	for y in 60: for x in 60:
		var q := Vector2(x + 0.5, y + 0.5) - o
		if q.length() > 19.0 or (q - Vector2(10.5, -7.5)).length() < 16.0: continue
		var t := 2.2 + (q.length() / 19.0 - 0.75) * 6.0 * (1.0 if q.x < 0.0 else 0.4) + (1.6 if (q - Vector2(10.5, -7.5)).length() < 17.6 else 0.0)
		for k: Array in [[-10.0, 6.0, 2.6], [-3.0, 14.0, 2.0], [-13.0, -3.0, 1.8]]: if (q - Vector2(k[0], k[1])).length() < k[2]: t += 2.0
		v.zet(x, y, rij, clampi(roundi(t), 0, 9))
	# een slapend oog en een mondje op de binnenkant
	var oog := Color("#8D7F9E")
	if p.get("doet", "slaapt") == "slaapt": for q: Vector2i in [Vector2i(22, 33), Vector2i(23, 34), Vector2i(24, 34), Vector2i(25, 33)]: v.kleur(q.x, q.y, oog)
	else: for y in 4: for x in 3: v.kleur(23 + x, 31 + y, oog if not (x == 2 and y == 0) else Color.WHITE)
	for q: Vector2i in [Vector2i(27, 40), Vector2i(28, 41), Vector2i(29, 41), Vector2i(30, 40)]: v.kleur(q.x, q.y, oog)
	v.omlijn(6)
	return v.plaat(Vector2i(o), _vlak)

# ------------------------------------------------------------------ de gieter en het gat

static func gieter_(p := {}) -> Art.Plaat:
	var b = Beesten.new()
	b.naam = "gieter"
	var giet: bool = p.get("beeld", 0) > 0
	var pl: Art.Plaat = b.plaat("giet" if giet else "staat", 0)
	if not giet: return pl
	# de druppels vallen uit de broes, het gat in
	var img := Image.create_empty(90, 80, false, Image.FORMAT_RGBA8)
	for i in 34:
		var x := 12.0 + Ruis.punt(i, 1, 4) * 26.0
		var t := fposmod(Ruis.punt(i, 2, 4) + p.get("beeld", 1) * 0.33, 1.0)
		var y := 16.0 + t * 30.0
		for j in 5: K.meng(img, int(x - j * 0.3), int(y - j), Color("#6FB4E0") if j < 3 else Color("#BFE4F6"), 0.95)
	return K.stapel([pl, K.plaat(img, 57, 14)])

## Het gat in de wolken. Heel diep beneden ligt het dorp aan de rivier.
static func gat_(_p := {}) -> Art.Plaat:
	const RX := 48.0
	const RY := 24.0
	var v := Vel.new(132, 80)
	var o := Vector2(66, 40)
	var rand := func(h: float) -> float: return 1.0 + (Ruis.vlek(h * 3.0 + 9.0, 2.0, 1.0, 6) - 0.5) * 0.14
	for y in 80:
		for x in 132:
			var q := Vector2((x + 0.5 - o.x) / RX, (y + 0.5 - o.y) / RY)
			var r: float = rand.call(q.angle())
			if q.length() > r: continue
			# de dikte van de wolk: een wand aan de achterkant, naar beneden toe steeds blauwer
			var wand := Vector2(q.x * 1.02, (y + 0.5 - o.y - 12.0) / RY).length() - r
			if wand > -0.02 and q.y < 0.35:
				v.zet(x, y, Wolk.WIT, clampi(roundi(8.2 - wand * 6.5 + (Ruis.vlek(x, y * 1.5, 8.0, 4) - 0.5) * 2.0 - q.x * 0.9), 3, 9))
				continue
			v.kleur(x, y, _dorp(x + 0.5 - o.x, y + 0.5 - o.y, x, y))
	for i in 30:                                          # de dikke rand, van achter naar voren
		var h := -PI * 0.5 + PI * ((i + 1) / 2) / 15.0 * (1.0 if i % 2 else -1.0)
		var r: float = rand.call(h)
		var m := o + Vector2(cos(h) * RX * r, sin(h) * RY * r)
		var s := 5.0 + 3.0 * Ruis.punt(i, 3, 8) + (1.6 if sin(h) > 0.2 else 0.0)
		Wolk.bollen(v, [[m.x, m.y - (2.5 if sin(h) < 0.0 else -2.0), s]], {"toon": 2.6})
	return v.plaat(Vector2i(o), _vlak)

## Het land van heel hoog: velden, een rivier die slingert, huisjes met rode daken, een kerkje en bomen.
static func _dorp(x: float, y: float, px: int, py: int) -> Color:
	var cel := Vector2(x / 23.0 + y * 0.03 + 0.2, y / 12.0 - x * 0.02 + 0.35)
	var nr := Ruis.heel(floori(cel.x), floori(cel.y), 7)
	var k: Color = [Palet.GRAS[2], Palet.GRAS[3], Palet.WEI[1], Palet.GRAS[1], Palet.WEI[2], Palet.GEEL[1]][nr % 6]
	if fposmod(cel.x, 1.0) < 0.05 or fposmod(cel.y, 1.0) < 0.09: k = Palet.GRAS[5]
	elif nr % 3 == 0 and py % 3 == 0: k = k.darkened(0.07)
	var beek := 5.0 + 7.5 * sin(x * 0.075 + 2.2) + x * 0.06
	if absf(y - beek) < 2.6: k = Palet.WATER[3] if y - beek < 1.2 else Palet.WATER[1]
	elif absf(y - beek) < 3.6: k = Palet.ZAND[1]
	for b: Array in [[-31, 10], [-27, 13], [-16, 14], [24, 13], [29, 11], [33, 2], [17, -6], [-30, -2], [1, 17], [6, 16]]:
		var q := Vector2(x - b[0], y - b[1])
		if q.length() < 2.3: k = Palet.LOOF[5] if q.x - q.y < 0.0 else Palet.LOOF[3]
	for h: Array in [[-6, -5, 0], [5, -7, 1], [14, 1, 0], [-15, 1, 2], [-2, 5, 0], [20, 7, 0], [-20, 7, 1]]:
		var q := Vector2(x - h[0], y - h[1])
		if absf(q.x) < 3.6 and q.y > -2.6 and q.y < 1.0: k = ([Palet.DAKPAN[3], Palet.BLAUW[3], Palet.HERFST[4]] if q.y > -0.9 else [Palet.DAKPAN[1], Palet.BLAUW[1], Palet.HERFST[2]])[h[2]]
		elif absf(q.x) < 3.0 and q.y >= 1.0 and q.y < 2.8: k = Palet.PLEISTER[0] if q.x > -1.0 else Palet.PLEISTER[3]
	k = k.lerp(Color("#BFE1F2"), 0.20)
	if Ruis.wolk(px, py * 2.4, 24.0, 15) > 0.74: k = k.lerp(Color.WHITE, 0.55)       # een sliert wolk eronder, zo hoog zit je
	return k

# ------------------------------------------------------------------ het onweer

## De kist met onweer: blauw hout met ijzer eromheen, een rond deksel, en een gele schicht op de voorkant. `stand`: dicht, kier, open. Gebouwd zoals de schatkist van plekken/onderwater.
static func kist_(p := {}) -> Art.Plaat:
	var st: String = p.get("stand", "dicht")
	var hout := [Color("#8F93C8"), Color("#747AB4"), Color("#5E659E"), Color("#4A5086")]
	var ijzer := [Color("#EEF0F8"), Color("#C6CCE0"), Color("#9AA3C2"), Color("#747DA2")]
	const HX := 7.0
	const HZ := 10.0
	const BAK := 9.0
	var los := {}
	var zet := func(q: Vector3, k: Color) -> void: los[Vector3i(roundi(q.x), roundi(q.y), roundi(q.z))] = k
	var band := func(z: float) -> bool: return absf(absf(z) - 6.0) < 0.8
	for xi in range(-14, 15):
		for zi in range(-20, 21):
			for yi in range(0, 19):
				var q := Vector3(xi, yi, zi) * 0.5
				if not (absf(q.x) > HX - 1.2 or absf(q.z) > HZ - 1.2 or q.y < 1.0): continue
				var k: Color = hout[1 if fposmod(q.y, 3.0) > 0.8 else 3]
				if band.call(q.z) or (absf(q.x) > HX - 0.8 and absf(q.z) > HZ - 0.8) or q.y > BAK - 1.0 or q.y < 1.0: k = ijzer[2 if q.y < 1.0 else 1]
				zet.call(q, k)
	var op: float = deg_to_rad({"dicht": 0.0, "kier": 18.0, "open": 104.0}[st])
	var spil := Vector2(-HX, BAK)
	for zi in range(-20, 21):
		var z := zi * 0.5
		for g in range(0, 49):
			for r2 in range(0, 15):
				if r2 < 12 and absf(z) < HZ - 0.8: continue                # van binnen hol
				var a := PI * g / 48.0
				var r := r2 * 0.5
				var s := Vector2(cos(a) * r, BAK + 0.6 + sin(a) * r * 0.74)
				var k: Color = hout[3 if g % 12 < 2 else 0 if g < 30 else 1]
				if band.call(z) or (r2 == 14 and absf(z) > HZ - 0.8): k = ijzer[1]
				if r2 < 13 and absf(z) < HZ - 0.8: k = hout[3]
				elif r2 < 13: k = hout[1]
				if st != "dicht": s = (s - spil).rotated(op) + spil
				zet.call(Vector3(s.x, s.y, z), k)
	# de schicht op de voorkant, op een rond ijzeren schild
	for y in range(1, 10): for z in range(-4, 5): if Vector2(z, y - 5).length() < 4.4: zet.call(Vector3(HX + 1, y, z), ijzer[1] if Vector2(z, y - 5).length() > 3.4 else hout[3])
	for q: Array in [[1, 8], [0, 8], [1, 7], [0, 7], [2, 6], [1, 6], [0, 6], [-1, 6], [-2, 5], [-1, 5], [0, 5], [1, 5], [0, 4], [-1, 4], [0, 3], [-1, 3], [-1, 2]]: zet.call(Vector3(HX + 2, q[1], -q[0]), Palet.GEEL[1] if q[0] > 0 else Palet.GEEL[2])
	var v: Array = []
	for i: Vector3i in los: v.append({"x": i.x, "y": i.y, "z": i.z, "k": los[i]})
	var pl := Art.bak(v)
	if st == "dicht": return pl
	var t := Vel.new(110, 110)
	var o := Vector2(55, 92)
	var bui: Array = K.rij(["#E6E6F6", "#BFC1E2", "#9497C8", "#6F73AC", "#555A92", "#43477A"])
	var geel: Array = K.rij(["#FFFBD6", "#FFEB9C", "#FFD25E", "#F0AC48"])
	if st == "kier":
		t.vh([[o.x - 5, o.y - 16], [o.x + 31, o.y - 34], [o.x + 31, o.y - 29], [o.x - 5, o.y - 11]], geel, 1, {"lijn": false})
		return K.stapel([pl, t.plaat(Vector2i(o), _vlak)])
	# open: er komt een klein onweersbuitje uit, met drie schichten
	for q: Array in [[[4, -40], [-4, -26], [3, -26], [-4, -10]], [[20, -46], [14, -34], [20, -34], [15, -20]], [[-10, -44], [-18, -32], [-11, -31], [-18, -18]]]:
		t.st(q.map(func(a: Array) -> Array: return [o.x + a[0] + 4, o.y + a[1]]), 3.4, geel, 1, {})
	var l: Array = []
	for q: Array in [[-16, -52, 10], [0, -62, 13], [16, -60, 12], [27, -50, 9], [-6, -48, 11], [10, -48, 12]]: l.append([o.x + q[0] + 2, o.y + q[1], q[2]])
	Wolk.bollen(t, l, {"rij": bui, "toon": 4.4})
	t.omlijn(7)
	for q: Vector2i in [Vector2i(-2, -52), Vector2i(12, -54)]:                 # het buitje kijkt boos, maar het is nog klein
		for a in 3: for b in 3: t.kleur(int(o.x) + q.x + a, int(o.y) + q.y + b, Color("#FFF6D0") if b > 0 or a == (2 if q.x < 0 else 0) else Color("#43477A"))
		t.kleur(int(o.x) + q.x + 1, int(o.y) + q.y + 2, Color("#3C3F6C"))
	t.st([[o.x + 4, o.y - 46], [o.x + 7, o.y - 47.5], [o.x + 10, o.y - 46.5]], 1.2, bui, 9, {"lijn": false})
	return K.stapel([pl, t.plaat(Vector2i(o), _vlak)])

# ------------------------------------------------------------------ de zon

const R := 31.0

## De zon in zijn bed van wolk. Dezelfde zon als op het erf (plekken/erf/modellen.gd). `doet`: slaapt, ademt, wakker, knipoog.
static func zon_(p := {}) -> Art.Plaat:
	var doet: String = p.get("doet", "slaapt")
	var wakker := doet in ["wakker", "knipoog"]
	const B := 150
	var o := Vector2(75, 78)
	var m := o + Vector2(0, {"slaapt": 3.0, "ademt": 1.0, "wakker": -14.0, "knipoog": -14.0}[doet])
	var img := Image.create_empty(B, B, false, Image.FORMAT_RGBA8)
	for y in B:
		for x in B:
			var s := Vector2(x + 0.5, y + 0.5) - m
			var d := s.length()
			var c := Color(0, 0, 0, 0)
			if d < (62.0 if wakker else 52.0): c = Color(Color("#FFE0A6"), 0.14)
			if d < (53.0 if wakker else 43.0): c = Color(Color("#FFE4AE"), 0.26)
			if wakker and d < 45.0: c = Color(Color("#FFE9B8"), 0.42)
			# stralen: wakker zijn ze lang, in zijn slaap zijn het stompjes
			var h := fposmod(s.angle() + PI / 2.0, TAU) / TAU * 14.0
			var af := absf(h - roundf(h)) / 14.0 * TAU * d
			var lang: float = R + ((15.0 if int(roundf(h)) % 2 == 0 else 10.0) if wakker else 5.0)
			if d > R + 1.5 and d < lang:
				var br := 4.4 * (1.0 - (d - R - 1.5) / (lang - R)) + 1.0
				if af < br: c = Color("#FFCF6A") if af < br - 1.3 else Color("#EBA24F")
			if d < R + 1.2: c = Color("#DE8F47")
			if d < R:
				var licht := (s - Vector2(8.0, -9.0)).length() / R
				c = Color("#FFF0B0") if licht < 0.52 else (Color("#FFE38C") if licht < 0.92 else (Color("#FFD36E") if licht < 1.22 else Color("#F8BE5C")))
				var q := Vector2(absf(s.x) - 11.0, s.y + 3.0)
				var dicht := not wakker or (doet == "knipoog" and s.x > 0.0)
				if dicht:
					var boog := q.length()
					if boog < 5.4 and boog > 3.6 and (q.y > 0.4 if not wakker else q.y < 0.4): c = OOG
				else:
					if Vector2(q.x / 3.4, q.y / 4.8).length() < 1.0: c = OOG
					if Vector2(s.x - (11.0 * signf(s.x) + 1.2), s.y + 5.0).length() < 1.5: c = Color.WHITE
				if Vector2((absf(s.x) - 18.5) / 4.8, (s.y - 6.0) / 3.1).length() < 1.0: c = Color("#FFAE86")
				var mond := Vector2(s.x, s.y - 5.0)
				if wakker:
					if mond.y > 0.0 and mond.length() < 9.4: c = Color("#9A4A44") if mond.y > 1.6 and mond.length() < 8.0 else Color("#6E3A3A")
					if mond.y > 4.4 and mond.length() < 8.0: c = Color("#F08E86")
				elif Vector2(mond.x / 3.2, (mond.y - 4.0) / 2.6).length() < 1.0: c = Color("#9A4A44")       # hij slaapt met zijn mond open
			if c.a > 0.0: img.set_pixel(x, y, c)
	# het bed: een kussen achter hem heb je al in de wolken; de deken ligt ervoor
	var v := Vel.new(B, B)
	var l: Array = []
	var laag := 9.0 if wakker else 0.0
	for q: Array in [[-38, 24, 13], [-24, 21, 13], [-8, 19, 13], [9, 19, 13], [25, 21, 13], [39, 25, 12], [-46, 34, 12], [-30, 34, 15], [-12, 33, 16], [8, 33, 16], [27, 34, 15], [44, 35, 12]]: l.append([o.x + q[0], o.y + q[1] + laag, q[2]])
	Wolk.bollen(v, l, {"toon": 2.5, "voet": o.y + 44.0, "hoogte": 22.0})
	v.omlijn(6)
	return K.stapel([K.plaat(img, int(o.x), int(o.y) + 42), v.plaat(Vector2i(int(o.x), int(o.y) + 42), _vlak)])

## Ganzen die heel ver weg voorbij vliegen, in een V.
static func ganzen(p := {}) -> Art.Plaat:
	var img := Image.create_empty(80, 40, false, Image.FORMAT_RGBA8)
	var k: int = p.get("beeld", 0)
	for i in 7:
		var q := Vector2i(12 + absi(i - 3) * 9, 20 + (i - 3) * 4)
		var s: int = [-2, 0, 1, 0][(k + absi(i - 3)) % 4]
		for x in range(-2, 4): K.meng(img, q.x - x, q.y, Color("#7F82B4"))
		for j in range(1, 4): K.meng(img, q.x + j - 1, q.y + roundi(s * j / 2.0), Color("#9C9ECB"))
	return K.plaat(img, 40, 20)

## Het geheim van het veld: een schaap dat precies op een kussen van wolk lijkt. `doet`: slaapt, kijkt, blaat.
static func wolkenschaap(p := {}) -> Art.Plaat:
	var doet: String = p.get("doet", "slaapt")
	var v := Vel.new(96, 66)
	var o := Vector2(48, 52)
	var l: Array = []
	for q: Array in [[-20, -20, 12], [-4, -26, 13], [13, -22, 12], [-27, -9, 12], [-10, -12, 14], [8, -11, 14], [24, -10, 11], [-18, -2, 9], [0, -1, 10], [16, -2, 9]]: l.append([o.x + q[0], o.y + q[1], q[2]])
	Wolk.bollen(v, l, {"toon": 2.5, "voet": o.y + 3.0, "hoogte": 22.0})
	v.omlijn(6)
	var kop: Array = K.rij(["#C9BBD0", "#A596B4", "#83769A", "#675C80", "#4F466A"])
	var h := 0.0 if doet == "slaapt" else -7.0
	var g := o + Vector2(21, -9 + h)
	for s: float in [-1.0, 1.0]: v.ovs(g.x + s * 9.5, g.y - 2.5, 4.6, 2.3, s * (26.0 if doet == "slaapt" else 4.0), kop, 4)
	v.ov(g.x, g.y, 7.6, 8.8, kop, 3, {"bol": true})
	Wolk.bollen(v, [[g.x - 4, g.y - 8, 5.0], [g.x + 3, g.y - 9, 5.4], [g.x, g.y - 6.0, 4.4]], {"toon": 2.2})
	for s: int in [-1, 1]:
		if doet == "slaapt": for q: Vector2i in [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0)]: v.kleur(int(g.x) + s * 3 + q.x, int(g.y) + q.y, Color("#F2E6F0"))
		else:
			for a in 3: for b2 in 3: v.kleur(int(g.x) + s * 3 - 1 + a, int(g.y) - 2 + b2, Color("#FFF6E6"))
			v.kleur(int(g.x) + s * 3, int(g.y) - 1, Color("#3F3855"))
			v.kleur(int(g.x) + s * 3, int(g.y), Color("#3F3855"))
	if doet == "blaat": v.ov(g.x, g.y + 5.5, 2.6, 2.2, K.rij(["#E79AA4", "#B5606F"]), 4, {"lijn": false})
	else: for q: Vector2i in [Vector2i(-1, 4), Vector2i(0, 5), Vector2i(1, 4)]: v.kleur(int(g.x) + q.x, int(g.y) + q.y, Color("#F0B9C0"))
	return v.plaat(Vector2i(o), _vlak)
