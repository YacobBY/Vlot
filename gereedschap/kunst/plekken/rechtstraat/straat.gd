# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De Rechtstraat zelf: de lucht, de huizen, de kaarsrechte straat met zijn rails, het gemaaide veld en het hoekhuis. Laat in de middag; `avond` verandert alleen wat licht geeft
## (de ramen) en de lucht, want de rest kleurt kern/plekbouw.gd zelf om.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")

const HEMEL: Array = [Color("#7DB3DF"), Color("#8EC0E5"), Color("#A2CCE9"), Color("#B8D8EB"), Color("#CFE2E8"), Color("#E3E7DC"), Color("#F3E6CB"), Color("#FDE2B9"), Color("#FFE8C4")]
const NACHT: Array = [Color("#1D2453"), Color("#252E61"), Color("#303C72"), Color("#3F4C84"), Color("#555F94"), Color("#756FA0"), Color("#9B83A9"), Color("#C39CAC"), Color("#E3B6A6")]
const ZON := Vector2(64, 60)

static func hemel(x: int, y: int, avond: bool) -> Color:
	var t := 0.5 + 7.6 * pow(clampf((y + 14.0) / 132.0, 0.0, 1.0), 1.15) + minf(0.0, y + 14.0) / 90.0
	return (NACHT if avond else HEMEL)[clampi(Vel.trap(t, x, y), 0, 8)]

## Sterren: [x, y, dekking].
static func sterren(hoog: int, zaad: int) -> Array:
	var uit := []
	for i in hoog / 3: uit.append([Ruis.heel(i, 1, zaad) % 158, Ruis.heel(i, 2, zaad) % hoog, [0.9, 0.5, 0.35, 0.5, 0.3][i % 5]])
	return uit

# ------------------------------------------------------------------ licht en schaduw

static func licht(x: int, y: int, avond := false) -> float:
	var l := 0.6
	if y > M.VP.y and x < M.HOEKHUIS[0] or y > M.HOEKHUIS[1] and not avond: l += 1.7 * schaduw(x + 0.5, y + 0.5)
	l += 0.9 * clampf((y - 326.0) / 50.0, 0.0, 1.0)
	return l

## De zon staat laag, rechts achter ons. Het hoekhuis legt zijn schaduw dus over de straat achter hem, en het pleintje ligt in het licht. Daar valt alleen de lange schaduw van nog een
## paal met borden, die wij niet zien: hij staat rechts achter ons.
static func schaduw(px: float, py: float) -> float:
	var z := M.z(py)
	var x := M.x(px, py)
	if z > 380.0: return clampf((x + 34.0 - (z - 380.0) * 0.05) * 0.25, 0.0, 1.0)
	var q := Vector2(px, py) - Vector2(304, 374)
	var d := Vector2(-132, -78).normalized()
	var langs := q.dot(d)
	var dwars := q.dot(d.orthogonal())
	if langs > 0.0 and langs < 118.0 and absf(dwars) < 2.4: return 0.62
	if langs > 60.0 and langs < 86.0 and dwars > -15.0 and dwars < 9.0: return 0.62
	var acht := Vector2(absf(langs - 124.0), absf(dwars * 1.5))
	return 0.62 if acht.x < 17.0 and acht.y < 17.0 and acht.x + acht.y < 25.0 else 0.0

# ------------------------------------------------------------------ tekenen

static func teken(avond: bool) -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	var o := M.BOVEN
	_sluis(v, o)
	_huizen(v, o, avond)
	_grond(v, o)
	_overkant(v, o, avond)
	_hoekhuis(v, o, avond)
	return v

## Aan het eind van de straat: de sluisdeur, zwart en hoger dan alle huizen. Het water staat er hoog achter; er ligt een schip, en dat zie je erbovenuit komen.
static func _sluis(v: Vel, o: int) -> void:
	var ver := [Color("#D9D3D6"), Color("#B9B3C0"), Color("#9790A6"), Color("#736C88"), Color("#5E5775"), Color("#4D4764")]
	var x0 := 78
	var x1 := 134
	# het schip: een rode romp, twee masten, en gereefde zeilen
	for y in range(58, 78):
		for x in range(87, 126):
			var diep := (y - 58) / 20.0
			if x > 87 + diep * 7.0 and x < 126 - diep * 5.0 and y > 61 - int(x < 92) * 3 - int(x > 120) * 2: v.kleur(x, y + o, Color("#F2E8DC") if y < 64 else Color("#C98079") if y > 65 else Color("#8E6475"))
	for m: Array in [[99, 18], [113, 26]]:
		for y in range(m[1], 62): v.kleur(m[0], y + o, ver[3])
		for k in 3: for x in range(m[0] - 9 + k * 2, m[0] + 10 - k * 2): v.kleur(x, m[1] + 24 - k * 8 + o, ver[3]); if absi(x - m[0]) % 4 != 3: v.kleur(x, m[1] + 25 - k * 8 + o, Color("#F4ECE0")); v.kleur(x, m[1] + 26 - k * 8 + o, Color("#DDD3D2"))
		for i in 5: v.kleur(m[0] + 1 + i, m[1] + 1 + o, Color("#C98079")); v.kleur(m[0] + 1 + i / 2, m[1] + 2 + o, Color("#C98079"))
	for x in range(x0, x1):
		for y in range(70, 152):
			var toren := x < x0 + 9 or x >= x1 - 9
			if not toren and y < 75: continue
			if toren: v.kleur(x, y + o, ver[0] if y < 73 else ver[2] if posmod(y - 73, 8) == 0 or posmod(x + (4 if posmod(floori((y - 73) / 8.0), 2) else 0), 9) == 0 else ver[1])
			else:
				var k := 4 if y < 77 else 5 if posmod(x - x0, 5) == 0 or absi(x - (x0 + x1) / 2) < 1 else 3 if posmod(y - 77, 18) < 3 else 4
				v.kleur(x, y + o, ver[k])

## Een raam met een witte rand. Overdag spiegelt de lucht erin; in de avond brandt er soms licht.
static func _raam(v: Vel, x: int, y: int, b: int, h: int, o: int, aan: bool, toon := 4) -> void:
	for j in range(-1, h + 1): for i in range(-1, b + 1):
		if i < 0 or j < 0 or i >= b or j >= h: v.zet(x + i, y + j + o, R.PAPIER, 1 if j < h else 0)
		elif aan: v.kleur(x + i, y + j + o, Palet.LICHT if j > h / 3 else Palet.LICHT_D)
		else: v.zet(x + i, y + j + o, R.KANAAL, toon - int(i + j < b / 2 + 1) + int(j == 0))
	if b > 3: for j in h: v.zet(x + b / 2, y + j + o, R.PAPIER, 1)
	for i in b: v.zet(x + i, y + h / 2 + o, R.PAPIER, 1)

## De huizen achter het veld: vier deftige gevels, allemaal even recht, in een beetje nevel.
static func _huizen(v: Vel, o: int, avond: bool) -> void:
	var x := -6
	for q: Array in [[30, 96, "trap", R.BAKSTEEN, 1], [25, 108, "lijst", R.ZANDSTEEN, 1], [30, 92, "klok", R.WAND, 1]]:
		_gevel(v, o, x, x + q[0], q[1], M.HUIZEN + 4, q[2], q[3], q[4], avond, x + 7)
		x += q[0]
	for xx in range(0, 114): for j in 5: v.zet(xx, M.HUIZEN - 1 + j + o, R.GRAS, 4 - j / 2 + int(Ruis.punt(xx, j, 3) < 0.3))      # een strak geschoren heg
	for xx in range(0, 114): v.zet(xx, M.HUIZEN - 2 + o, R.GRAS, 2)

static func _gevel(v: Vel, o: int, x0: int, x1: int, top: int, voet: int, soort: String, rij: Array, toon: int, avond: bool, zaad: int) -> void:
	var m := (x0 + x1) * 0.5
	var half := (x1 - x0) * 0.5
	for y in range(top - 22, voet):
		for x in range(x0, x1):
			var u := absf(x + 0.5 - m)
			var j := top - y                                                          # boven de goot
			var in_ := y >= top
			if not in_:
				match soort:
					"trap": in_ = u < half - 2.0 - floorf(j / 4.0) * 3.0 and j < 18
					"klok": in_ = j < 17 and u < (half - 2.0 if j < 3 else half * 0.52 + 3.0 * cos(j * 0.35) if j < 13 else 7.0 - pow(j - 13, 1.3))
					"lijst": in_ = j < 4 and u < half + 0.5
			if not in_: continue
			var t := toon + 1
			if x == x0: t += 2
			if soort == "lijst" and j > 0: t = 0 if j > 2 else 3
			var boven := y - 1 < top and soort != "lijst"
			if boven:                                                               # een witte rand langs de gevel
				var vrij := false
				for d: Vector2i in [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0)]:
					var uu := absf(x + d.x + 0.5 - m)
					var jj := j - d.y
					var ook := jj <= 0
					if soort == "trap": ook = ook or uu < half - 2.0 - floorf(jj / 4.0) * 3.0 and jj < 18
					else: ook = ook or jj < 17 and uu < (half - 2.0 if jj < 3 else half * 0.52 + 3.0 * cos(jj * 0.35) if jj < 13 else 7.0 - pow(jj - 13, 1.3))
					if not ook: vrij = true
				if vrij:
					v.zet(x, y + o, R.PAPIER, 1)
					continue
			v.zet(x, y + o, rij, t)
	var n := 3 if x1 - x0 > 28 else 2
	var stap := (x1 - x0) / float(n)
	for r in 4:
		for k in n:
			var rx := int(x0 + stap * (k + 0.5) - 2)
			var ry := top + 6 + r * 20
			if ry + 9 > voet - 8: continue
			_raam(v, rx, ry, 4, 9, o, avond and Ruis.punt(k, r, zaad) < 0.55, 4)
	if soort != "lijst": _raam(v, int(m) - 2, top - 9, 4, 6, o, avond and zaad % 2 == 0, 4)
	# ook hier hangt overal een bordje
	for i in 2:
		var bx := x0 + 4 + Ruis.heel(i, zaad, 5) % maxi(1, x1 - x0 - 11)
		var by := top + 17 + Ruis.heel(i, zaad, 6) % 3 * 20
		if by > voet - 20: continue
		for yy in 5: for xx in 7: v.zet(bx + xx, by + yy + o, R.PAPIER if xx in range(1, 6) and yy in range(1, 4) else [R.ROOD, R.PETROL, R.BLAUW][(i + zaad) % 3], 0 if xx in range(1, 6) and yy in range(1, 4) else 2)

## De grond, pixel voor pixel: het veld, de rijweg met klinkers, de stoep, de rails en het pleintje van grote tegels.
static func _grond(v: Vel, o: int) -> void:
	for y in range(int(M.VP.y) + 1, 360):
		var z := M.z(y + 0.5)
		var pz := M.z(y) - M.z(y + 1.0)                                               # zoveel Z is een pixel hoog
		var px := z / M.F
		for x in 270:
			var wx := M.x(x + 0.5, y + 0.5)
			var rij: Array = R.STOEP
			var t := 1
			if z < M.VOOR:                                                            # het pleintje
				var tu := (wx + 400.0) / 31.0
				var tz := z / 31.0
				var k := Ruis.heel(floori(tu), floori(tz), 7)
				t = 1 + int(k % 5 == 0) + int(k % 11 == 0)
				if fposmod(tu, 1.0) * 31.0 < px or fposmod(tz, 1.0) * 31.0 < pz: t += 2
				elif absf(Ruis.vlek(x * 0.9, y * 1.8, 12.0, 3) - 0.5) < 0.014: t += 1
			elif wx < M.VELD[0]:                                                      # gras, in banen gemaaid
				rij = R.GRAS
				var baan := floori(z / 78.0 + wx / 400.0)
				t = 2 + posmod(baan, 2)
				if Ruis.punt(x, y, 4) < 0.05: t += 1
				elif Ruis.punt(x, y, 5) < 0.04: t -= 1
				if wx > M.VELD[0] - 5.0: t += 1
			elif wx < M.WEG[0] or wx >= M.WEG[1]:                                    # stoep, met een stoeprand
				t = 2
				if absf(wx - M.WEG[0]) < 1.6 + px or absf(wx - M.WEG[1]) < 1.2 + px: t = 0 if wx < 0 else 3
				elif fposmod(z / 22.0, 1.0) * 22.0 < pz: t = 3
			else:
				rij = R.KLINKER
				var kz := z / 9.0
				var ku := wx / 11.0 + 0.5 * posmod(floori(kz), 2)
				t = 3 + [0, 0, 1, 0, 1, 0, 2][Ruis.heel(floori(ku), floori(kz), 5) % 7]
				if y > 200 and (fposmod(ku, 1.0) * 11.0 < px * 0.8 or fposmod(kz, 1.0) * 9.0 < pz * 0.9): t += 1
			# de streep voor de slagboom, en een stippellijn langs de rails: hier wachten
			if z > 424.0 and z < 436.0 and wx > M.WEG[0] + 3 and wx < M.WEG[1] - 2: rij = R.PAPIER; t = 1
			if z > 309.0 and z < 314.5 and wx < -20.0 and fposmod(wx / 17.0, 1.0) < 0.62: rij = R.PAPIER; t = 0
			# de rails
			var af := spoor(wx, z)
			if absf(af) < M.SPOOR[3] + 7.0 and z < M.VOOR and t < 3: rij = R.KLINKER; t = 2 + int(Ruis.punt(floori(wx / 7.0), floori(z / 7.0), 2) < 0.3)
			var dik := maxf(1.5, 0.55 * px + (pz * 0.5 if z < 440.0 else 0.0))
			var r := absf(absf(af) - M.SPOOR[3])
			if r < dik: rij = R.IJZER; t = 1
			elif r < dik + maxf(1.2, px * 0.9) and z < 700.0: rij = R.IJZER; t = 4
			v.zet(x, y + o, rij, t)

## Hoe ver een punt van het midden van de rails af ligt, met een teken. Ze komen recht uit de verte en buigen dan naar links, naar de halte.
static func spoor(wx: float, wz: float) -> float:
	var q: Array = M.SPOOR
	if wz > q[1]: return wx - q[0]
	var m := Vector2(q[0] - q[2], q[1])
	if wx > m.x: return Vector2(wx, wz).distance_to(m) - q[2]
	return m.y - q[2] - wz

## De gevels rechts langs de straat, schuin gezien en in de schaduw: grote rustige vlakken, want zo smal zie je geen kozijnen meer. Hoe verder weg, hoe lichter.
static func _overkant(v: Vel, o: int, avond: bool) -> void:
	var rand: float = M.HOEKHUIS[0] - M.VP.x
	for x in range(int(M.VP.x) + 4, M.HOEKHUIS[0]):
		var s := (x + 0.5 - M.VP.x) / rand
		var z := 380.0 / s
		var nr := floori((z - 380.0) / 190.0)
		var fz := fposmod((z - 380.0) / 190.0, 1.0)
		var voet := M.VP.y + (M.HOEKHUIS[1] - M.VP.y) * s
		var hoog: float = [-46.0, 6.0, -24.0, 26.0][posmod(nr, 4)]                       # de bovenkant, op de schaal van het hoekhuis
		var ver := int(s < 0.56) + int(s < 0.34)
		for y in range(-o, int(voet)):
			var q := M.VP.y + (y + 0.5 - M.VP.y) / s
			if q < hoog: continue
			var rij: Array = [R.ZANDSTEEN, R.WAND, R.BAKSTEEN, R.ZANDSTEEN][posmod(nr, 4)]
			var t := 4 - ver
			if q < hoog + 9.0: rij = R.ZANDSTEEN; t = 3 - ver
			else:
				var fq := fposmod((q - hoog - 20.0) / 58.0, 1.0)
				var fk := fposmod(fz * 2.0, 1.0)
				if s > 0.30 and fk > 0.26 and fk < 0.76 and fq > 0.06 and fq < 0.62 and q < 232.0:
					if avond and Ruis.punt(nr * 2 + int(fz > 0.5), floori((q - hoog) / 58.0), 9) < 0.5:
						v.kleur(x, y + o, Palet.LICHT_D)
						continue
					rij = R.KANAAL
					t = 5 - ver
			v.zet(x, y + o, rij, t)
	for i in range(3, -1, -1):                                                          # uithangborden, steeds kleiner
		var s := 380.0 / (440.0 + i * 150.0)
		var fx := M.VP.x + rand * s
		var fy: float = M.VP.y + ([70.0, 96.0, 58.0, 88.0][i] - M.VP.y) * s
		var b := 17.0 * s
		var h := 12.0 * s
		v.blok(fx - b, fy - h * 0.5 + o, fx, fy + h * 0.5 + o, [R.ROOD, R.PETROL, R.GOUD, R.BLAUW][i % 4], 3, {"kant": false, "lijn": true})
		v.blok(fx - b + 1.0, fy - h * 0.5 + 1.0 + o, fx - 1.0, fy + h * 0.5 - 1.0 + o, R.PAPIER, 1, {"kant": false, "lijn": false})

## Het hoekhuis, recht van voren: baksteen met lichte stenen randen, boven hoge ramen, beneden de houten pui van de snackbar.
static func _hoekhuis(v: Vel, o: int, avond: bool) -> void:
	var x0: int = M.HOEKHUIS[0]
	for y in range(-o, M.HOEKHUIS[1]):
		for x in range(x0, 270):
			var t := 3
			var rij: Array = R.BAKSTEEN
			var laag := posmod(y + 200, 4)
			var steen := posmod(x + (4 if posmod(floori((y + 200) / 4.0), 2) else 0), 8)
			if laag == 3 or steen == 0: t = 4
			elif Ruis.heel(floori((x + (4 if posmod(floori((y + 200) / 4.0), 2) else 0)) / 8.0), floori((y + 200) / 4.0), 6) % 6 == 0: t = 2
			if Ruis.vlek(x * 1.0, y * 1.0, 16.0, 4) > 0.72: t += 1
			# hoekstenen
			var j := posmod(y + 200, 16)
			if x < x0 + (9 if j < 8 else 6): rij = R.ZANDSTEEN; t = 4 if j in [7, 15] else 1 if j in [0, 8] else 2
			if x == x0: t += 2
			# lijsten: boven de snackbar, en tussen de verdiepingen
			for lijst: Array in [[62, 7], [152, 9]]:
				var d: int = y - lijst[0]
				if d >= 0 and d < lijst[1]: rij = R.ZANDSTEEN; t = 0 if d == 0 else 2 if d < lijst[1] - 3 else 4 if d < lijst[1] - 1 else 6
				elif d >= lijst[1] and d < lijst[1] + 3: t += 1
			if y < -70: rij = R.ZANDSTEEN; t = 0 if y < -84 else 2 if y < -74 else 5
			if y < -88: continue
			v.zet(x, y + o, rij, t)
	# het dak
	for y in range(-o, -88): for x in range(x0 + 4, 270):
		v.zet(x, y + o, R.PETROL, 3 + int(posmod(y, 4) == 0) * 2 + int(posmod(x + (3 if posmod(floori(y / 4.0), 2) else 0), 6) == 0))
	for q: Array in [[170, 78, 20, 62], [170, -6, 20, 56], [206, -6, 20, 56], [242, -6, 20, 56], [170, -62, 20, 42], [206, -62, 20, 42], [242, -62, 20, 42]]:
		_hoog_raam(v, q[0], q[1], q[2], q[3], o, avond and Ruis.heel(q[0], q[1], 3) % 5 < 3)
	if avond:                                                                       # iemand met een lange snavel werkt nog over
		var wie := ["....KK......", "...KKKK.....", "KKKKKKK.....", "....KKKK....", "......KK....", ".....KKK....", "....KKK.....", "....KKK.....", ".....KKK....", "....KKKKK...", "...KKKKKKK..", "..KKKKKKKKK.", "..KKKKKKKKKK", ".KKKKKKKKKKK"]
		for j in wie.size(): for i in wie[j].length(): if wie[j][i] == "K": v.kleur(211 + i, 32 + j + o, Color("#A9744F"))
	_pui(v, o)

## Een hoog raam met een stenen lijst en een bloembak die precies recht hangt.
static func _hoog_raam(v: Vel, x: int, y: int, b: int, h: int, o: int, aan: bool) -> void:
	v.blok(x - 3, y - 3 + o, x + b + 3, y + h + 2 + o, R.ZANDSTEEN, 1)
	v.blok(x - 4, y - 6 + o, x + b + 4, y - 2 + o, R.ZANDSTEEN, 1)
	for j in h: for i in b:
		var lijst := i < 2 or i >= b - 2 or j < 2 or j >= h - 2 or i in [b / 2 - 1, b / 2] or j in [int(h * 0.36), int(h * 0.36) + 1]
		if lijst: v.zet(x + i, y + j + o, R.PAPIER, 1 + int(i == 0 or i == b / 2 - 1))
		elif aan: v.kleur(x + i, y + j + o, Palet.LICHT if j > h * 0.36 and posmod(i, b / 2) < 7 else Palet.LICHT_D)
		else: v.zet(x + i, y + j + o, R.KANAAL, 5 - int(i + j * 0.6 < b * 0.9) - int(absf(i + j * 0.5 - b * 1.3) < 3.0) * 2 + int(j < 4))

## De pui van de snackbar: petrolgroen hout, met een toonbank aan de straat.
static func _pui(v: Vel, o: int) -> void:
	var l: Array = M.LUIK
	v.blok(168, 161 + o, 270, M.HOEKHUIS[1] + o, R.PETROL, func(x: int, y: int) -> int: return 4 + int(Ruis.punt(x, floori(y / 8.0), 5) < 0.10), {})
	v.blok(168, M.HOEKHUIS[1] - 5 + o, 270, M.HOEKHUIS[1] + o, R.STOEP, 4, {"lijn": false})
	for x0: int in [l[0] - 3, l[0] + 23, l[0] + 49]:                                    # panelen onder de toonbank
		v.blok(x0 + 2, l[3] + 9 + o, x0 + 24, M.HOEKHUIS[1] - 8 + o, R.PETROL, 4)
		v.blok(x0 + 4, l[3] + 11 + o, x0 + 22, M.HOEKHUIS[1] - 10 + o, R.PETROL, 3, {"lijn": false})
	for xx: int in [169, 258]: v.blok(xx, 192 + o, xx + 6, M.HOEKHUIS[1] - 5 + o, R.PETROL, 3)
	v.blok(l[0] - 1, l[1] - 1 + o, l[2] + 1, l[3] + 1 + o, R.PETROL, 8, {"kant": false, "lijn": false})
