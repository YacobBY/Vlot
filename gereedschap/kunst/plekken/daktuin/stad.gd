# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het uitzicht: alle daken van de stad, van heel ver weg tot vlak achter de rand. Rij na rij gevels, elke rij groter en minder nevelig. De vormen van de gevels zijn die van het grachtenhuis.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const MUUR := ["#E8C3A2", "#D99C85", "#F1DDBB", "#C98677", "#E5B08C", "#F4E6CE", "#B98A80", "#DDB9A0"]
const DAK := ["#E0876A", "#C9705F", "#8A9ABC", "#D6795F", "#73849F", "#E59A76"]
## Per rij: de voet, hoe breed, hoe hoog, en hoe veel nevel.
const RIJEN := [[113, 10, 11, 0.60], [122, 14, 17, 0.44], [138, 19, 25, 0.28], [164, 27, 36, 0.14], [212, 40, 52, 0.0]]

static func _in(soort: int, m: float, op: float) -> bool:                 # m: 0 midden, 1 rand; op: 0 onder aan de top, 1 bovenaan
	match soort:
		0: return m < 1.0 - floorf(op * 4.0 + 0.999) / 4.6
		1: return m < (0.80 - op * 0.1 if op < 0.35 else 0.64 * sqrt(maxf(0.0, 1.0 - pow((op - 0.35) / 0.62, 2.0))))
		2: return m < 1.0 - op * 1.02
	return m < 0.72 and op < 0.62 or op < 0.16

static func _stip(pl, x: int, y: int, k: Color) -> void:
	if x < 0 or y < 0 or x >= pl.b or y >= pl.h: return
	pl.punt(x, y, k)
	pl._laag[y * pl.b + x] = pl.VERTE

static func huis(pl, x0: int, b: int, voet: int, hoog: int, zaad: int, nevel: float, nk: Color) -> void:
	var muur := Color(MUUR[Ruis.heel(zaad, 1, 3) % MUUR.size()])
	var dak := Color(DAK[Ruis.heel(zaad, 2, 3) % DAK.size()])
	var soort := Ruis.heel(zaad, 3, 3) % 4
	var spits := int(b * (0.62 if soort == 2 else 0.54))
	var top := voet - hoog
	var diep := int(b * 0.42)
	var rand := Color("#FFF6E4").lerp(nk, nevel)
	var c := b / 2.0
	var bovenkant := PackedInt32Array()
	for i in b:
		var m := absf(i + 0.5 - c) / c
		var y := top
		while y > top - spits and _in(soort, m, float(top - y + 1) / spits): y -= 1
		bovenkant.append(y)
	# het dak erachter, schuin naar rechts weg
	for d in range(diep, 0, -1):
		for i in b:
			var m := absf(i + 0.5 - c) / c
			var y := top - int((1.0 - m) * spits * 0.86)
			var k := dak.lightened(0.10) if i > c else dak.darkened(0.12)
			if d % 4 == 0: k = k.darkened(0.08)
			for j in 3: _stip(pl, x0 + i + d, y + j - d / 2, k.lerp(nk, nevel))
			if i == b - 1: for yy in range(y + 2 - d / 2, voet - d / 2): _stip(pl, x0 + i + d, yy, muur.lightened(0.08).lerp(nk, nevel))
	for i in b:
		for y in range(bovenkant[i], voet):
			var k := muur
			var buur := maxi(bovenkant[maxi(0, i - 1)], bovenkant[mini(b - 1, i + 1)])
			if y < bovenkant[i] + (1 if b < 20 else 2) or (y < buur + 1 and y < top + 2): k = Color("#FFF6E4")
			elif i == 0: k = muur.darkened(0.16)
			elif i == b - 1: k = muur.lightened(0.16)
			elif b > 16 and y % 3 == 0 and Ruis.punt((x0 + i) / 3, y, 4) < 0.32: k = muur.darkened(0.07)
			elif i < c * 0.5: k = muur.darkened(0.04)
			_stip(pl, x0 + i, y, k.lerp(nk, nevel))
	# ramen
	var n := 2 if b < 13 else 3
	var rb := maxi(1, int(b / float(n) * 0.46))
	var rh := maxi(2, int(rb * 1.7))
	for rij in range(0, int(hoog / (rh * 1.9)) + 1):
		for q in n:
			var rx := x0 + int((q + 0.5) * b / n - rb / 2.0)
			var ry := top + 2 + int(rij * rh * 1.9)
			var aan: bool = pl.avond and Ruis.punt(rx, ry, 6) < 0.55
			for y in rh: for x in rb:
				if ry + y >= voet: continue
				var k := Color("#8FB0C9").lightened(0.25 if x + y < rb else 0.0)
				if b > 18 and (x == rb / 2 or y == rh / 3): k = Color("#FFF6E4")
				if aan: _stip(pl, rx + x, ry + y, Palet.LICHT if y < rh / 2 else Palet.LICHT_D)
				else: _stip(pl, rx + x, ry + y, k.lerp(nk, nevel))
			if b > 18:
				for x in range(-1, rb + 1): _stip(pl, rx + x, ry + rh, rand)
				if b > 30 and not aan and Ruis.punt(rx, ry, 9) < 0.4: for x in rb: _stip(pl, rx + x, ry + rh - 1, Color("#8FBF7A") if x % 2 else Color("#E8836F"))
	# een schoorsteen
	if Ruis.punt(zaad, 5, 3) < 0.6:
		var sx := x0 + b - int(b * 0.2)
		var sb := maxi(2, b / 9)
		for y in range(top - spits - maxi(2, b / 8), top - spits / 3): for x in sb: _stip(pl, sx + x + diep / 2, y - diep / 4, (Color("#B9695C") if x < sb - 1 else Color("#D98B74")).lerp(nk, nevel))
		for x in range(-1, sb + 1): _stip(pl, sx + x + diep / 2, top - spits - maxi(2, b / 8) - diep / 4, rand)

static func boom(pl, x0: int, y0: int, r: float, zaad: int, nevel: float, nk: Color) -> void:
	for y in range(int(y0 - r), int(y0 + r)):
		for x in range(int(x0 - r * 1.2), int(x0 + r * 1.2)):
			var d := Vector2((x - x0) / 1.2, y - y0).length() / r
			if d > 0.88 + 0.2 * Ruis.punt(x / 2, y / 2, zaad): continue
			var l := (x - x0) * 0.6 - (y - y0) + (Ruis.punt(x / 2, y / 2, zaad + 1) - 0.5) * r
			_stip(pl, x, y, (Color("#B9D98E") if l > r * 0.5 else (Color("#8EBB7B") if l > -r * 0.4 else Color("#6A9A70"))).lerp(nk, nevel))

## Een kerktoren met een spits, en een koepel.
static func toren(pl, x0: int, voet: int, b: int, hoog: int, koepel: bool, nevel: float, nk: Color) -> void:
	var c := b / 2.0
	for y in range(voet - hoog, voet):
		for i in b:
			var k := Color("#E9CDAE") if i > c else Color("#CDA994")
			if (voet - hoog - y) % 11 == 0: k = Color("#FFF3DC")
			if absf(i + 0.5 - c) < b * 0.16 and y > voet - hoog + 3 and y < voet - hoog + 9: k = Color("#7E7E9C") if not pl.avond else Palet.LICHT_D
			_stip(pl, x0 + i, y, k if k == Palet.LICHT_D else k.lerp(nk, nevel))
	var sp := int(b * (1.0 if koepel else 2.4))
	for y in range(voet - hoog - sp, voet - hoog):
		var t := float(y - (voet - hoog - sp)) / sp
		var half := c * (sqrt(maxf(0.0, 1.0 - pow(1.0 - t, 2.0))) * 1.1 if koepel else t * 0.95)
		for x in range(int(x0 + c - half), int(x0 + c + half) + 1): _stip(pl, x, y, (Color("#9FC7B6") if x > x0 + c else Color("#78A79D")).lerp(nk, nevel))
	for y in 5: _stip(pl, int(x0 + c), voet - hoog - sp - y, Color("#E9B95C").lerp(nk, nevel * 0.6))

static func teken(pl, avond: bool) -> void:
	var nk := Color("#FBEBD2") if not avond else Color("#9C86B4")
	# de rivier, heel ver weg
	for y in range(100, 108): for x in pl.b: _stip(pl, x, y, (Color("#F7E9CF") if y < 103 or Ruis.punt(x / 6, y, 2) < 0.4 else Color("#BFDCE0")).lerp(nk, 0.35))
	toren(pl, 44, 113, 8, 26, false, 0.46, nk)
	toren(pl, 232, 122, 15, 22, true, 0.38, nk)
	for r in RIJEN.size():
		var q: Array = RIJEN[r]
		var x := -6 - r * 5
		var i := 0
		while x < pl.b + 10:
			var z := i + r * 37
			var b: int = int(q[1]) + Ruis.heel(z, 7, 5) % int(maxi(2, int(q[1]) / 3))
			var hoog: int = int(q[2]) + Ruis.heel(z, 8, 5) % int(maxi(2, int(q[2]) / 2)) - int(q[2]) / 5
			if Ruis.punt(z, 9, 5) < 0.13 and r < 4: boom(pl, x + b / 2, int(q[0]) - int(q[2]) / 2, b * 0.44, z, q[3], nk)
			else: huis(pl, x, b, q[0], hoog, z, q[3], nk)
			x += b + (Ruis.heel(z, 10, 5) % 3 if r < 3 else 2)
			i += 1
		for x2 in pl.b: for y in range(int(q[0]) - 1, int(q[0]) + 24 + r * 6): if y < pl.h: _stip(pl, x2, y, Color("#C9A79A").lerp(nk, minf(1.0, float(q[3]) + 0.2)))
	toren(pl, 92, 164, 14, 60, false, 0.20, nk)
