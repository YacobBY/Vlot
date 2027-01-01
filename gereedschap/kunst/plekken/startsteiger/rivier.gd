# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De rivier bij de start: de lucht, de twee dorpen (links rode daken, rechts blauwe), de oevers, het water, de startpoort en de steiger. Vroeg op een heldere ochtend; en in de avond, als de maan
## opkomt waar eerst de zon was. Donker maakt kern/plekbouw.gd het zelf: `avond` verandert hier alleen de lucht en wat licht geeft.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const K := preload("rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

const HEMEL: Array = [Color("#6FA6DA"), Color("#84B5E1"), Color("#9DC6E7"), Color("#B9D6EA"), Color("#D5E3E6"), Color("#EDE8D8"), Color("#FBE6C6"), Color("#FFE0B0"), Color("#FFEAC2")]

const NACHT: Array = [Color("#1D2453"), Color("#252E61"), Color("#303C72"), Color("#3F4C84"), Color("#555F94"), Color("#756FA0"), Color("#9B83A9"), Color("#C39CAC"), Color("#E3B6A6")]

static func hemel(x: int, y: int, avond := false) -> Color:
	var t := 0.7 + 7.0 * pow(clampf((y + 90.0) / 220.0, 0.0, 1.0), 1.4) + minf(0.0, y + 90.0) / 60.0
	var d := Vector2(x + 0.5 - M.ZON.x, y + 0.5 - M.ZON.y).length()
	if d < 9.5: return Color("#FFFDF0") if not avond else Color("#EFE0C4") if Vector2(x - M.ZON.x + 3.0, y - M.ZON.y + 3.0).length() < 2.6 or Vector2(x - M.ZON.x - 4.0, y - M.ZON.y + 1.0).length() < 1.8 else Color("#FFF3CF")
	t += 2.4 * clampf(1.0 - d / 62.0, 0.0, 1.0)
	return (NACHT if avond else HEMEL)[clampi(Vel.trap(t, x, y), 0, 8)]

## Sterren boven rij `tot`: [x, y, dekking].
static func sterren(van: int, tot: int, zaad: int) -> Array:
	var uit := []
	for i in (tot - van) / 3: uit.append([Ruis.heel(i, 1, zaad) % 270, van + Ruis.heel(i, 2, zaad) % (tot - van), [0.9, 0.5, 0.35, 0.5, 0.3][i % 5]])
	return uit

static func op_lijn(lijn: Array, x: float) -> float:
	for i in lijn.size() - 1:
		var a: Array = lijn[i]
		var z: Array = lijn[i + 1]
		if (x >= a[0] and x <= z[0]) or (x <= a[0] and x >= z[0]): return lerpf(a[1], z[1], (x - a[0]) / float(z[0] - a[0]))
	return 999.0

## Ligt hier water? De oevers hebben een grillige rand.
static func is_water(x: int, y: int) -> bool:
	if y <= M.VP.y or y >= M.DEK: return false
	var s := clampf((y - M.VP.y) / 90.0, 0.0, 1.0)
	var golf := (Ruis.vlek(x, y * 2.0, 9.0, 3) - 0.5) * 5.0 * s
	var l := op_lijn(M.OEVER_L, x)
	var r := op_lijn(M.OEVER_R, x)
	return y > l + golf if x < 150 else y > r + golf

static func licht(_x: int, y: int) -> float: return 0.5 + 0.8 * clampf((y - 330.0) / 40.0, 0.0, 1.0)

# ------------------------------------------------------------------ tekenen

## Ver: de heuvels en de twee dorpen, met nevel eroverheen.
static func ver(o: int, avond := false) -> Vel:
	var v := Vel.new(270, 360 + o)
	for x in 270:
		var top := M.VP.y - 9.0 - 9.0 * Ruis.vlek(x, 2.0, 46.0, 7) + absf(x - M.VP.x) * -0.03
		for y in range(int(top), int(M.VP.y) + 3): v.zet(x, y + o, R.GROEN, 4 + int(y > top + 4) + int(Ruis.punt(x / 3, y / 2, 4) < 0.2))
	# de blauwe daken, rechts
	for q: Array in [[178, 125, 9, 8, 0], [186, 126, 8, 10, 1], [196, 127, 11, 9, 2], [209, 129, 9, 11, 0], [234, 131, 12, 11, 1], [247, 133, 11, 14, 2], [259, 135, 14, 12, 0]]: _huisje(v, o, q, R.BLAUW, avond)
	# de rode daken, links, met een kerktoren
	for q: Array in [[128, 126, 8, 7, 0], [118, 128, 9, 9, 1], [106, 130, 10, 9, 2], [92, 132, 12, 11, 0], [80, 134, 10, 13, 1], [66, 136, 13, 12, 2]]: _huisje(v, o, q, R.ROOD, avond)
	v.blok(99, 120 + o, 106, 132 + o, R.ZANDSTEEN, 2, {"lijn": false})
	v.vh([[98, 121 + o], [107, 121 + o], [102.5, 109 + o]], R.ROOD, 4, {"lijn": false})
	v.blok(101, 123 + o, 104, 127 + o, R.PAPIER, 1, {"lijn": false})
	if avond: for j in 3: for i in 2: v.kleur(101 + i, 123 + j + o, Palet.LICHT)
	# de molen staat bij het blauwe dorp; zijn wieken zijn los
	v.vh([[217, 131 + o], [227, 131 + o], [225, 108 + o], [219, 108 + o]], R.PAPIER, 2)
	v.vh([[218, 109 + o], [226, 109 + o], [224, 103 + o], [220, 103 + o]], R.BLAUW, 5)
	for i in 46:                                                                     # bomen tussen de huizen
		var x := 62.0 + i * 4.6
		if absf(x - M.VP.x) < 10.0: continue
		var y := M.VP.y + 2.0 + absf(x - M.VP.x) * 0.075
		v.ov(x + 2.0 * Ruis.punt(i, 3, 2), y + o, 3.0 + absf(x - M.VP.x) * 0.022, 3.0 + absf(x - M.VP.x) * 0.018, R.GROEN, 4 + i % 2, {"lijn": false})
	return v

static func _huisje(v: Vel, o: int, q: Array, dak: Array, avond: bool) -> void:
	var x: float = q[0]
	var y: float = q[1] + 4.0
	var b: float = q[2]
	var h: float = q[3]
	var muur: Array = [R.PAPIER, R.ZANDSTEEN, R.ROZE][q[4]]
	v.blok(x, y - h + o, x + b, y + o, muur, 2, {"lijn": false})
	v.vh([[x - 1, y - h + 1 + o], [x + b + 1, y - h + 1 + o], [x + b * 0.5, y - h - b * 0.55 + o]], dak, 3, {"lijn": false})
	for k: float in [0.25, 0.66]:
		v.blok(x + b * k - 0.5, y - h * 0.62 + o, x + b * k + 1.5, y - h * 0.62 + 2.5 + o, R.PETROL, 5, {"kant": false, "lijn": false})
		if avond and Ruis.heel(int(x), int(k * 10.0), 4) % 4 > 0: for j in 2: for i in 2: v.kleur(int(x + b * k) + i, int(y - h * 0.62) + j + o, Palet.LICHT)

## Dichterbij: de oevers, het water, de startpoort en de steiger.
static func dichtbij(o: int, avond := false) -> Vel:
	var v := Vel.new(270, 360 + o)
	_water(v, o)
	_oevers(v, o)
	_poort(v, o, avond)
	_steiger(v, o)
	return v

static func _water(v: Vel, o: int) -> void:
	for y in range(int(M.VP.y) + 1, M.DEK): for x in 270:
		if not is_water(x, y): continue
		var d := y - M.VP.y
		var s := clampf(d / 164.0, 0.0, 1.0)
		var t := 1.7 + 3.6 * pow(s, 0.62)
		# brede, platte vlekken: groter naarmate ze dichterbij zijn
		var sx := (x - M.VP.x) / (0.16 + s * 1.3)
		var sy := 240.0 / (0.10 + s)
		t += (Ruis.vlek(sx + 400.0, sy * 0.9, 24.0, 6) - 0.5) * 2.2 + (Ruis.vlek(sx * 2.2 + 90.0, sy * 2.3, 21.0, 8) - 0.5) * 1.3
		# de zon trekt een baan over het water
		var baan := 1.0 - absf(x - M.ZON.x + d * 0.10 + 5.0 * sin(y * 0.55)) / (7.0 + d * 0.22)
		if baan > 0.0: t -= 2.6 * baan * (1.0 - 0.55 * s)
		# langs de kant spiegelt de oever
		var l := op_lijn(M.OEVER_L, x) if x < 150 else op_lijn(M.OEVER_R, x)
		var rand := (y - l) / (4.0 + 22.0 * s)
		var rij: Array = K.WATER
		if rand < 1.0 and l < 900.0:
			t += 1.5 * (1.0 - rand)
			if rand < 0.42 + 0.3 * (Ruis.vlek(x * 0.7, y * 3.0, 8.0, 5) - 0.5): rij = R.GROEN; t = 4.6 + 1.6 * s
		var tt := Vel.trap(t, x, y)
		# golfjes: streepjes licht en donker
		var lang := 3.0 + 9.0 * s
		var kx := floori((x + Ruis.heel(y, 3, 5) % 60) / lang)
		var h := Ruis.heel(kx, y, 12) % 100
		if y % (2 + int(s * 2.4)) == 0:
			if h < 9 + int(maxf(0.0, baan) * 34.0): tt -= 2
			elif h > 90: tt += 1
		v.zet(x, y + o, rij, clampi(tt, 0, 8))

static func _oevers(v: Vel, o: int) -> void:
	for y in range(int(M.VP.y), 262): for x in 270:
		if is_water(x, y) or y >= M.DEK: continue
		var l := op_lijn(M.OEVER_L, x) if x < 150 else op_lijn(M.OEVER_R, x)
		if l > 900.0 or y > l + 8.0: continue
		var s := clampf((y - M.VP.y) / 90.0, 0.0, 1.0)
		var top := M.VP.y + 3.0 + 4.0 * Ruis.vlek(x, 5.0, 24.0, 3)
		if y < top: continue
		# weilanden in stroken, die met de verte mee smaller worden
		var diep := 1800.0 / (y - M.VP.y + 2.0)
		var strook := floori(diep / 13.0 + absf(x - M.VP.x) * 0.006)
		var t: int = 3 + [0, -1, 0, 1, 0, -1][posmod(strook * 5 + int(x < 150) * 2, 6)]
		if fposmod(diep / 13.0 + absf(x - M.VP.x) * 0.006, 1.0) < 0.10: t = 5
		if Ruis.punt(x, y, 4) < 0.07 * s: t += 1
		elif Ruis.punt(x, y, 5) < 0.06 * s: t -= 1
		var rij: Array = R.GRAS
		var af := l - y + (Ruis.vlek(x, y * 2.0, 9.0, 3) - 0.5) * 5.0 * s
		if af < 1.0 + 3.0 * s: rij = R.KAFT; t = 4 + int(af < 1.0)                               # een randje aarde
		elif af < 2.0 + 4.0 * s: t += 1
		v.zet(x, y + o, rij, t)
	for q: Array in [[226, 143], [232, 145], [250, 148], [214, 140], [84, 142], [94, 145], [76, 147]]:      # schapen
		v.blok(q[0], q[1] + o, q[0] + 4, q[1] + 2 + o, R.PAPIER, 1, {"kant": false, "lijn": false})
		v.zet(q[0] + 4, q[1] + o, R.NOOT, 6); v.zet(q[0], q[1] + 2 + o, R.NOOT, 6); v.zet(q[0] + 3, q[1] + 2 + o, R.NOOT, 6)
	# riet, in plukjes langs het water
	for i in 74:
		var links := i % 2 == 0
		var x := (Ruis.punt(i, 1, 33) * 92.0) if links else 270.0 - Ruis.punt(i, 1, 33) * 74.0
		var l := op_lijn(M.OEVER_L, x) if links else op_lijn(M.OEVER_R, x)
		var s := clampf((l - M.VP.y) / 90.0, 0.1, 1.2)
		for k in 3: v.st([[x + k * 1.6, l + 1.0 + o], [x + k * 2.2 - 1.0 + 1.5 * Ruis.punt(i, k, 3), l - (5.0 + 9.0 * Ruis.punt(i, k, 7)) * s + o]], 1.0, R.GROEN, 4 + k % 2, {"kant": false, "lijn": false})

## De startpoort: twee hoge palen, rood en blauw om en om met wit, met een gouden knop. Ze spiegelen in het water.
static func _poort(v: Vel, o: int, avond: bool) -> void:
	for q: Array in [[M.PAAL_L, R.ROOD], [M.PAAL_R, R.BLAUW]]:
		var p: Vector2i = q[0]
		for y in range(M.PAALTOP, p.y): for x in range(p.x - 3, p.x + 3):
			var band := posmod(y + (x - p.x) / 2, 20) < 10
			v.zet(x, y + o, q[1] if band else R.PAPIER, (4 if band else 2) + int(x < p.x - 1) - int(x == p.x + 1))
		v.ov(p.x, M.PAALTOP - 3 + o, 4.4, 4.4, R.GOUD, 2, {"bol": true})
		if avond: for y in range(-4, 4): for x in range(-4, 4): if Vector2(x + 0.5, y + 0.5).length() < 3.8: v.kleur(p.x + x, M.PAALTOP - 3 + y + o, Palet.LICHT)      # de gouden knoppen zijn lampen
		for y in range(p.y, p.y + 46):                                                # het spiegelbeeld, dat uit elkaar valt
			var golf := int(2.0 * sin(y * 0.9))
			if (y - p.y) > 10 and Ruis.punt(y / 2, p.x, 3) < (y - p.y) / 60.0: continue
			for x in range(p.x - 3 + golf, p.x + 3 + golf): if v.vol(x, y + o): v.zet(x, y + o, q[1] if posmod(y, 20) < 10 else R.PAPIER, 5 if posmod(y, 20) < 10 else 4)
		for x in range(p.x - 6, p.x + 7): v.zet(x, p.y + int(absi(x - p.x) > 3) + o, K.WATER, 1)

## De steiger: planken die van je af lopen, in strijklicht, met een dikke balk aan de waterkant en drie palen.
static func _steiger(v: Vel, o: int) -> void:
	for y in range(M.DEK - 3, 360): for x in 270:
		var s := (y + 0.5 - M.VP.y) / (M.DEK - M.VP.y)
		var wx := (x + 0.5 - M.VP.x) / s
		if y < M.DEK + 5:
			var j: int = y - M.DEK + 3
			v.zet(x, y + o, K.VERF, [1, 2, 3, 4, 5, 6, 7, 8][j] + int(Ruis.punt(x / 11, j, 5) < 0.2))
			continue
		var nr := floori(wx / 15.0)
		var u := wx - nr * 15.0
		var diep := 150.0 / s + Ruis.heel(nr, 2, 5) % 40
		var stuk := floori(diep / 44.0)
		var t: int = 3 + [0, 0, 1, 0, -1][Ruis.heel(nr, stuk, 8) % 5]
		if u < 1.1: t = 7
		elif u < 2.0: t -= 1
		elif u > 14.0: t += 1
		if fposmod(diep, 44.0) < 0.9: t = 6
		elif fposmod(diep, 44.0) < 3.4 and absf(u - 4.0) < 0.8 or fposmod(diep, 44.0) < 3.4 and absf(u - 11.5) < 0.8: t = 6
		if Ruis.punt(floori(u * 1.4) + nr * 20, floori(diep / 7.0), 3) < 0.07: t += 1
		v.zet(x, y + o, K.VERF, t)
	for x: int in [14, 92, 184, 258]:                                                # lange schaduwen van de palen
		for i in 44: for j in 5: v.tint(x - 3 + j - i * 7 / 10, M.DEK + 6 + i + o, 1 if i > 30 and (i + j) % 2 else 2 if i < 30 else 0)
	for x in 270: for j in 2: v.tint(x, M.DEK + 5 + j + o, 1)

static func paal(v: Vel, x: float, y: float) -> void:
	v.blok(x - 5, y - 20, x + 5, y + 6, R.KAFT, func(xx: int, yy: int) -> int: return 3 + int(xx < x - 2) * 2 - int(xx > x + 2) + int(Ruis.punt(xx, yy / 7, 4) < 0.2))
	v.ov(x, y - 20, 5.0, 2.2, R.KAFT, 1)
	for j: int in [-9, -6, -3]: v.st([[x - 6, y + j - 1], [x + 6, y + j + 1]], 2.2, R.ZANDSTEEN, 2)
