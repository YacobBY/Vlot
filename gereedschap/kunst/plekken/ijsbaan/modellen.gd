# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De dingen van blokjes op de ijsbaan: de koek-en-zopietent, de stoeltjes met hun schoenen, de slee, de paal, de kachelpijp, de deurmat en de knotwilgen. Wat plat getekend is staat in plat.gd.
const Vorm := preload("res://kern/vorm.gd")
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")
const Plat := preload("res://plekken/ijsbaan/plat.gd")
const Tex := preload("res://plekken/ijsbaan/texturen.gd")
const H: Array = Palet.HOUT
const S: Array = Tex.SNEEUW
const ROOD := [Color("#F4AE8C"), Color("#E5805F"), Color("#CF6450"), Color("#AC4E4A"), Color("#873E46")]
const ROOM := [Color("#FDEBC8"), Color("#F8DFB6"), Color("#E8CCA4"), Color("#CDB092")]
const IJZER := [Color("#9BA0B4"), Color("#7C8199"), Color("#61657F"), Color("#4B4E68"), Color("#3B3C55")]
const OOG := Color("#4A3F47")

static func tabel() -> Dictionary:
	return Plat.tabel().merged({"tent_": tent_, "stoel_": stoel_, "slee_": slee_, "paal_": paal_, "pijp": pijp, "mat_": mat_})

# ------------------------------------------------------------------ de tent

const L := 14                      ## half zo lang als de tent, langs z

## Hoe hoog het doek is, van achter (x = -3) naar voren (x = 20). De nok hangt een beetje door.
static func _nok(x: int, z: int) -> int:
	var zak := roundi(sin(PI * (z + L) / (2.0 * L)) * 1.6)
	return (roundi(36.0 - pow(maxf(0.0, x - 6.0) / 14.0, 0.86) * 6.5) if x >= 6 else 36 - (6 - x)) - zak

static func _baan(a: int) -> bool: return posmod(a + 42, 8) < 4

## De koek-en-zopietent, open naar +x. stand: "open", "kier" (twee ogen kijken naar buiten) of "dicht".
static func tent_(p := {}) -> Array:
	var v: Array = []
	var stand: String = p.get("stand", "open")
	var nacht: bool = p.get("nacht", false)
	for x in range(-1, 21): for z in range(-L - 1, L + 2): Vorm.bx(v, x, 0, z, 1, 1, 1, H[3] if posmod(z, 5) else H[4])
	# de achterwand en de zijkanten
	for z in range(-L, L + 1):
		for y in range(1, 27):
			var k: Color = ROOD[2] if _baan(z) else ROOM[2]
			if nacht: k = Palet.LICHT_D if not _baan(z) else Palet.VUUR
			elif y < 9: k = k.darkened(0.14)
			Vorm.bx(v, 0, y, z, 1, 1, 1, k)
	for x in range(0, 17):
		for y in range(1, _nok(x, L)):
			Vorm.bx(v, x, y, L, 1, 1, 1, ROOD[1] if _baan(x) else ROOM[0])
			Vorm.bx(v, x, y, -L, 1, 1, 1, ROOD[2] if _baan(x) else ROOM[2])
	if stand == "open":
		# een plank met potten tegen de achterwand, en de toonbank
		Vorm.bx(v, 1, 12, -L + 1, 4, 1, 2 * L - 1, H[2])
		for i in 7:
			var z := -L + 3 + i * 4
			Vorm.cil(v, 2, 13, z, 1.2, 3 + i % 2, [Palet.MINT[2], Palet.GEEL[2], Palet.ROOD[1], Palet.BLAUW[2], ROOM[1], Palet.HERFST[3], Palet.LILA[2]][i])
			Vorm.cil(v, 2, 16 + i % 2, z, 1.2, 1, H[3])
		for z in range(-L + 1, L):
			for y in range(1, 10): Vorm.bx(v, 17, y, z, 2, 1, 1, H[4] if posmod(z, 5) == 0 else (H[2] if y > 1 else H[4]))
		Vorm.bx(v, 15, 10, -L, 6, 1, 2 * L + 1, H[1])
		Vorm.bx(v, 20, 9, -L, 1, 1, 2 * L + 1, H[3])
		# de pan snert, met een lepel erin
		Vorm.cil(v, 17, 11, -7, 3.7, 6, Palet.BLAUW[3])
		Vorm.cil(v, 17, 13, -7, 3.8, 1, Palet.BLAUW[1])
		Vorm.cil(v, 17, 16, -7, 3.9, 1, Palet.BLAUW[2])
		Vorm.cil(v, 17, 16, -7, 2.9, 1, Palet.LOOF[3])
		for q: Array in [[16, -8], [18, -6], [18, -8]]: Vorm.bx(v, q[0], 16, q[1], 1, 1, 1, Palet.HERFST[2])
		for s: int in [-12, -2]: Vorm.bx(v, 17, 14, s, 1, 1, 1, Palet.BLAUW[4])
		Vorm.tak(v, Vector3(17, 16, -7), Vector3(13, 23, -4), 0.0, IJZER[0])
		# bekers, en een stapel koek
		for q: Array in [[18, -1, Palet.ROOD[2]], [16, 1, ROOM[0]], [19, 2, Palet.MINT[3]]]:
			Vorm.cil(v, q[0], 11, q[1], 1.1, 3, q[2])
			Vorm.bx(v, q[0], 13, q[1], 1, 1, 1, H[6])
		Vorm.cil(v, 17, 11, 8, 3.4, 1, ROOM[0])
		for i in 4: Vorm.cil(v, 17 + i % 2, 12 + i, 8, 2.5, 1, Palet.HERFST[3] if i % 2 else Palet.HERFST[2])
		# koek aan een touwtje: happen maar
		for q: Array in [[4, 4], [8, 3], [12, 5]]:
			Vorm.bx(v, 20, 27 - int(q[1]), q[0], 1, q[1], 1, ROOM[2])
			Vorm.bx(v, 20, 24 - int(q[1]), int(q[0]) - 1, 1, 3, 3, Palet.HERFST[4])
			Vorm.bx(v, 20, 25 - int(q[1]), q[0], 1, 1, 1, ROOM[1])
	if stand != "open":
		for z in range(-L, L + 1):
			if stand == "kier" and absi(z) < 6:
				for y in range(1, 26):
					if absi(z) >= 3 + y / 9: Vorm.bx(v, 20, y, z, 1, 1, 1, ROOM[1] if absi(z) % 2 else ROOM[2])
					else: Vorm.bx(v, 16, y, z, 1, 1, 1, Palet.GROT[5] if not nacht else Palet.VUUR)
				continue
			for y in range(1, 30):
				var plooi := 1 if posmod(z, 4) == 0 else 0
				var k: Color = ROOD[1 + plooi] if _baan(z) else ROOM[plooi]
				if nacht: k = Palet.LICHT if not _baan(z) else Palet.VUUR
				if y == 1: k = S[1]
				Vorm.bx(v, 19 - plooi, y, z, 1, 1, 1, k)
		if stand == "dicht":                                             # de veters
			for y in range(4, 24, 3):
				for i in range(-2, 3): Vorm.bx(v, 20, y + (1 if absi(i) == 2 else 0), i, 1, 1, 1, H[1] if absi(i) < 2 else IJZER[2])
		else:
			Vorm.ell(v, 19, 9, 0, 3.4, 4.0, 3.6, Color("#B5835F"), {"e": 2.3})           # iemand met een snuit kijkt of er al klanten zijn
			for s: int in [-2, 2]:
				Vorm.bx(v, 22, 10, s, 1, 2, 1, OOG)
				Vorm.bx(v, 19, 13, s * 2 - (1 if s > 0 else 0), 1, 3, 2, Color("#8E6249"))
			Vorm.ell(v, 22, 7, 0, 1.4, 1.4, 1.8, Color("#F3DEC0"), {"e": 2.0})
			Vorm.bx(v, 23, 8, 0, 1, 1, 1, OOG)
			for s: int in [-4, 4]: Vorm.bx(v, 21, 5, s - 1, 1, 2, 2, Color("#B5835F"))
	# de palen vooraan
	for z: int in [-L, L]: Vorm.bx(v, 20, 1, z, 1, 28, 1, H[4])
	# het dak, met de sneeuw die er nog op ligt
	for z in range(-L - 2, L + 3):
		for x in range(-3, 22):
			var y := _nok(x, clampi(z, -L, L))
			var k: Color = ROOD[1] if _baan(z) else ROOM[0]
			if Ruis.vlek(x * 1.3, z, 5.0, 8) < 0.26: k = ROOD[2] if _baan(z) else ROOM[1]
			Vorm.bx(v, x, y - 1, z, 1, 2, 1, k)
			var grens := 7.5 + (Ruis.wolk(z, 3.0, 6.0, 4) - 0.5) * 11.0
			if x < grens:
				var dik := 3 if x < grens - 4.0 else (2 if x < grens - 1.5 else 1)
				for i in dik: Vorm.bx(v, x, y + 1 + i, z, 1, 1, 1, (S[0] if Ruis.vlek(x, z, 4.0, 6) > 0.30 else S[1]) if x < grens - 1.0 else S[3])
			elif x > 17 and Ruis.vlek(z, 9.0, 3.5, 12) > 0.62: Vorm.bx(v, x, y + 1, z, 1, 1, 1, S[0])
		var bocht: int = [2, 3, 3, 2][posmod(z + 42, 4)]                  # de rand: schulpen
		for i in bocht: Vorm.bx(v, 21, _nok(21, clampi(z, -L, L)) - 1 - i, z, 1, 1, 1, ROOD[2] if _baan(z) else ROOM[1])
	# een lantaarn aan de nok, en een wimpel
	if stand == "open":
		Vorm.bx(v, 19, 23, -2, 1, 1, 3, IJZER[3])
		Vorm.bx(v, 19, 20, -2, 1, 3, 3, Palet.LICHT if nacht else Palet.GEEL[1])
		Vorm.bx(v, 19, 19, -2, 1, 1, 3, IJZER[3])
	Vorm.bx(v, 6, 36, -L - 1, 1, 13, 1, H[4])
	for i in 8: Vorm.bx(v, 7 + i, 42 + i / 2, -L - 1, 1, 7 - i, 1, Palet.MINT[4] if i % 3 else Palet.MINT[3])
	# zakken stro en een krat ernaast
	Vorm.bx(v, 4, 1, L + 2, 9, 7, 6, H[2])
	for y: int in [1, 4, 7]: Vorm.bx(v, 4, y, L + 7, 9, 1, 1, H[4])
	for i in 3: Vorm.ell(v, 6 + i * 2.6, 9, L + 4 + i % 2, 1.6, 1.6, 1.6, Palet.ROOD[1 + i % 2], {"e": 2.0})
	return v

# ------------------------------------------------------------------ stoeltjes en schoenen

const VERF := [["#E2C094", "#C79C6E", "#9A7450"], ["#B5D8F2", "#7FAEDA", "#527EB2"], ["#FFE9A0", "#F2C55F", "#C08A48"], ["#C2E8D6", "#83C2AC", "#56968A"], ["#F9B9A8", "#E07E6B", "#AD4F50"]]

static func _laars(v: Array, x: int, z: int, hoog: int, lang: int, rij: Array) -> void:
	Vorm.bx(v, x, 0, z, 2 if lang > 2 else 1, hoog, 2 if lang > 2 else 1, rij[2])
	Vorm.bx(v, x, 0, z, 2 if lang > 2 else 1, 2 if lang > 2 else 1, lang, rij[3])
	Vorm.bx(v, x, hoog, z, 2 if lang > 2 else 1, 1, 2 if lang > 2 else 1, S[1])

## Een stoeltje dat naar +z kijkt. kleur 0 tot 2: voor de rij, elk met andere schoenen eronder (2, 2 kleine, 6 heel kleine). kleur 3: alleen twee reuzenlaarzen. kleur 4: op ijzers, om achter te leren schaatsen.
static func stoel_(p := {}) -> Array:
	var v: Array = []
	var n: int = p.get("kleur", 0)
	if n == 3:
		for x: int in [-5, 1]:
			Vorm.bx(v, x, 0, -3, 4, 10, 4, H[4])
			Vorm.bx(v, x, 0, -3, 4, 3, 8, H[5])
			Vorm.bx(v, x, 9, -3, 4, 2, 4, Palet.ZAND[2])
			for y: int in [4, 6]: Vorm.bx(v, x + 1, y, 1, 2, 1, 1, ROOM[1])
			Vorm.bx(v, x + 1, 11, -2, 2, 1, 2, S[0])
		return v
	var r: Array = VERF[n].map(func(q: String) -> Color: return Color(q))
	var h := 1 if n == 4 else 0
	for x: int in [-3, 3]:
		Vorm.bx(v, x, h, -3, 1, 15, 1, r[2])
		Vorm.bx(v, x, h, 3, 1, 6, 1, r[2])
		if n == 4: Vorm.bx(v, x, 0, -6, 1, 1, 13, IJZER[1])
	Vorm.bx(v, -3, h + 6, -3, 7, 1, 7, r[1])
	for x: int in [-3, -1, 1, 3]: Vorm.bx(v, x, h + 6, -3, 1, 1, 7, r[0])
	for y: int in [9, 13]: Vorm.bx(v, -3, h + y, -3, 7, 2, 1, r[1] if y == 9 else r[0])
	if n == 1:                                                           # een plukje sneeuw dat bleef liggen
		for x in range(-3, 4): for z in range(-3, 3): if Vector2(x * 0.9, z + 1.0).length() < 2.8: Vorm.bx(v, x, h + 7, z, 1, 1, 1, S[0])
		for x in range(-3, 4): if x != 0: Vorm.bx(v, x, h + 15, -3, 1, 1, 1, S[0])
	match n:
		0:
			for x: int in [-2, 1]: _laars(v, x, 2, 4, 4, Palet.NAALD)
		1:
			for x: int in [-1, 1]: _laars(v, x, 2, 2, 2, Palet.ROOD)
		2:
			for i in 6: _laars(v, -3 + i % 3 * 3, 1 + i / 3 * 4, 2, 2, [0, Palet.ROZE[2], Palet.ROZE[3], Palet.ROZE[4]])
	for _k in int(p.get("beeld", 0)): v = Art.kwartslag(v)
	return v

# ------------------------------------------------------------------ slee, paal, pijp, mat

static func slee_(_p := {}) -> Array:
	var v: Array = []
	for z: int in [-4, 4]:
		Vorm.bx(v, -11, 0, z, 21, 1, 1, IJZER[0])
		for q: Array in [[10, 0], [11, 1], [12, 2], [12, 3], [12, 4], [11, 5], [10, 5]]: Vorm.bx(v, q[0], q[1], z, 1, 1, 1, H[4])
		for x: int in [-8, 0, 7]: Vorm.bx(v, x, 1, z, 1, 3, 1, H[4])
	for z in range(-5, 6, 2): Vorm.bx(v, -11, 4, z, 21, 1, 2 if z < 5 else 1, H[1] if (z + 5) % 4 else H[2])
	for x: int in [-9, 6]: Vorm.bx(v, x, 4, -5, 1, 1, 11, H[3])
	# een geruite deken, half eraf
	for x in range(-9, 1):
		for z in range(-5, 6):
			var k: Color = Palet.MINT[4] if posmod(x, 4) < 2 else Palet.MINT[2]
			if posmod(z, 4) < 2: k = k.lerp(Palet.GEEL[0], 0.45)
			Vorm.bx(v, x, 5 + (1 if x < -5 else 0), z, 1, 1, 1, k)
			if z == 5: Vorm.bx(v, x, 2, 6, 1, 3, 1, k)
	for x in range(-9, 1, 2): Vorm.bx(v, x, 1, 6, 1, 1, 1, Palet.GEEL[1])
	# het touw ligt in een bocht voor de slee
	for i in 16:
		var t := i / 15.0
		Vorm.bx(v, 12 + sin(t * PI) * 7.0, 3 if i in [0, 15] else 0, -4 + t * 8.0, 1, 1, 1, Palet.ZAND[3])
	return v

static func paal_(p := {}) -> Array:
	var v: Array = []
	var h: int = p.get("hoog", 34)
	Vorm.ell(v, 0, 0, 0, 4.2, 2.6, 4.2, S[1], {"ymin": 0, "e": 2.0})
	Vorm.cil(v, 0, 0, 0, 1.1, h, H[3], 0.8)
	Vorm.bx(v, 0, h - 9, -1, 1, 1, 3, H[5])
	Vorm.cil(v, 0, h, 0, 1.6, 1, S[0])
	return v

## Een kachelpijp die zomaar uit het ijs steekt.
static func pijp(_p := {}) -> Array:
	var v: Array = []
	for x in range(-4, 5): for z in range(-4, 5):
		var d := Vector2(x, z).length()
		if d < 4.3 and d > 1.5 and Ruis.punt(x, z, 3) < 0.75: Vorm.bx(v, x, 0, z, 1, 1, 1, S[1] if d > 2.8 else Color("#8FC0CF"))
	Vorm.cil(v, 0, 0, 0, 1.5, 9, IJZER[2])
	Vorm.cil(v, 0, 3, 0, 1.9, 1, IJZER[1])
	for q: Array in [[-1, -1], [1, 1], [1, -1], [-1, 1]]: Vorm.bx(v, q[0], 9, q[1], 1, 2, 1, IJZER[3])
	Vorm.cil(v, 0, 11, 0, 2.6, 1, IJZER[1])
	Vorm.cil(v, 0, 12, 0, 1.2, 1, S[0])
	return v

static func mat_(_p := {}) -> Array:
	var v: Array = []
	for x in range(-7, 8):
		for z in range(-4, 5):
			var rand := absi(x) == 7 or absi(z) == 4
			var k: Color = Palet.HERFST[4] if rand else (Color("#D9A46C") if (x + z) % 2 else Color("#CE9660"))
			if Vector2(x + 1, (z - 1) * 1.2).length() < 1.9 or [x, z] in [[2, -2], [3, 0], [3, 2], [0, -3]]: k = H[6]      # een afdruk van een poot
			Vorm.bx(v, x, 0, z, 1, 1, 1, k)
	return v
