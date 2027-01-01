# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De vijf huizen van de praatstraat, hun deuren, de goot, de kar en wat er verder los is.
## Een huis is gebouwd met zijn voorkant op z = 0 (kijkt naar +z), breed langs x, en wordt aan het eind omgedraaid: dan kijkt het naar +x.
## De ramen, luiken, het glas en de rook komen uit plekken/markt/modellen.gd van Leesspel (zelfde licentie), wat aangepast.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const M := preload("res://plekken/praatstraat/maten.gd")
const Bever := preload("res://plekken/beverwerk/modellen.gd")

const OOG := Color("#4A3F47")
const WIT: Array = Palet.WITHOUT
const BINT := [Color("#A98464"), Color("#8E6B53"), Color("#74564A")]                  ## het donkere hout van het vakwerk
const PLANK := [Color("#A9D0D2"), Color("#90BCC4"), Color("#76A4B2"), Color("#5E879B")]   ## de blauwe planken van de schipper
const STEEN := [Color("#E3A98D"), Color("#CF8D77"), Color("#BC7868"), Color("#9F6259")]   ## de baksteen van het pakhuis
const ZINK := [Color("#D7DEE6"), Color("#B9C3D0"), Color("#98A3B6"), Color("#77829A")]
const GROEN := [Color("#A9CDA9"), Color("#7FAE8E"), Color("#5F9079"), Color("#4A7568")]
const PAARS := [Color("#D3BFE4"), Color("#A98CC6"), Color("#8568A6"), Color("#675086")]
const ROOD := [Color("#F0A08C"), Color("#DB6E60"), Color("#BC5150"), Color("#93414A")]
const BLAUW := [Color("#A8CBEA"), Color("#6C9CCB"), Color("#5080B1"), Color("#41658E")]
const GEEL := [Color("#FFEDB0"), Color("#F9D272"), Color("#E6B352"), Color("#BE8A45")]

static func tabel() -> Dictionary:
	return {"huis": huis, "deur": deur, "goot": goot, "brood": brood, "kar": kar, "klos": klos, "rook": rook, "drup": drup, "kuip": kuip,
		"regenton": regenton, "lantaarn": lantaarn, "haak": haak, "wimpel": wimpel, "mus": mus, "geranium": geranium, "niets": niets, "broodbord": broodbord, "ankerbord": ankerbord, "blikjes": blikjes, "klimop": klimop}

static func niets(_p := {}) -> Art.Plaat:
	return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een lange stenen pijp: een klein kopje en een dunne steel van wit aardewerk. `hoek` in radialen; 0 = de steel wijst naar rechts; `om` zet de kop aan de andere kant. Er regenen pijpenstelen.
static func pijpje(hoek: float, om := false) -> Image:
	var img := Image.create_empty(44, 44, false, Image.FORMAT_RGBA8)
	var klei := [Color("#FFFDF6"), Color("#F3E8DA"), Color("#D9C8C4")]
	for y in 44:
		for x in 44:
			var q := Vector2(x - 21.5, y - 21.5).rotated(-hoek)
			if om: q.y = -q.y
			var t := clampf((q.x + 9.0) / 27.0, 0.0, 1.0)
			var as_ := 5.0 - t * 4.5 + t * t * 1.5                                # de steel begint onder aan het kopje en loopt een beetje omhoog
			var k = null
			if q.x > -11.0 and q.x < 18.0 and absf(q.y - as_) < lerpf(1.7, 0.8, t): k = klei[0] if q.y < as_ else klei[1]
			if q.x > 15.5 and k != null: k = Color("#C98F7E")                    # het mondstuk is rood gelakt
			var kop := (q - Vector2(-12.5, -1.5)).rotated(0.20)                 # een flinke kop, open van boven
			var half := 4.6 - maxf(0.0, kop.y - 1.0) * 0.42 - maxf(0.0, -3.0 - kop.y) * 0.25
			if kop.y > -7.5 and kop.y < 7.5 and absf(kop.x) < half:
				k = klei[0] if kop.x < -0.6 else (klei[1] if kop.x < 2.6 else klei[2])
				if kop.y < -5.2: k = Color("#6E4F4C") if absf(kop.x) < half - 1.2 else klei[0]
				elif kop.y < -3.9: k = klei[2]
			if k != null: img.set_pixel(x, y, k)
	var uit: Image = img.duplicate()                                       # een dunne lila rand: zo lees je het wit ook op een witte gevel
	for y in 44: for x in 44:
		if img.get_pixel(x, y).a > 0.0: continue
		for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
			var q := Vector2i(x, y) + d
			if q.x >= 0 and q.y >= 0 and q.x < 44 and q.y < 44 and img.get_pixelv(q).a > 0.0:
				uit.set_pixel(x, y, Color("#85748F"))
				break
	return uit

## Een plat plaatje scheef gezet alsof het op een wand hangt. kant 1: langs x (rechts is omlaag), -1: langs z (rechts is omhoog).
static func _scheef(img: Image, kant: int) -> Image:
	var b := img.get_width()
	var h := img.get_height()
	var uit := Image.create_empty(b, h + b / 2 + 1, false, Image.FORMAT_RGBA8)
	for x in b:
		for y in h:
			var c := img.get_pixel(x, y)
			if c.a > 0.0: uit.set_pixel(x, y + (x / 2 if kant > 0 else (b - 1 - x) / 2), c)
	return uit

static func _plat(v: Array, rijen: Array, x: int, y: int, z: int, kl: Dictionary) -> void:
	for j in rijen.size():
		var r: String = rijen[j]
		for i in r.length():
			var k = kl.get(r[i])
			if k == null: continue
			if k is Array: Vorm.bx(v, x + r.length() - 1 - i, y + rijen.size() - 1 - j, z + k[1], 1, 1, k[2], k[0])       # omgedraaid: na de kwartslag klopt links weer
			else: Vorm.bx(v, x + r.length() - 1 - i, y + rijen.size() - 1 - j, z, 1, 1, 1, k)

static func _glas(nacht: bool, x: int, y: int) -> Color:
	if nacht: return Palet.LICHT if (x + y) % 5 else Palet.LICHT_D
	return Color("#E7EFF5") if posmod(x + y, 7) in [0, 1] else (Color("#B9CFE0") if y % 5 else Color("#A9C2D8"))

## Raam met kruis, vensterbank en open luiken.
static func _raam(v: Array, x: int, y: int, b: int, h: int, luik, nacht: bool, z := 1, lijst: Color = WIT[0]) -> void:
	Vorm.bx(v, x - 1, y - 1, z, b + 2, h + 2, 1, lijst)
	for i in b:
		for j in h:
			if i == b / 2 or j == h * 2 / 3: continue
			Vorm.bx(v, x + i, y + j, z, 1, 1, 1, _glas(nacht, x + i, y + j))
	Vorm.bx(v, x - 1, y - 2, z, b + 2, 1, 2, lijst.lerp(Palet.STEEN[3], 0.12))
	if luik != null:
		for x0 in [x - 5, x + b + 1]:
			Vorm.bx(v, x0, y - 1, z, 4, h + 2, 1, luik[3])
			for i in range(1, 3): for j in range(1, h + 1): if j != h / 2: Vorm.bx(v, x0 + i, y - 1 + j, z, 1, 1, 1, luik[2])

## Bloembak op een vensterbank.
static func _bak(v: Array, x: int, y: int, b: int, z: int, zaad: int) -> void:
	Vorm.bx(v, x, y, z, b, 3, 2, Palet.HOUT[3])
	Vorm.bx(v, x, y + 2, z, b, 1, 2, Palet.HOUT[2])
	for i in b:
		var h := Ruis.heel(i, x, zaad) % 4
		Vorm.bx(v, x + i, y + 3, z + i % 2, 1, 1 + int(h == 0), 1, [Palet.LOOF[3], ROOD[1], Palet.LOOF[2], ROOD[0]][h])
		if h == 2: Vorm.bx(v, x + i, y + 1, z + 2, 1, 2, 1, Palet.LOOF[4])

## Het gat van de deur met zijn lijst en een stoepje; de deur zelf is een los ding.
static func _deurgat(v: Array, x: int, b: int, h: int, lijst: Color, boog := false) -> void:
	var c := x + (b - 1) / 2.0
	for i in range(-1, b + 1):
		for y in range(0, h + 5):
			var r := (b - 1) / 2.0
			var d := Vector2(x + i - c, maxf(0.0, y - (h - r))).length()
			if boog and d > r + 2.4: continue
			if not boog and y > h + 1: continue
			Vorm.bx(v, x + i, y, 1, 1, 1, 1, lijst if y % 6 or not boog else lijst.lerp(Palet.STEEN[3], 0.3))
	Vorm.bx(v, x - 2, 0, 1, b + 4, 1, 4, Palet.STEEN[1])

## Het dak achter een gevel met de punt naar voren, en de zijmuur aan de linkerkant (die zie je als de buren lager zijn).
static func _dak(v: Array, b: int, h: int, nok: int, dak: Array, zij: Color, zaad: int, diep := 16) -> void:
	var c := (b - 1) / 2.0
	for z in range(-diep, 0):
		for x in b:
			var t := 1.0 - absf(x - c) / (c + 0.5)
			var y := h - 3 + roundi(t * (nok - h + 3))
			var k: Color = dak[3] if posmod(z, 4) == 0 else dak[1 + Ruis.heel(x / 3, floori(z / 4.0), zaad) % 2]
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, k)
		Vorm.bx(v, b - 1, 0, z, 1, h - 3, 1, zij)

static func _rand(v: Array, tops: PackedInt32Array, k: Color, z := 1) -> void:
	var b := tops.size()
	for x in b:
		var buur := mini(tops[maxi(0, x - 1)], tops[mini(b - 1, x + 1)])
		var y0 := mini(tops[x] - 2, buur - 1)
		Vorm.bx(v, x, y0, z, 1, tops[x] - y0 + 1, 1, k)
		v.append({"x": x, "y": tops[x], "z": z - 1, "k": k})

static func huis(p := {}) -> Array:
	var v: Array = []
	var n: bool = p.get("nacht", false)
	match p.get("wie", ""):
		"pakhuis": _pakhuis(v, n)
		"kleermaker": _kleermaker(v, n)
		"laag": _laag(v, n)
		"bakker": _bakker(v, n)
		"schipper": _schipper(v, n)
	return Vorm.draai(v)

# ------------------------------------------------------------------ 1. het pakhuis: hoog, van baksteen, met een hijsbalk

static func _pakhuis(v: Array, n: bool) -> void:
	const B := 30
	const H := 54
	var tops := PackedInt32Array()
	for x in B:
		var r := mini(x, B - 1 - x)
		tops.append(H + (mini(r, 11) if r < 12 else 15))
	_dak(v, B, H, H + 9, Palet.DAKPAN, STEEN[2], 4)
	for x in B:
		for y in tops[x]:
			var k: Color = STEEN[1]
			if y < 4: k = Palet.STEEN[3 if (x + 2) % 6 == 0 or y == 3 else 2]
			elif y in [27, 28, 49, 50]: k = Color("#F0DCC6")                      # banden van lichte steen
			elif y % 3 == 0: k = STEEN[1].lerp(STEEN[2], 0.35)
			elif Ruis.punt((x + (y / 3 % 2) * 2) / 4, y / 3, 3) < 0.20: k = STEEN[2]
			elif Ruis.punt((x + (y / 3 % 2) * 2) / 4, y / 3, 3) > 0.86: k = STEEN[0]
			v.append({"x": x, "y": y, "z": 0, "k": k})
	_rand(v, tops, Color("#F3E6D6"))
	_deurgat(v, 6, 14, 25, Color("#F3E6D6"), false)
	# een brede boog van lichte steen boven de dubbele deur
	for x in range(4, 23):
		for y in range(24, 36):
			var d := Vector2(x - 12.5, (y - 22) * 1.25).length()
			if d < 9.6 and y > 26: Vorm.bx(v, x, y, 1, 1, 1, 1, _glas(n, x, y) if d < 7.4 and x != 12 and x != 13 else Color("#F3E6D6"))
	# de laaddeuren op de verdieping, met ijzeren banden
	for y0 in [37]:
		Vorm.bx(v, 7, y0 - 1, 1, 12, 13, 1, Color("#F3E6D6"))
		for x in range(8, 18):
			for y in range(y0, y0 + 11): Vorm.bx(v, x, y, 1, 1, 1, 1, GROEN[3] if x in [12, 13] and x == 12 else (OOG.lerp(GROEN[3], 0.4) if y - y0 in [2, 8] else GROEN[2 if x % 2 else 1]))
	for x in [1, 22]: _raam(v, x, 38, 5, 8, null, n, 1, Color("#F3E6D6"))
	_raam(v, 24, 9, 5, 9, null, n, 1, Color("#F3E6D6"))
	_raam(v, 10, 55, 7, 7, null, n, 1, Color("#F3E6D6"))
	# de hijsbalk
	Vorm.bx(v, 13, 66, 0, 3, 3, 11, Palet.HOUT[4])
	Vorm.bx(v, 13, 68, 0, 3, 1, 11, Palet.HOUT[3])

# ------------------------------------------------------------------ 2. de kleermaker: vakwerk, met een verdieping die naar voren steekt

static func _kleermaker(v: Array, n: bool) -> void:
	const B := 28
	const H := 45
	var pl := Color("#F7EBD8")
	var pd := Color("#EADAC6")
	var tops := PackedInt32Array()
	for x in B: tops.append(H + mini(mini(x, B - 1 - x) + 1, 13))
	_dak(v, B, H, H + 12, PAARS, BINT[1], 7)
	for x in B:
		for y in 26:
			var k: Color = pl if Ruis.vlek(x, y, 8.0, 5) > 0.34 else pd
			if y < 4: k = Palet.STEEN[3 if (x + 4) % 6 == 0 or y == 3 else 2]
			v.append({"x": x, "y": y, "z": 0, "k": k})
	for z in 3:                                                            # de overstek, op klossen
		for x in B: Vorm.bx(v, x, 25, z, 1, 2, 1, BINT[1])
	for x in [0, 1, 13, 14, 26, 27]: Vorm.bx(v, x, 22, 0, 1, 3, 2, BINT[2])
	for x in B:
		for y in range(27, tops[x]):
			var k: Color = pl if Ruis.vlek(x + 40, y, 8.0, 5) > 0.34 else pd
			var r := mini(x, B - 1 - x)
			var hout := r < 2 or (y < H and x in [9, 18]) or y in [27, 36, 45] or (y > 27 and y < 36 and absi(r - (y - 28)) < 1 and r > 1 and r < 9)
			v.append({"x": x, "y": y, "z": 2, "k": BINT[1] if hout else k})
			if hout and (x + y) % 9 == 0: v[-1]["k"] = BINT[0]
	_rand(v, tops, BINT[2], 3)
	_raam(v, 11, 37, 6, 7, null, n, 3, WIT[0])
	_raam(v, 3, 37, 4, 7, null, n, 3, WIT[0])
	_raam(v, 21, 37, 4, 7, null, n, 3, WIT[0])
	_bak(v, 10, 33, 8, 3, 4)
	_deurgat(v, 2, 11, 21, BINT[1])
	# de etalage: een paspop met een half jasje, en rollen stof
	Vorm.bx(v, 15, 5, 1, 12, 17, 1, PAARS[2])
	for x in range(16, 26):
		for y in range(7, 21): Vorm.bx(v, x, y, 1, 1, 1, 1, Palet.LICHT if n else (Color("#F3E4D2") if posmod(x + y, 9) in [0, 1] else Color("#D9C3BE")))
	Vorm.bx(v, 15, 5, 1, 12, 2, 3, Palet.HOUT[3])
	Vorm.bx(v, 15, 6, 1, 12, 1, 3, Palet.HOUT[2])
	for q in [[23, PAARS[1]], [24, Palet.MINT[2]], [25, ROOD[1]]]: Vorm.bx(v, q[0], 7, 2, 1, 6 + (q[0] % 2) * 2, 1, q[1])
	Vorm.bx(v, 19, 7, 2, 1, 3, 1, Palet.HOUT[5])
	_plat(v, ["..o..", ".bbb.", "bbybb", ".byb.", ".bbb.", "bbbbb"], 17, 10, 2, {"b": BLAUW[2], "y": GEEL[1], "o": Palet.HOUT[3]})
	# een bord op de gevel: een klosje garen met een naald
	Vorm.bx(v, 15, 22, 1, 12, 1, 2, PAARS[3])

# ------------------------------------------------------------------ 3. het lage huisje: scheef, met een groot mossig dak

static func _laag(v: Array, n: bool) -> void:
	const B := 22
	const H := 23
	for x in B:
		for y in H:
			var k: Color = Color("#F6F0E8") if Ruis.vlek(x, y, 6.0, 9) > 0.36 else Color("#E6DCD6")
			if y < 5 - (x / 9): k = [Palet.STEEN[2], Palet.ROTS[2], Palet.STEEN[3]][Ruis.heel(x / 3, y / 2, 4) % 3]
			v.append({"x": x, "y": y, "z": 0, "k": k})
	# het dak loopt naar achteren omhoog; de nok zakt in het midden door
	for z in range(-17, 4):
		for x in range(-1, B + 1):
			var zak := 2.2 * sin(PI * clampf((x + 1.0) / (B + 1.0), 0.0, 1.0)) * clampf(-z / 16.0, 0.0, 1.0)
			var y := roundi(20.5 + (3 - z) * 0.98 - zak)
			var rij := floori((3 - z) / 3.0)
			var k: Color = [Color("#C98A6C"), Color("#BC7D63"), Color("#D39A7A")][Ruis.heel((x + rij % 2) / 3, rij, 6) % 3]
			if (3 - z) % 3 == 0: k = Color("#97615A")
			if Ruis.wolk(x + 30, z, 9.0, 3) > 0.56: k = Palet.MOS[2 if (x + z) % 3 else 3] if (3 - z) % 3 else Palet.MOS[4]
			Vorm.bx(v, x, y - 2, z, 1, 3, 1, k)
	for x in range(-1, B + 1): Vorm.bx(v, x, roundi(40.2 - 2.2 * sin(PI * clampf((x + 1.0) / (B + 1.0), 0.0, 1.0))), -18, 1, 2, 2, Color("#A86C5E"))
	# een dakkapel
	for x in range(8, 17):
		for y in range(27, 36):
			var dakje := y > 32 - absi(x - 12) / 2 + 1
			if y > 35 - absi(x - 12) * 2 / 3: continue
			Vorm.bx(v, x, y, -7, 1, 1, 6, Color("#A86C5E") if dakje else WIT[1])
	_raam(v, 10, 28, 5, 4, null, n, -1, WIT[0])
	Vorm.bx(v, 18, 35, -14, 4, 12, 4, Palet.BAKSTEEN[2])                    # de schoorsteen staat scheef
	Vorm.bx(v, 17, 45, -15, 6, 2, 6, Palet.STEEN[2])
	_deurgat(v, 5, 11, 15, Palet.HOUT[4], true)
	# een rond raampje
	for x in range(17, 22):
		for y in range(8, 14):
			var d := Vector2(x - 19, y - 10.5).length()
			if d < 2.0: Vorm.bx(v, x, y, 1, 1, 1, 1, _glas(n, x, y))
			elif d < 3.0: Vorm.bx(v, x, y, 1, 1, 1, 1, Palet.HOUT[4])

# ------------------------------------------------------------------ 4. de bakker: een trapgevel, een luifel, en brood in de etalage

static func _bakker(v: Array, n: bool) -> void:
	const B := 26
	const H := 41
	var tops := PackedInt32Array()
	for x in B: tops.append(H + mini(mini(x, B - 1 - x) / 3, 3) * 4)
	var g := [Color("#FFF1CF"), Color("#F9E3B4"), Color("#EBCB97"), Color("#D3AC7C")]
	_dak(v, B, H, H + 9, BLAUW, g[2], 5)
	for z in range(-14, 0): for y in H - 3: if Ruis.vlek(z, y, 6.0, 12) < 0.36: Vorm.bx(v, B - 1, y, z, 1, 1, 1, g[2].lerp(g[3], 0.6))
	for x in B:
		for y in tops[x]:
			var k: Color = g[1]
			if y < 4: k = Palet.STEEN[3 if (x + 1) % 6 == 0 or y == 3 else 2]
			elif Ruis.vlek(x + 80, y, 10.0, 2) < 0.32: k = g[1].lerp(g[2], 0.5)
			v.append({"x": x, "y": y, "z": 0, "k": k})
	_rand(v, tops, WIT[0])
	Vorm.bx(v, 0, H - 1, 1, B, 1, 1, WIT[1])
	_deurgat(v, 2, 11, 21, WIT[0])
	# etalage
	Vorm.bx(v, 14, 5, 1, 12, 18, 1, WIT[0])
	for x in range(15, 25):
		for y in range(8, 22): Vorm.bx(v, x, y, 1, 1, 1, 1, Palet.LICHT if n else (Color("#FFF0CE") if posmod(x + y, 9) in [0, 1] else Color("#E8C9A4")))
	Vorm.bx(v, 14, 5, 1, 12, 3, 3, Palet.HOUT[3])
	Vorm.bx(v, 14, 7, 1, 12, 1, 3, Palet.HOUT[1])
	# luifel, oranje met wit
	for z in range(1, 8):
		var y := 33 - (z - 1) * 2 / 3
		for x in range(14, B):
			var kl: Color = Palet.HERFST[2] if (x + 2) / 4 % 2 == 0 else WIT[0]
			Vorm.bx(v, x, y, z, 1, 1, 1, kl)
			if z == 7:
				Vorm.bx(v, x, y - 2, z, 1, 2, 1, kl)
				if (x + 2) % 4 in [1, 2]: Vorm.bx(v, x, y - 3, z, 1, 1, 1, kl)
	# een klein raam boven in de top
	_raam(v, 11, 43, 4, 5, null, n, 1, WIT[0])

# ------------------------------------------------------------------ 5. de schipper: blauwe planken, een patrijspoort, een stuurwiel

static func _schipper(v: Array, n: bool) -> void:
	const B := 22
	const H := 36
	var tops := PackedInt32Array()
	for x in B:
		var t := (mini(x, B - 1 - x) + 1.0) / 11.0
		tops.append(H + (roundi(1 + t * 5.0) if t < 0.34 else roundi(3.0 + 11.0 * sqrt(clampf((t - 0.34) / 0.62, 0.0, 1.0)))))
	_dak(v, B, H, H + 11, Palet.DAKPAN, PLANK[2], 6)
	for z in range(-16, 0): for y in range(0, H - 3, 4): Vorm.bx(v, B - 1, y, z, 1, 1, 1, PLANK[3])
	for x in B:
		for y in tops[x]:
			var k: Color = PLANK[1] if y % 4 != 3 else PLANK[2]
			if y % 4 == 0: k = PLANK[0]
			if y < 4: k = Palet.STEEN[3 if (x + 3) % 6 == 0 or y == 3 else 2]
			elif x in [0, B - 1]: k = WIT[0]
			elif Ruis.punt(x / 5, y / 4, 8) < 0.12: k = k.lerp(PLANK[3], 0.25)
			v.append({"x": x, "y": y, "z": 0, "k": k})
	_rand(v, tops, WIT[0])
	Vorm.bx(v, 0, H - 1, 1, B, 1, 1, WIT[1])
	_deurgat(v, 8, 11, 21, WIT[0])
	# patrijspoort van koper
	for x in range(0, 7):
		for y in range(9, 17):
			var d := Vector2(x - 3, y - 12.5).length()
			if d < 2.3: Vorm.bx(v, x, y, 1, 1, 1, 1, _glas(n, x, y))
			elif d < 3.5: Vorm.bx(v, x, y, 1, 1, 1, 1, GEEL[2])
	_raam(v, 5, 27, 4, 7, null, n, 1, WIT[0])
	_raam(v, 13, 27, 4, 7, null, n, 1, WIT[0])
	Vorm.bx(v, 3, 23, 1, 17, 1, 3, WIT[0])                                 # een lijst boven de deur
	Vorm.bx(v, 8, 38, 1, 6, 1, 1, WIT[1])

# ------------------------------------------------------------------ de deuren

## Een deur: rij (vier kleuren), b, h, vorm ("recht" "boog" "dubbel"), open, ogen (iemand kijkt), nacht. De hoek is rechtsonder.
static func deur(p := {}) -> Array:
	var v: Array = []
	var rij: Array = p.get("rij", ROOD)
	var b: int = p.get("b", 11)
	var h: int = p.get("h", 21)
	var vorm: String = p.get("vorm", "recht")
	var open: bool = p.get("open", false)
	var nacht: bool = p.get("nacht", false)
	var r := (b - 1) / 2.0
	var binnen := func(x: int, y: int) -> bool: return vorm != "boog" or Vector2(x - r, maxf(0.0, y - (h - r - 1.0))).length() <= r + 0.3
	var blad := func(x: int, y: int) -> Color:
		var bb := b / 2 if vorm == "dubbel" else b
		var i := x % bb if vorm == "dubbel" else x
		if i == 0 or i == bb - 1 or y == 0 or y >= h - 1: return rij[2]
		if vorm == "boog":                                                  # brede planken met twee banden
			if y in [3, 4, 11, 12]: return OOG.lerp(rij[3], 0.45)
			return rij[3] if i % 3 == 0 else rij[1]
		if y in [9, 10, 11]: return rij[2]
		if vorm != "dubbel" and y > 12 and y < h - 2: return _glas(nacht, x, y) if i != bb / 2 else rij[2]
		if y == 1 or y == h - 2 or (vorm != "dubbel" and i == bb / 2): return rij[2]
		return rij[1] if (i > 1 and i < bb - 2) else rij[2].lerp(rij[1], 0.4)
	if not open:
		for x in b: for y in h: if binnen.call(x, y): v.append({"x": x, "y": y, "z": 1, "k": blad.call(x, y)})
		if vorm == "dubbel": for q in [b / 2 - 2, b / 2 + 1]: Vorm.bx(v, q, 9, 2, 1, 3, 1, GEEL[1])
		else: Vorm.bx(v, b - 3, 9, 2, 1, 2, 1, GEEL[1])
		if p.has("bel"): Vorm.bx(v, b / 2, 14, 2, 1, 1, 1, GEEL[1])
		return Vorm.draai(v)
	# open: je kijkt een gang in. Een gewone deur staat naar buiten, met zijn scharnier rechts; een dubbele ligt plat tegen de muur
	var gang: Array = [Color("#9A7A70"), Color("#735863"), Color("#5E4A5C")] if not nacht else [Palet.LICHT, Palet.LICHT_D, Palet.LICHT_D]
	for x in b:
		for y in h:
			if not binnen.call(x, y): continue
			var k: Color = gang[2] if y > h * 0.62 else gang[1]
			if y < 3: k = Color("#B08C70") if (x + y) % 4 else Color("#9A7862")
			elif x < 3: k = gang[0]                                         # de wand vangt licht
			v.append({"x": x, "y": y, "z": 1, "k": k})
	if vorm == "dubbel":
		for q in [[4, 3, 4, 4], [4, 7, 3, 3], [8, 3, 4, 3]]:                # kisten in het pakhuis
			Vorm.bx(v, q[0], q[1], 1, q[2], q[3], 1, Palet.HOUT[3])
			Vorm.bx(v, q[0], q[1] + q[3] - 1, 1, q[2], 1, 1, Palet.HOUT[1])
	elif not p.get("ogen", false):
		Vorm.bx(v, b - 4, h - 8, 1, 2, 3, 1, GEEL[0] if not nacht else Palet.VUUR)   # een lampje in de gang
		Vorm.bx(v, b - 4, h - 5, 1, 1, 2, 1, OOG)
	if p.get("ogen", false):
		var oy := 13 if vorm == "dubbel" else h / 2 - 1
		for x in [b / 2 - 4, b / 2 + 1]:
			Vorm.bx(v, x, oy + 1, 1, 4, 2, 1, WIT[0])
			Vorm.bx(v, x + 1, oy, 1, 2, 4, 1, WIT[0])
			Vorm.bx(v, x + 1, oy + 1, 1, 2, 2, 1, OOG)
	if vorm == "dubbel":
		var br := b / 2
		for x in br:
			for y in h:
				v.append({"x": b + x, "y": y, "z": 2, "k": blad.call(x, y)})
				v.append({"x": -br + x, "y": y, "z": 2, "k": blad.call(x, y)})
	else:
		for z in range(1, b):
			for y in h:
				if binnen.call(z, y): v.append({"x": 0, "y": y, "z": z + 1, "k": blad.call(z, y)})
		Vorm.bx(v, 1, 9 if h > 16 else 7, b - 1, 1, 2, 1, GEEL[1])
	return Vorm.draai(v)

# ------------------------------------------------------------------ de goot en de regenpijp

## De goot langs het lage dak (breed langs x), met een pijp die links naar beneden komt. 0 gewoon; 1 2 3 er zakt een bult door de pijp; 4 plop: een kikker; 5 plop: een eendje.
static func goot(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	const B := 21
	for x in range(-1, B + 2):
		var y := 19 - (x * 2 / B)                                             # hij hangt een beetje scheef
		Vorm.bx(v, x, y, 2, 1, 1, 2, ZINK[2])
		Vorm.bx(v, x, y, 4, 1, 3, 1, ZINK[1])
		if x % 8 == 3: Vorm.bx(v, x, y, 4, 1, 3, 1, ZINK[3])
		v.append({"x": x, "y": y + 2, "z": 4, "k": ZINK[0]})
	Vorm.bx(v, B + 1, 15, 2, 2, 5, 3, ZINK[2])
	var bult: int = [-9, 12, 8, 4, -9, -9][k]
	for y in range(3, 16):
		var dik := 1 if absi(y - bult) < 2 else 0
		Vorm.bx(v, B + 1 - dik, y, 2 - 0, 2 + dik * 2, 1, 2 + dik, ZINK[1] if y % 5 else ZINK[3])
	Vorm.bx(v, B + 1, 1, 2, 2, 3, 3, ZINK[1])
	Vorm.bx(v, B + 1, 1, 5, 2, 2, 2, ZINK[2])                               # het tuitje
	Vorm.bx(v, B + 1, 2, 5, 2, 1, 2, ZINK[0])
	if k == 4:
		var g: Array = Palet.WEI
		Vorm.ell(v, B + 2, 2.4, 11, 3.2, 2.6, 3.4, g[3], {"e": 2.4, "ymin": 0})
		Vorm.ell(v, B + 2, 4.6, 12.4, 2.8, 1.8, 2.4, g[2], {"e": 2.4})
		for x in [B, B + 4]:
			Vorm.bx(v, x, 6, 12, 1, 2, 2, WIT[0])
			Vorm.bx(v, x, 6, 14, 1, 1, 1, OOG)
		for x in [B - 1, B + 5]: Vorm.bx(v, x, 0, 11, 1, 1, 4, g[4])
	var uit := Vorm.draai(v)
	if k == 5: Bever._eendje(uit, 9, -1, B + 2, 1.0, 1)                      # een houten eendje van Bever, rechtstreeks uit de goot
	return uit

## Een druppel uit het tuitje, 5 beeldjes.
static func drup(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(15, 14, false, Image.FORMAT_RGBA8)
	var w := Color("#EAF6FA")
	var c := Color("#A9CFE4")
	match k:
		0: img.set_pixel(7, 1, w)
		1:
			for j in 3: img.set_pixel(7, 3 + j, w if j else c)
		2:
			for x in [5, 6, 8, 9]: img.set_pixel(x, 9, w)
			for q in [[4, 6], [10, 7], [7, 5]]: img.set_pixel(q[0], q[1], c)
		3:
			for x in range(3, 12): img.set_pixel(x, 8 if absi(x - 7) < 3 else 9, c)
			for x in range(4, 11): img.set_pixel(x, 11, c)
		4:
			for x in [1, 2, 3, 11, 12, 13]: img.set_pixel(x, 9, c)
			for x in range(4, 11): img.set_pixel(x, 12, c)
	return Art.Plaat.new(img, -7, -9)

# ------------------------------------------------------------------ in en aan de huizen

## Het brood in de etalage. 0 gewoon, 1 twee oortjes erachter, 2 een muis kijkt, 3 een hap eruit.
static func brood(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	var h: Array = Palet.HERFST
	# onder: twee broden en een bolletje; boven op een plankje: drie bolletjes
	for q in [[0, 4], [5, 4]]:
		Vorm.bx(v, q[0], 0, 0, q[1], 3, 2, h[3])
		Vorm.bx(v, q[0], 2, 0, q[1], 1, 2, h[2])
		Vorm.bx(v, q[0] + 1, 3, 0, q[1] - 2, 1, 1, h[2])
		Vorm.bx(v, q[0] + 1, 2, 2, 1, 1, 1, h[0])
	Vorm.bx(v, 0, 7, 0, 10, 1, 1, Palet.HOUT[2])
	for x in [0, 4, 7]:
		Vorm.bx(v, x, 8, 0, 3, 2, 1, h[2])
		Vorm.bx(v, x + 1, 10, 0, 1, 1, 1, h[1])
	if k in [1, 2]:
		var m := [Color("#D9CDD6"), Color("#B9ABBD")]
		var y := 3 if k == 1 else 4
		for x in [1, 5]: Vorm.bx(v, x, y + 1, 1, 2, 2, 1, m[1])
		if k == 2:
			Vorm.bx(v, 2, 3, 1, 4, 3, 1, m[0])
			for x in [2, 5]: Vorm.bx(v, x, 4, 2, 1, 1, 1, OOG)
			Vorm.bx(v, 3, 3, 2, 2, 1, 1, Palet.ROZE[2])
	if k == 3:
		v = v.filter(func(q): return not (q["x"] in [5, 6] and q["y"] in [2, 3, 1] and q["z"] >= 0 and q["y"] > 7 - q["x"]))
		Vorm.bx(v, 6, 0, 0, 1, 2, 1, h[0])
	return Vorm.draai(v)

## Het uithangbord van de kleermaker: een grote klos paars garen met een naald erdoor, in de top van zijn gevel. 0 en 1: hij draait.
static func klos(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(26, 24, false, Image.FORMAT_RGBA8)
	for y in range(1, 22):
		for x in range(2, 20):
			var c := Color(0, 0, 0, 0)
			var half := 8.0 if y < 5 or y > 17 else 6.0
			if absf(x + 0.5 - 11.0) > half: continue
			if y < 5 or y > 17: c = Palet.HOUT[1] if y in [1, 18] else (Palet.HOUT[2] if x > 5 else Palet.HOUT[3])
			else:
				c = PAARS[1] if x > 12 else PAARS[2]
				if x < 7: c = PAARS[3]
				if posmod(y * 2 + x + k * 2, 6) < 2: c = c.lerp(PAARS[0], 0.55)      # de draad loopt schuin om de klos
			img.set_pixel(x, y, c)
	for i in 21:                                                            # de naald
		var q := Vector2(23, 1).lerp(Vector2(9, 21), i / 20.0)
		for d in 2: img.set_pixel(int(q.x) + d, int(q.y), ZINK[0] if d else Color("#8793AC"))
	img.set_pixel(22, 3, PAARS[2])
	for i in 9: img.set_pixel(24 - (i / 3) % 2, 4 + i, PAARS[1])            # en het eindje draad
	return Art.Plaat.new(_scheef(_omlijn(img), -1), -4, -6)

## Een groot brood op de gevel van de bakker.
static func broodbord(_p := {}) -> Art.Plaat:
	var img := Image.create_empty(33, 18, false, Image.FORMAT_RGBA8)
	var h: Array = Palet.HERFST
	for y in 18:
		for x in 33:
			var q := Vector2((x - 16.0) / 14.6, (y - 9.0) / (7.6 if y < 9 else 6.6))
			if pow(absf(q.x), 2.4) + pow(absf(q.y), 2.4) > 1.0: continue
			var k: Color = h[2] if y < 9 else h[3]
			if y < 4: k = h[1]
			if y > 13: k = h[4]
			var s := posmod(x + (y - 9) / 2 + 1, 8)
			if y > 2 and y < 11 and x > 4 and x < 29 and s < 3: k = Color("#FFEBC4") if s == 1 else h[0]
			img.set_pixel(x, y, k)
	return Art.Plaat.new(_scheef(_omlijn(img), -1), 0, 0)

## Het anker in de top van de schipper.
static func ankerbord(_p := {}) -> Art.Plaat:
	var rijen := ["......bbb......", ".....bb.bb.....", ".....bb.bb.....", "......bbb......", "...bbbbbbbbb...", "...bbbbbbbbb...", "......bbb......", "......bbb......", "......bbb......", "b.....bbb.....b", "bb....bbb....bb", "bbb...bbb...bbb", ".bbb..bbb..bbb.", "..bbbbbbbbbbb..", "....bbbbbbb....", "......bbb......"]
	var img := Image.create_empty(15, 16, false, Image.FORMAT_RGBA8)
	for y in 16: for x in 15: if rijen[y][x] == "b": img.set_pixel(x, y, Color("#4B5F83") if x < 9 else Color("#5F779E"))
	return Art.Plaat.new(_scheef(img, -1), 0, 0)

## Twee blikjes aan een touw, van raam naar raam: zo praten de kleermaker en de bakker met elkaar. 0 stil, 1 tot 3 er loopt een trilling doorheen.
static func blikjes(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var naar := Vector2(p.get("dx", 90), p.get("dy", -50))
	var img := Image.create_empty(int(absf(naar.x)) + 16, int(absf(naar.y)) + 34, false, Image.FORMAT_RGBA8)
	var nul := Vector2(8, absf(naar.y) + 10)
	var blik := func(m: Vector2, kleur: Array) -> void:
		for y in 7:
			for x in 6:
				var c: Color = kleur[0] if x > 3 else kleur[1]
				if y in [0, 6]: c = ZINK[0] if x > 1 else ZINK[1]
				img.set_pixel(int(m.x) - 3 + x, int(m.y) - 3 + y, c)
	blik.call(nul, [ROOD[0], ROOD[1]])
	blik.call(nul + naar, [Palet.MINT[1], Palet.MINT[3]])
	img = _omlijn(img)
	for i in 240:
		var t := i / 239.0
		var tril := 0.0
		if k > 0 and absf(t - (k - 0.5) / 3.0) < 0.20: tril = sin(t * 60.0) * 2.2
		var q := (nul + Vector2(2, 0)).lerp(nul + naar - Vector2(3, 0), t) + Vector2(0, sin(PI * t) * 11.0 + tril)
		img.set_pixel(int(q.x), int(q.y), Palet.HOUT[5])
	return Art.Plaat.new(img, -int(nul.x), -int(nul.y))

## Klimop op de zijmuur van de bakker, boven het lage dak: op de wand die naar linksonder kijkt.
static func klimop(_p := {}) -> Array:
	var v: Array = []
	for x in range(-13, 1):
		for y in 16:
			var dicht := Ruis.wolk(x, y, 4.0, 3) + (x + 13) * 0.030 - absf(y - 5.0) * 0.030
			if dicht < 0.56: continue
			var r := Ruis.heel(x, y, 6) % 5
			Vorm.bx(v, x, y, 0, 1, 1, 1 + int(r == 0), Palet.LOOF[[2, 3, 4, 3, 5][r]])
	return v

## Touw met een haak aan de hijsbalk, 4 beeldjes: het schommelt.
static func haak(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(23, 50, false, Image.FORMAT_RGBA8)
	var zw: float = [0.0, 1.4, 0.0, -1.4][k]
	for y in 38:
		var x := 11 + roundi(zw * y / 38.0)
		img.set_pixel(x, y, Palet.HOUT[1])
		img.set_pixel(x + 1, y, Palet.HOUT[4])
	var x0 := 11 + roundi(zw)
	for q in [[0, 38], [1, 38], [0, 39], [1, 39], [0, 40], [1, 41], [2, 42], [2, 43], [1, 44], [0, 45], [-1, 45], [-2, 44], [-3, 43], [-3, 42]]:
		for d in 2: img.set_pixel(x0 + q[0], q[1] + d, Palet.GROT[4] if d else Palet.GROT[2])
	return Art.Plaat.new(img, -11, 0)

## Een wimpel op het dak van de schipper, 4 beeldjes.
static func wimpel(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(30, 34, false, Image.FORMAT_RGBA8)
	for y in range(2, 34):
		img.set_pixel(3, y, Palet.HOUT[1])
		img.set_pixel(4, y, Palet.HOUT[4])
	for x in 22:
		var golf := roundi(sin(x * 0.42 - k * PI / 2.0) * minf(2.0, x * 0.2))
		var hoog := 9 - x * 7 / 22
		for y in hoog:
			var c: Color = ROOD[1] if y < hoog / 2.0 else WIT[0]
			if cos(x * 0.42 - k * PI / 2.0) < -0.2: c = c.darkened(0.10)
			img.set_pixel(5 + x, 5 + x * 3 / 22 + y + golf, c)
	for q in [[3, 1], [4, 1], [3, 0], [4, 0]]: img.set_pixel(q[0], q[1], GEEL[1])
	return Art.Plaat.new(_omlijn(img), -4, -33)

static func _omlijn(img: Image) -> Image:
	var uit: Image = img.duplicate()
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5: continue
			for d: Vector2i in [Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 0), Vector2i(-1, 0)]:
				var q := Vector2i(x, y) + d
				if q.x < 0 or q.y < 0 or q.x >= img.get_width() or q.y >= img.get_height(): continue
				var c := img.get_pixelv(q)
				if c.a > 0.5:
					uit.set_pixel(x, y, Color(c.r * 0.60, c.g * 0.58, c.b * 0.64))
					break
	return uit

## Rook uit de scheve schoorsteen, 4 beeldjes: wolkjes die groter en dunner worden.
static func rook(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(40, 54, false, Image.FORMAT_RGBA8)
	for i in 4:
		var t := (i + k / 4.0) / 4.0
		var r := 1.8 + t * 4.4
		var m := Vector2(6 + t * 22.0 + sin(t * 9.0) * 1.6, 50 - t * 44.0 + t * t * 8.0)
		for y in 54:
			for x in 40:
				var d := minf(Vector2(x - m.x, y - m.y).length() / r, Vector2(x - m.x - r * 0.8, (y - m.y - r * 0.3) * 1.1).length() / (r * 0.75))
				if d < 1.0 and (t < 0.62 or (x + y) % 2): img.set_pixel(x, y, Color("#FBF6F4") if x - m.x + (m.y - y) > -r * 0.5 else Color("#DDD3DE"))
	return Art.Plaat.new(img, -6, -51)

# ------------------------------------------------------------------ op straat

## Een handkar met pompoenen en kisten appels, lang langs x. 0 gewoon, 1 een pompoen wipt op, 2 er zit een egeltje onder, 3 het lacht.
static func kar(p := {}) -> Array:
	var v: Array = []
	var k: int = p.get("beeld", 0)
	Vorm.bx(v, -13, 7, -6, 26, 2, 13, Palet.HOUT[3])
	for z in [-7, 7]:
		Vorm.bx(v, -13, 8, z, 26, 5, 1, BLAUW[2])
		Vorm.bx(v, -13, 12, z, 26, 1, 1, BLAUW[0])
		for x in [-13, -1, 12]: Vorm.bx(v, x, 7, z, 1, 6, 1, BLAUW[3])
	for x in [-14, 13]:
		Vorm.bx(v, x, 8, -7, 1, 5, 15, BLAUW[1])
		Vorm.bx(v, x, 12, -7, 1, 1, 15, BLAUW[0])
	for z in [-9, 8]:                                                        # grote wielen met spaken
		for x in range(-8, 9):
			for y in range(-8, 9):
				var d := Vector2(x, y).length()
				if d > 7.7: continue
				var hoek := fposmod(Vector2(x, y).angle() + 0.2, TAU / 6.0)
				var spaak := d < 2.0 or hoek * d < 1.2
				if d < 6.2 and not spaak: continue
				Vorm.bx(v, x - 1, y + 8, z, 1, 1, 2, Palet.HOUT[5] if d > 6.6 else (GEEL[2] if d < 1.6 else Palet.HOUT[2]))
	for z in [-6, 6]: Vorm.bx(v, 14, 9, z, 9, 1, 1, Palet.HOUT[3])
	Vorm.bx(v, 22, 9, -6, 1, 1, 13, Palet.HOUT[2])
	Vorm.bx(v, 11, 0, 0, 2, 8, 2, Palet.HOUT[4])
	Vorm.bx(v, -12, 9, -6, 25, 1, 13, Palet.HOUT[4])
	# een kist appels
	Vorm.bx(v, 3, 9, -5, 9, 5, 11, Palet.HOUT[1])
	Vorm.bx(v, 3, 11, 5, 9, 1, 1, Palet.HOUT[3])
	for i in 4: for j in 5:
		var kl: Color = [ROOD[1], ROOD[2], Palet.WEI[2], ROOD[1]][Ruis.heel(i, j, 5) % 4]
		Vorm.bx(v, 4 + i * 2, 14, -4 + j * 2, 1 + (i + j) % 2, 1 + (i * j) % 2, 2, kl)
	# pompoenen
	_pompoen(v, -8, 13, -1, 5.2)
	_pompoen(v, -1, 12, 3, 3.6)
	var y0 := 21 + (4 if k in [1, 2, 3] else 0)
	if k == 0: _pompoen(v, -5, 21, 0, 3.8)
	else:
		_pompoen(v, -5, y0 + 4, 0, 3.8)
		if k > 1:
			Vorm.ell(v, -5, 21, 0, 3.6, 3.4, 3.6, Color("#9A7864"), {"e": 2.3})
			Vorm.ell(v, -4, 20.4, 2.6, 2.6, 2.2, 2.4, Color("#EBCFAE"), {"e": 2.3})
			for x in [-6, -3]:
				if k == 2: Vorm.bx(v, x, 21, 4, 1, 2, 1, OOG)
				else: Vorm.bx(v, x, 22, 4, 2, 1, 1, OOG)
			Vorm.bx(v, -4, 20, 5, 1, 1, 1, OOG)
		else:
			for x in [-6, -3]: Vorm.bx(v, x, 21, 3, 1, 1, 1, WIT[0])
	return Vorm.draai(v) if p.get("om", false) else v

static func _pompoen(v: Array, x: float, y: float, z: float, r: float) -> void:
	var n := v.size()
	Vorm.ell(v, x, y, z, r, r * 0.8, r, Palet.HERFST[2], {"e": 2.3})
	for i in range(n, v.size()):
		var h := fposmod(atan2(v[i]["z"] - z, v[i]["x"] - x) + 0.3, TAU / 8.0)
		if h < 0.22: v[i]["k"] = Palet.HERFST[3]
		elif h > 0.40 and h < 0.62: v[i]["k"] = Palet.HERFST[1]
	Vorm.bx(v, x, y + r * 0.8, z, 1, 2, 1, Palet.LOOF[5])

## Een kuip met een rond boompje.
static func kuip(p := {}) -> Array:
	var v: Array = []
	var m: float = p.get("maat", 1.0)
	Vorm.cil(v, 0, 0, 0, 4.4 * m, roundi(8 * m), Palet.HOUT[3], 5.2 * m)
	for q in v:
		if q["y"] in [1, roundi(8 * m) - 2]: q["k"] = ZINK[3]
		elif (int(q["x"]) + int(q["z"]) * 3 + 60) % 4 == 0: q["k"] = Palet.HOUT[4]
	Vorm.cil(v, 0, roundi(8 * m) - 1, 0, 3.8 * m, 1, Palet.AARDE[4])
	Vorm.bx(v, 0, roundi(8 * m), 0, 1, roundi(7 * m), 1, Palet.HOUT[5])
	Vorm.loof(v, 0, 18 * m, 0, 6.4 * m, 6.6 * m, 6.4 * m, Palet.LOOF.slice(1), {"zaad": p.get("zaad", 3), "ruw": 0.25})
	return v

## Een regenton onder de pijp.
static func regenton(_p := {}) -> Array:
	var v: Array = []
	Vorm.cil(v, 0, 0, 0, 4.0, 11, Palet.HOUT[2], 4.0)
	for q in v:
		if q["y"] in [2, 8]: q["k"] = ZINK[3]
		elif (int(q["x"]) + int(q["z"]) * 2 + 60) % 3 == 0: q["k"] = Palet.HOUT[3]
	Vorm.cil(v, 0, 10, 0, 3.0, 1, Palet.WATER[3])
	return v

## Een lantaarn op een paal; aan als het nacht is.
static func lantaarn(p := {}) -> Array:
	var v: Array = []
	var k := [Color("#7D879C"), Color("#5F687F"), Color("#4C536A")]
	Vorm.bx(v, -3, 0, -3, 6, 2, 6, k[2])
	Vorm.bx(v, -2, 2, -2, 4, 3, 4, k[1])
	Vorm.bx(v, -1, 5, -1, 2, 29, 2, k[1])
	Vorm.bx(v, -2, 20, -2, 4, 1, 4, k[2])
	Vorm.bx(v, -3, 33, -3, 6, 1, 6, k[2])
	Vorm.bx(v, -3, 34, -3, 6, 7, 6, Palet.LICHT if p.get("aan", false) else Color("#FCEFC8"))
	for q in [[-3, -3], [2, -3], [-3, 2], [2, 2]]: Vorm.bx(v, q[0], 34, q[1], 1, 7, 1, k[1])
	Vorm.bx(v, -4, 41, -4, 8, 1, 8, k[2])
	Vorm.bx(v, -3, 42, -3, 6, 1, 6, k[1])
	Vorm.bx(v, -2, 43, -2, 4, 1, 4, k[1])
	Vorm.bx(v, -1, 44, -1, 2, 2, 2, k[0])
	return v

## Een bak geraniums voor vooraan.
static func geranium(p := {}) -> Array:
	var v: Array = []
	Vorm.bx(v, -13, 0, -6, 26, 9, 12, Palet.HOUT[3])
	Vorm.bx(v, -14, 9, -7, 28, 2, 14, Palet.HOUT[2])
	Vorm.loof(v, -6, 13, 0, 8, 6, 7, Palet.LOOF.slice(1), {"zaad": 5})
	Vorm.loof(v, 6, 14, 0, 8, 7, 7, Palet.LOOF.slice(1), {"zaad": 8})
	for i in 26:
		var x := -12 + Ruis.heel(i, 1, 4) % 25
		var z := -6 + Ruis.heel(i, 2, 4) % 13
		var y := 17 + Ruis.heel(i, 3, 4) % 4
		Vorm.bx(v, x, y, z, 2, 2, 2, [ROOD[1], ROOD[0], ROOD[2]][i % 3])
	return v

## Een musje. 0 zit, 1 kijkt om, 2 pikt, 3 vliegt op.
static func mus(p := {}) -> Art.Plaat:
	var kl := {"b": Color("#B98A6C"), "d": Color("#8A6250"), "w": Color("#F3E4D0"), "k": OOG, "s": Palet.HERFST[3]}
	var r: Array = [["....bbb...", "...bbkb...", "ss.bwwbs..", ".ddbwwb...", ".dddbwww..", "..ddbwwd..", "...s.s...."],
		["...bbb....", "...bkbb...", "..sbwwb...", ".ddbwwb...", ".dddbwww..", "..ddbwwd..", "...s.s...."],
		["..........", "..d.......", ".ddd.bb...", ".ddbbwbb..", "..dbwwbkb.", "...bww.s..", "...s.s...."],
		[".dd...dd..", "..ddbbd...", "...dbkb...", "....wwbs..", "...bwwb...", "..d.bb....", ".........."]][int(p.get("beeld", 0))]
	r = r.map(func(q: String) -> String: return q.replace("ss.", "..."))
	var img := Image.create_empty(12, 9, false, Image.FORMAT_RGBA8)
	for y in r.size(): for x in (r[y] as String).length(): if r[y][x] != ".": img.set_pixel(x + 1, y + 1, kl[r[y][x]])
	return Art.Plaat.new(_omlijn(img), -5, -7)
