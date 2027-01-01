# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De oude drukkerij: bovenaan een lange rij ramen met ijzeren roeden, daaronder warme baksteen, een letterkast met precies honderd vakjes, en een vloer van grijze plavuizen.
## Het licht komt van boven, door de ramen en dwars door het natte papier.
const Vel := preload("res://plekken/klokkenmaker/vel.gd")
const R := preload("res://plekken/klokkenmaker/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")

const EIKEN: Array = [Color("#FFEFC6"), Color("#F8D9A2"), Color("#E9BE80"), Color("#D4A067"), Color("#B88256"), Color("#98684B"), Color("#795145"), Color("#5E403E"), Color("#493238"), Color("#372731")]      ## de letterkast
const PLAVUIS: Array = [Color("#F6F0E4"), Color("#E0DEDA"), Color("#C5C7CC"), Color("#A9AEBB"), Color("#8F96A8"), Color("#777E95"), Color("#626881"), Color("#4F546C"), Color("#3F4359"), Color("#323447")]      ## de vloer

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## De ramen op de vloer: vakken licht met de schaduw van de roeden ertussen. 0 tot 1.
static func zon(x: float, y: float) -> float:
	var s := y - M.VLOER
	if s < 30.0 or s > 112.0: return 0.0
	var u := (x + s * 0.55 - 44.0) / (34.0 + s * 0.10)
	if u < 0.0 or u > 9.0: return 0.0
	var fu := fposmod(u, 1.0)
	var w := (s - 30.0) / 41.0
	var fw := fposmod(w, 1.0)
	if minf(fu, 1.0 - fu) < 0.055 or minf(fw, 1.0 - fw) < 0.045: return 0.0
	return (1.0 if s < 90.0 else 0.6) * clampf((8.6 - u) / 3.4, 0.0, 1.0)

static func licht(x: int, y: int) -> float:
	var l := 2.3
	l -= 1.1 * clampf((130.0 - y) / 90.0, 0.0, 1.0)
	l += 1.6 * clampf((-44.0 - y) / 60.0, 0.0, 1.0)
	l += 0.5 * clampf((26.0 - x) / 60.0, 0.0, 1.0)
	l += 0.8 * clampf((y - 310.0) / 50.0, 0.0, 1.0)
	l -= 0.6 * _om(x, y, Vector2(150, 250), Vector2(150, 70))
	if y >= M.VLOER: l -= 1.5 * zon(x + 0.5, y + 0.5)
	return maxf(-1.0, l)

static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	_dak(v, M.BOVEN)
	_ramen(v, M.BOVEN)
	_muur(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	_kast(v, M.BOVEN)
	_onder_de_pers(v, M.BOVEN)
	return v

static func _dak(v: Vel, o: int) -> void:
	for y in range(-o, M.RAMEN[0]):
		for x in 270: v.zet(x, y + o, R.NOOT, 3 + int(posmod(y + 200, 11) == 0) * 2 + int(Ruis.punt(floori((x + y * 7) / 14.0), y, 3) < 0.12))
	for i in 4:                                                              # ijzeren spanten, met een boog naar het raam
		var x := 8.0 + i * 85.0
		v.blok(x - 3, -o + o, x + 3, M.RAMEN[0] + o, R.IJZER, 3)
		for k: float in [-1.0, 1.0]: v.slinger([[x + k * 2, -74 + o], [x + k * 14, -96 + o], [x + k * 34, -110 + o]], 4.0, R.IJZER, 3)
	v.blok(-2, -114 + o, 272, -108 + o, R.IJZER, 4)

## Buiten is het helder en wit, met onderin een paar daken en een schoorsteen.
static func _ramen(v: Vel, o: int) -> void:
	const LUCHT := [Color("#CFE6EE"), Color("#DDEDEC"), Color("#EAF2E6"), Color("#F5F3DE"), Color("#FDF1D2"), Color("#FFEBC0")]
	for y in range(M.RAMEN[0], M.RAMEN[1]):
		for x in 270:
			var k: Color = LUCHT[clampi(Vel.trap((y - M.RAMEN[0]) / 140.0 * 6.0, x, y), 0, 5)]
			# een rij daken in de verte, met schoorstenen en een torentje
			for q: Array in [[0, 26, 74, 0], [26, 20, 66, 1], [46, 30, 77, 0], [76, 24, 70, 1], [100, 30, 75, 0], [130, 22, 64, 1], [152, 32, 78, 0], [184, 20, 68, 1], [204, 30, 74, 0], [234, 20, 70, 1], [254, 22, 76, 0]]:
				var u: int = x - q[0]
				if u < 0 or u >= q[1]: continue
				var half: float = q[1] * 0.5
				var dak: float = q[2] + (absf(u + 0.5 - half) * 0.8 if q[3] == 0 else floorf(absf(u + 0.5 - half) / 3.0) * 3.0)
				if u in [4, 5, 6, 7] and y > q[2] - 3 and q[3] == 0: dak = minf(dak, q[2] - 2.0)
				if y > dak:
					k = Color("#C3CBDA") if q[3] else Color("#CFD2DC")
					if y < dak + 2: k = Color("#E4E4E4")
					elif u % 6 in [2, 3] and posmod(y, 8) in [1, 2, 3, 4] and y > dak + 6: k = Color("#F6EFD2")
			v.kleur(x, y + o, k)
	for x in range(0, 270): for d in 4: v.zet(x, M.RAMEN[0] + d + o, R.IJZER, [3, 4, 5, 6][d])
	for i in 11:                                                             # de roeden
		var x := i * 27
		for y in range(M.RAMEN[0], M.RAMEN[1]): for d in (4 if i % 5 == 0 else 2): v.zet(x - 1 + d, y + o, R.IJZER, 4 if d == 0 else 2 if d == 3 or i % 5 else 3)
	for y0: int in [-16, 20, 57]: for x in 270: for d in 2: v.zet(x, y0 + d + o, R.IJZER, 2 + d * 2)
	for x in 270: for d in 7: v.zet(x, M.RAMEN[1] + d + o, R.MUUR, [1, 2, 2, 3, 3, 5, 7][d])

static func _muur(v: Vel, o: int) -> void:
	for y in range(M.RAMEN[1] + 7, M.VLOER):
		for x in 270:
			var rij_ := floori((y + 3) / 7.0)
			var u := posmod(x + (rij_ % 2) * 8, 16)
			var nr := Ruis.heel(floori((x + (rij_ % 2) * 8) / 16.0), rij_, 4)
			var t := 3 + int(nr % 5 == 0) - int(nr % 7 == 0)
			if posmod(y + 3, 7) == 0 or u == 0: t = 5
			elif posmod(y + 3, 7) == 1: t -= 1
			if y < M.RAMEN[1] + 12: t += 1
			v.zet(x, y + o, R.BAKSTEEN, t)
	for x in 270: for d in 8: v.zet(x, M.VLOER - 8 + d + o, R.MUUR, [2, 3, 3, 3, 4, 4, 5, 7][d])

## Grote plavuizen, schuin gelegd, met hier en daar een barst en overal oude inkt.
static func _vloer(v: Vel, o: int) -> void:
	const B := 46.0
	for y in range(M.VLOER, 360):
		var z := 226.0 / (y + 0.5 - 134.0)
		for x in 270:
			var wx := (x + 0.5 - 135.0) * z
			var wz := 380.0 * z
			var p := (wx + wz) / B / 1.4142
			var q := (wx - wz) / B / 1.4142
			var i := floori(p)
			var j := floori(q)
			var fx := p - i
			var fz := q - j
			var t := 2 + int(Ruis.heel(i, j, 9) % 3 == 0) - int(Ruis.heel(i, j, 9) % 5 == 0)
			if fx < 0.03 * z or fz < 0.03 * z: t += 2
			elif fx > 1.0 - 0.03 * z or fz > 1.0 - 0.03 * z: t -= 1
			elif Ruis.vlek(wx, wz * 0.6, 8.0, 3) > 0.83: t += 1
			v.zet(x, y + o, PLAVUIS, t)
	for y in range(M.VLOER, M.VLOER + 6): for x in 270: v.tint(x, y + o, 2 if y < M.VLOER + 3 else 1)
	for q: Array in [[120, 318, 8, 3.0, R.INKTZWART], [131, 322, 2.6, 1.2, R.INKTZWART], [206, 342, 6, 2.4, R.ROOD], [214, 338, 2.0, 1.0, R.ROOD], [70, 346, 5, 2.0, R.INKTZWART], [246, 312, 3, 1.3, R.INKTZWART]]:
		v.ov(q[0], q[1] + o, q[2], q[3], q[4], 4, {"kant": false, "lijn": false})
	for i in 9:                                                              # de muis liep door de inkt
		var p := Vector2(66, 306).lerp(Vector2(127, 250), i / 8.0) + Vector2(3 if i % 2 else -3, 2 if i % 2 else -1)
		poot(v, int(p.x), int(p.y) + o)
	v.veeg(68, 244 + o, 70, 6, 2)
	v.veeg(200, 272 + o, 74, 8, 2)
	v.veeg(30, 300 + o, 32, 6, 2)

# ------------------------------------------------------------------ de letterkast

## Welke vakjes er zijn: [kolom, rij, breed, hoog]. Het zijn er precies honderd: voor de letters die je vaak nodig hebt zijn ze groter.
static func vakjes() -> Array:
	var vol := {}
	var uit := []
	for q: Array in [M.NEST, [0, 0, 2, 2], [4, 1, 2, 2], [10, 0, 2, 2], [2, 4, 2, 2], [4, 7, 2, 2], [9, 8, 2, 2], [7, 1, 2, 1], [2, 2, 2, 1], [0, 3, 2, 1], [5, 4, 2, 1], [10, 6, 2, 1], [0, 7, 2, 1], [7, 7, 2, 1], [1, 9, 2, 1], [6, 10, 2, 1]]:
		uit.append(q)
		for i in q[2]: for j in q[3]: vol[Vector2i(q[0] + i, q[1] + j)] = true
	for j in 11: for i in 12: if not vol.has(Vector2i(i, j)): uit.append([i, j, 1, 1])
	return uit

static func _kast(v: Vel, o: int) -> void:
	var k: Array = M.KAST
	v.blok(k[0], k[1] + o, k[2], k[3] + o, EIKEN, 3)
	v.blok(k[0] - 4, k[1] - 6 + o, k[2] + 4, k[1] + 1 + o, EIKEN, 2, {"rond": 1.0})
	v.blok(M.HOEK.x - 1, M.HOEK.y - 1 + o, M.HOEK.x + 121, M.HOEK.y + 111 + o, EIKEN, 4, {"lijn": false})
	for q: Array in vakjes():
		var x0: int = M.HOEK.x + q[0] * M.CEL
		var y0: int = M.HOEK.y + q[1] * M.CEL + o
		var x1: int = x0 + q[2] * M.CEL - 1
		var y1: int = y0 + q[3] * M.CEL - 1
		for y in range(y0, y1): for x in range(x0, x1): v.zet(x, y, EIKEN, 8 if y < y0 + 2 else 7 if x > x0 else 8)
		for x in range(x0, x1 + 1): v.zet(x, y1, EIKEN, 1)                       # de bovenkant van het schotje eronder vangt licht
		for y in range(y0, y1 + 1): v.zet(x1, y, EIKEN, 3)
		if q == M.NEST: continue
		_blokjes(v, x0, y0, x1, y1, Ruis.heel(q[0], q[1], 7))
	# het beschot eronder, met zes laatjes
	v.blok(k[0], M.LADEN - 1 + o, k[2], M.LADEN + 2 + o, EIKEN, 2)
	for i in 6: lade(v, 8 + i * 20, M.LADEN + 3 + o, i)
	v.blok(k[0] - 2, k[3] - 4 + o, k[2] + 2, k[3] + 2 + o, EIKEN, 4)
	# pootjes van inkt: omhoog langs de stijl, en dan over het schotje naar het nest
	for i in 8: poot(v, k[2] - 6 + (i % 2) * 3, k[3] - 30 - i * 7 + o, 3)
	for i in 3: poot(v, k[2] - 12 - i * 7, M.HOEK.y + 59 + o - (i % 2), 3)

## Een pootje van inkt: twee teentjes, en het kussentje eronder.
static func poot(v: Vel, x: int, y: int, toon := 4) -> void:
	for q: Array in [[0, 0], [2, -1], [4, 0], [1, 2], [2, 2], [3, 2], [2, 1]]: v.zet(x + q[0], y + q[1], R.INKTZWART, toon)

static func lade(v: Vel, x: int, y: int, _nr: int) -> void:
	v.blok(x, y, x + 19, y + 15, EIKEN, 3)
	v.blok(x + 5, y + 3, x + 14, y + 7, R.PAPIER, 2)
	v.ov(x + 9.5, y + 11, 1.7, 1.5, R.GOUD, 2)

## Loden blokjes op een hoopje: hoe meer, hoe voller het vakje. Je ziet alleen de kanten, nooit een letter.
static func _blokjes(v: Vel, x0: int, y0: int, x1: int, y1: int, z: int) -> void:
	var breed := x1 - x0
	var soort := z % 11
	if soort == 0: return                                                     # leeg
	var rij: Array = R.LOOD
	if soort == 1: rij = R.HOUT                                                # houten letters, voor affiches
	elif soort == 2: rij = R.KOPER
	var lagen := 1 + (z / 11) % (2 if y1 - y0 < 12 else 4)
	for l in lagen:
		var x := x0 + (z / 7 + l) % 2
		var i := 0
		while x < x1 - 1:
			var b := mini(2 + Ruis.heel(i, l, z) % 2, x1 - x)
			var h := 3 if Ruis.heel(i, l + 9, z) % 4 else 4
			if l < lagen - 1 or Ruis.punt(i, l, z + 3) > 0.28 or breed < 12:
				for yy in h: for xx in b: v.zet(x + xx, y1 - 1 - l * 3 - yy, rij, (1 if yy == h - 1 else 3 if xx == 0 else 2) + int(l == 0) + int(Ruis.heel(i, l, z + 5) % 4 == 0))
				v.zet(x, y1 - 1 - l * 3, rij, 5)
			x += b
			i += 1

static func _onder_de_pers(v: Vel, o: int) -> void:
	# riemen papier, met een touw erom
	for q: Array in [[150, 268, 34, 4], [152, 256, 30, 3]]:
		for i in q[3]: v.blok(q[0] + (i * 3) % 4, q[1] - 3 - i * 3 + o, q[0] + q[2] + (i * 5) % 3, q[1] - i * 3 + o, R.PAPIER, 2 + i % 2, {"kant": false})
	v.blok(165, 246 + o, 168, 268 + o, R.KAFT, 4, {"lijn": false})
