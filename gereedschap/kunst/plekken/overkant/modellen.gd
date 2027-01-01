# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen modellen van de overkant: de bakkerij met zijn etalage, het vissershuis, de pontbel, de wachtbank, de roeiboot, de bakfiets en het schaap.
## Raam, deur en luik komen uit plekken/gracht/gevels.gd, de straatlamp uit plekken/gracht/modellen.gd: het is dezelfde stad.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const G := preload("res://plekken/gracht/gevels.gd")
const Gracht := preload("res://plekken/gracht/modellen.gd")
const Schaap := preload("res://plekken/overkant/schaap.gd")
const Markt := preload("res://plekken/marktplein/modellen.gd")
const WIT: Array = Palet.WITHOUT
const INKT := Color("#575B70")
const TEER := [Color("#7C9894"), Color("#5B7A78"), Color("#456363"), Color("#365052"), Color("#2C4145")]      ## geteerd hout
const PAN := [Color("#F2B08F"), Color("#E29478"), Color("#CC7C68"), Color("#A9635A")]
const BOOT := [Color("#B9D3D8"), Color("#8DB3BF"), Color("#66929F"), Color("#4C7584"), Color("#3B5D6C")]

const BB := 40                      ## de bakkerij: zo breed
const BH := 21                      ## en zo hoog is de muur
const ETALAGE := [17, 6, 20, 13]    ## x, y, breed, hoog

static func tabel() -> Dictionary:
	return {"bakkerij": bakkerij, "etalage": etalage, "vissershuis": vissershuis, "laatste_raam": laatste_raam, "pontbel": pontbel, "wachtbank": wachtbank, "roeiboot_": roeiboot, "bakfiets": bakfiets,
		"straatlamp": Gracht.straatlamp, "schaapje": schaapje, "rook": Markt.rook, "netten": netten, "meerpaal": meerpaal, "vogel": vogel, "boom_": boom, "rietkraag": rietkraag, "halmen": halmen}

static func _om(v: Array, p: Dictionary) -> Array: return Vorm.draai(v) if p.get("om", false) else v

## Een dakvlak met pannen dat vanaf de goot schuin omhoog gaat, naar achteren. langs x, van z = `voor` af.
static func _pannen(v: Array, x0: int, b: int, y0: int, voor: int, lang: int, zaad: int) -> void:
	for i in lang:
		for x in b:
			var k: Color = PAN[1 + Ruis.heel(x / 3, i / 2, zaad) % 2]
			if i % 3 == 0: k = PAN[3]
			elif posmod(x + (i / 3 % 2), 3) == 0: k = PAN[2].lerp(PAN[3], 0.35)
			if Ruis.vlek(x * 1.0 + zaad * 30.0, i * 2.0, 9.0, zaad) > 0.74: k = k.lerp(Palet.MOS[3], 0.45)
			Vorm.bx(v, x0 + x, y0 + i, voor - i, 1, 1, 1, k)
			if i > 0: Vorm.bx(v, x0 + x, y0 + i - 1, voor - i, 1, 1, 1, k)

## De bakkerij: laag, wit, met een groot dak tot bijna op de grond. Het raam is leeg gelaten: daar hoort `etalage`. Op de dakrand staat een houten brood.
static func bakkerij(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	for x in BB:
		for y in BH:
			var k: Color = Palet.PLEISTER[1]
			if y < 4: k = TEER[2] if y < 3 else TEER[1]
			elif Ruis.vlek(x + 13.0, y * 1.0, 9.0, 4) < 0.30: k = Palet.PLEISTER[2]
			Vorm.bx(v, x, y, 0, 1, 1, 1, k)
	Vorm.bx(v, 0, BH - 1, 1, BB, 1, 1, WIT[1])
	G.deur(v, 3, G.GROEN, nacht)
	# de lijst van de etalage en een bankje eronder
	var e: Array = ETALAGE
	Vorm.bx(v, e[0] - 1, e[1] - 1, 1, e[2] + 2, e[3] + 2, 1, WIT[0])
	Vorm.bx(v, e[0] - 2, e[1] - 2, 1, e[2] + 4, 1, 4, Palet.HOUT[2])
	Vorm.bx(v, e[0] - 2, e[1] + e[3] + 1, 1, e[2] + 4, 1, 2, WIT[1])
	# het dak, met een dakkapel
	_pannen(v, -1, BB + 2, BH - 1, 3, 17, 3)
	Vorm.bx(v, -1, BH - 2, 4, BB + 2, 1, 1, WIT[1])
	Vorm.bx(v, 24, BH + 4, -9, 10, 8, 7, WIT[1])
	for i in 6:
		for j in 4: if i != 3: Vorm.bx(v, 26 + i, BH + 6 + j, -2, 1, 1, 1, G.glas(nacht, i, j, true))
	for i in 3: Vorm.bx(v, 23 + i, BH + 12 + i, -10, 12 - i * 2, 1, 9, PAN[2] if i % 2 else PAN[3])
	# de schoorsteen van de oven
	Vorm.bx(v, 9, BH + 8, -13, 6, 15, 6, G.ROOD_STEEN[2])
	Vorm.bx(v, 8, BH + 22, -14, 8, 2, 8, Palet.STEEN[2])
	# een houten brood op een bord boven de deur
	Vorm.bx(v, 3, BH + 1, 3, 14, 9, 1, WIT[0])
	Vorm.bx(v, 3, BH, 3, 14, 1, 2, Palet.HOUT[4])
	var brood := ["...ooooooo..", ".ooOoooOooo.", "oooOooOoooOo", "ooOoooOoooOo", "ZZZZZZZZZZZZ", ".ZZZZZZZZZZ."]
	for j in 6: for i in 12: if brood[j][i] != ".": Vorm.bx(v, 4 + i, BH + 8 - j, 4, 1, 1, 1, {"o": Palet.HERFST[2], "O": Palet.GEEL[0], "Z": Palet.HERFST[4]}[brood[j][i]])
	return _om(v, p)

## Wat er achter het raam ligt. stand: "leeg" (kale planken, een leeg kaartje, en de kat die er is gaan liggen) of "vol" (brood tot bovenaan). Voetpunt: dat van de bakkerij.
static func etalage(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	var vol: bool = p.get("stand", "leeg") == "vol"
	var e: Array = ETALAGE
	for i in e[2]:
		for j in e[3]:
			var k: Color = Color("#F6DDB0") if j > 1 else Color("#E3BF8E")
			if not vol: k = Color("#B7A79E") if j > 1 else Color("#A0908C")
			if posmod(i - j, 13) in [0, 1, 4]: k = k.lerp(WIT[0], 0.35)
			if nacht: k = (Palet.LICHT if j > 1 else Palet.LICHT_D) if vol else (Palet.LICHT_D if j > 7 else Palet.VUUR)
			Vorm.bx(v, e[0] + i, e[1] + j, 1, 1, 1, 1, k)
	for y: int in [0, 7]: Vorm.bx(v, e[0], e[1] + y, 1, e[2], 1, 3 if y == 0 else 2, Palet.HOUT[2 if y == 0 else 3])
	if vol:
		var h: Array = Palet.HERFST
		for q: Array in [[0, 1, 5, 3, 0], [6, 1, 4, 4, 1], [11, 1, 5, 3, 0], [17, 1, 3, 4, 2], [0, 8, 3, 3, 1], [4, 8, 4, 2, 0], [9, 8, 3, 3, 2], [13, 8, 3, 2, 1], [17, 8, 3, 3, 0]]:
			var rij: Array = [[h[2], h[1], h[3]], [h[3], h[2], h[4]], [Palet.GEEL[3], Palet.GEEL[2], h[2]]][q[4]]
			for i in q[2]:
				for j in q[3]:
					var hoek: bool = (i == 0 or i == q[2] - 1) and j == q[3] - 1
					if hoek: continue
					Vorm.bx(v, e[0] + q[0] + i, e[1] + q[1] + j, 2, 1, 1, 1 if q[1] > 4 else 2, rij[1] if j == q[3] - 1 else (rij[2] if (i + j) % 3 == 0 and q[2] > 3 else rij[0]))
		for i in 3: Vorm.bx(v, e[0] + 7 + i, e[1] + 1, 4, 1, 6 - i % 2, 1, h[2 + i % 2])                     # een mand stokbrood
		Vorm.bx(v, e[0] + 6, e[1] + 1, 4, 5, 2, 1, Palet.HOUT[4])
	else:
		Vorm.bx(v, e[0] + 3, e[1] + 8, 2, 5, 3, 1, WIT[0])                                                    # een leeg kaartje
		for i: int in [1, 11, 16]: Vorm.bx(v, e[0] + i, e[1] + 8, 2, 1, 1, 1, Palet.HERFST[2])                  # een paar kruimels
		# de kat slaapt waar het brood hoort
		for q: Array in [[9, 1, 8, 2], [10, 3, 6, 1]]: Vorm.bx(v, e[0] + q[0], e[1] + q[1], 2, q[2], q[3], 2, Palet.HERFST[2])
		for x: int in [11, 13, 15]: Vorm.bx(v, e[0] + x, e[1] + 2, 3, 1, 2, 1, Palet.HERFST[3])
		Vorm.bx(v, e[0] + 7, e[1] + 1, 3, 4, 3, 2, Palet.HERFST[2])
		for x: int in [7, 10]: Vorm.bx(v, e[0] + x, e[1] + 4, 4, 1, 1, 1, Palet.HERFST[3])
		for x: int in [8, 9]: Vorm.bx(v, e[0] + x, e[1] + 2, 5, 1, 1, 1, INKT if x == 8 else Palet.HERFST[2])
		Vorm.bx(v, e[0] + 7, e[1] + 1, 5, 4, 1, 1, Palet.PLEISTER[0])
		Vorm.bx(v, e[0] + 15, e[1] + 1, 4, 3, 1, 1, Palet.HERFST[3])
	# roeden
	for x: int in [6, 13]: Vorm.bx(v, e[0] + x, e[1] + 1, 1, 1, e[3] - 1, 1, WIT[0])
	return _om(v, p)

## Een vissershuis van geteerd hout, met de punt naar het pad: donkere planken, witte randen, een klein raam en een rode deur. Voorkant op z = 0, breed langs x.
const RAAM := [11, 7]                ## waar het raam zit
static func vissershuis(p := {}) -> Array:
	var v: Array = []
	var nacht: bool = p.get("nacht", false)
	const B := 19
	const H := 18
	const D := 24
	var c := (B - 1) / 2.0
	for x in B:
		var top := H + roundi((c - absf(x - c)) * 1.2)
		for y in top:
			var k: Color = TEER[1] if y % 3 else TEER[2]
			if y < 2: k = Palet.STEEN[3]
			elif Ruis.punt(x / 4, y / 3, 6) < 0.14: k = k.lerp(TEER[0], 0.4)
			Vorm.bx(v, x, y, 0, 1, 1, 1, k)
		for z in range(-D, 3):                                              # het dak, aan twee kanten
			var i := int(c - absf(x - c))
			var k: Color = PAN[1 + Ruis.heel(z / 3, i, 5) % 2]
			if i % 3 == 0: k = PAN[3]
			Vorm.bx(v, x, top, z, 1, 2, 1, k)
		Vorm.bx(v, x, top - 1, 2, 1, 2, 1, WIT[0])                            # de witte rand
	for s in 2: Vorm.bx(v, -1 if s == 0 else B, H - 2, -D, 1, 2, D + 3, PAN[3])
	for z in range(-D, 0): for y in H - 1: Vorm.bx(v, B - 1, y, z, 1, 1, 1, TEER[1] if y % 3 else TEER[2])      # de zijkant
	# het raam, met een smalle lijst en een bloembak
	Vorm.bx(v, RAAM[0] - 1, RAAM[1] - 1, 1, 7, 8, 1, WIT[1])
	for i in 5: for j in 6: if i != 2 and j != 4: Vorm.bx(v, RAAM[0] + i, RAAM[1] + j, 1, 1, 1, 1, (Color("#DCEBEE") if posmod(i - j, 6) in [0, 1] else Color("#A9C4D2")) if not nacht else Palet.GROT[4])
	for i in 7: Vorm.bx(v, RAAM[0] - 1 + i, RAAM[1] - 2, 2, 1, 1 + int(i % 3 == 1), 1, [Palet.LOOF[4], G.BORDEAUX[1], Palet.LOOF[3]][i % 3])
	Vorm.bx(v, RAAM[0] - 1, RAAM[1] - 3, 1, 7, 1, 2, Palet.HOUT[4])
	# het zolderraampje en de deur
	G.raam(v, 7, 21, 4, 4, nacht, {"zaad": 4, "aan": false})
	Vorm.bx(v, 2, 0, 1, 7, 14, 1, WIT[1])
	Vorm.bx(v, 3, 0, 1, 5, 13, 1, G.BORDEAUX[2])
	for x: int in [5]: Vorm.bx(v, x, 1, 1, 1, 11, 1, G.BORDEAUX[3])
	Vorm.bx(v, 7, 6, 2, 1, 1, 1, Palet.GEEL[3])
	Vorm.bx(v, 1, 0, 2, 9, 1, 3, Palet.STEEN[1])
	for x: int in [11, 14]: Vorm.bx(v, x, 0, 3, 2, 2, 3, Palet.GEEL[2])              # klompen naast de deur
	Vorm.bx(v, 11, H + 8, -14, 4, 11, 4, G.ROOD_STEEN[2])
	Vorm.bx(v, 10, H + 18, -15, 6, 1, 6, Palet.STEEN[2])
	return _om(v, p)

## Het raam van het laatste huis, waar de weduwe woont. stand: "uit" (er ligt niets over het gewone raam), "aan", "zwaait0" en "zwaait1": iemand met een lange snavel zwaait met een zakdoek. Voetpunt: dat van het huis.
static func laatste_raam(p := {}) -> Array:
	var v: Array = []
	var stand: String = p.get("stand", "aan")
	for i in 5:
		for j in 6: Vorm.bx(v, RAAM[0] + i, RAAM[1] + j, 1, 1, 1, 1, WIT[1] if i == 2 and j > 3 or j == 4 else (Palet.LICHT if j > 1 else Palet.LICHT_D))
	if stand.begins_with("zwaait"):                                         # een bruine kop met een lange kromme snavel, en een zakdoek
		for q: Array in [[1, 0, 3, 2], [2, 2, 2, 2]]: Vorm.bx(v, RAAM[0] + q[0], RAAM[1] + q[1], 1, q[2], q[3], 1, Color("#7A5B45"))
		Vorm.bx(v, RAAM[0] + 1, RAAM[1] + 2, 2, 1, 1, 1, Color("#5F473D"))
		Vorm.bx(v, RAAM[0], RAAM[1] + 1, 2, 1, 1, 1, Color("#5F473D"))
		for q: Array in ([[4, 4], [4, 5], [3, 5]] if stand == "zwaait0" else [[0, 4], [0, 5], [1, 5]]): Vorm.bx(v, RAAM[0] + q[0], RAAM[1] + q[1], 2, 1, 1, 1, WIT[0])
	return _om(v, p)

## De bel waar je de pont mee roept: een klokkenstoel van twee palen met een dakje, een koperen bel en een touw met een knoop. beeld 0 hangt, 1 naar links, 2 naar rechts.
static func pontbel(p := {}) -> Array:
	var v: Array = []
	var s: int = [0, -1, 1][p.get("beeld", 0)]
	for x: int in [-6, 6]:
		Vorm.bx(v, x - 1, 0, -1, 3, 2, 3, Palet.STEEN[3])
		Vorm.bx(v, x, 2, 0, 1, 24, 1, Palet.HOUT[3])
		Vorm.bx(v, x, 2, 1, 1, 24, 1, Palet.HOUT[4])
	Vorm.bx(v, -7, 24, 0, 15, 2, 2, Palet.HOUT[3])
	for x: int in [-1, 1]: Vorm.tak(v, Vector3(x * 5, 20, 1), Vector3(x * 2, 23, 1), 0.0, Palet.HOUT[4])
	for z in range(-3, 5):
		for x in range(-9, 10): Vorm.bx(v, x, 29 - absi(z * 2 - 1) / 2, z, 1, 1, 1, PAN[3] if posmod(z, 3) == 0 else (PAN[1] if posmod(x + z, 3) else PAN[2]))
	Vorm.cil(v, s * 0.4, 20, 0.5, 1.0, 4, Palet.GEEL[4])
	Vorm.cil(v, s * 0.7, 17, 0.5, 2.0, 3, Palet.GEEL[2])
	Vorm.cil(v, s * 1.2, 14, 0.5, 2.8, 3, Palet.GEEL[3])
	Vorm.cil(v, s * 1.6, 13, 0.5, 3.6, 1, Palet.GEEL[2])
	Vorm.bx(v, s * 3, 12, 0, 1, 1, 2, G.IJZER[2])
	for j in 5: Vorm.bx(v, s * (3 - j / 2), 11 - j, 1, 1, 1, 1, Palet.ZAND[2] if j % 2 else Palet.ZAND[4])
	Vorm.bx(v, s, 5, 1, 1, 2, 1, G.BORDEAUX[2])
	return v

## De wachtbank, met de rug naar het dorp: je kijkt uit over het water. Een plank is ooit vervangen.
static func wachtbank(_p := {}) -> Array:
	var v: Array = []
	for x: int in [-10, 9]:
		Vorm.bx(v, x, 0, -4, 1, 5, 1, Palet.HOUT[5])
		Vorm.bx(v, x, 0, 3, 1, 15, 1, Palet.HOUT[5])
		Vorm.bx(v, x, 5, -4, 1, 1, 8, Palet.HOUT[5])
		Vorm.bx(v, x, 9, -4, 1, 1, 8, Palet.HOUT[4])
	for z: int in [-4, -2, 0]: Vorm.bx(v, -12, 6, z, 24, 1, 2, G.GROEN[1] if z != -2 else G.GROEN[2])
	for y: int in [8, 11, 14]: Vorm.bx(v, -12, y, 4, 24, 2, 1, [G.GROEN[2], Palet.HOUT[2], G.GROEN[1]][(y - 8) / 3])
	return v

## Een blauwe roeiboot langs de steiger, langs z, met zijn riemen binnenboord. Voetpunt op de waterlijn.
static func roeiboot(_p := {}) -> Array:
	var v: Array = []
	const L := 13
	for z in range(-L, L + 1):
		var t := absf(z) / L
		var half := 5.0 * (1.0 - pow(maxf(0.0, t - 0.25) / 0.78, 2.2) * (0.92 if z < 0 else 0.45))
		var op := 1 if t > 0.75 else 0
		for x in range(-5, 6):
			if absf(x) > half: continue
			var rand := absf(x) > half - 1.1 or absi(z) == L
			if rand:
				for y in range(-1, 5 + op): Vorm.bx(v, x, y, z, 1, 1, 1, BOOT[3] if y < 3 else BOOT[2])
				Vorm.bx(v, x, 5 + op, z, 1, 1, 1, WIT[1])
			else: Vorm.bx(v, x, 1, z, 1, 1, 1, Palet.HOUT[2] if posmod(z, 3) else Palet.HOUT[3])
	for z: int in [-5, 3]: Vorm.bx(v, -4, 3, z, 9, 1, 2, Palet.HOUT[1])
	for x: int in [-2, 2]: Vorm.tak(v, Vector3(x, 5, -7), Vector3(x + 1, 5, 10), 0.0, Palet.HOUT[2])
	for x: int in [-2, 2]: Vorm.bx(v, x, 5, 9, 2, 1, 4, WIT[2])
	return v

## De oude boom achter de bakkerij, een beetje scheef van de wind.
static func boom(_p := {}) -> Array:
	var v: Array = []
	var blad := [Color("#BCD08F"), Color("#A3BF80"), Color("#88AC76"), Color("#6F976C"), Color("#587F63"), Color("#48695A")]
	Vorm.tak(v, Vector3(3, 0, 0), Vector3(0, 20, 0), 1.6, Palet.HOUT[5])
	Vorm.loof(v, -1, 34, 0, 13, 11, 13, blad, {"zaad": 4, "ruw": 0.34})
	Vorm.loof(v, -9, 27, 6, 9, 7, 9, blad, {"zaad": 5, "ruw": 0.34})
	Vorm.loof(v, 8, 27, 3, 8, 7, 8, blad, {"zaad": 6, "ruw": 0.34})
	return v

static func _halm(img: Image, x: float, y: float, hoog: float, buig: float, k: Color, dik := 1) -> Vector2:
	var q := Vector2(x, y)
	for i in int(hoog):
		var t := i / hoog
		q = Vector2(x + buig * t * t, y - i)
		for d in (dik if t < 0.6 else 1):
			var m := Vector2i(roundi(q.x) + d, roundi(q.y))
			if m.x >= 0 and m.y >= 0 and m.x < img.get_width() and m.y < img.get_height(): img.set_pixelv(m, k)
	return q

## Riet langs het water, met bruine sigaren. beeld 0 tot 3: het wiegt.
static func rietkraag(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(64, 56, false, Image.FORMAT_RGBA8)
	var wind: float = [0.0, 1.0, 1.6, 0.8][k]
	for i in 34:
		var x := 6.0 + 50.0 * Ruis.punt(i, 1, 6)
		var voet := 52.0 - Ruis.punt(i, 2, 6) * 9.0
		var hoog := 16.0 + Ruis.punt(i, 3, 6) * 22.0
		_halm(img, x, voet, hoog, (Ruis.punt(i, 4, 6) - 0.5) * 9.0 + wind, [Color("#6F976C"), Color("#8DAE74"), Color("#587F63"), Color("#A9BF7C")][i % 4], 1 + i % 2)
	for i in 6:
		var top := _halm(img, 12.0 + i * 8.0, 50.0, 30.0 + (i * 7 % 5) * 3.0, wind + (i % 3 - 1) * 2.0, Color("#7C9A68"))
		for j in 7: for d in 2: img.set_pixel(clampi(roundi(top.x) + d, 0, 63), clampi(roundi(top.y) + j + 2, 0, 55), Palet.HOUT[5] if d else Palet.HOUT[4])
	return Art.Plaat.new(img, -32, -50)

## Hoge halmen helemaal vooraan, langs de onderrand. breed (px), zaad.
static func halmen(p := {}) -> Art.Plaat:
	var b: int = p.get("breed", 90)
	var z: int = p.get("zaad", 1)
	var img := Image.create_empty(b, 52, false, Image.FORMAT_RGBA8)
	for i in b * 3 / 2:
		var u := Ruis.punt(i, 1, z)
		var hoog := (8.0 + Ruis.punt(i, 2, z) * 26.0) * (0.35 + 0.65 * sin(PI * u))
		var top := _halm(img, 3.0 + u * (b - 8), 51.0, hoog, (Ruis.punt(i, 3, z) - 0.4) * 12.0, [Color("#587F63"), Color("#6B9468"), Color("#7FA66E"), Color("#9AB97A"), Color("#B9CD8B")][clampi(int(i * 5 / (b * 1.5)), 0, 4)], 2 if i % 3 else 1)
		if i % 11 == 0 and hoog > 20.0:
			for j in 5: for d in 2: img.set_pixel(clampi(roundi(top.x) + d, 0, b - 1), clampi(roundi(top.y) + j, 0, 51), Palet.ZAND[2] if (j + d) % 2 else Palet.ZAND[3])
	return Art.Plaat.new(img, -b / 2, -51)

static func _wiel(v: Array, x: float, y: float, z: int, r: float) -> void:
	for a in 40:
		var h := TAU * a / 40.0
		Vorm.bx(v, roundi(x + cos(h) * r), roundi(y + sin(h) * r), z, 1, 1, 1, INKT)
	for a in 4:
		var h := TAU * a / 8.0
		Vorm.tak(v, Vector3(x - cos(h) * (r - 1), y - sin(h) * (r - 1), z), Vector3(x + cos(h) * (r - 1), y + sin(h) * (r - 1), z), 0.0, Palet.STEEN[2])
	Vorm.bx(v, x, y, z, 1, 1, 1, Palet.GEEL[3])

## De bakfiets van de bakker, langs x: een houten bak voor, een zadel en een achterwiel. De bak is leeg, op een doek na; met "vol" zit er brood in.
static func bakfiets(p := {}) -> Array:
	var v: Array = []
	_wiel(v, 8, 4, -6, 4.2)
	_wiel(v, -12, 5, 0, 5.0)
	Vorm.bx(v, 1, 5, -5, 16, 7, 1, Palet.PLEISTER[1])
	Vorm.bx(v, 1, 5, 4, 16, 7, 1, Palet.PLEISTER[1])
	Vorm.bx(v, 1, 5, -5, 1, 7, 10, Palet.PLEISTER[1])
	Vorm.bx(v, 16, 5, -5, 1, 7, 10, Palet.PLEISTER[1])
	Vorm.bx(v, 2, 5, -4, 14, 1, 8, Palet.HOUT[4])
	for z: int in [-5, 4]: Vorm.bx(v, 1, 11, z, 16, 1, 1, G.BORDEAUX[2]); Vorm.bx(v, 1, 5, z, 16, 1, 1, G.BORDEAUX[2])
	for x: int in [1, 16]: Vorm.bx(v, x, 11, -5, 1, 1, 10, G.BORDEAUX[2]); Vorm.bx(v, x, 5, -5, 1, 1, 10, G.BORDEAUX[2])
	for q: Array in [[6, 8], [8, 9], [10, 8]]: Vorm.bx(v, q[0], q[1], 5, 2, 1, 1, Palet.HERFST[2])                     # een klein brood op de zijkant
	if p.get("vol", false):
		for i in 6: Vorm.ell(v, 4 + (i % 3) * 5, 11, -2 + (i / 3) * 4, 2.6, 2.2, 2.0, Palet.HERFST[2 + i % 2], {"e": 2.2, "ymin": 8})
	else: for i in 7: Vorm.bx(v, 4 + i, 6, -2 + i % 3, 2, 1, 3, WIT[1] if i % 2 else WIT[2])
	_wiel(v, 8, 4, 6, 4.2)
	Vorm.tak(v, Vector3(1, 8, 0), Vector3(-12, 5, 0), 0.0, G.BORDEAUX[3])
	Vorm.tak(v, Vector3(-6, 7, 0), Vector3(-8, 14, 0), 0.0, G.BORDEAUX[3])
	Vorm.bx(v, -10, 14, -1, 4, 1, 3, Palet.HOUT[5])
	Vorm.tak(v, Vector3(0, 8, 0), Vector3(-2, 16, 0), 0.0, G.BORDEAUX[3])
	Vorm.bx(v, -3, 16, -4, 1, 1, 9, G.IJZER[1])
	for z: int in [-4, 4]: Vorm.bx(v, -4, 16, z, 2, 1, 1, Palet.HOUT[5])
	return v

## Netten te drogen aan twee stokken.
static func netten(_p := {}) -> Array:
	var v: Array = []
	for x: int in [0, 16]: Vorm.bx(v, x, 0, 0, 1, 17, 1, Palet.HOUT[4])
	Vorm.bx(v, -1, 16, 0, 19, 1, 1, Palet.HOUT[3])
	for x in range(1, 16):
		var tot := 4 + roundi(3.0 * absf(sin(x * 0.42)))
		for y in range(tot, 16): if (x + y) % 3 == 0 or (x - y + 60) % 3 == 0: Vorm.bx(v, x, y, 0, 1, 1, 1, BOOT[2] if (x + y) % 2 else BOOT[3])
		if x % 4 == 1: Vorm.bx(v, x, tot - 1, 0, 1, 1, 1, Palet.HERFST[2])
	return v

static func meerpaal(_p := {}) -> Array:
	var v: Array = []
	for y in range(-10, 9): Vorm.cil(v, 0, y, 0, 1.9, 1, Palet.HOUT[4] if y > -3 else (Palet.MOS[5] if y > -6 else Palet.HOUT[6]))
	Vorm.cil(v, 0, 8, 0, 2.0, 1, Palet.HOUT[2])
	Vorm.cil(v, 0, 4, 0, 2.3, 1, Palet.ZAND[2])
	return v

static var _schaap = null
static func schaapje(p := {}) -> Art.Plaat:
	if _schaap == null: _schaap = Schaap.new()
	return _schaap.plaat(p.get("doet", "rust"), p.get("kijkt", 3))

## Een meeuw die ver weg rondjes zweeft (van de haven van Leesspel).
static func vogel(p := {}) -> Art.Plaat:
	var k := int(p.get("beeld", 0))
	var a := k * TAU / 12.0
	var vormen := [["ww.....ww", "..ww.ww..", "....s...."], [".........", "wwwwswwww", "....w...."], ["....w....", "..wwsww..", "ww.....ww"], [".........", "wwwwswwww", "....w...."]]
	var pl: Art.Plaat = preload("res://kern/teken.gd").vel(vormen[k % 4])
	return Art.Plaat.new(pl.img, pl.dx + roundi(cos(a) * 17.0), pl.dy + roundi(sin(a) * 6.0))
