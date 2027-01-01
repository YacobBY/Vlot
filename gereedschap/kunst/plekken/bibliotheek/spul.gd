# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er los in de bibliotheek staat: de lessenaar met het grote boek, de luie stoel, de paddenstoellamp met de mot, de kat op haar stapel, het luik met de glijbaan, het bord, en de deur tussen de boeken.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func rustig(erbij := 0.0) -> Callable: return func(x: int, y: int) -> float: return clampf(Zaal.licht(x, y) * 0.6 + erbij, -0.5, 2.0)

# ------------------------------------------------------------------ de lessenaar en het boek

## De lessenaar groeit uit de vloer: een krom stammetje met wortels en twee takken die de plank vasthouden.
static func lessenaar(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.LESSENAAR)
	for q: Array in [[-13, 1], [-6, 3], [5, 3], [13, 0]]: v.slinger([[m.x, m.y - 9], [m.x + q[0] * 0.5, m.y - 3], [m.x + q[0], m.y + q[1] - 1]], 3.0, R.SCHORS, 3)
	var vezel := func(x: int, y: int) -> int: return (4 if x < m.x - 2 else 2) + int(Ruis.vlek(x * 1.6, y * 0.4, 2.4, 3) > 0.66)
	v.slinger([[m.x, m.y - 2], [m.x + 2, m.y - 10], [m.x - 1, m.y - 18], [m.x, m.y - 27]], 7.0, R.SCHORS, vezel)
	v.slinger([[m.x, m.y - 17], [m.x - 10, m.y - 23], [m.x - 17, m.y - 32]], 3.4, R.SCHORS, 4)
	v.slinger([[m.x, m.y - 16], [m.x + 10, m.y - 23], [m.x + 17, m.y - 32]], 3.4, R.SCHORS, 2)
	# de schuine plank
	v.vh([[m.x - 21, m.y - 45], [m.x + 21, m.y - 45], [m.x + 25, m.y - 25], [m.x - 25, m.y - 25]], R.SCHORS, func(x: int, y: int) -> int: return 3 + int(Ruis.punt(floori(x / 7.0), y, 2) < 0.2))
	v.blok(m.x - 26, m.y - 26, m.x + 26, m.y - 22, R.SCHORS, 2, {"rond": 1.5})
	Zaal.twijg(v, m.x + 22, m.y - 27, 1.0, 0.8, 2)
	Zaal.twijg(v, m.x - 23, m.y - 29, -1.0, 0.7, 2)
	v.omlijn(7)
	return v.plaat(M.LESSENAAR, Zaal.licht)

const KAFTEN := [[R.ROOD, R.GOUD], [R.BLAUW, R.PAPIER], [R.LILA, R.GOUD]]

## Het grote boek op de lessenaar. stand "dicht": een dikke rode kaft met een gouden boom. "open": uit de bladzijden klapt een boompje omhoog, met een raampje waar licht brandt.
static func boek1(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.LESSENAAR) + Vector2(0, -27)
	var stand: String = p.get("stand", "dicht")
	if stand == "dicht":
		v.vh([[m.x - 15, m.y - 18], [m.x + 15, m.y - 18], [m.x + 18, m.y - 1], [m.x - 18, m.y - 1]], R.ROOD, 3)
		v.blok(m.x - 18, m.y - 2, m.x + 18, m.y + 2, R.PAPIER, func(_x: int, y: int) -> int: return 2 + (y % 2) * 2, {"kant": false})
		v.blok(m.x - 19, m.y + 1, m.x + 19, m.y + 3, R.ROOD, 5, {"kant": false, "lijn": false})
		for q: Array in [[-15, -18, 1, 1], [14, -18, -1, 1], [-17, -2, 1, -1], [16, -2, -1, -1]]:
			for i in 5: for j in 5 - i: v.zet(int(m.x) + q[0] + i * q[2], int(m.y) + q[1] + j * q[3], R.GOUD, 2 + int(i + j == 4) * 2)
		for q: Array in [[0, -12, 4.6, 3.4], [-3, -9.5, 3.4, 2.4], [3, -9.5, 3.4, 2.4]]: v.ov(m.x + q[0], m.y + q[1], q[2], q[3], R.GOUD, 2, {"kant": false, "lijn": false})
		v.blok(m.x - 1, m.y - 9, m.x + 1, m.y - 4, R.GOUD, 2, {"kant": false, "lijn": false})
		v.blok(m.x + 4, m.y + 2, m.x + 7, m.y + 9, R.PETROL, 2, {"kant": false})                # het leeslint
		v.omlijn(7)
		return v.plaat(M.LESSENAAR, rustig(-0.3))
	if stand == "kier":
		v.vh([[m.x - 15, m.y - 18], [m.x + 15, m.y - 18], [m.x + 18, m.y - 1], [m.x - 18, m.y - 1]], R.PAPIER, 1)
		v.vh([[m.x - 16, m.y - 18], [m.x + 15, m.y - 30], [m.x + 18, m.y - 16], [m.x - 18, m.y - 1]], R.ROOD, 4)
		for i in 5: v.kleur(int(m.x) + 4 + i * 2, int(m.y) - 8 + i % 2, Color("#FFF3C0"))
		v.omlijn(7)
		return v.plaat(M.LESSENAAR, rustig(-0.3))
	v.vh([[m.x - 24, m.y - 17], [m.x + 24, m.y - 17], [m.x + 28, m.y + 1], [m.x - 28, m.y + 1]], R.ROOD, 4)
	for k: int in [-1, 1]:
		v.vh([[m.x, m.y - 16], [m.x + k * 8, m.y - 19], [m.x + k * 22, m.y - 18], [m.x + k * 26, m.y - 2], [m.x + k * 9, m.y - 3], [m.x, m.y]], R.PAPIER, 1 if k > 0 else 2, {"kant": false})
		for i in 3: for x in range(12 + i, 23 + i): if x < 21 + i - (i * 5 + int(k > 0)) % 4: v.zet(int(m.x) + k * x - int(k < 0), int(m.y) - 14 + i * 4, R.PAPIER, 5)
	# het boompje dat omhoog klapt: platte lagen van papier
	v.vh([[m.x - 9, m.y - 4], [m.x + 9, m.y - 4], [m.x + 5, m.y - 9], [m.x + 4, m.y - 20], [m.x - 4, m.y - 20], [m.x - 5, m.y - 9]], R.SCHORS, func(x: int, _y: int) -> int: return 2 if x > m.x else 3)
	for q: Array in [[-10, -27, 9.0, 8.0, 4], [11, -28, 9.0, 8.0, 3], [0, -34, 11.0, 9.5, 2], [-4, -24, 8.0, 6.0, 3], [6, -23, 7.0, 5.5, 3]]: v.ov(m.x + q[0], m.y + q[1], q[2], q[3], R.BLAD, q[4], {})
	for i in 16:
		var q := Vector2(m.x - 17 + 34 * Ruis.punt(i, 1, 5), m.y - 42 + 24 * Ruis.punt(i, 2, 5))
		if v.vol(int(q.x), int(q.y)): v.tint(int(q.x), int(q.y), -1); v.tint(int(q.x) + 1, int(q.y), -1)
	v.blok(m.x - 2.5, m.y - 18, m.x + 2.5, m.y - 11, R.NOOT, 5, {"rond": 2.0, "kant": false})
	v.blok(m.x - 1.5, m.y - 17, m.x + 1.5, m.y - 11, R.GOUD, 1, {"rond": 1.0, "kant": false, "lijn": false})
	for q: Array in [[-9, -29], [9, -30], [1, -38]]: for i in 2: for j in 2: v.kleur(int(m.x) + q[0] + i, int(m.y) + q[1] + j, Color("#FFEBAA"))
	v.omlijn(7)
	for q: Array in [[-22, -30], [23, -36], [-15, -46], [18, -47], [-27, -20], [28, -22], [2, -50]]:            # glinsters eromheen
		v.kleur(int(m.x) + q[0], int(m.y) + q[1], Color("#FFF6CC"))
		if q[0] % 2 == 0: for d: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]: v.kleur(int(m.x) + q[0] + d.x, int(m.y) + q[1] + d.y, Color("#FFE49A"))
	return v.plaat(M.LESSENAAR, rustig(-0.5))

## Een gewoon boek. nr 1 ligt op de stoel, nr 2 boven aan de glijbaan. stand "dicht" of "open".
static func boek(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var nr: int = p.get("nr", 1)
	var k: Array = KAFTEN[nr]
	var voet: Vector2i = [Vector2i.ZERO, Vector2i(M.STOEL.x - 2, M.STOEL.y - 24), Vector2i(161, 161)][nr]
	var m := Vector2(voet)
	if p.get("stand", "dicht") == "dicht":
		var s := 0.0 if nr == 1 else 3.4
		v.vh([[m.x - 10, m.y - 8 - s], [m.x + 8, m.y - 8], [m.x + 11, m.y - 2 + s], [m.x - 11, m.y - 2 - s]], k[0], 3)
		v.vh([[m.x - 11, m.y - 2 - s], [m.x + 11, m.y - 2 + s], [m.x + 11, m.y + s], [m.x - 11, m.y - s]], R.PAPIER, 2, {"kant": false})
		v.st([[m.x - 11, m.y + 1 - s], [m.x + 11, m.y + 1 + s]], 1.6, k[0], 5, {"kant": false, "lijn": false})
		v.vh([[m.x - 5, m.y - 6.4 - s * 0.6], [m.x + 4, m.y - 6.4], [m.x + 5, m.y - 3.4 + s * 0.4], [m.x - 5, m.y - 3.4 - s * 0.4]], k[1], 2, {"kant": false, "lijn": false})
	else:
		v.vh([[m.x - 15, m.y - 11], [m.x + 15, m.y - 11], [m.x + 17, m.y], [m.x - 17, m.y]], k[0], 4)
		for s: int in [-1, 1]:
			v.vh([[m.x, m.y - 9], [m.x + s * 6, m.y - 12], [m.x + s * 14, m.y - 11], [m.x + s * 16, m.y - 2], [m.x + s * 7, m.y - 3], [m.x, m.y - 1]], R.PAPIER, 1 if s > 0 else 2, {"kant": false})
			for i in 3: for x in range(5, 12): if x < 12 - (i + int(s > 0)) % 3: v.zet(int(m.x) + s * x - int(s < 0), int(m.y) - 9 + i * 2, R.PAPIER, 5)
	v.omlijn(7)
	return v.plaat(voet, rustig(-0.2))

# ------------------------------------------------------------------ zitten en lezen

## De luie stoel: groen fluweel, oren, dikke armen, een lapjesdeken over de ene en een kussen.
static func stoel(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.STOEL)
	for x: float in [-26, 22]: v.blok(m.x + x, m.y - 6, m.x + x + 5, m.y + 1, R.NOOT, 4)
	# de rug, met oren
	v.vh([[m.x - 25, m.y - 20], [m.x - 29, m.y - 44], [m.x - 26, m.y - 58], [m.x - 17, m.y - 67], [m.x, m.y - 71], [m.x + 17, m.y - 67], [m.x + 26, m.y - 58], [m.x + 29, m.y - 44], [m.x + 25, m.y - 20]], R.PETROL, func(x: int, y: int) -> int:
		return 4 + int(Ruis.vlek(x, y, 6.0, 4) > 0.68) - int(Ruis.vlek(x, y, 6.0, 4) < 0.2))
	v.blok(m.x - 19, m.y - 62, m.x + 19, m.y - 22, R.PETROL, 3, {"rond": 12.0})
	for q: Array in [[-9, -52], [9, -52], [0, -43], [-9, -34], [9, -34]]:                                          # de knopen
		v.ov(m.x + q[0], m.y + q[1], 1.5, 1.5, R.GOUD, 3, {"kant": false})
		for s: int in [-1, 1]: for i in range(2, 6): v.tint(int(m.x) + q[0] + s * i, int(m.y) + q[1] + i - 1, 1)
	# de zitting
	v.blok(m.x - 20, m.y - 27, m.x + 20, m.y - 15, R.PETROL, 2, {"rond": 5.0})
	v.blok(m.x - 21, m.y - 17, m.x + 21, m.y - 4, R.PETROL, 4, {"rond": 2.0})
	for x in range(int(m.x) - 19, int(m.x) + 19, 3): v.zet(x, int(m.y) - 5, R.GOUD, 3); v.zet(x, int(m.y) - 4, R.GOUD, 5)
	# de armen
	for s: float in [-1.0, 1.0]:
		v.blok(m.x + s * 26 - 7, m.y - 33, m.x + s * 26 + 7, m.y - 4, R.PETROL, 4 if s < 0 else 3, {"rond": 4.0})
		v.ov(m.x + s * 26, m.y - 32, 8.0, 6.6, R.PETROL, 3 if s < 0 else 2, {"bol": true})
		v.ov(m.x + s * 26, m.y - 32, 2.6, 2.2, R.PETROL, 5, {"kant": false, "lijn": false})
	# het kussen
	v.vh([[m.x + 1, m.y - 43], [m.x + 17, m.y - 46], [m.x + 19, m.y - 28], [m.x + 3, m.y - 26]], R.GOUD, func(x: int, y: int) -> int: return 3 + int(posmod(x + y, 6) < 2), {})
	# de lapjesdeken over de linker arm
	var lap := [R.ROOD, R.PAPIER, R.BLAUW, R.GOUD, R.GROEN, R.LILA]
	v.vh([[m.x - 35, m.y - 36], [m.x - 19, m.y - 38], [m.x - 18, m.y - 16], [m.x - 20, m.y - 13], [m.x - 36, m.y - 11]], R.PAPIER, 3)
	for y in range(int(m.y) - 37, int(m.y) - 12): for x in range(int(m.x) - 35, int(m.x) - 18):
		if not v.vol(x, y) or x < m.x - 34.0 and y > m.y - 13: continue
		var i := floori((x - m.x + 36) / 5.7)
		var j := floori((y - m.y + 38 - i * 0.6) / 6.4)
		var rand := posmod(int(y - m.y + 38 - i * 0.6), 6) == 0
		if Vector2(x - m.x + 27, y - m.y + 25).length() < 30.0 and x >= int(m.x) - 35: v.zet(x, y, lap[(i + j * 2 + 6) % 6], 3 + int(rand) + int(x < m.x - 33))
	for x in range(int(m.x) - 35, int(m.x) - 19, 2): v.zet(x, int(m.y) - 11, R.PAPIER, 4)
	v.omlijn(7)
	return v.plaat(M.STOEL, func(x: int, y: int) -> float: return Zaal.licht(x, y) * 0.8 - 0.2)

## Een afgezaagde stronk als tafeltje, met een kopje thee.
static func stronk(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.STRONK)
	v.vh([[m.x - 14, m.y + 1], [m.x - 11, m.y - 6], [m.x - 11, m.y - 17], [m.x + 11, m.y - 17], [m.x + 11, m.y - 6], [m.x + 15, m.y], [m.x + 5, m.y + 2], [m.x, m.y], [m.x - 6, m.y + 2]], R.SCHORS, func(x: int, y: int) -> int:
		return (5 if x < m.x - 5 else 3 if x > m.x + 4 else 4) + int(Ruis.vlek(x * 1.7, y * 0.4, 2.4, 9) > 0.64))
	v.ov(m.x, m.y - 18, 12.5, 4.6, R.RING, 1, {})
	v.ov(m.x - 1, m.y - 18, 8.0, 2.7, R.RING, 3, {"kant": false, "lijn": false})
	v.ov(m.x - 1, m.y - 18, 6.8, 2.0, R.RING, 1, {"kant": false, "lijn": false})
	v.blok(m.x + 3, m.y - 23, m.x + 9, m.y - 17, R.PAPIER, 1, {"rond": 1.4})
	v.ov(m.x + 10, m.y - 20, 1.8, 1.8, R.PAPIER, 3, {"kant": false})
	v.omlijn(7)
	return v.plaat(M.STRONK, Zaal.licht)

## De lamp is een paddenstoel die op de stronk groeit. stand "uit" of "aan".
static func lampje(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.STRONK) + Vector2(-4, -18)
	var aan: bool = p.get("stand", "uit") == "aan"
	v.vh([[m.x - 3, m.y], [m.x - 2, m.y - 12], [m.x + 2, m.y - 12], [m.x + 3.4, m.y]], R.BERK, 2 if not aan else 1)
	if aan: v._vorm(Rect2(m.x - 13, m.y - 27, 26, 18), func(q: Vector2) -> bool: return q.y < m.y - 10 and Vector2((q.x - m.x) / 13.0, (q.y - m.y + 11) / 15.0).length() < 1.0, R.GOUD, 1, {"bol": true})
	else: v._vorm(Rect2(m.x - 13, m.y - 27, 26, 18), func(q: Vector2) -> bool: return q.y < m.y - 10 and Vector2((q.x - m.x) / 13.0, (q.y - m.y + 11) / 15.0).length() < 1.0, R.ROOD, 3, {"bol": true})
	for q: Array in [[-7, -16, 1.8], [1, -22, 2.2], [7, -15, 1.7], [-1, -14, 1.4]]: v.ov(m.x + q[0], m.y + q[1], q[2], q[2] * 0.9, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.blok(m.x - 11, m.y - 11, m.x + 11, m.y - 9, R.PAPIER, 4 if not aan else 0, {"kant": false, "lijn": false, "rond": 1.0})
	v.omlijn(7 if not aan else 5)
	if aan:                                                                                                      # een zachte krans van stippen
		for y in range(-44, 14): for x in range(-34, 35):
			var af := Vector2(x, (y + 15) * 1.1).length()
			if af > 17.0 and af < 33.0 and not v.vol(int(m.x) + x, int(m.y) + y) and (posmod(x, 4) + posmod(y, 4) * 2) % 8 == (0 if af < 25.0 else 9): v.kleur(int(m.x) + x, int(m.y) + y, Color("#FFE9A6"))
			if af > 15.0 and af < 22.0 and not v.vol(int(m.x) + x, int(m.y) + y) and posmod(x + y, 2) == 0 and posmod(x - y, 4) == 0: v.kleur(int(m.x) + x, int(m.y) + y, Color("#FFF1C4"))
	return v.plaat(M.STRONK, rustig(-0.4) if aan else Zaal.licht)

## De mot, die om de lamp fladdert: vier beeldjes.
static func mot(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var v := Vel.new()
	var m: Vector2 = Vector2(198, 231) + ([Vector2(0, 0), Vector2(3, -4), Vector2(6, -1), Vector2(3, 3)][k] as Vector2)
	var w: float = [7.0, 4.6, 2.4, 4.6][k]
	for s: float in [-1.0, 1.0]:
		v.vh([[m.x, m.y], [m.x + s * w, m.y - 6], [m.x + s * (w + 1.0), m.y - 1], [m.x + s * 2, m.y + 1]], R.BERK, 1 if s > 0 else 2)
		v.vh([[m.x, m.y], [m.x + s * (w * 0.8), m.y + 1], [m.x + s * w * 0.6, m.y + 5], [m.x, m.y + 3]], R.KAFT, 2)
		if w > 3.0: v.zet(int(m.x + s * w * 0.66), int(m.y) - 3, R.LILA, 4)
	v.blok(m.x - 1, m.y - 2, m.x + 1, m.y + 4, R.NOOT, 3, {"kant": false, "lijn": false})
	v.zet(int(m.x) - 2, int(m.y) - 4, R.NOOT, 5)
	v.zet(int(m.x) + 1, int(m.y) - 4, R.NOOT, 5)
	v.omlijn(6)
	return v.plaat(M.STRONK, func(_x: int, _y: int) -> float: return 0.3)

# ------------------------------------------------------------------ de kat

## De kat slaapt op een stapel boeken. beeld 0 en 1: ze ademt. "oog": ze kijkt met een oog, "gaap": ze gaapt.
static func kat(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var m := Vector2(M.KAT)
	var stand: String = p.get("stand", "0")
	# de stapel: vijf dikke boeken, niet helemaal recht
	var y := m.y
	for q: Array in [[-25, 27, 8, R.PETROL, 4], [-23, 24, 7, R.KAFT, 3], [-26, 21, 8, R.ROOD, 4], [-20, 25, 6, R.BLAUW, 4], [-23, 22, 7, R.GOUD, 4]]:
		v.blok(m.x + q[0], y - q[2], m.x + q[1], y, q[3], q[4], {"rond": 1.6})
		v.blok(m.x + q[0] + 5, y - q[2] + 2, m.x + q[1] + 0.5, y - 1.6, R.PAPIER, func(_x: int, yy: int) -> int: return 2 + yy % 2, {"kant": false, "lijn": false})
		for x: float in [q[0] + 1.0]: v.blok(m.x + x + 1, y - q[2] + 1, m.x + x + 2.4, y - 1, R.GOUD if q[3] != R.GOUD else R.ROOD, 3, {"kant": false, "lijn": false})
		y -= q[2]
	var a := 1.0 if stand == "1" else 0.0
	# het lijf: een bol, met strepen
	var streep := func(t: int) -> Callable: return func(x: int, yy: int) -> int: return t + (2 if posmod(floori(x + 2.4 * sin(yy * 0.5)), 8) < 2 and yy < y - 8 else 0)
	v.ov(m.x + 1, y - 9 - a * 0.5, 22.0, 11.5 + a, R.GINGER, 2, {"bol": true})
	for i in 5:
		var x0 := m.x - 6 + i * 6.0
		v.slinger([[x0, y - 20 - a + absf(i - 2) * 1.3], [x0 + 2.4, y - 14], [x0 + 1.4, y - 9]], 2.2, R.GINGER, 4, {"op": true, "kant": false})
	# de staart om haar heen
	v.slinger([[m.x + 21, y - 8], [m.x + 20, y - 2], [m.x + 8, y - 1], [m.x - 4, y - 2]], 6.0, R.GINGER, 2)
	for x: float in [12.0, 4.0, 18.0]: v.blok(m.x + x, y - 5, m.x + x + 2, y + 2, R.GINGER, 4, {"op": true, "kant": false, "lijn": false})
	v.ov(m.x - 4, y - 2.4, 3.2, 2.8, R.PAPIER, 1, {})
	# de kop
	var k := Vector2(m.x - 13, y - 9)
	if stand == "gaap": k.y -= 4.0
	for s: float in [-1.0, 1.0]:
		v.vh([[k.x + s * 2, k.y - 7], [k.x + s * 9, k.y - 14], [k.x + s * 10, k.y - 3]], R.GINGER, 3)
		v.vh([[k.x + s * 4.6, k.y - 7], [k.x + s * 8, k.y - 11], [k.x + s * 8.6, k.y - 5]], R.ROZE, 3, {"kant": false, "lijn": false})
	v.ov(k.x, k.y, 11.0, 8.6, R.GINGER, 2, {"bol": true})
	for x: float in [-3.0, 0.0, 3.0]: v.st([[k.x + x, k.y - 8], [k.x + x * 0.8, k.y - 4.6]], 1.3, R.GINGER, 4, {"kant": false, "lijn": false, "op": true})
	v.ov(k.x - 3, k.y + 3.4, 3.8, 3.0, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.ov(k.x + 3, k.y + 3.4, 3.8, 3.0, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.blok(k.x - 1.4, k.y + 0.6, k.x + 1.4, k.y + 2.4, R.ROZE, 4, {"kant": false, "lijn": false})
	var donker := Color("#5B3B44")
	for s: int in [-1, 1]:
		var ox := int(k.x) + (s * 5 if s > 0 else s * 6)
		if stand == "oog" and s > 0:
			v.ov(ox + 1.0, k.y - 0.6, 2.4, 2.2, R.GROEN, 1, {"kant": false, "lijn": false})
			v.kleur(ox, int(k.y) - 1, donker); v.kleur(ox, int(k.y), donker); v.kleur(ox + 1, int(k.y) - 1, donker); v.kleur(ox + 1, int(k.y), donker)
		else: for d: Vector2i in [Vector2i(-1, -1), Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, -1)]: v.kleur(ox + d.x, int(k.y) + d.y, donker)
	if stand == "gaap":
		v.ov(k.x, k.y + 5.6, 3.6, 3.6, R.ROOD, 6, {"kant": false, "lijn": false})
		v.ov(k.x, k.y + 7.2, 2.4, 1.7, R.ROZE, 2, {"kant": false, "lijn": false})
	else: for d: Vector2i in [Vector2i(-2, 4), Vector2i(-1, 5), Vector2i(0, 4), Vector2i(1, 5), Vector2i(2, 4)]: v.kleur(int(k.x) + d.x, int(k.y) + d.y, donker)
	v.omlijn(7)
	return v.plaat(M.KAT, func(x: int, yy: int) -> float: return minf(1.6, Zaal.licht(x, yy)))

# ------------------------------------------------------------------ luik, bord en de deur tussen de boeken

## Het luik boven de stoel, waar de boeken naar buiten glijden. stand "dicht" of "open" (je ziet de blaadjes en de lucht).
static func luik(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var q: Array = M.LUIK
	var open: bool = p.get("stand", "dicht") == "open"
	v.blok(q[0] - 4, q[1] - 4, q[2] + 4, q[3] + 4, R.SCHORS, func(x: int, y: int) -> int: return 2 + int(Ruis.vlek(x * 1.3, y * 0.6, 3.0, 2) > 0.62), {"rond": 7.0})
	if open:
		for y in range(q[1], q[3]): for x in range(q[0], q[2]):
			var d := Vector2(maxf(0.0, absf(x + 0.5 - (q[0] + q[2]) / 2.0) - 13.0), maxf(0.0, absf(y + 0.5 - (q[1] + q[3]) / 2.0) - 14.5))
			if d.length() > 5.0: continue
			var l := Ruis.wolk(x * 1.3, y * 1.3, 7.0, 31)
			var k := Color("#C9E8F3") if y < q[1] + 14 else Color("#E4F2E6") if y < q[1] + 24 else Color("#FBF3D2")
			if l > 0.53 or x > q[2] - 8 and l > 0.34: k = Color("#A8D384") if l > 0.60 else Color("#CBE59B")
			if x < q[0] + 2 or y < q[1] + 2: k = Color("#9A7B66")
			v.kleur(x, y, k)
		v.vh([[q[0] - 2, q[3] - 9], [q[0] + 10, q[3] - 4], [q[0] + 14, q[3] + 1], [q[0] - 3, q[3] + 1]], R.SCHORS, 1)            # het eind van de glijbaan
		# het luik hangt open, omhoog geklapt
		v.vh([[q[0] - 1, q[1] - 2], [q[2] + 1, q[1] - 2], [q[2] + 6, q[1] - 17], [q[0] - 6, q[1] - 17]], R.GROEN, func(x: int, _y: int) -> int: return 5 if posmod(x - q[0], 9) else 7)
		v.st([[q[2] + 4, q[1] - 14], [q[2] + 3, q[1] + 8]], 1.2, R.IJZER, 3, {"kant": false})
	else:
		v.blok(q[0], q[1], q[2], q[3], R.GROEN, func(x: int, _y: int) -> int: return 4 if posmod(x - q[0], 9) else 6, {"rond": 5.0})
		for y: int in [q[1] + 7, q[3] - 10]: v.blok(q[0] + 1, y, q[2] - 1, y + 3, R.GROEN, 3, {"lijn": true})
		v.ov((q[0] + q[2]) / 2.0, q[3] - 15.0, 3.6, 3.6, R.GOUD, 2, {})
		v.ov((q[0] + q[2]) / 2.0, q[3] - 15.0, 1.8, 1.8, R.GROEN, 6, {"kant": false, "lijn": false})
	for x: int in [q[0] + 5, q[2] - 9]: v.blok(x, q[1] - 3, x + 4, q[1] + 1, R.IJZER, 4)
	v.omlijn(7)
	return v.plaat(Vector2i(223, 190), (func(x: int, y: int) -> float: return minf(1.5, Zaal.licht(x, y))))

## Het lege bord: een plak berkenhout met de bast er nog om, aan twee touwen aan de gaanderij.
static func bord(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var q: Array = M.BORD
	for x: int in [q[0] + 14, q[2] - 14]:
		v.st([[x, 74], [x, q[1]]], 1.8, R.KAFT, func(_x: int, y: int) -> int: return 3 + int(y % 3 == 0) * 2, {"kant": false})
	var vorm := func(g: float) -> Callable: return func(p: Vector2) -> bool:
		var r := 1.1 * sin(p.x * 0.06) + 0.5 * sin(p.x * 0.17 + 1.0)
		if p.y < q[1] - g + r or p.y > q[3] + g + 1.1 * sin(p.x * 0.07 + 2.0): return false
		var k := 1.0 * sin(p.y * 0.14)
		return p.x > q[0] - g + k and p.x < q[2] + g + k
	v._vorm(Rect2(q[0] - 6, q[1] - 6, q[2] - q[0] + 12, q[3] - q[1] + 12), vorm.call(4.0), R.SCHORS, func(x: int, y: int) -> int: return 2 + int(Ruis.vlek(x * 0.5, y * 1.3, 3.0, 6) > 0.62), {})
	v._vorm(Rect2(q[0] - 3, q[1] - 3, q[2] - q[0] + 6, q[3] - q[1] + 6), vorm.call(1.4), R.SCHORS, 5, {"kant": false, "lijn": false})
	v._vorm(Rect2(q[0] - 2, q[1] - 2, q[2] - q[0] + 4, q[3] - q[1] + 4), vorm.call(0.4), R.PAPIER, 1, {"kant": false, "lijn": false})
	for i in 3:                                                                                                  # een paar heel lichte nerven, alleen langs de rand
		var y := [q[1] + 3, q[3] - 4, q[3] - 2][i] as int
		for x in range(q[0] + 3 + i * 9, q[2] - 6 - i * 13): if Ruis.punt(floori(x / 6.0), i, 4) < 0.7: v.tint(x, y, 1)
	for x: int in [q[0] + 14, q[2] - 14]: v.ov(x, q[1] + 3, 1.6, 1.6, R.NOOT, 5, {"kant": false, "lijn": false})
	v.omlijn(7)
	return v.plaat(Vector2i(143, 134), func(_x: int, _y: int) -> float: return 0.6)

## Onder in de kast: een rij groene boeken die een deur is. stand "dicht", "kier" (er kijkt iemand), "open": een kamertje met een lampje, waar een muis zit te lezen.
static func geheim(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var q: Array = M.GEHEIM
	var stand: String = p.get("stand", "dicht")
	var voet := func(x: int) -> int: return roundi(Zaal.plankrij(x, 0))
	var boeken := func(x0: int, x1: int, smal: float) -> void:
		var x := x0
		var i := 0
		while x < x1:
			var w := maxi(2, roundi((5 + Ruis.heel(i, 2, 8) % 2) * smal))
			var onder: int = voet.call(x + w / 2)
			var top: int = onder - 18 + Ruis.heel(i, 3, 8) % 3
			v.blok(x, top, mini(x1, x + w), onder, R.GROEN, 4 + i % 2, {})
			v.blok(x, top + 3, mini(x1, x + w), top + 5, R.GOUD, 3, {"kant": false, "lijn": false})
			v.blok(x, onder - 5, mini(x1, x + w), onder - 4, R.GOUD, 4, {"kant": false, "lijn": false})
			x += w
			i += 1
	for x in range(q[0], q[2]):
		var onder: int = voet.call(x)
		for y in range(onder - 20, onder):
			if stand == "dicht": v.zet(x, y, R.PRUIM, 8)
			elif stand == "kier": v.zet(x, y, R.GOUD, 5)
			else: v.zet(x, y, R.GOUD, 2 if Vector2(x - q[0] - 21, y - onder + 13).length() < 8.0 else 4)
	var laag: int = voet.call(q[0] + 20)
	if stand == "dicht": boeken.call(q[0], q[2], 1.0)
	elif stand == "kier":
		for s: int in [0, 7]:
			v.ov(q[2] - 12.5 + s, laag - 8.5, 2.5, 2.8, R.PAPIER, 0, {"kant": false, "lijn": false})
			for j in 2: v.kleur(q[2] - 13 + s, laag - 9 + j, Color("#4A3F47"))
		boeken.call(q[0], q[2] - 17, 0.8)
	else:
		for x in range(q[0], q[2]): for j in 2: v.zet(x, int(voet.call(x)) - 1 - j, R.SCHORS, 3 + j)
		v.st([[q[0] + 21, laag - 20], [q[0] + 21, laag - 16]], 1.0, R.NOOT, 5, {"kant": false, "lijn": false})
		v.vh([[q[0] + 17, laag - 14], [q[0] + 25, laag - 14], [q[0] + 23, laag - 17], [q[0] + 19, laag - 17]], R.ROOD, 3, {"kant": false})
		var m := Vector2(q[0] + 19, laag - 1)
		v.ov(m.x, m.y - 3, 4.4, 4.0, R.BERK, 3, {})
		for s: float in [-1.0, 1.0]: v.ov(m.x + s * 4, m.y - 11, 2.7, 2.7, R.BERK, 4, {}); v.ov(m.x + s * 4, m.y - 11, 1.4, 1.4, R.ROZE, 2, {"kant": false, "lijn": false})
		v.ov(m.x, m.y - 8.0, 4.6, 3.6, R.BERK, 2, {})
		for s: int in [-3, 2]: v.kleur(int(m.x) + s, int(m.y) - 9, Color("#4A3F47"))
		v.kleur(int(m.x), int(m.y) - 7, Color("#D08C97"))
		v.vh([[m.x - 6, m.y - 5], [m.x, m.y - 4], [m.x + 6, m.y - 5], [m.x + 5, m.y], [m.x, m.y + 1], [m.x - 5, m.y]], R.ROOD, 3)
		boeken.call(q[0], q[0] + 9, 0.5)
	return v.plaat(Vector2i(182, 225), func(_x: int, _y: int) -> float: return 1.5 if stand == "dicht" else 0.3)

# ------------------------------------------------------------------ stof in het licht

static func stof(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 262, false, Image.FORMAT_RGBA8)
	for i in 34:
		var x := 92.0 + Ruis.punt(i, 1, 9) * 130.0
		var y := 40.0 + Ruis.punt(i, 2, 9) * 196.0
		var fase := posmod(k + i * 3, 6)
		if fase > 4: continue
		var f := (k + i * 3) / 6.0 * TAU
		var q := Vector2i(int(x + 2.6 * sin(f)), int(y + fase))
		if Zaal.baan(q.x, q.y) > 0.5: img.set_pixel(q.x, q.y, Color(Color("#FFF8DC"), 0.9 if fase in [1, 2] else 0.55))
	var r := img.get_used_rect()
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)
