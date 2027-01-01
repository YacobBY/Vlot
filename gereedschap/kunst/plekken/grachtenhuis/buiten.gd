# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles buiten de kamers: de avondlucht, de huizen aan de overkant van het water, de straat, het dak, de witte randen van het poppenhuis, en de voorgevel die links openstaat als een deurtje.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

const HEMEL: Array = [Color("#7E9BD0"), Color("#93AAD8"), Color("#AEB8DE"), Color("#CBC4DF"), Color("#E5CCD6"), Color("#F6D2C4"), Color("#FFDBB2"), Color("#FFE6B8")]
const NACHT: Array = [Color("#1A2150"), Color("#222A5D"), Color("#2C366C"), Color("#3A437B"), Color("#4D5189"), Color("#686296"), Color("#8A76A2"), Color("#AE8CA8")]
const DAKPAN: Array = [Color("#FFD0AE"), Color("#F7AE8C"), Color("#E68C72"), Color("#D07263"), Color("#B45D5B"), Color("#954C55"), Color("#783F50"), Color("#5E354A"), Color("#482B40"), Color("#352335")]
const BEHANG: Array = [R.GROEN, R.LILA, R.MARMER, R.PETROL, R.HOUT]
const BEHANGTOON := [3, 3, 2, 4, 4]

static func hemel(x: int, y: int, avond: bool) -> Color:
	var t := 0.3 + 7.4 * clampf((y + 6.0) / 246.0, 0.0, 1.0) + minf(0.0, y + 6.0) / 120.0
	return (NACHT if avond else HEMEL)[clampi(Vel.trap(t, x, y), 0, 7)]

static func licht(x: int, y: int) -> float:
	var l := 0.5
	if y > 330: l += 0.9 * clampf((y - 330.0) / 40.0, 0.0, 1.0)
	# de straat ligt in de schaduw van het huis, behalve rechts waar de zon tussen de huizen door komt
	if y >= M.VLOER[0] and x < 186 + (y - 291) * 0.8: l += 0.9
	return l

static func teken(avond: bool) -> Vel:
	var v := Vel.new(270, 360)
	_overkant(v, avond)
	_straat(v)
	_gevel(v, avond)
	_dak(v)
	return v

# ------------------------------------------------------------------ de overkant

static func _overkant(v: Vel, avond: bool) -> void:
	var nevel := Color("#F7D6C4") if not avond else Color("#8C7BA6")
	# [x, breed, hoog, top, kleur van de muur, kleur van het dak]
	for h: Array in [[181, 22, 66, "klok", "#C98E80", "#8D6A78"], [203, 17, 78, "trap", "#E6C29A", "#9A6F70"], [220, 20, 60, "tuit", "#A7737A", "#7B6178"], [240, 16, 72, "trap", "#D9A98E", "#8D6A78"], [256, 20, 64, "klok", "#B9858A", "#7B6178"]]:
		var muur := Color(h[4]).lerp(nevel, 0.34)
		var b: int = h[1]
		var voet := 248
		var top: int = voet - int(h[2])
		for y in range(top - 18, voet):
			for i in b:
				var m := absf(i + 0.5 - b / 2.0) / (b / 2.0)
				var erin := y >= top
				if not erin:
					var op := float(top - y) / 16.0
					match h[3]:
						"trap": erin = m < 1.0 - floorf(op * 4.0 + 0.999) / 4.6
						"klok": erin = m < (0.78 - op * 0.1 if op < 0.35 else 0.62 * sqrt(maxf(0.0, 1.0 - pow((op - 0.35) / 0.62, 2.0))))
						"tuit": erin = m < 1.0 - op * 1.05 or (m < 0.2 and op < 1.06)
				if not erin: continue
				var k := muur
				var rand := y < top and (y - 1 < top - 17 or m > 0.0) and not _in_top(h[3], m + 2.2 / b, (top - y + 1.5) / 16.0, top - y)
				if rand: k = Color("#FBEADB").lerp(nevel, 0.2)
				elif i == 0: k = muur.darkened(0.14)
				elif i == b - 1: k = muur.lightened(0.16)
				elif (y - top) % 3 == 0 and Ruis.punt(x_(h[0], i) / 3, y, 4) < 0.3: k = muur.darkened(0.05)
				v.kleur(int(h[0]) + i, y, k)
		# ramen: drie op een rij, per verdieping
		for rij in range(0, int(h[2]) / 15):
			for n in 3:
				var rx := int(h[0]) + 2 + n * ((b - 2) / 3)
				var ry := top + 4 + rij * 15
				var aan: bool = Ruis.punt(rx, ry, 6) < (0.62 if avond else 0.30)
				for y in 8: for x in 4:
					var k2 := Color("#FBEADB").lerp(nevel, 0.2) if x == 0 or y == 0 else ((Palet.LICHT if y < 5 else Palet.LICHT_D) if aan else Color("#8E97BC").lerp(nevel, 0.25))
					v.kleur(rx + x, ry + y, k2)
		for i in range(int(h[0]) + b / 2 - 2, int(h[0]) + b / 2 + 3): for y in range(voet - 11, voet): v.kleur(i, y, Color("#6E6A84").lerp(nevel, 0.2))
	# een boom op de andere kade, al half kaal
	for q: Array in [[214, 222, 11], [206, 228, 8], [222, 229, 8], [262, 226, 10], [254, 231, 7]]:
		for y in range(int(q[1]) - int(q[2]), int(q[1]) + int(q[2])):
			for x in range(int(q[0]) - int(q[2]), int(q[0]) + int(q[2])):
				var d := Vector2(x - q[0], (y - q[1]) * 1.15).length() / float(q[2])
				if d > 0.9 + 0.2 * Ruis.punt(x / 2, y / 2, 5) or Ruis.punt(x, y, 8) < 0.16: continue
				var l: float = (x - q[0]) * 0.6 - (y - q[1])
				v.kleur(x, y, (Color("#F6C480") if l > 3 else Color("#E29F68") if l > -4 else Color("#C07F62")).lerp(nevel, 0.16))
	for q: Array in [[214, 232], [262, 236]]: for y in range(int(q[1]), 249): for x in 2: v.kleur(int(q[0]) + x, y, Color("#7D5A5C"))
	for x in range(181, 270):                                             # de kade aan de overkant
		for y in range(247, 251): v.kleur(x, y, Color("#EAD3C6") if y == 247 else Color("#B69AA4") if y < 250 else Color("#8F7C92"))

static func x_(a: int, c: int) -> int: return a + c

static func _in_top(soort: String, m: float, op: float, hoog: int) -> bool:
	if hoog <= 0: return m < 1.0
	match soort:
		"trap": return m < 1.0 - floorf(op * 4.0 + 0.999) / 4.6
		"klok": return m < (0.78 - op * 0.1 if op < 0.35 else 0.62 * sqrt(maxf(0.0, 1.0 - pow((op - 0.35) / 0.62, 2.0))))
	return m < 1.0 - op * 1.05 or (m < 0.2 and op < 1.06)

# ------------------------------------------------------------------ de straat

static func _straat(v: Vel) -> void:
	# de stoep langs het huis: blauwe hardsteen
	for y in range(291, 303):
		for x in range(0, 186):
			var voeg := posmod(x + (11 if y > 296 else 0), 26) == 0 or y == 297
			v.zet(x, y, R.MUUR, 4 if y == 302 else (3 if voeg else (1 if Ruis.vlek(x, y * 3.0, 14.0, 3) > 0.45 else 2)))
	# de rand van de kade
	for y in range(289, 303):
		for x in range(184, 270):
			var t := 1 if y < 297 else 3
			if posmod(x - 184, 21) == 0 and y > 289: t += 2
			if y == 289: t = 0
			v.zet(x, y, R.ZANDSTEEN, t + (1 if Ruis.vlek(x, y * 2.0, 9.0, 5) > 0.62 else 0))
	# klinkers, naar voren toe steeds groter
	var y0 := 303.0
	var rij := 0
	while y0 < 360.0:
		var hoog := 3.6 + rij * 0.42
		var breed := 12.0 + rij * 1.3
		for y in range(int(y0), mini(360, int(y0 + hoog))):
			for x in 270:
				var a := (x - 135.0) + (breed * 0.5 if rij % 2 else 0.0) + 400.0
				var steen := int(a / breed)
				var voeg := fposmod(a, breed) < 1.0 or y == int(y0 + hoog) - 1
				var r := Ruis.punt(steen, rij, 7)
				var t := 1 + int(r > 0.35) + int(r > 0.80)
				if Ruis.vlek(x, y * 2.0, 44.0, 9) > 0.66: t -= 1
				v.zet(x, y, R.KLINKER, t + (2 if voeg else (-1 if y == int(y0) and r > 0.3 else 0)))
		y0 = floorf(y0 + hoog)
		rij += 1
	# gevallen blad
	for i in 26:
		var x := 8 + Ruis.heel(i, 1, 3) % 254
		var y := 304 + Ruis.heel(i, 2, 3) % 52
		var k: Color = [Color("#F0AA69"), Color("#DB8A5E"), Color("#FBC97F")][i % 3]
		v.kleur(x, y, k)
		v.kleur(x + 1, y, k.darkened(0.1))
		if i % 2: v.kleur(x + 1, y - 1, k.lightened(0.1))

# ------------------------------------------------------------------ de gevel die openstaat

static func _s(x: float) -> float: return (41.0 - x) / 34.0
static func _sy(y: float, s: float) -> float: return y + (y - 196.0) * 0.14 * s                         # wat dichterbij is is groter

## De binnenkant van de voorgevel: in elke verdieping het behang van de kamer waar hij voor hoort, met een raam.
static func _gevel(v: Vel, avond: bool) -> void:
	for x in range(3, 42):
		var s := _s(x)
		var top := _geveltop(s)
		for y in range(int(top), int(_sy(291.0, s)) + 1):
			if x < 7:                                                       # de dikte van de gevel
				if y < _geveltop(1.0) - 1: continue
				v.zet(x, y, R.BAKSTEEN, 4 if posmod(y, 5) == 0 else 3)
				continue
			if y < top + 4.0:
				v.zet(x, y, R.PAPIER, 1 if y < top + 2.0 else 3)
				continue
			if y < _geveltop(s + 0.05) + 4.0 or y < _geveltop(s - 0.05) + 4.0:      # de zijkant van een trede
				v.zet(x, y, R.BAKSTEEN, 3 if y % 4 else 5)
				continue
			var k := 0
			for i in 5: if y < _sy(M.VLOER[i], s): k = i
			var onder := _sy(M.VLOER[k], s)
			var boven := _sy(M.PLAFOND[k] if k < 4 else 46.0, s)
			if k < 4 and y > onder - 4.0 * 1.1 and k > 0: v.zet(x, y, R.PAPIER, 2 if y < onder - 2 else 4)       # de naad tussen de verdiepingen
			else:
				var t: int = BEHANGTOON[k]
				if k == 0 and int(s * 12.0) % 2: t += 1
				if k == 1 and (int(s * 30.0) + int(y)) % 7 == 0 and int(y) % 4 == 0: t -= 2
				if k == 2 and (int(y - boven) % 7 == 0 or int(s * 40.0) % 7 == 0): t += 2
				if k == 4 and int(s * 30.0) % 6 == 0: t += 1
				v.zet(x, y, BEHANG[k], t + (1 if s < 0.1 else 0))
			# het raam, of beneden de voordeur
			var u := (s - 0.20) / 0.62
			var w := (y - lerpf(boven, onder, 0.16)) / ((onder - boven) * 0.58)
			if k == 0:
				w = (y - lerpf(boven, onder, 0.10)) / ((onder - boven) * 0.90)
				if u > -0.06 and u < 1.06 and w > -0.05 and w < 1.0:
					if u < 0.04 or u > 0.96 or w < 0.02: v.zet(x, y, R.PAPIER, 1)
					elif w < 0.20: v.kleur(x, y, hemel(x, y - 60, avond))
					elif w < 0.25: v.zet(x, y, R.PAPIER, 2)
					else: v.zet(x, y, R.PETROL, 5 + int(u > 0.2 and u < 0.8 and absf(fposmod(w * 2.2, 1.0) - 0.5) < 0.32))
				continue
			if k == 4:
				var rond := Vector2((s - 0.52) / 0.24, (y - 84.0) / 10.0).length()
				if rond < 1.0: v.kleur(x, y, hemel(x, y, avond))
				elif rond < 1.28: v.zet(x, y, R.PAPIER, 1)
				if rond < 1.0 and (absf(s - 0.52) < 0.025 or y == 84): v.zet(x, y, R.PAPIER, 2)
				continue
			if u > -0.08 and u < 1.08 and w > -0.06 and w < 1.10:
				if u < 0.03 or u > 0.97 or w < 0.03 or w > 0.97: v.zet(x, y, R.PAPIER, 1 if w < 1.0 else 2)
				elif absf(u - 0.5) < 0.05 or absf(w - 0.36) < 0.035: v.zet(x, y, R.PAPIER, 2)
				else: v.kleur(x, y, hemel(x, y - 20, avond) if posmod(x + y, 11) > 1 else hemel(x, y - 20, avond).lightened(0.3))
	# de vensterbank waar de kat op zit, en twee potjes geraniums een verdieping lager
	for q: Array in [[2, 0.77], [1, 0.80], [3, 0.77]]:
		for x in range(8, 38):
			var s := _s(x)
			var y := lerpf(_sy(M.PLAFOND[q[0]], s), _sy(M.VLOER[q[0]], s), q[1])
			for i in 3: v.zet(x, int(y) + i, R.PAPIER, [0, 2, 5][i])
	for q: Array in [[14, 0], [24, 1]]:
		var s := _s(q[0])
		var y := lerpf(_sy(M.PLAFOND[1], s), _sy(M.VLOER[1], s), 0.80)
		v.vh([[q[0] - 3, y - 5], [q[0] + 3, y - 5], [q[0] + 2, y], [q[0] - 2, y]], R.POT, 3)
		for i in 9: v.zet(int(q[0]) - 4 + Ruis.heel(i, q[0], 2) % 9, int(y) - 6 - Ruis.heel(i, q[0], 3) % 6, R.GROEN if i % 3 else R.ROOD, 3 if i % 3 else 2)
	# scharnieren
	for y: int in [122, 172, 218, 270]:
		v.blok(37, y, 48, y + 4, R.GOUD, 3)
		v.zet(42, y + 1, R.GOUD, 1)

## De bovenrand van de gevel: een trapgevel, schuin van opzij gezien.
static func _geveltop(s: float) -> float:
	var m := absf(s - 0.52) / 0.50                                        # 0 in het midden, 1 aan de randen
	var tree := int(clampf((1.0 - m) * 5.2, 0.0, 4.0))
	return _sy(float(M.GOOT) - tree * 11.0, s)

# ------------------------------------------------------------------ het dak en de witte randen

static func _dak(v: Vel) -> void:
	# de schoorsteen
	v.blok(66, 36, 79, 84, R.BAKSTEEN, func(x: int, y: int) -> int: return 5 if y % 4 == 0 or posmod(x + (3 if y / 4 % 2 else 0), 6) == 0 else 3)
	v.blok(64, 32, 81, 37, R.ZANDSTEEN, 2)
	for x: int in [69, 75]: v.blok(x - 2, 27, x + 2, 32, R.POT, 3)
	# de muren: witte randen, zoals bij een poppenhuis
	v.blok(M.X0 - M.WAND, M.GOOT - 4, M.X0, 292, R.PAPIER, 1)
	v.blok(M.X1, M.GOOT - 4, M.X1 + M.WAND, 292, R.PAPIER, 1)
	for y in range(M.GOOT, 292, 1): v.zet(M.X1 + M.WAND, y, R.MUUR, 6)
	# de twee schuine kanten: een rij pannen, met een witte plank eronder
	for kant: int in [-1, 1]:
		var eind := Vector2(M.NOK.x + kant * 82.0, M.GOOT + 2.0)
		var d := (eind - M.NOK).normalized()
		var n := Vector2(d.y * kant, -d.x * kant)
		var lang: float = M.NOK.distance_to(eind)
		for y in range(20, 124):
			for x in range(20, 206):
				var q := Vector2(x + 0.5, y + 0.5) - M.NOK
				var a := q.dot(d)
				var o := q.dot(n)
				if a < -4.0 or a > lang or (x + 0.5 - M.NOK.x) * kant < -1.0: continue
				if o > -1.0 and o <= 7.0:
					var pan := fposmod(a, 7.0)
					var bol := 6.6 - 1.6 * absf(pan - 3.5) / 3.5
					if o < bol: v.zet(x, y, DAKPAN, (1 if kant > 0 else 3) + int(pan < 1.4) * 2 + int(o < 1.4) + (1 if Ruis.punt(int(a / 7.0), kant, 5) > 0.6 else 0))
				elif o <= -1.0 and o > -6.0: v.zet(x, y, R.PAPIER, (1 if o < -2.0 else 3) + int(kant < 0))
	# de hijsbalk steekt opzij door het dak naar buiten, met een schoor eronder en een katrol
	v.st([[M.X1 + 3, 104], [206, 69]], 3.4, R.NOOT, 3)
	v.blok(130, M.BALK - 1, 223, M.BALK + 5, R.HOUT, func(x: int, y: int) -> int: return (4 if y > M.BALK + 2 else 3) - int(Ruis.vlek(x, y * 9.0, 13.0, 4) > 0.55))
	for x: int in [158, 196]: v.blok(x, M.BALK - 1, x + 3, M.BALK + 5, R.IJZER, 3)
	v.blok(221, M.BALK - 2, 225, M.BALK + 6, R.IJZER, 3)
	v.st([[136, M.BALK - 2], [214, M.BALK - 2]], 1.0, R.KAFT, 2, {"lijn": false, "kant": false})
	v.st([[M.KATROL.x, M.BALK + 4], [M.KATROL.x, M.KATROL.y]], 2.4, R.IJZER, 3)
	v.ov(M.KATROL.x, M.KATROL.y, 4.4, 4.4, R.IJZER, 3, {"bol": true})
	v.ov(M.KATROL.x, M.KATROL.y, 1.4, 1.4, R.GOUD, 2, {"kant": false})
	# de top
	v.ov(M.NOK.x, M.NOK.y - 9, 4.4, 4.0, R.ZANDSTEEN, 2)
	v.st([[M.NOK.x, M.NOK.y - 12], [M.NOK.x, M.NOK.y - 24]], 1.6, R.IJZER, 3)
	v.ov(M.NOK.x, M.NOK.y - 15, 2.0, 2.0, R.GOUD, 2, {"bol": true})
	v.vh([[M.NOK.x + 1, M.NOK.y - 25], [M.NOK.x + 11, M.NOK.y - 22], [M.NOK.x + 1, M.NOK.y - 19]], R.GOUD, 2)
	v.st([[M.NOK.x - 7, M.NOK.y - 22], [M.NOK.x, M.NOK.y - 22]], 1.2, R.GOUD, 3)
