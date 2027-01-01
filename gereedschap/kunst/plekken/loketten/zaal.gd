# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De hal zelf: de groene wand met zuilen, het grote halfronde raam erboven (op een lange telefoon), de houten lijst, de zijwand met de deur naar de straat, de tegelvloer, en het licht.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Ruis := preload("res://kern/ruis.gd")

# ------------------------------------------------------------------ licht

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

static func _om(x: float, y: float, m: Vector2, r: Vector2) -> float: return _val(Vector2((x - m.x) / r.x, (y - m.y) / r.y).length())

## Hoeveel trappen onder vol licht. Zonder de banen licht: zo is het voor wat rustig moet blijven (het grote bord).
static func stil(x: int, y: int) -> float:
	var l := 1.9
	l += 1.2 * clampf((40.0 - y) / 150.0, 0.0, 1.0)
	l += 0.8 * clampf((90.0 - x) / 120.0, 0.0, 1.0)
	l -= 0.8 * _om(x, y, Vector2(244, 190), Vector2(90, 110))
	l -= 0.9 * _om(x, y, Vector2(150, 292), Vector2(150, 70))
	l += 1.1 * clampf((y - 322.0) / 60.0, 0.0, 1.0)
	return l

static func licht(x: int, y: int) -> float:
	var l := stil(x, y)
	if y < vloerrij(x): l -= 1.1 * banen(x + 0.5, y + 0.5)
	else: l -= 1.7 * deurlicht(x + 0.5, y + 0.5)
	return maxf(-1.0, l)

## Zon door hoge ramen die je niet ziet: twee brede banen, van rechtsboven naar linksonder.
static func banen(x: float, y: float) -> float:
	var k := x + (y + 40.0) * 0.62
	var a := 0.0
	for q: Array in [[212.0, 25.0], [262.0, 15.0], [122.0, 17.0]]: a = maxf(a, clampf((q[1] - absf(k - q[0])) * 0.5, 0.0, 1.0))
	return a * clampf((196.0 - y) / 90.0, 0.0, 1.0)

## De rij waar de vloer begint: langs de achterwand recht, langs de zijwand schuin naar voren.
static func vloerrij(x: float) -> float:
	return M.VLOER if x < M.HOEK else M.VP.y + (M.VLOER - M.VP.y) * (x - M.VP.x) / (M.HOEK - M.VP.x)

const DEUR := [1.045, 1.235, 118.0]         ## van en tot (hoeveel keer zo groot als de achterwand) en de bovenkant, in rijen van de achterwand

## Hoe vol de zon door de open deur op de vloer valt, 0 tot 1: een baan naar links vooraan.
static func deurlicht(x: float, y: float) -> float:
	var a := M.VP + Vector2(M.HOEK - M.VP.x, M.VLOER - M.VP.y) * float(DEUR[0])
	var z := M.VP + Vector2(M.HOEK - M.VP.x, M.VLOER - M.VP.y) * float(DEUR[1])
	var u := a.x - x + (y - a.y) * 0.8
	var boven := a.y + (a.x - x) * 0.21
	var onder := z.y + (z.x - x) * 0.40
	if u < 0.0 and x < a.x: return 0.0
	return clampf(minf(y - boven, onder - y) * 0.45, 0.0, 1.0) * clampf((262.0 - (a.x - x) - (y - a.y) * 0.75) / 120.0, 0.0, 1.0)

# ------------------------------------------------------------------ tekenen

## De hele hal, met `M.BOVEN` rijen erbij aan de bovenkant: rij 0 van het beeld ligt dus op rij M.BOVEN van dit doek.
static func teken() -> Vel:
	var v := Vel.new(270, 360 + M.BOVEN)
	_wand(v, M.BOVEN)
	_boograam(v, M.BOVEN)
	_zuilen(v, M.BOVEN)
	_bollen(v, M.BOVEN)
	_lijst(v, M.BOVEN)
	_onder(v, M.BOVEN)
	_zijwand(v, M.BOVEN)
	_vloer(v, M.BOVEN)
	_schaduwen(v, M.BOVEN)
	return v

## De groene wand: grote vlakken met een dunne lijst erin, en hier en daar een veeg.
static func _wand(v: Vel, o: int) -> void:
	for y in range(-o, M.VLOER):
		for x in M.HOEK:
			var t := 3
			if Ruis.punt(floori((x + y * 5) / 9.0), y, 11) < 0.035: t += 1
			# een lijst om het vlak achter het bord
			var rand := mini(mini(x - 20, 215 - x), mini(y + 6, 114 - y))
			if rand == 0: t = 5
			elif rand == 1: t = 2
			v.zet(x, y + o, R.WAND, t)

## Boven het beeld: een groot halfrond raam, met de lucht erachter, en het plafond met vakken.
static func _boograam(v: Vel, o: int) -> void:
	var m := Vector2(118, -14)
	for y in range(-o, 0):
		for x in M.HOEK:
			var q := Vector2(x + 0.5, y + 0.5) - m
			var r := q.length()
			if y >= int(m.y) or r > 80.0: continue
			if r > 74.0: v.zet(x, y + o, R.MARMER, 3 if r < 75.2 else 1 if r < 78.6 else 5)
			else:
				var h := fposmod(q.angle() + PI, PI) / PI * 6.0
				var spijl := absf(h - roundf(h)) * r * 0.52 < 1.1 or absf(r - 42.0) < 1.2 or r > 72.6
				if spijl: v.zet(x, y + o, R.MARMER, 4)
				else: v.kleur(x, y + o, [Color("#8FC4EA"), Color("#A6D2EF"), Color("#BFDFF2"), Color("#DBEBEE")][clampi(int((y + 88) / 19.0 + 0.4 * sin(x * 0.11)), 0, 3)])
	for x in M.HOEK: for j in 5: v.zet(x, int(m.y) + j + o, R.MARMER, [0, 1, 2, 3, 6][j])

## Twee zuilen naast het bord, en een halve aan de linkerkant: gegroefd, met een koperen ring.
static func _zuilen(v: Vel, o: int) -> void:
	for q: Array in [[2, 17], [218, 233]]:
		for y in range(-o, M.LIJST[0]):
			for x in range(q[0], q[1]):
				var u: float = (x + 0.5 - q[0]) / (q[1] - q[0])
				var t := 4 if u < 0.10 else 3 if u < 0.24 else 2 if u < 0.42 else 1 if u < 0.86 else 2 if u < 0.95 else 3
				if posmod(x - q[0], 3) == 1 and u > 0.05 and u < 0.95: t += 2          # de groeven
				var j: int = M.LIJST[0] - y
				if j <= 9: t = [6, 3, 1, 1, 2, 5, 2, 1, 4][j - 1]                       # de voet
				v.zet(x, y + o, R.MARMER, t)
			var k: int = M.LIJST[0] - y
			if k <= 4: for x: int in [q[0] - 1, q[1]]: v.zet(x, y + o, R.MARMER, [6, 3, 1, 3][k - 1])
			if k in [10, 11, 12]: for x in range(q[0], q[1]): v.zet(x, y + o, R.KOPER, [4, 2, 3][k - 10] + (1 if x < q[0] + 4 else -1 if x == q[0] + 9 else 0))
		for x in range(q[0] - 1, q[0] + 1): for y in range(-o, M.LIJST[0]): v.tint(x - 1, y + o, 1)

## Aan elke zuil een lamp: een bol van melkglas op een koperen arm. Overdag zijn ze uit.
static func _bollen(v: Vel, o: int) -> void:
	for x: float in [9.5, 225.5]:
		for y0: float in [72.0, -44.0]:
			v.blok(x - 3, y0 + 8 + o, x + 3, y0 + 20 + o, R.KOPER, 3, {"rond": 2.0})
			v.blok(x - 4.5, y0 + 5 + o, x + 4.5, y0 + 9 + o, R.KOPER, 2, {"rond": 1.0})
			v.ov(x, y0 - 1 + o, 7.0, 7.0, R.PAPIER, 1, {"bol": true})

## De lijst boven de loketten: notenhout, met een rij blokjes en een koperen streep.
static func _lijst(v: Vel, o: int) -> void:
	for y in range(M.LIJST[0], M.LIJST[1]):
		var j: int = y - M.LIJST[0]
		for x in M.HOEK:
			var t: int = [1, 2, 3, 5, 6, 4, 4, 4, 6, 3, 3, 3, 3, 4, 6][j]
			if j in [5, 6, 7]: t = 2 + (1 if j == 7 else 0) if posmod(x - 1, 6) < 4 else 7
			if Ruis.punt(floori((x + j * 7) / 12.0), y, 5) < 0.12: t += 1
			v.zet(x, y + o, R.NOOT, t)
	for x in M.HOEK: v.zet(x, M.LIJST[0] + 9 + o, R.KOPER, 2 + int(Ruis.punt(x / 5, 3, 2) < 0.3))

## Tussen en naast de loketten: houten stijlen met een smal paneel, met een koperen plaatje boven elk loket.
static func _onder(v: Vel, o: int) -> void:
	for y in range(M.LIJST[1], M.VLOER):
		for x in M.HOEK:
			var u := posmod(x - M.VAK0, M.VAK)
			var k := mini(u, M.VAK - 1 - u)                                          # afstand tot het midden van een stijl
			var t := 4
			if y == M.LIJST[1] or y == M.LIJST[1] + 1: t = 6
			elif k == 4: t = 6
			elif k == 3: t = 2 if u < 23 else 4
			elif k < 2 and y > M.LIJST[1] + 7 and y < M.RAAM[1] - 6: t = 5
			if Ruis.punt(x, floori(y / 9.0), 8) < 0.16: t += 1
			v.zet(x, y + o, R.NOOT, t)

## Wat je door de deur ziet: de straat in de zon, met een huis en een paal vol borden.
static func buiten(q: float, u: float) -> Color:
	var paal := absf(u - 0.36) < 0.035 and q > 140.0
	if q > 203.0: return Color("#FBE9CB") if fposmod(u * 5.0 + q * 0.14, 1.0) > 0.12 else Color("#E9CFB0")
	for b: Array in [[0.36, 148.0, 0.19, 9.0, 0], [0.36, 170.0, 0.16, 6.0, 1], [0.40, 185.0, 0.17, 5.0, 2]]:
		var d := Vector2((u - b[0]) / b[2], (q - b[1]) / b[3])
		if maxf(absf(d.x), absf(d.y)) < 1.0: return Color("#FFFBEF") if maxf(absf(d.x), absf(d.y)) < 0.72 else [Color("#C5555B"), Color("#47828D"), Color("#D4943F")][b[4]]
	if paal: return Color("#6E6A8C")
	if u > 0.56 and q > 128.0:                                                    # een huis aan de overkant
		if absf(fposmod((q - 128.0) / 25.0, 1.0) - 0.52) < 0.26 and absf(u - 0.82) < 0.10: return Color("#7FA6BC") if fposmod((q - 128.0) / 25.0, 1.0) > 0.34 else Color("#FFF8E6")
		return Color("#F0B79B") if fposmod(q, 5.0) > 1.0 else Color("#E2A48D")
	if q > 190.0: return Color("#BFD6A0")
	return [Color("#A3CDEE"), Color("#BADAF0"), Color("#D3E6EC"), Color("#EFEBDD")][clampi(int((q - 118.0) / 19.0), 0, 3)]

## De zijwand, met alles van de achterwand wat groter en schuin.
static func _zijwand(v: Vel, o: int) -> void:
	for x in range(M.HOEK, 270):
		var s := (x + 0.5 - M.VP.x) / (M.HOEK - M.VP.x)
		var voet := M.VP.y + (M.VLOER - M.VP.y) * s
		for y in range(-o, int(voet)):
			var q := M.VP.y + (y + 0.5 - M.VP.y) / s                                 # de rij op de achterwand waar dit bij hoort
			var u: float = (s - DEUR[0]) / (DEUR[1] - DEUR[0])
			var rij: Array = R.WAND
			var t := 4 + int(Ruis.punt(x, floori(q / 9.0), 13) < 0.03)
			var top: float = DEUR[2] + 9.0 * pow(absf(u * 2.0 - 1.0), 2.2)
			if u > 0.0 and u < 1.0 and q > top:
				v.kleur(x, y + o, buiten(q, u))
				continue
			if u > -0.16 and u < 1.16 and q > DEUR[2] - 7.0 + 9.0 * pow(absf(clampf(u, 0.0, 1.0) * 2.0 - 1.0), 2.2):      # de omlijsting
				rij = R.MARMER
				t = 1 if u <= 0.0 else 4 if u >= 1.0 else 3
				if absf(q - top) < 1.6 and u > 0.0 and u < 1.0: t = 5
			elif q > M.LIJST[0]:
				rij = R.NOOT
				t = 4
				if q < M.LIJST[1]: t = 3 if q < M.LIJST[0] + 3 else 6 if q < M.LIJST[0] + 5 else 4
				elif q > M.VLOER - 6: t = 6 if q < M.VLOER - 5 else 4
				if q > M.LIJST[0] + 9 and q < M.LIJST[0] + 10.3: rij = R.KOPER
			v.zet(x, y + o, rij, t)
	for y in range(-o, M.VLOER): v.tint(M.HOEK, y + o, 1); v.tint(M.HOEK - 1, y + o, 1)

## Grote tegels, licht en groen om en om, met een donker ruitje op elke hoek; langs de loketten een rand.
static func _vloer(v: Vel, o: int) -> void:
	for y in range(M.VLOER, 360):
		var s := y + 0.5 - M.VP.y
		for x in 270:
			if y < int(vloerrij(x)): continue
			var u := (x + 0.5 - M.VP.x) * 6.2 / s + 0.5
			var w := 2580.0 / s
			var iu := floori(u)
			var iw := floori(w)
			var du := u - iu
			var dw := w - iw
			var pu := 6.2 / s                                                       # zoveel tegel is een pixel opzij, en omlaag
			var pw := 2580.0 / (s * s)
			var rand := absf(du - roundf(du)) + absf(dw - roundf(dw))
			var licht_ := (iu + iw) % 2 == 0
			var rij: Array = R.TEGEL if licht_ else R.TEGELD
			var t: int = 1 + int(Ruis.heel(iu, iw, 7) % 7 == 0)
			if absf(Ruis.vlek(x * 0.9 + iu * 40.0, y * 1.9 + iw * 40.0, 11.0, 3) - 0.5) < 0.018: t += 1          # een dunne ader
			if w > 18.0:                                                            # de rand langs de loketten: donker, met een lichte streep
				rij = R.PETROL if w > 18.6 else R.TEGEL
				t = 4 if w > 18.6 else 1
				if w > 18.6 and absf(fposmod(u * 2.0, 1.0) - 0.5) + absf(w - 18.95) * 1.2 < 0.24: rij = R.TEGEL
			elif rand < 0.20:
				rij = R.PETROL
				t = 4
			elif du < pu or dw < pw: t += 1
			v.zet(x, y + o, rij, t)

## Onder en links van wat er staat is de vloer donkerder; vlak voor de balie spiegelt hij een beetje.
static func _schaduwen(v: Vel, o: int) -> void:
	for x in 270:
		var top := int(vloerrij(x))
		for y in range(top, top + 7): v.tint(x, y + o, 2 if y < top + 3 else 1)
	for q: Array in [[M.PLANT.x - 6, M.PLANT.y, 24, 6], [M.NUMMER.x - 5, M.NUMMER.y, 15, 4], [M.PRULLEN.x - 6, M.PRULLEN.y - 1, 16, 5]]:
		for y in range(q[1] - q[3], q[1] + q[3] + 1):
			for x in range(q[0] - q[2], q[0] + q[2] + 1):
				var af := Vector2((x + 0.5 - q[0]) / float(q[2]), (y + 0.5 - q[1]) / float(q[3])).length()
				if af < 1.0: v.tint(x, y + o, 1 if af > 0.74 else 2)
	for px: int in M.PAALTJES:
		for i in 26: for j in 2: v.tint(px - 3 - i, M.PAALRIJ + i / 5 + j + o, 1)
		for y in range(M.PAALRIJ - 2, M.PAALRIJ + 4): for x in range(px - 9, px + 7): if Vector2((x + 1.5 - px) / 8.0, (y + 0.5 - M.PAALRIJ) / 2.8).length() < 1.0: v.tint(x, y + o, 2)
