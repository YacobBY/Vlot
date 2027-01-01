# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://plekken/dashuis/leven.gd"
## Wat er in de keuken van Das staat: de haard van veldkeien, de tafel (of een wafel op poten), de deur, de pan (of een pen).
## Het kleine leven (de slak in de klok, de kikker in de laars ...) staat in leven.gd. De linker muur kijkt naar +x, de rechter naar +z.
const Penseel := preload("res://tas/penseel.gd")

const KEI := [Color("#E9DAC6"), Color("#D6C3AF"), Color("#C2AE9F"), Color("#CDB593"), Color("#B3A5A3")]
const KEI_VOEG := Color("#8D7B74")
const ROET := [Color("#7A5C52"), Color("#654A45"), Color("#54403E"), Color("#46363A")]
const IJZER := [Color("#8E889C"), Color("#6F6A82"), Color("#57536C"), Color("#474459")]
const INKT := [Color("#9CB8E8"), Color("#5F83CC"), Color("#3F60AE"), Color("#33498C")]
const KOPER := [Color("#F7CFA0"), Color("#E8A878"), Color("#D08A5E"), Color("#AE6A4C")]
const BAKSEL := [Color("#FBDC9C"), Color("#F0BF74"), Color("#DDA056"), Color("#C48445"), Color("#A66B3C")]

static func tabel() -> Dictionary:
	return super().merged({"haard": haard, "vuur": vuur, "pan": pan, "pen": pen, "damp": damp, "tafel": tafel, "wafel": wafel, "deurmatje": deurmatje, "deur": deur,
		"lepels": lepels, "toog": toog, "bordenkast": bordenkast, "mand": mand, "bosjes": bosjes, "ton": ton, "krukje": krukje})

# ------------------------------------------------------------------ steen en hout

## Een muur van ronde veldkeien: (a, y) is de plek op de muur in voxels.
static func _kei(a: float, y: float, zaad: int) -> Color:
	const B := 7.4
	const H := 5.4
	var cy := floori(y / H)
	var d1 := 99.0
	var d2 := 99.0
	var wie := 0
	var boven := 0.0
	for j in range(cy - 1, cy + 2):
		var a2 := a + (B * 0.5 if posmod(j, 2) else 0.0)
		var cx := floori(a2 / B)
		for i in range(cx - 1, cx + 2):
			var h := Ruis.heel(i, j, zaad)
			var mx := (i + 0.5 + (h % 97 / 97.0 - 0.5) * 0.55) * B
			var my := (j + 0.5 + (h / 97 % 97 / 97.0 - 0.5) * 0.45) * H
			var d := Vector2((a2 - mx) * 0.76, y - my).length()
			if d < d1:
				d2 = d1
				d1 = d
				wie = h
				boven = y - my
			elif d < d2: d2 = d
	if d2 - d1 < 0.75: return KEI_VOEG
	var c: Color = KEI[wie / 7 % KEI.size()]
	if boven > 1.0: return c.lerp(Color.WHITE, 0.22)
	return c.lerp(KEI_VOEG, 0.24) if boven < -1.2 else c

## Een blok waarvan je alleen de drie kanten ziet die naar ons toe staan. f(kant, a, y): kant 0 = +x, 1 = +z, 2 = boven (dan is y de z).
static func _blok(v: Array, x0: int, y0: int, z0: int, x1: int, y1: int, z1: int, f: Callable) -> void:
	for y in range(y0, y1 + 1):
		for z in range(z0, z1 + 1): v.append({"x": x1, "y": y, "z": z, "k": f.call(0, z, y)})
		for x in range(x0, x1): v.append({"x": x, "y": y, "z": z1, "k": f.call(1, x, y)})
	for x in range(x0, x1):
		for z in range(z0, z1): v.append({"x": x, "y": y1, "z": z, "k": f.call(2, x, z)})

static func _nerf(a: int, y: int, zaad: int, rij: Array, toon := 3) -> Color:
	var n := Ruis.punt(y, a >> 3, zaad)
	return rij[toon + 1] if n < 0.16 else (rij[toon - 1] if n > 0.90 else rij[toon])

# ------------------------------------------------------------------ de haard

const BREED := 20                ## de halve breedte van de haard, langs z
const DIEP := 20
const BLAD := 20                 ## hoogte van het blad waar de pan op staat
const RING := Vector2(11, 0)

## De haard: een fornuis van veldkeien met een groot gat voor het vuur, een donkere nis waar de pan in staat, een zware balk en een schoorsteen tot door het dak.
static func haard(_p := {}) -> Array:
	var v: Array = []
	# het onderstuk, met het vuurgat erin
	var gat := func(z: int, y: int, groei: float) -> bool: return y >= 2 and (absf(z) < 9.0 + groei if y < 9 else Vector2(z, (y - 9) * 1.35).length() < 9.0 + groei)
	for y in range(0, BLAD - 1):
		for z in range(-BREED, BREED + 1):
			if gat.call(z, y, 0.0):
				v.append({"x": DIEP - 10, "y": y, "z": z, "k": ROET[2 if (y + z) % 5 else 3]})
				continue
			if gat.call(z, y, 2.6):                          # een boog van lichte stenen
				var h := Vector2(z, maxf(0.0, (y - 9) * 1.35)).angle() if y >= 9 else 0.0
				var nr := floori(h / 0.42) if y >= 9 else floori(y / 3.5) + 9
				v.append({"x": DIEP + 1, "y": y, "z": z, "k": KEI[0] if posmod(nr, 2) else KEI[1]})
				v.append({"x": DIEP, "y": y, "z": z, "k": KEI[1]})
			else: v.append({"x": DIEP, "y": y, "z": z, "k": _kei(z + 60.0, y, 3)})
			if y < 9 and z == -9: for x in range(DIEP - 9, DIEP): v.append({"x": x, "y": y, "z": -10, "k": ROET[1]})
		for x in range(0, DIEP): v.append({"x": x, "y": y, "z": BREED, "k": _kei(x + 20.0, y, 5)})
	for x in range(DIEP - 9, DIEP + 2):                          # de bodem van het gat, met gloeiende as
		for z in range(-9, 10): v.append({"x": x, "y": 1, "z": z, "k": ROET[1] if Ruis.punt(x, z, 4) > 0.35 else ROET[0]})
	for x in range(DIEP - 9, DIEP):
		for z in range(-9, 0): if y_boog(z) > 0: v.append({"x": x, "y": y_boog(z), "z": z - 1, "k": ROET[1]})
	for q in [[-5, 2, 4], [1, 2, -5], [-2, 4, 5]]: Vorm.tak(v, Vector3(DIEP - 5 + q[1] - 2, 3 + (1 if q[1] == 4 else 0), q[0] - 3), Vector3(DIEP - 6 + q[1], 3 + (2 if q[1] == 4 else 0), q[0] + 5), 1.1, HOUT[4])
	# het blad: een lichte rand van steen, met een ijzeren plaat en een ring
	_blok(v, 0, BLAD - 1, -BREED - 1, DIEP + 2, BLAD + 1, BREED + 1, func(kant: int, a: int, y: int) -> Color:
		if kant == 2 and a >= 2 and a <= DIEP - 1 and absi(y) <= 13: return IJZER[1] if a in [2, DIEP - 1] or absi(y) == 13 else IJZER[2]
		if kant == 2 and Vector2(a - RING.x, y).length() < 2.0: return ROET[2]
		return KEI[0] if y >= BLAD + 1 or kant == 2 else KEI[1])
	for q in v: if q["y"] == BLAD + 1 and q["x"] > 1 and q["x"] < DIEP:
		var r := Vector2(q["x"] - RING.x, q["z"] - RING.y).length()
		if r > 7.6 and r < 9.0: q["k"] = IJZER[0]
		elif r <= 7.6: q["k"] = Color("#A85F4E") if r > 5.6 else ROET[2]
	# de nis: beroet, met wat vlammen erop die er al jaren zitten
	for z in range(-14, 15):
		for y in range(BLAD + 2, 47):
			var af := Vector2(z * 0.9, y - 26.0).length() + (Ruis.vlek(z + 40, y, 5.0, 6) - 0.5) * 5.0
			var voeg := posmod(y, 5) == 0 or posmod(z + (4 if (y / 5) & 1 else 0), 8) == 0
			v.append({"x": 1, "y": y, "z": z, "k": (ROET[1] if voeg else ROET[0]) if af > 15.0 else (ROET[2] if voeg else ROET[1]) if af > 9.0 else (ROET[3] if voeg else ROET[2])})
	# twee zuilen
	for z0: int in [-BREED, 14]: _blok(v, 0, BLAD + 2, z0, 14, 47, z0 + 6, func(kant: int, a: int, y: int) -> Color: return _kei(a + (60.0 if kant == 0 else 11.0), y, 3) if not (kant == 1 and z0 < 0 and a < 13) else ROET[0 if a > 7 else 1])
	# de balk met de schoorsteenmantel
	_blok(v, 0, 45, -BREED - 2, 17, 50, BREED + 2, func(kant: int, a: int, y: int) -> Color:
		if kant == 2: return HOUT[2]
		return HOUT[5] if y == 45 else _nerf(a, y, 5, HOUT, 4))
	_blok(v, 0, 51, -BREED - 3, 19, 52, BREED + 3, func(kant: int, a: int, y: int) -> Color: return HOUT[2] if kant == 2 else (HOUT[2] if y == 52 else HOUT[3]))
	for z in [-15, 15]: _blok(v, 14, 40, z - 1, 16, 44, z + 1, func(_k: int, _a: int, y: int) -> Color: return HOUT[5 if y < 42 else 4])
	# de schoorsteen: recht omhoog, van rustige keien
	for y in range(53, 163):
		for z in range(-15, 16): v.append({"x": 12, "y": y, "z": z, "k": _stil(z + 80, y)})
		for x in range(0, 12): v.append({"x": x, "y": y, "z": 15, "k": _stil(x + 20, y)})
	for x in range(0, 14): for z in range(-16, 17): if x == 13 or z == 16: v.append({"x": x, "y": 53, "z": z, "k": KEI[1]})
	# wat er op de mantel staat: twee voorraadpotten, een kandelaar en een klein rood busje
	for q in [[18, 2.6, 6, Palet.MINT], [12, 2.2, 5, Palet.GEEL]]:
		Vorm.cil(v, 16, 53, q[0], q[1], q[2], q[3][2])
		Vorm.cil(v, 16, 53 + q[2], q[0], float(q[1]) + 0.3, 1, HOUT[2])
		Vorm.bx(v, 16, 54 + q[2], q[0], 1, 1, 1, HOUT[4])
	_busje(v, 15, 53, -17)
	return v

## Het busje van de halte, heel klein.
static func _busje(v: Array, x0: int, y0: int, z0: int) -> void:
	for z in 13:
		for y in range(1, 8):
			for x in 4:
				if y == 7 and z in [0, 12]: continue
				var k: Color = Palet.ROOD[2] if y < 4 else (Palet.PLEISTER[0] if y < 7 else Palet.WITHOUT[0])
				if x == 3 and y in [4, 5] and z % 4 != 0: k = Palet.BLAUW[1]
				v.append({"x": x0 + x, "y": y0 + y, "z": z0 + z, "k": k})
	for z in [2, 9]: Vorm.bx(v, x0 + 3, y0, z0 + z, 2, 2, 2, IJZER[2])

static func _stil(a: float, y: float) -> Color: return _kei(a, y, 9).lerp(Color("#C9B6A6"), 0.42)

static func y_boog(z: int) -> int: return 9 + int(sqrt(maxf(0.0, 81.0 - z * z)) / 1.35)

## Het vuur: grote vlammen in het gat, en kleine die om de ring heen likken. 4 beeldjes.
static func vuur(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("beeld", 0))
	const TONG := [[6, 10, 7, 12, 8, 13, 9, 11, 6], [8, 7, 11, 9, 13, 10, 11, 7, 9], [5, 11, 9, 13, 10, 12, 7, 12, 7], [9, 8, 12, 8, 14, 9, 12, 9, 5]]
	for laag in 2:
		for z in range(-8, 9):
			var i := (z + 8) / 2.0
			var h0: int = TONG[(b + laag * 2) % 4][floori(i)]
			var h1: int = TONG[(b + laag * 2) % 4][mini(8, ceili(i))]
			var top := roundi(lerpf(h0, h1, i - floorf(i)) * (1.0 - pow(absf(z) / 9.5, 3.0))) + (2 if laag == 0 else -1)
			if z & 1 and laag == 1: top -= 1
			for y in range(2, 2 + top):
				if y > y_boog(z) - 1 and laag == 0: continue
				var t := float(y - 2) / top
				var k: Color = GLOED if t > 0.84 else (Palet.VUUR if t > 0.52 else (Palet.LICHT_D if t > 0.24 else Palet.LICHT))
				if laag == 0 and t > 0.6: k = GLOED
				v.append({"x": DIEP - 6 + laag * 4, "y": y, "z": z, "k": k})
	for i in 14:                                                 # om de ring
		var h := TAU * i / 14.0
		var q := RING + Vector2(cos(h), sin(h)) * 8.4
		var hoog: int = [3, 1, 4, 2, 5, 2, 3][(i * 3 + b * 2) % 7]
		for y in hoog: v.append({"x": roundi(q.x), "y": BLAD + 2 + y, "z": roundi(q.y), "k": Palet.LICHT_D if y < hoog - 2 else (Palet.VUUR if y < hoog - 1 else GLOED)})
	return v

const GLOED := Color("#EC8450")

## De pan: rood email, met inkt erin die zachtjes bobbelt. dicht (true): met het deksel erop.
static func pan(p := {}) -> Array:
	var v: Array = []
	var b := int(p.get("beeld", 0))
	var r: Array = Palet.ROOD
	for y in 13:
		var s: float = [6.6, 7.6, 8.2, 8.6, 8.8, 8.8, 8.8, 8.8, 8.7, 8.6, 8.5, 8.6, 9.2][y]
		for x in range(-10, 11):
			for z in range(-10, 11):
				var d := Vector2(x, z).length()
				if d > s + 0.1 or (y > 9 and d < 7.2): continue
				var k: Color = r[2]
				if y == 12: k = Palet.WITHOUT[0]
				elif y < 2: k = r[4]
				elif y == 9: k = Palet.WITHOUT[1]
				elif d < 7.9 and y > 9: k = Palet.WITHOUT[2]
				elif x - z > 8 and y > 3 and y < 8: k = r[1]
				v.append({"x": x, "y": y, "z": z, "k": k})
	for x in range(-8, 9):
		for z in range(-8, 9):
			var d := Vector2(x, z).length()
			if d > 7.4: continue
			var golf := Vector2(x + 2, z + 2).length()
			v.append({"x": x, "y": 10, "z": z, "k": INKT[1] if golf > 5.0 and golf < 6.0 and x < z else INKT[2]})
	for i in 3:                                                  # bellen die opkomen, groeien en knappen
		var q: Vector2i = [Vector2i(-3, 2), Vector2i(3, -2), Vector2i(1, 4)][i]
		match (b + i) % 4:
			0: v.append({"x": q.x, "y": 11, "z": q.y, "k": INKT[1]})
			1: Vorm.bx(v, q.x, 11, q.y, 2, 1, 2, INKT[1])
			2:
				Vorm.bx(v, q.x - 1, 11, q.y - 1, 3, 2, 3, INKT[1])
				Vorm.bx(v, q.x, 13, q.y, 1, 1, 1, INKT[0])
	for z in [-11, 9]:                                           # de oren
		Vorm.bx(v, -2, 8, z, 5, 2, 2, IJZER[1])
	if p.get("dicht", false):
		for y in 4:
			var s: float = [9.4, 8.2, 6.0, 3.0][y]
			Vorm.cil(v, 0, 13 + y, 0, s, 1, r[3] if y == 0 else r[2])
		Vorm.cil(v, 0, 17, 0, 1.6, 2, IJZER[2])
	return v

## Een reusachtige vulpen, met zijn punt in de vlammen. Plat getekend, langs een schuine lijn.
static func pen(_p := {}) -> Art.Plaat:
	const A := Vector2(9, 101)            # de punt
	const E := Vector2(68, 9)             # de dop
	var as_ := (E - A).normalized()
	var dwars := Vector2(-as_.y, as_.x)
	var lang := A.distance_to(E)
	var img := Image.create_empty(84, 112, false, Image.FORMAT_RGBA8)
	var goud: Array = Palet.GEEL
	var blauw := [Color("#A9C6F0"), Color("#6F97DB"), Color("#4C73C2"), Color("#3C5BA3"), Color("#334A85")]
	for y in 112:
		for x in 84:
			var q := Vector2(x + 0.5, y + 0.5) - A
			var u := q.dot(as_)
			var w := q.dot(dwars)                     # plus = naar rechtsonder, dus in de schaduw
			if u < 0.0 or u > lang: continue
			var half := 0.0
			var k: Color
			if u < 24.0:                              # de punt van goud, met een spleetje
				half = 0.8 + 7.6 * pow(u / 24.0, 0.72)
				k = goud[1] if w < -half * 0.35 else (goud[2] if w < half * 0.35 else goud[4])
				if absf(w) < 0.6 and u > 5.0 and u < 17.0: k = INKT[3]
				if Vector2(u - 17.0, w).length() < 1.7: k = INKT[3]
			elif u < 38.0:                            # de greep
				half = lerpf(7.4, 8.8, (u - 24.0) / 14.0)
				k = IJZER[1] if w < -half * 0.4 else (IJZER[2] if w < half * 0.4 else IJZER[3])
				if u < 25.6: k = goud[3]
			elif u < 42.0:
				half = 10.4
				k = goud[1] if w < -half * 0.3 else (goud[2] if w < half * 0.4 else goud[4])
			else:                                     # het lijf, met een glans over de hele lengte
				half = 10.0 - maxf(0.0, u - lang + 7.0) * 0.9
				k = blauw[0] if w > -half * 0.72 and w < -half * 0.44 and u > 46.0 and u < lang - 10.0 else (blauw[1] if w < -half * 0.18 else (blauw[2] if w < half * 0.42 else blauw[3]))
				if u > 66.0 and u < 69.5: k = goud[1] if w < -2.0 else (goud[2] if w < 4.0 else goud[4])
				elif u > 69.5 and u < 71.0: k = blauw[4]
				if u > lang - 6.0 : k = goud[2] if w < 0.0 else goud[4]
				if u > 71.0 and u < lang - 7.0 and w > 1.6 and w < 4.4: k = goud[2] if w < 3.2 else goud[4]        # de clip
				if Vector2(u - 71.5, w - 3.0).length() < 2.4: k = goud[1]
			if absf(w) > half: continue
			img.set_pixel(x, y, k)
	# inkt die van de punt druppelt en op de plaat sist
	for q in [[6, 104, 7, 2.0], [14, 106, 5, 1.6]]:
		for x in range(-int(q[2]), int(q[2]) + 1):
			for y in range(-2, 3):
				if Vector2(x / float(q[2]), y / float(q[3])).length() <= 1.0: img.set_pixel(q[0] + x + 1, q[1] + y, INKT[2] if y > -1 else INKT[1])
	return Art.Plaat.new(_rand(img), -10, -100)

## De omlijning van alles in het spel, om een los getekend plaatje heen.
static func _rand(img: Image) -> Image:
	var uit := img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.0: continue
			for q in [[0, 1], [0, -1], [1, 0], [-1, 0]]:
				var a: int = x + q[0]
				var b: int = y + q[1]
				if a < 0 or b < 0 or a >= img.get_width() or b >= img.get_height() or img.get_pixel(a, b).a == 0.0: continue
				var k := img.get_pixel(a, b)
				uit.set_pixel(x, y, Color(k.r * Art.P_OMLIJN, k.g * Art.P_OMLIJN, k.b * Art.P_OMLIJN))
				break
	return uit

## Damp: drie slierten die kronkelend opstijgen, onderaan dun, in het midden breed en bovenaan weer weg. 4 beeldjes, en dan weer van voren af aan.
static func damp(p := {}) -> Art.Plaat:
	var b := int(p.get("beeld", 0))
	const B := 50
	const H := 62
	var img := Image.create_empty(B, H, false, Image.FORMAT_RGBA8)
	for rij: Array in [[11.0, 0.9, 40.0, 2.6], [37.0, 2.9, 44.0, 2.8], [24.0, 0.0, 58.0, 3.6]]:
		for y in H:
			var u: float = (H - 1 - y) / float(rij[2])                 # 0 onderaan, 1 waar hij ophoudt
			if u > 1.0: continue
			var m: float = float(rij[0]) + sin((H - y) * 0.21 - b * TAU / 4.0 + float(rij[1])) * (1.2 + 4.2 * u) + u * 3.0
			var w: float = float(rij[3]) * sin(PI * pow(u, 0.72)) + 0.5 + 0.9 * sin((H - y) * 0.42 - b * TAU / 4.0 + float(rij[1])) * u
			for x in range(floori(m - w - 1.0), ceili(m + w + 1.0) + 1):
				if x < 0 or x >= B: continue
				var d := (x + 0.5 - m) / maxf(0.6, w)
				if absf(d) > 1.0: continue
				if u > 0.80 and (x + y) % 2: continue                # bovenaan lost hij op
				if u > 0.92 and y % 2: continue
				img.set_pixel(x, y, Color("#DAD3E3") if d < -0.45 else (Color("#FFFEFA") if d > -0.05 else Color("#F0EAF0")))
	return Art.Plaat.new(img, -B / 2, -H + 1)

# ------------------------------------------------------------------ de tafel, of een wafel

const TB := 9                    ## halve breedte (langs x) en halve lengte (langs z)
const TL := 23
const TH := 14

static func _poten(v: Array) -> void:
	for x in [-TB + 1, TB - 3]:
		for z in [-TL + 2, TL - 4]:
			Vorm.bx(v, x, 0, z, 3, TH - 3, 3, HOUT[4])
			Vorm.bx(v, x, 2, z, 3, 1, 3, HOUT[3])
			Vorm.bx(v, x, TH - 6, z, 3, 1, 3, HOUT[3])

## Een lange tafel van dikke planken, met een geruit kleedje en een lege kom: iedereen heeft honger.
static func tafel(_p := {}) -> Array:
	var v: Array = []
	_poten(v)
	Vorm.bx(v, TB - 2, 3, -TL + 4, 1, 2, TL * 2 - 7, HOUT[3])
	Vorm.bx(v, -TB + 2, TH - 5, -TL + 2, TB * 2 - 3, 2, TL * 2 - 4, HOUT[3])
	for x in range(-TB - 1, TB + 2):
		for z in range(-TL, TL + 1):
			var plank := floori((x + TB + 1) / 5.0)
			var k := _nerf(z + plank * 23, x, 7, HOUT, 1)
			if posmod(x + TB + 1, 5) == 0 and x > -TB: k = HOUT[3]
			if absi(z) == TL - 2: k = HOUT[2] if posmod(x, 5) else HOUT[3]
			for y in 3: v.append({"x": x, "y": TH - 3 + y, "z": z, "k": k if y == 2 else HOUT[2 if y == 1 else 3]})
	_kleedje(v, TH)
	_kom(v, TH + 1)
	return v

## Precies zo groot als de tafel, maar het is een wafel: goudbruin, met vakjes, stroop en een klontje boter. Op vier poten.
static func wafel(_p := {}) -> Array:
	var v: Array = []
	_poten(v)
	for x in range(-TB - 2, TB + 3):
		for z in range(-TL - 1, TL + 2):
			var h := Vector2(maxf(0.0, absi(x) - TB + 3), maxf(0.0, absi(z) - TL + 4))
			if h.length() > 5.4: continue
			var rx := posmod(x + 12, 6)
			var rz := posmod(z + 27, 6)
			var ribbel := rx < 2 or rz < 2 or h.length() > 4.2 or absi(x) > TB or absi(z) > TL - 1
			for y in 6:
				if y == 5 and not ribbel: continue
				var k: Color = BAKSEL[3] if y == 0 else (BAKSEL[2] if y < 4 else BAKSEL[1])
				if y == 5: k = BAKSEL[0] if (rx == 1 or rz == 1) else BAKSEL[1]
				if y == 4 and not ribbel: k = BAKSEL[3] if rx == 2 or rz == 2 else BAKSEL[2]
				v.append({"x": x, "y": TH - 5 + y, "z": z, "k": k})
	# stroop die in de vakjes loopt en over de rand druipt
	for q in v:
		if q["y"] < TH - 1: continue
		var d := Vector2(q["x"] - 2.0, (q["z"] - 15.0) * 0.8).length() + (Ruis.vlek(q["x"] + 30, q["z"] + 30, 4.0, 4) - 0.5) * 6.0
		if d < 7.0: q["k"] = Color("#B4642F") if q["y"] == TH else Color("#9A5228")
	for q in [[15, 7], [11, 4], [19, 5]]:
		for y in q[1]: v.append({"x": TB + 3, "y": TH - y, "z": q[0], "k": Color("#B4642F") if y < int(q[1]) - 1 else Color("#CF8443")})
	Vorm.bx(v, -1, TH + 1, 13, 5, 3, 5, Palet.GEEL[0])
	Vorm.verf(v, -1, 3, TH + 3, TH + 3, 13, 17, Color("#FFFBE6"))
	_kleedje(v, TH + 1)
	_kom(v, TH + 2)
	return v

## Een geruit kleedje dwars over het midden; aan de lange kant hangt het over de rand.
static func _kleedje(v: Array, y: int) -> void:
	var ruit := func(a: int, b: int) -> Color:
		var n := int(posmod(a, 4) < 2) + int(posmod(b, 4) < 2)
		return Palet.WITHOUT[0] if n == 0 else (Palet.ROOD[1] if n == 1 else Palet.ROOD[2])
	for z in range(-13, 6):
		for x in range(-TB - 1, TB + 3): v.append({"x": x, "y": y, "z": z, "k": ruit.call(x + 40, z + 40)})
		for h in 7: v.append({"x": TB + 3, "y": y - h, "z": z, "k": Palet.WITHOUT[0] if h == 6 else ruit.call(h + 2, z + 40)})

## Een lege kom met een lepel ernaast.
static func _kom(v: Array, y: int) -> void:
	for h in 5:
		var s: float = [2.8, 3.8, 4.6, 5.0, 5.2][h]
		for x in range(-6, 7):
			for z in range(-6, 7):
				var d := Vector2(x, z).length()
				if d > s + 0.1 or (h > 2 and d < 4.0): continue
				v.append({"x": x, "y": y + h, "z": z - 5, "k": (Palet.WITHOUT[2] if d < 4.0 else Palet.WITHOUT[0]) if h == 2 else (Palet.BLAUW[2] if h == 3 else Palet.WITHOUT[0])})
	Vorm.bx(v, 2, y, 2, 3, 1, 1, HOUT[2])
	Vorm.bx(v, -5, y, 2, 7, 1, 1, HOUT[3])
	Vorm.bx(v, 5, y, 1, 2, 1, 3, HOUT[2])

static func krukje(_p := {}) -> Array:
	var v: Array = []
	for q in [[-4, -3], [4, -3], [0, 4]]: Vorm.tak(v, Vector3(q[0] * 1.1, 0, q[1] * 1.1), Vector3(q[0] * 0.6, 7, q[1] * 0.6), 0.7, HOUT[4])
	Vorm.cil(v, 0, 7, 0, 5.6, 1, HOUT[3])
	Vorm.cil(v, 0, 8, 0, 6.0, 1, HOUT[1])
	Vorm.cil(v, 0, 9, 0, 5.0, 1, Palet.BLAUW[2])
	return v

# ------------------------------------------------------------------ bij de deur

## De mat van de weg (uit plekken/weg/modellen.gd van Los): bruine kokos met een rode rand.
static func deurmatje(_p := {}) -> Array:
	var v: Array = []
	for x in range(-8, 9):
		for z in range(-5, 6):
			var rand := mini(8 - absi(x), 5 - absi(z))
			var c: Color = Palet.HOUT[5] if rand == 0 else (Palet.ROOD[2] if rand == 1 else (Palet.HOUT[1] if Ruis.punt(x, z, 5) > 0.25 else Palet.HOUT[2]))
			v.append({"x": x, "y": 0, "z": z, "k": c})
	return v

const DEUR_B := 15
const DEUR_H := 34

## De deur, van blauwe planken met een rond ruitje. Voetpunt: de linkerkant van het gat, tegen de muur. open (true): hij staat de kamer in.
static func deur(p := {}) -> Array:
	var v: Array = []
	var open: bool = p.get("open", false)
	const L := [Color("#A8CBE6"), Color("#7FAED6"), Color("#6595C2"), Color("#4F7AA8")]
	for a in DEUR_B:
		for y in DEUR_H:
			var r := (DEUR_B - 1) / 2.0
			if y > DEUR_H - 1 - r and Vector2(a - r, y - (DEUR_H - 1 - r)).length() > r + 0.4: continue
			var k: Color = L[1] if (a / 3) % 2 else L[1].lerp(L[2], 0.4)
			if a % 3 == 2: k = L[2]
			if a == 0 or a == DEUR_B - 1 or y == 0: k = L[3]
			var glas := Vector2(a - r, y - 23.0).length()
			if glas < 3.4: k = Palet.BLAUW[0] if a - y < -17 else Palet.BLAUW[1]
			var voor := 1
			if glas >= 3.4 and glas < 4.7:
				k = HOUT[2]
				voor = 2
			if y in [6, 7, 27, 28] and a < 11 and glas > 4.7:            # ijzeren hengsels
				k = IJZER[1] if y in [7, 28] else IJZER[2]
				voor = 2
			if a in [DEUR_B - 4, DEUR_B - 3] and y in [15, 16]:
				k = Palet.GEEL[2]
				voor = 3
			for d in voor:
				var kk: Color = k if d == voor - 1 else L[2]
				if open: v.append({"x": d - (voor - 1) + 1, "y": y, "z": a, "k": kk})
				else: v.append({"x": a, "y": y, "z": d, "k": kk})
	return v

# ------------------------------------------------------------------ aan de muur en ertegenaan

## Een rek met vijf lepels, van heel groot tot heel klein, om en om van hout en van koper. Plat getekend, schuin mee met de muur. beeld 1 en 2: ze zwaaien.
static func lepels(p := {}) -> Art.Plaat:
	var b := int(p.get("beeld", 0))
	var t := Penseel.new(56, 84)
	const LANG := [39.0, 34.0, 29.0, 23.0, 17.0]
	const BAK := [[5.8, 8.0], [4.6, 6.6], [4.2, 6.0], [3.5, 5.0], [2.7, 3.9]]
	t.vh([[2, 3], [42, 23], [42, 29], [2, 9]], HOUT, {"toon": 3})
	t.vh([[0, 1], [4, 0], [46, 21], [44, 24.5], [41, 24]], HOUT, {"toon": 1})
	for i in 5:
		var haak := Vector2(7.5 + i * 7.7, 8.2 + i * 3.85)
		var h := 0.0 if b == 0 else deg_to_rad((7.0 if (i + b) % 2 else -7.0) * (1.0 + i * 0.15))
		var om := func(x: float, y: float) -> Vector2: return haak + Vector2(x, y).rotated(h)
		var rij: Array = KOPER if i % 2 else HOUT
		var eind: Vector2 = om.call(0, LANG[i])
		var bak: Vector2 = om.call(0, LANG[i] + BAK[i][1] * 0.8)
		t.st([[haak.x, haak.y - 1], [eind.x, eind.y]], 2.5 if i < 3 else 2.0, rij, {"toon": 2})
		t.ov(bak.x, bak.y, BAK[i][0], BAK[i][1], rij, {"hoek": rad_to_deg(h), "toon": 1})
		t.ov(bak.x - 0.4, bak.y + 0.3, BAK[i][0] * 0.66, BAK[i][1] * 0.68, rij, {"hoek": rad_to_deg(h), "toon": 3 if i % 2 == 0 else 2, "lijn": false, "glad": true})
		t.ov(bak.x + BAK[i][0] * 0.16, bak.y + BAK[i][1] * 0.22, BAK[i][0] * 0.36, BAK[i][1] * 0.36, rij, {"hoek": rad_to_deg(h), "toon": 2 if i % 2 == 0 else 1, "lijn": false, "glad": true})
		t.bk(haak.x - 1.5, haak.y - 3, haak.x + 1.5, haak.y, IJZER, {"toon": 1})
	return Art.Plaat.new(t.klaar(), -6, -52)

## De toog onder het raam: een blad met een spoelbak, een gordijntje van geruite stof ervoor, en wat er zoal op blijft staan. beeld: het gordijntje (zie leven.gd, muis).
static func toog(_p := {}) -> Array:
	var v: Array = []
	const B := 29
	_blok(v, 0, 0, 0, B, 15, 9, func(kant: int, a: int, y: int) -> Color: return _nerf(a, y, 9, HOUT, 3) if kant < 2 else HOUT[1])
	# twee gordijntjes aan een roede, met plooien
	for x in range(2, B - 1):
		if x in [14, 15]: continue
		for y in range(1, 13):
			var plooi := posmod(x, 4)
			var baan := posmod(y, 4) < 2
			var k: Color = Palet.ROOD[1] if baan else Palet.WITHOUT[0]
			if plooi == 0: k = Palet.ROOD[2] if baan else Palet.WITHOUT[2]
			if posmod(x, 8) < 2 and baan: k = Palet.ROOD[2]
			Vorm.bx(v, x, y, 10 if plooi in [1, 2] else 9, 1, 1, 1, k)
		Vorm.bx(v, x, 13, 10, 1, 1, 1, Palet.GEEL[3])
	_blok(v, -1, 16, 0, B + 1, 17, 11, func(kant: int, a: int, y: int) -> Color: return HOUT[2] if kant < 2 else _nerf(a, y, 2, HOUT, 1))
	# een witte spoelbak met een koperen kraan
	for x in range(2, 14):
		for z in range(2, 10):
			var rand := x in [2, 13] or z in [2, 9]
			v.append({"x": x, "y": 18 if rand else 17, "z": z, "k": Palet.WITHOUT[0] if rand else (Palet.WATER[2] if (x + z) % 5 else Palet.WATER[1])})
	Vorm.bx(v, 7, 18, 1, 1, 8, 1, KOPER[2])
	Vorm.bx(v, 7, 25, 1, 1, 1, 5, KOPER[1])
	Vorm.bx(v, 7, 23, 5, 1, 2, 1, KOPER[2])
	for q in [[5, Palet.ROOD[2]], [9, Palet.BLAUW[3]]]: Vorm.bx(v, q[0], 18, 1, 1, 2, 1, q[1])
	# een stapel kommen, en een pot met een plantje
	for i in 3:
		Vorm.cil(v, 18, 18 + i * 2, 5, 3.0, 1, Palet.WITHOUT[2])
		Vorm.cil(v, 18, 19 + i * 2, 5, 3.8 - i * 0.2, 1, Palet.WITHOUT[0] if i != 1 else Palet.BLAUW[1])
	Vorm.cil(v, 25, 18, 5, 2.0, 1, Palet.DAKPAN[3])
	Vorm.cil(v, 25, 19, 5, 2.6, 3, Palet.DAKPAN[2])
	Vorm.cil(v, 25, 22, 5, 3.0, 1, Palet.DAKPAN[1])
	Vorm.loof(v, 25, 26, 5, 3.6, 3.4, 3.4, Palet.LOOF, {"zaad": 3, "ruw": 0.7})
	for q in [[23, 29, 6], [27, 28, 7], [25, 30, 4]]: Vorm.bx(v, q[0], q[1], q[2], 1, 1, 1, Palet.ROZE[1])
	return v

## De hoge kast met borden, tegen de linker muur en half uit beeld. Onderin twee deurtjes, erop een pompoen.
static func bordenkast(_p := {}) -> Array:
	var v: Array = []
	const L := 26
	_blok(v, 0, 0, 0, 12, 17, L, func(kant: int, a: int, y: int) -> Color: return HOUT[1] if kant == 2 else _nerf(a, y, 4, HOUT, 3))
	for z0 in [2, 14]:
		_blok(v, 12, 3, z0, 13, 14, z0 + 10, func(_k: int, _a: int, _y: int) -> Color: return LAK_D[1])
		for z in range(z0 + 2, z0 + 9): for y in range(5, 13): v.append({"x": 13, "y": y, "z": z, "k": LAK_D[0]})
	Vorm.bx(v, 14, 9, 11, 1, 2, 1, Palet.GEEL[2])
	Vorm.bx(v, 14, 9, 15, 1, 2, 1, Palet.GEEL[2])
	_blok(v, -1, 17, -1, 14, 18, L, func(kant: int, _a: int, _y: int) -> Color: return HOUT[1] if kant == 2 else HOUT[2])
	for z in range(0, L): for y in range(19, 49): v.append({"x": 0, "y": y, "z": z, "k": HOUT[5] if posmod(z, 6) else HOUT[6]})
	for y in range(19, 50): for x in 5: v.append({"x": x, "y": y, "z": 0, "k": HOUT[3]})
	for y in [29, 39]: _blok(v, 1, y, 1, 4, y, L - 2, func(kant: int, _a: int, _y: int) -> Color: return HOUT[1] if kant == 2 else HOUT[2])
	_blok(v, -1, 49, -1, 6, 51, L, func(kant: int, _a: int, y: int) -> Color: return HOUT[1] if kant == 2 else HOUT[2 if y > 49 else 3])
	for q in [[24, 5, 4.2, 0], [24, 14, 4.2, 1], [34, 5, 4.0, 1], [34, 14, 4.0, 0], [44, 5, 4.0, 0], [44, 14, 4.0, 1]]:                # borden op hun kant
		for yy in range(-5, 6):
			for zz in range(-5, 6):
				var d := Vector2(yy, zz).length()
				if d > float(q[2]) + 0.2: continue
				Vorm.bx(v, 4, q[0] + yy, q[1] + zz, 1, 1, 1, Palet.WITHOUT[0] if d > float(q[2]) - 0.9 else ([Palet.BLAUW[2], Palet.ROOD[1]][q[3]] if d > float(q[2]) - 2.0 else Palet.WITHOUT[1]))
	for q in [[4, Palet.MINT], [9, Palet.GEEL]]:                     # een kan en een potje op het blad
		Vorm.cil(v, 10, 19, q[0], 2.2, 5, q[1][2])
		Vorm.cil(v, 10, 24, q[0], 1.5, 1, q[1][3])
		Vorm.cil(v, 10, 25, q[0], 2.0, 1, HOUT[2])
	var n := v.size()
	Vorm.ell(v, 3, 55, 7, 4.6, 4.2, 6.0, Palet.HERFST[2], {"e": 2.4, "ymin": 52})
	for i in range(n, v.size()): if posmod(int(v[i]["z"]), 4) == 1: v[i]["k"] = Palet.HERFST[3]
	Vorm.bx(v, 3, 59, 7, 2, 3, 2, Palet.GRAS[5])
	return v

const LAK_D := [Color("#A3C6A9"), Color("#86AE94")]

## Een mand met wat er uit de tuin komt: knollen met een paars hoedje, en een bos wortels. beeld: er kijkt iemand tussenuit (zie leven.gd, mol).
static func mand(p := {}):
	var v: Array = []
	for y in 11:
		var s := 7.6 + y * 0.26
		for x in range(-12, 13):
			for z in range(-12, 13):
				var d := Vector2(x, z).length()
				if d > s or d < s - 1.8 and y > 1: continue
				var h := int((Vector2(x, z).angle() + PI) * s / 2.1)
				v.append({"x": x, "y": y, "z": z, "k": HOUT[1] if (h + y / 2) % 2 else HOUT[3]})
	for x in range(-11, 12):
		for z in range(-11, 12):
			var d := Vector2(x, z).length()
			if d < 11.0 and d > 8.8: v.append({"x": x, "y": 11, "z": z, "k": HOUT[2]})
			elif d <= 8.8: v.append({"x": x, "y": 8, "z": z, "k": HOUT[5]})
	# een pompoen, een kool en twee knollen
	var n := v.size()
	Vorm.ell(v, -4, 12, 3, 5.6, 4.6, 5.6, Palet.HERFST[2], {"e": 2.3})
	for i in range(n, v.size()):
		var h := posmod(int((Vector2(v[i]["x"] + 4, v[i]["z"] - 3).angle() + PI) * 10.0), 8)
		if h == 0: v[i]["k"] = Palet.HERFST[3]
		elif h in [4, 5] and v[i]["y"] > 12: v[i]["k"] = Palet.HERFST[1]
	Vorm.bx(v, -4, 16, 3, 2, 3, 2, Palet.GRAS[5])
	n = v.size()
	Vorm.ell(v, 5, 11, -4, 4.8, 4.4, 4.8, Palet.WILG[2], {"e": 2.2})
	for i in range(n, v.size()):
		var w := Ruis.vlek(v[i]["x"] * 1.3 + 20, v[i]["y"] * 2.0 + v[i]["z"], 3.4, 4)
		v[i]["k"] = Palet.WILG[1] if w > 0.58 else (Palet.WILG[3] if w < 0.36 else Palet.WILG[2])
	for q in [[5, 10, 5, 3.4], [-4, 10, -6, 3.2]]:
		n = v.size()
		Vorm.ell(v, q[0], q[1], q[2], q[3], float(q[3]) * 0.95, q[3], Palet.WITHOUT[0], {"e": 2.2})
		for i in range(n, v.size()): if v[i]["y"] > int(q[1]): v[i]["k"] = Palet.LILA[3] if v[i]["y"] > int(q[1]) + 1 else Palet.LILA[2]
		Vorm.tak(v, Vector3(q[0], int(q[1]) + 3, q[2]), Vector3(q[0] - 2, int(q[1]) + 7, q[2]), 0.3, Palet.GRAS[5])
		Vorm.tak(v, Vector3(q[0], int(q[1]) + 3, q[2]), Vector3(q[0] + 2, int(q[1]) + 6, q[2] - 1), 0.3, Palet.GRAS[4])
	return v if int(p.get("beeld", 0)) == 0 else mol_erin(v, int(p["beeld"]))

## Een ton met appels.
static func ton(p := {}) -> Array:
	var v: Array = []
	for y in 15:
		var s := 5.4 + sin(PI * y / 14.0) * 1.5
		Vorm.cil(v, 0, y, 0, s, 1, IJZER[1] if y in [2, 12] else HOUT[3])
	for q in v: if q["k"] == HOUT[3] and posmod(int(q["x"]) - int(q["z"]), 4) == 0: q["k"] = HOUT[4]
	for i in 6:
		var q: Array = [[-3, -3], [3, -3], [-3, 3], [4, 3], [0, 0], [0, 6]][i]
		var y := 15.6 + (2.4 if i == 4 else 0.0) + (float([0, 1, 4, 0][int(p.get("beeld", 0)) % 4]) if i == 4 else 0.0)
		var k: Color = Palet.ROOD[2] if i != 2 else Palet.GRAS[2]
		var n := v.size()
		Vorm.ell(v, q[0], y, q[1], 2.6, 2.4, 2.6, k, {"e": 2.0})
		for w in range(n, v.size()): if v[w]["y"] > y + 1.4 and v[w]["x"] >= q[0]: v[w]["k"] = k.lerp(Color.WHITE, 0.28)
		Vorm.bx(v, q[0], y + 3, q[1], 1, 1, 1, HOUT[5])
		if i == 4 and int(p.get("beeld", 0)) >= 2:                     # er woont iemand in de bovenste appel
			Vorm.bx(v, q[0] + 2, y - 1, q[1] + 1, 2, 2, 2, Palet.WEI[1])
			Vorm.bx(v, q[0] + 3, y + 1, q[1] + 1, 2, 2, 2, Palet.WEI[1])
			Vorm.bx(v, q[0] + 5, y + 2, q[1] + 2, 1, 1, 1, OOG)
			Vorm.bx(v, q[0] + 3, y + 2, q[1] + 3, 1, 1, 1, OOG)
	return v

## Wat er boven het raam aan de balk te drogen hangt, plat getekend en schuin mee met de muur: een streng uien, een bos lavendel, een koperen pannetje en een takje laurier.
static func bosjes(_p := {}) -> Art.Plaat:
	var t := Penseel.new(72, 62)
	const UI := [Color("#FCE2AE"), Color("#F3BE78"), Color("#E29F58"), Color("#C37F45"), Color("#9C6238")]
	t.st([[8, 0], [8, 24]], 1.4, HOUT, {"toon": 2})                         # uien
	for q in [[4.5, 9], [11, 11], [4, 16.5], [11.5, 18.5], [7.5, 24]]:
		t.ov(q[0], q[1], 4.2, 3.9, UI, {"bol": true, "toon": 1})
		t.stip([[int(q[0]), int(q[1]) - 4], [int(q[0]), int(q[1]) - 5]], UI[3])
	var x := 25.0                                                           # lavendel
	var y := 8.0
	t.st([[x, y], [x, y + 5]], 1.3, HOUT, {"toon": 2})
	for i in 5:
		var d := (i - 2) * 1.0
		t.st([[x + d * 0.5, y + 5], [x + d * 2.1, y + 14]], 1.2, Palet.GRAS, {"toon": 5, "lijn": false})
		for j in 4: t.ov(x + d * (2.1 + j * 0.42), y + 14 + j * 2.0 + absf(d) * -0.6, 1.5, 1.4, Palet.LILA, {"toon": 2 + (i + j) % 2, "lijn": false})
	t.bk(x - 2.5, y + 5, x + 2.5, y + 8, Palet.PLEISTER, {"toon": 1})
	x = 41.0                                                                # een pannetje
	y = 16.0
	t.st([[x, y], [x, y + 12]], 2.0, IJZER, {"toon": 2})
	t.ov(x, y + 17, 7.6, 7.2, KOPER, {"toon": 1})
	t.ov(x, y + 17, 5.4, 5.0, KOPER, {"toon": 2, "lijn": false, "glad": true})
	t.ring(x, y + 17, 4.6, 4.2, 1.2, KOPER, {"van": -80, "tot": 10, "toon": 0, "lijn": false, "glad": true})
	x = 58.0                                                                # laurier
	y = 24.0
	t.st([[x, y], [x, y + 20]], 1.4, Palet.GRAS, {"toon": 5})
	for i in 5:
		for kant in [-1.0, 1.0]: t.ov(x + kant * 3.4, y + 5 + i * 3.6 + (1.2 if kant > 0 else 0.0), 3.7, 1.8, Palet.LOOF, {"hoek": kant * 32.0, "toon": 3 if (i + int(kant > 0)) % 2 else 2, "lijn": false})
	t.ov(x, y + 24, 1.9, 3.2, Palet.LOOF, {"toon": 2, "lijn": false})
	t.bk(x - 2, y + 1, x + 2, y + 3.4, Palet.ROOD, {"toon": 2})
	return Art.Plaat.new(t.klaar(), -6, 0)
