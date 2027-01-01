# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De eigen modellen van de woonwagen, in blokjes. De wagen staat met zijn lange kant langs z: die kant (+x) vangt het licht. Zijn voorste hoek onderaan is (0, 0, 0); hij loopt naar x -WB en z -WL.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

const WB := 24                  ## breed
const WL := 50                  ## lang
const V := 11                   ## de vloer
const D := 37                   ## de onderkant van het dak
const DEUR := [-33, -23]
const RAAM := [-17, -7, 19, 29] ## z van, z tot, y van, y tot
const GROEN := [Color("#9CCB9E"), Color("#7DB58A"), Color("#63A07B"), Color("#4D876C"), Color("#3E6F5D")]
const CREME := Color("#FBEFD6")
const CREME2 := Color("#E9D5B4")

static func tabel() -> Dictionary:
	return {"wagen": wagen, "trap": trap, "luik": luik, "rook": rook, "was": was, "vuur": vuur, "muziekdoos": muziekdoos, "wiel": wiel, "huisje": huisje, "emmer_": emmer, "stoeltje": stoeltje, "blaadje": blaadje}

static func _hoog(x: float) -> int:                      # de onderkant van het dak boven x
	return D + roundi(10.0 * sqrt(maxf(0.0, 1.0 - pow((x + WB / 2.0 + 0.5) / (WB / 2.0 + 2.6), 2.0))))

static func _plank(a: int, y: int) -> Color:              # de groene planken, rechtop
	var k: Color = GROEN[1 if Ruis.heel(floori(a / 4.0), 1, 3) % 3 else 2]
	if posmod(a, 4) == 0: k = GROEN[3]
	elif Ruis.punt(a, y / 5, 4) < 0.10: k = GROEN[2]
	return k

static func wagen(p := {}) -> Array:
	var v: Array = []
	var licht: bool = p.get("avond", false)
	# onderstel
	Vorm.bx(v, -WB + 2, V - 2, -WL + 1, WB - 3, 2, WL - 2, Palet.HOUT[5])
	for z: int in [-WL + 9, -9]: Vorm.bx(v, -WB + 1, V - 4, z - 1, WB, 2, 3, Palet.HOUT[4])
	# de wanden: de lange kant en de voorkant; de rest zie je niet
	for z in range(-WL, 0):
		for y in range(V, D + 1):
			var k := _plank(z + 200, y)
			if y == V or y == V + 1 or y >= D - 1 or z == -1 or z == -WL: k = CREME
			elif y == V + 8 or y == V + 9: k = Palet.ROOD[2] if posmod(z, 4) < 2 else Palet.GEEL[2]
			v.append({"x": -1, "y": y, "z": z, "k": k})
	for x in range(-WB, 0):
		for y in range(V, _hoog(x)):
			var k := _plank(x + 200, y)
			if y <= V + 1 or x == -WB or x == -1 or y >= _hoog(x) - 2: k = CREME
			elif y == V + 8 or y == V + 9: k = Palet.ROOD[2] if posmod(x, 4) < 2 else Palet.GEEL[2]
			v.append({"x": x, "y": y, "z": -1, "k": k})
	# het rozetraam in de voorkant
	var mx := -WB / 2.0 - 0.5
	for x in range(-WB, 0):
		for y in range(V, D + 8):
			var af := Vector2(x - mx, y - 31.0).length()
			if af < 6.2: v.append({"x": x, "y": y, "z": 0, "k": CREME if af > 4.6 or absf(x - mx) < 0.6 or y == 31 else (Palet.LICHT_D if licht else Palet.BLAUW[1])})
	# het dak: een boog van lichte planken, met blaadjes erop
	for x in range(-WB - 2, 2):
		for z in range(-WL - 3, 3):
			var h := _hoog(x)
			var k: Color = Palet.ZAND[1] if posmod(z, 7) else Palet.ZAND[3]
			if z <= -WL - 2 or z >= 1: k = Palet.ROOD[2]
			elif Ruis.punt(x / 2, z / 2, 8) < 0.045: k = Palet.HERFST[2 + Ruis.heel(x, z, 3) % 2]
			for j in 2: v.append({"x": x, "y": h + j, "z": z, "k": k})
			if x == 1 or x == -WB - 2: v.append({"x": x, "y": h - 1, "z": z, "k": Palet.ROOD[2] if posmod(z, 4) < 2 else Palet.GEEL[2]})
			if x == 1 and posmod(z, 4) < 2: v.append({"x": x, "y": h - 2, "z": z, "k": Palet.ROOD[2]})
	# lampjes langs de dakrand
	for i in 8: Vorm.bx(v, 1, D - 5, -WL + 3 + i * 6, 1, 2, 2, Palet.LICHT if licht else [Palet.GEEL[1], Palet.ROOD[1], Palet.BLAUW[1]][i % 3])
	# de deur, met een ruitje
	Vorm.bx(v, 0, V + 1, DEUR[0] - 1, 1, 23, DEUR[1] - DEUR[0] + 2, CREME)
	Vorm.bx(v, 1, V + 1, DEUR[0], 1, 21, DEUR[1] - DEUR[0], Palet.ROOD[2])
	for z in range(DEUR[0], DEUR[1]): if posmod(z, 3) == 0: Vorm.bx(v, 1, V + 1, z, 1, 21, 1, Palet.ROOD[3])
	Vorm.bx(v, 2, V + 12, DEUR[0] + 2, 1, 7, 6, CREME)
	Vorm.bx(v, 2, V + 13, DEUR[0] + 3, 1, 5, 4, Palet.LICHT_D if licht else Palet.BLAUW[1])
	Vorm.bx(v, 2, V + 9, DEUR[1] - 2, 1, 2, 1, Palet.GEEL[2])
	# een klein raam achteraan, met een bloembak
	Vorm.bx(v, 0, 19, -WL + 4, 1, 11, 10, CREME)
	Vorm.bx(v, 1, 20, -WL + 5, 1, 9, 8, Palet.LICHT_D if licht else Palet.BLAUW[1])
	Vorm.bx(v, 1, 24, -WL + 5, 1, 1, 8, CREME)
	Vorm.bx(v, 1, 20, -WL + 8, 1, 9, 1, CREME)
	Vorm.bx(v, 1, 16, -WL + 4, 3, 3, 10, Palet.HOUT[3])
	for i in 10: Vorm.bx(v, 1 + i % 3, 19 + i % 2, -WL + 4 + i, 1, 2, 1, [Palet.ROZE[2], Palet.GEEL[2], Palet.LOOF[3], Palet.ROOD[1], Palet.LOOF[2]][i % 5])
	# de schoorsteen
	Vorm.cil(v, -WB + 6, D + 7, -WL + 14, 1.8, 12, Palet.GROT[2])
	Vorm.cil(v, -WB + 6, D + 18, -WL + 14, 2.8, 2, Palet.GROT[3])
	# waar het wiel hoort staat de wagen op een paar houtblokken
	Vorm.bx(v, -4, 0, -13, 6, 3, 8, Palet.HOUT[3])
	Vorm.bx(v, -3, 3, -12, 5, 2, 6, Palet.HOUT[2])
	Vorm.bx(v, -4, 5, -12, 5, 2, 6, Palet.HOUT[3])
	# het wiel dat er nog wel aan zit
	for q in _wiel(): v.append({"x": 1 + int(q["z"]), "y": int(q["y"]) + 9, "z": -WL + 9 + int(q["x"]), "k": q["k"]})
	return v

## Een houten wiel, recht van voren in x en y, met zijn midden op (0, 0, 0).
static func _wiel() -> Array:
	var v: Array = []
	for x in range(-9, 10):
		for y in range(-9, 10):
			var r := Vector2(x, y).length()
			var k = null
			if r <= 9.3 and r > 7.2: k = Palet.GEEL[3] if r < 8.4 else Palet.HOUT[5]
			elif r <= 2.4: k = Palet.ROOD[2]
			elif r <= 7.2:
				var a := fposmod(atan2(y, x) / (TAU / 8.0), 1.0)
				if minf(a, 1.0 - a) * r * TAU / 8.0 < 0.75: k = Palet.GEEL[2]
			if k != null: v.append({"x": x, "y": y, "z": 0, "k": k})
	Vorm.bx(v, -1, -1, 1, 3, 3, 1, Palet.ROOD[1])
	return v

## Het losse wiel. vast: het zit weer onder de wagen; anders leunt het ertegen.
static func wiel(p := {}) -> Array:
	var v: Array = []
	if p.get("vast", false):
		for q in _wiel(): v.append({"x": 1 + int(q["z"]), "y": int(q["y"]) + 9, "z": int(q["x"]), "k": q["k"]})
	else:
		var s := int(p.get("beeld", 0))
		for q in _wiel():
			var y := int(q["y"]) + 9
			v.append({"x": int(q["x"]) + (s if y > 9 else 0), "y": y, "z": int(q["z"]) - y / 5, "k": q["k"]})
	return v

## Het trapje voor de deur: drie treden.
static func trap(_p := {}) -> Array:
	var v: Array = []
	for i in 3:
		var y := 8 - i * 3
		Vorm.bx(v, i * 4, y, -5, 4, 1, 10, Palet.HOUT[1])
		Vorm.bx(v, i * 4 + 3, y - 2, -5, 1, 2, 10, Palet.HOUT[3])
		for z: int in [-6, 5]: Vorm.bx(v, i * 4, 0, z, 4, y + 1, 1, Palet.HOUT[4])
	return v

## Het raam met het luik. open: twee luiken tegen de wand, gordijntjes, een vensterbank met een taart erop, en warm licht.
static func luik(p := {}) -> Array:
	var v: Array = []
	var z0: int = RAAM[0]
	var n: int = RAAM[1] - RAAM[0]
	var y0: int = RAAM[2]
	var h: int = RAAM[3] - RAAM[2]
	Vorm.bx(v, 0, y0 - 1, z0 - 1, 1, h + 2, n + 2, CREME)
	if int(p.get("beeld", 0)) == 0:
		for z in n:
			for y in h:
				var k: Color = Palet.ROOD[2] if z != n / 2 else Palet.ROOD[4]
				if y in [2, h - 3]: k = Palet.ROOD[3]
				var m := Vector2(z - n / 2 + 0.5 + (2.5 if z < n / 2 else -2.5), y - h / 2 + 0.5)
				if absf(m.x) + absf(m.y) < 1.6: k = Palet.GEEL[1]                    # een ruitje in elk luik
				v.append({"x": 1, "y": y0 + y, "z": z0 + z, "k": k})
	else:
		for z in n:
			for y in h:
				var k: Color = Palet.LICHT_D
				if y > h - 3 or absf(z - n / 2.0 + 0.5) > 5.0 - (h - y) * 0.28: k = Color("#F4A99A") if z % 2 else Color("#E88F84")       # gordijntjes
				elif y < 4 and absf(z - n / 2.0 + 0.5) < 2.0: k = Palet.HOUT[4] if y < 3 else Palet.HOUT[3]                       # een theepot
				elif int(p.get("beeld", 0)) == 2 and Vector2(z - n / 2.0 + 0.5, y - 3.5).length() < 3.4: k = Palet.HOUT[5]
				v.append({"x": 0, "y": y0 + y, "z": z0 + z, "k": k})
		if int(p.get("beeld", 0)) == 2:                                                  # iemand met twee oren kijkt naar buiten
			for z: int in [n / 2 - 3, n / 2 + 1]: Vorm.bx(v, 1, y0 + 6, z0 + z, 1, 3, 2, Palet.HOUT[5])
			for z: int in [n / 2 - 2, n / 2 + 1]: Vorm.bx(v, 1, y0 + 4, z0 + z, 1, 1, 1, Color("#FFFDF6"))
		for kant: int in [z0 - 6, z0 + n + 1]:
			for z in 5: for y in h: v.append({"x": 1, "y": y0 + y, "z": kant + z, "k": Palet.ROOD[3] if y in [2, h - 3] else (Palet.GEEL[1] if absi(z - 2) + absi(y - h / 2) < 2 else Palet.ROOD[2])})
		Vorm.bx(v, 1, y0 - 2, z0 - 1, 4, 1, n + 2, Palet.HOUT[2])
	return v

## Rook uit de schoorsteen: wolkjes die groter en dunner worden. Geen blokjes maar een tekening, want rook heeft geen rand.
static func rook(p := {}):
	var b := int(p.get("beeld", 0))
	var img := Image.create_empty(40, 64, false, Image.FORMAT_RGBA8)
	for i in 5:
		var t := i + b / 4.0
		var c := Vector2(27.0 - t * 3.6 + sin(t * 1.7) * 2.2, 58.0 - t * 11.0)
		var r := 2.6 + t * 1.35
		for y in range(maxi(0, int(c.y - r) - 1), mini(64, int(c.y + r) + 2)):
			for x in range(maxi(0, int(c.x - r) - 1), mini(40, int(c.x + r) + 2)):
				var n := Vector2(x + 0.5 - c.x, (y + 0.5 - c.y) * 1.12) / r
				if n.length() > 1.0: continue
				var k := Color("#FFFFFF") if n.dot(Vector2(0.55, -0.83)) > 0.1 else (Color("#EFEAF2") if n.dot(Vector2(0.55, -0.83)) > -0.5 else Color("#D9D3E4"))
				k.a = [0.94, 0.86, 0.66, 0.42, 0.22][i]
				if k.a > img.get_pixel(x, y).a: img.set_pixel(x, y, k)
	return Art.Plaat.new(img, -27, -60)

## De waslijn, van (0, 0, 0) naar (`dx`, `dy`, `dz`). beeld 0 tot 2: de wind.
static func was(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("beeld", 0))
	var n := 30
	var tot := Vector3(p.get("dx", 9), p.get("dy", -2), p.get("dz", -28))
	var op := func(t: float) -> Vector3: return tot * t + Vector3(0, -4.0 * 4.0 * t * (1.0 - t), 0)
	for i in n * 2 + 1:
		var q: Vector3 = op.call(i / (n * 2.0))
		v.append({"x": roundi(q.x), "y": roundi(q.y), "z": roundi(q.z), "k": Palet.HOUT[1]})
	# een hemd, een laken, en de vier sokken van het paard. [van, tot, hoog, kleur, soort]
	for s: Array in [[0.04, 0.28, 12, Palet.ROOD[1], "hemd"], [0.34, 0.60, 15, CREME, "laken"], [0.66, 0.72, 7, Palet.ROOD[2], "sok"], [0.75, 0.81, 7, Palet.MINT[3], "sok"], [0.84, 0.90, 7, Palet.LILA[2], "sok"], [0.93, 0.99, 7, Palet.GEEL[2], "sok"]]:
		var z0 := roundi(tot.z * s[1])
		var z1 := maxi(z0 + 1, roundi(tot.z * s[0]))
		for z in range(z0, z1 + 1):
			var t := z / tot.z
			var q: Vector3 = op.call(t)
			var u := (z - z0) / float(maxi(1, z1 - z0))
			for j in int(s[2]):
				var af := j / float(s[2])
				match s[4]:
					"hemd": if j > 4 and (u < 0.15 or u > 0.85): continue
					"sok": if j > 4 and u > 0.7: continue
				var x := roundi(q.x + sin(b * 2.1 + z * 0.35) * 1.8 * af * af + (1.0 if b == 1 else 0.0) * af)
				var k: Color = s[3]
				if s[4] == "hemd" and j % 3 == 2: k = CREME
				if s[4] == "laken" and (j >= int(s[2]) - 2): k = Palet.BLAUW[1]
				if s[4] == "laken" and absi(j - 8) < 2 and absf(u - 0.35) < 0.2: k = Palet.MINT[2]
				if s[4] == "sok" and j % 3 == 1: k = CREME
				v.append({"x": x, "y": roundi(q.y) - 1 - j, "z": z, "k": k})
		for z: int in [z0 + 1, z1 - 1]: Vorm.bx(v, roundi(op.call(z / tot.z).x), roundi(op.call(z / tot.z).y), z, 1, 2, 1, Palet.HOUT[3])
	return v

## Het vuur met een pannetje aan drie stokken. beeld 0 tot 3; "uit": alleen as.
static func vuur(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("beeld", 0))
	for i in 11:
		var h := TAU * i / 11.0
		Vorm.ell(v, cos(h) * 8.6, 1, sin(h) * 8.6, 2.1, 1.9, 2.1, Palet.STEEN[2 + i % 2], {"ymin": 0})
	for i in 5:
		var h := TAU * i / 5.0 + 0.4
		Vorm.tak(v, Vector3(cos(h) * 6, 1, sin(h) * 6), Vector3(-cos(h) * 1.5, 4, -sin(h) * 1.5), 0.9, Palet.HOUT[4 if i % 2 else 5])
	if not p.get("uit", false):
		for q in [[0, 0, 8, 3.6], [4, 1, 9, 2.4], [-2, 4, 9, 2.4], [1, 5, 7, 2.0], [5, -2, 7, 2.0], [-4, -1, 7, 2.0]]:
			var top: int = q[2] + [0, 2, -1, 1][(b + q[0] + 4) % 4]
			for y in top:
				var s: float = q[3] * (1.0 - pow(float(y) / top, 1.6)) + 0.2
				Vorm.cil(v, q[0] + roundi(sin(y * 0.5 + b * 1.6) * y * 0.09), 2 + y, q[1], s, 1, Palet.LICHT if y < top * 0.4 else (Palet.LICHT_D if y < top * 0.7 else Palet.VUUR))
	# drie stokken, een ketting en de pan
	for q: Array in [[11, -4], [-9, -8], [-4, 11]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(-q[0] * 0.14, 25, -q[1] * 0.14), 0.0, Palet.HOUT[3])
	Vorm.bx(v, -1, 22, -1, 2, 1, 2, Palet.HOUT[1])
	Vorm.bx(v, 0, 18, 0, 1, 5, 1, Palet.STEEN[4])
	Vorm.ell(v, 0, 14, 0, 4.4, 3.4, 4.4, Palet.GROT[3], {"e": 2.6})
	Vorm.cil(v, 0, 17, 0, 4.6, 1, Palet.GROT[1])
	Vorm.cil(v, 0, 18, 0, 3.2, 1, Palet.ROOD[1])
	return v

## Een draaiorgeltje op een wagentje. Het draait vanzelf: beeld 0 en 1 zijn twee standen van de zwengel, en van het vogeltje erbovenop.
static func muziekdoos(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("beeld", 0))
	for q: Array in [[-5, 4], [4, 4], [4, -4]]:                                         # wieltjes
		for x in range(-2, 3): for y in range(-2, 3): if Vector2(x, y).length() < 2.5: Vorm.bx(v, q[0] + x, 2 + y, q[1], 1, 1, 1, Palet.GEEL[2] if Vector2(x, y).length() > 1.5 else Palet.ROOD[3])
	Vorm.bx(v, -7, 4, -4, 14, 2, 8, Palet.HOUT[3])
	Vorm.bx(v, -6, 6, -4, 12, 12, 8, Palet.BLAUW[3])
	Vorm.bx(v, -7, 17, -5, 14, 2, 10, Palet.GEEL[2])
	Vorm.bx(v, -7, 6, -5, 14, 1, 10, Palet.GEEL[2])
	for x in range(-5, 5):                                                              # de pijpen aan de voorkant (+z)
		if x % 2: Vorm.bx(v, x, 9, 4, 1, 7 - absi(x), 1, Palet.GEEL[1])
		else: Vorm.bx(v, x, 9, 4, 1, 7 - absi(x), 1, Palet.GEEL[3])
	for z in range(-3, 3): Vorm.bx(v, 6, 9 + absi(z), z, 1, 5 - absi(z), 1, Palet.ROOD[1] if z % 2 else CREME)      # een roos op de zijkant
	# de zwengel, aan de kant van het licht
	Vorm.bx(v, 7, 12, 0, 2, 1, 1, Palet.STEEN[4])
	if b == 0:
		Vorm.bx(v, 8, 12, 0, 1, 5, 1, Palet.STEEN[3])
		Vorm.bx(v, 9, 16, 0, 2, 2, 2, Palet.ROOD[2])
	else:
		Vorm.bx(v, 8, 12, 0, 1, 1, 5, Palet.STEEN[3])
		Vorm.bx(v, 9, 11, 4, 2, 2, 2, Palet.ROOD[2])
	# een vogeltje dat ronddraait
	Vorm.bx(v, 0, 19, 0, 1, 2, 1, Palet.GEEL[3])
	Vorm.ell(v, 0, 23, 0, 2.8, 2.4, 2.2, Palet.MINT[1])
	if b == 0:
		Vorm.bx(v, 3, 23, 0, 1, 1, 1, Palet.GEEL[3])
		Vorm.bx(v, 2, 24, 1, 1, 1, 1, Color("#4A3F47"))
		Vorm.bx(v, -4, 23, 0, 2, 1, 1, Palet.MINT[2])
	else:
		Vorm.bx(v, 0, 23, 3, 1, 1, 1, Palet.GEEL[3])
		Vorm.bx(v, 1, 24, 2, 1, 1, 1, Color("#4A3F47"))
		Vorm.bx(v, 0, 23, -4, 1, 1, 2, Palet.MINT[2])
	return v

## Het geheim: een vogelhuisje dat precies de woonwagen is, maar dan heel klein. beeld 1: er brandt licht, en het deurtje staat open.
static func huisje(p := {}) -> Array:
	var v: Array = []
	var open := int(p.get("beeld", 0)) == 1
	Vorm.bx(v, 0, 8, -1, 1, int(p.get("touw", 12)), 1, Palet.HOUT[2])
	Vorm.bx(v, -2, 1, -5, 5, 5, 9, GROEN[1])
	for z in range(-5, 4): if posmod(z, 3) == 0: Vorm.bx(v, 2, 1, z, 1, 5, 1, GROEN[3])
	Vorm.bx(v, -2, 1, -5, 5, 1, 9, CREME)
	for x in range(-3, 4):
		var h := 6 + [0, 1, 2, 2, 2, 1, 0][x + 3] as int
		Vorm.bx(v, x, h, -6, 1, 1, 11, Palet.ZAND[1])
		if h > 6 and absi(x) < 3: Vorm.bx(v, x, 6, 3, 1, h - 6, 1, GROEN[2])
		for z: int in [-6, 4]: Vorm.bx(v, x, h, z, 1, 1, 1, Palet.ROOD[2])
	Vorm.bx(v, 3, 2, -2, 1, 3, 2, Palet.LICHT if open else Palet.ROOD[2])
	if open: Vorm.bx(v, 3, 2, 0, 1, 3, 2, Palet.ROOD[2])
	for z: int in [-4, 2]:                                                              # twee wieltjes
		for a in range(-1, 2): for y in range(-1, 2): if absi(a) + absi(y) < 2: Vorm.bx(v, 3, y, z + a, 1, 1, 1, Palet.GEEL[2] if a or y else Palet.ROOD[2])
	return v

static func emmer(_p := {}) -> Array:
	var v: Array = []
	for j in 7: Vorm.cil(v, 0, j, 0, 3.0 + j * 0.18, 1, Palet.STEEN[2 if j % 3 else 3])
	Vorm.cil(v, 0, 6, 0, 3.2, 1, Palet.WATER[2])
	return v

## Een klapstoeltje met een streepje.
static func stoeltje(_p := {}) -> Array:
	var v: Array = []
	for q: Array in [[-4, -4], [4, -4], [-4, 4], [4, 4]]: Vorm.tak(v, Vector3(q[0], 0, q[1]), Vector3(-q[0], 8, q[1]), 0.4, Palet.HOUT[2])
	for x in range(-4, 5): Vorm.bx(v, x, 8 - int(absi(x) < 3), -5, 1, 1, 11, Palet.ROOD[1] if posmod(x, 4) < 2 else CREME)
	return v

static func blaadje(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("beeld", 0))
	for i in 3:
		var t := b / 6.0 + i * 0.34
		t = fposmod(t, 1.0)
		Vorm.bx(v, roundi(sin(t * 9.0 + i) * 3.0) + i * 9 - 8, roundi(34.0 * (1.0 - t)), i * 5 - 6, 2, 1, 1, Palet.HERFST[1 + i])
	return v
