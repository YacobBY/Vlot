# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in de hal hangt en staat: het grote bord, de klok, de bel, de stempel, de koperen paaltjes met hun koord, de plant, het bordje met het nummer en de prullenbak.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const M := preload("maten.gd")
const Zaal := preload("zaal.gd")
const Ruis := preload("res://kern/ruis.gd")
const Art := preload("res://kern/art.gd")

# ------------------------------------------------------------------ aan de wand

## Het enorme bord: leeg en licht, in een zware lijst met koperen hoeken. Het licht is er overal gelijk, zodat een zin er rustig op staat.
static func bord(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.BORD
	v.blok(q[0] - 7, q[1] - 7, q[2] + 7, q[3] + 7, R.NOOT, 3, {"rond": 2.0})
	v.blok(q[0] - 5, q[1] - 5, q[2] + 5, q[3] + 5, R.NOOT, func(x: int, y: int) -> int: return 4 + int(Ruis.punt(floori((x + y * 9) / 14.0), y, 4) < 0.25), {"lijn": false})
	v.blok(q[0] - 2, q[1] - 2, q[2] + 2, q[3] + 2, R.KOPER, 3, {"lijn": true})
	v.blok(q[0], q[1], q[2], q[3], R.PAPIER, 1, {"kant": false, "lijn": true})
	for x in range(q[0], q[2]): v.tint(x, q[1], 2); v.tint(x, q[1] + 1, 1)           # de schaduw van de lijst
	for y in range(q[1] + 2, q[3]): v.tint(q[2] - 1, y, 1)
	for s: Array in [[q[0] - 7, q[1] - 7, 1, 1], [q[2] + 6, q[1] - 7, -1, 1], [q[0] - 7, q[3] + 6, 1, -1], [q[2] + 6, q[3] + 6, -1, -1]]:      # koperen hoeken
		for i in 11: for j in 11:
			if i + j < 11 and (i < 5 or j < 5) and i + j > 0: v.zet(s[0] + i * s[2], s[1] + j * s[3], R.KOPER, 5 if i + j == 10 or i == 4 and j > 4 or j == 4 and i > 4 else 2)
		v.zet(s[0] + 2 * s[2], s[1] + 2 * s[3], R.KOPER, 5)
	v.omlijn(6)
	return v.plaat(Vector2i(118, 116), func(_x: int, _y: int) -> float: return 0.7)

## De klok, als kroon op het bord. beeld 0 tot 7: de grote wijzer gaat vijf tikken vooruit, en dan netjes weer terug naar waar hij hoort.
const TIKKEN := [0, 1, 2, 3, 2, 1, 0, -1]
static func klok(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.KLOK)
	var r: float = M.KLOK_R
	# twee krullen van notenhout, die op het bord staan
	for kant: float in [-1.0, 1.0]:
		v.vh([[m.x, m.y - 6], [m.x + kant * 15, m.y - 2], [m.x + kant * 21, m.y + 6], [m.x + kant * 31, m.y + 9], [m.x + kant * 38, m.y + 13], [m.x, m.y + 13]], R.NOOT, 3)
		v.ov(m.x + kant * 25, m.y + 7, 4.4, 4.4, R.NOOT, 2, {"bol": true})
		v.ov(m.x + kant * 25, m.y + 7, 1.6, 1.6, R.KOPER, 2, {"kant": false})
	v.ov(m.x, m.y, r + 3.0, r + 3.0, R.NOOT, 3)
	v.ov(m.x, m.y, r + 1.0, r + 1.0, R.KOPER, 2)
	v.ov(m.x, m.y, r - 1.6, r - 1.6, R.PAPIER, 1, {"kant": false})
	v.ov(m.x, m.y - r - 5, 2.6, 2.6, R.KOPER, 2, {"bol": true})
	for i in 12:
		var d := Vector2.UP.rotated(TAU * i / 12.0)
		for k in 2 if i % 3 == 0 else 1: v.zet(floori(m.x + d.x * (r - 3.2 - k)), floori(m.y + d.y * (r - 3.2 - k)), R.NOOT, 5)
	var tik: int = TIKKEN[posmod(int(p.get("beeld", 0)), 8)]
	var groot := Vector2.UP.rotated(TAU * (50 + tik * 1.5) / 60.0) * (r - 4.6)
	var klein := Vector2.UP.rotated(TAU * 9.83 / 12.0) * (r - 7.0)
	klein = Vector2.UP.rotated(TAU * 3.0 / 12.0) * (r - 7.4)
	v.st([[m.x, m.y], [m.x + klein.x, m.y + klein.y]], 2.0, R.NOOT, 6, {"kant": false, "lijn": false})
	v.st([[m.x, m.y], [m.x + groot.x, m.y + groot.y]], 1.5, R.NOOT, 6, {"kant": false, "lijn": false})
	v.ov(m.x, m.y, 1.6, 1.6, R.ROOD, 4, {"kant": false, "lijn": false})
	v.omlijn(6)
	return v.plaat(M.KLOK, func(_x: int, _y: int) -> float: return 0.7)

# ------------------------------------------------------------------ op het blad

## Een koperen bel. stand: "" of "tik" (de knop ingedrukt, met twee streepjes geluid).
static func bel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.BEL)
	var tik: bool = p.get("stand", "") == "tik"
	v.blok(m.x - 9, m.y - 3, m.x + 9, m.y, R.NOOT, 4, {"rond": 1.0})
	v._vorm(Rect2(m.x - 8, m.y - 13, 16, 20), func(q: Vector2) -> bool: return q.y < m.y - 2.6 and ((q - Vector2(m.x, m.y - 3)) / Vector2(8.0, 9.4)).length() < 1.0, R.GOUD, 2, {"bol": true})
	for x in range(int(m.x) - 8, int(m.x) + 8): v.zet(x, int(m.y) - 4, R.GOUD, 5)
	v.blok(m.x - 1.5, m.y - 15 + (2 if tik else 0), m.x + 1.5, m.y - 11, R.KOPER, 3)
	v.omlijn(6)
	if tik: for s: Array in [[-12, -10, -15, -13], [12, -10, 15, -13], [-13, -5, -17, -5], [13, -5, 17, -5]]: v.st([[m.x + s[0], m.y + s[1]], [m.x + s[2], m.y + s[3]]], 1.2, R.GOUD, 2, {"kant": false, "lijn": false})
	return v.plaat(M.BEL, Zaal.licht)

## De stempel van Reiger, op zijn kussen; ernaast een formulier. beeld 1: hij staat op het formulier, met een klap.
static func stempel(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.STEMPEL)
	var neer: bool = int(p.get("beeld", 0)) == 1
	# het formulier ligt schuin op het blad
	v.vh([[m.x + 8, m.y - 5], [m.x + 25, m.y - 5], [m.x + 28, m.y + 1], [m.x + 9, m.y + 1]], R.PAPIER, 1)
	for i in 2: for x in range(int(m.x) + 11 + i, int(m.x) + 21 + i * 3): v.zet(x, int(m.y) - 4 + i * 2, R.PAPIER, 5)
	v.blok(m.x - 9, m.y - 4, m.x + 6, m.y + 1, R.NOOT, 5, {"rond": 1.0})             # het inktkussen
	v.blok(m.x - 7, m.y - 5, m.x + 4, m.y - 2, R.LILA, 6, {"kant": false})
	var s := m + (Vector2(17, -2) if neer else Vector2(-2, -4))
	v.blok(s.x - 7, s.y - 4, s.x + 7, s.y, R.NOOT, 3, {"rond": 1.0})
	v.blok(s.x - 7, s.y - 1, s.x + 7, s.y + 1, R.ROOD, 5, {"kant": false, "lijn": false})
	v.vh([[s.x - 5, s.y - 4], [s.x + 5, s.y - 4], [s.x + 2, s.y - 8], [s.x - 2, s.y - 8]], R.NOOT, 2)
	v.blok(s.x - 1.5, s.y - 12, s.x + 1.5, s.y - 7, R.KOPER, 3)
	v.ov(s.x, s.y - 15, 4.2, 4.6, R.NOOT, 2, {"bol": true})
	v.omlijn(6)
	if neer: for q: Array in [[-10, -4, -14, -7], [10, -4, 14, -7], [-11, 0, -15, 1], [11, 0, 15, 1]]: v.st([[s.x + q[0], s.y + q[1]], [s.x + q[2], s.y + q[3]]], 1.2, R.PAPIER, 1, {"kant": false, "lijn": false})
	return v.plaat(M.STEMPEL, Zaal.licht)

## Het register: een dik boek op een houten steun, met zijn bladzijden naar ons toe. stand: "dicht", "open", of "vlek": open, met een inktvlek op een van de regels.
static func register(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "open")
	var v := Vel.new(270, 360)
	var m := Vector2(M.REGISTER)
	v.vh([[m.x - 12, m.y - 3], [m.x + 12, m.y - 3], [m.x + 14, m.y], [m.x - 14, m.y]], R.NOOT, 4)
	if stand == "dicht":
		v.blok(m.x - 10, m.y - 22, m.x + 10, m.y - 2, R.ROOD, 4, {"rond": 1.0})
		v.blok(m.x - 7, m.y - 19, m.x + 7, m.y - 5, R.GOUD, 4, {"kant": false, "lijn": false})
		v.blok(m.x - 6, m.y - 18, m.x + 6, m.y - 6, R.ROOD, 4, {"kant": false, "lijn": false})
		v.blok(m.x - 10, m.y - 22, m.x - 8, m.y - 2, R.ROOD, 6, {"kant": false, "lijn": false})
	else:
		v.vh([[m.x - 18, m.y - 20], [m.x + 18, m.y - 20], [m.x + 19, m.y - 2], [m.x - 19, m.y - 2]], R.ROOD, 5)
		for kant: int in [-1, 1]:
			v.vh([[m.x, m.y - 20], [m.x + kant * 7, m.y - 22], [m.x + kant * 16.5, m.y - 21], [m.x + kant * 17.5, m.y - 4], [m.x + kant * 7, m.y - 5], [m.x, m.y - 3]], R.PAPIER, 1 if kant > 0 else 2, {"kant": false})
			for i in 5: for x in range(4, 15): if x < 13 - (i * 5 + int(kant > 0)) % 4 or i == 4 and x < 9: v.zet(int(m.x) + kant * x - int(kant < 0), int(m.y) - 19 + i * 3, R.PAPIER, 5)
		for y in range(int(m.y) - 20, int(m.y) - 3): v.zet(int(m.x), y, R.PAPIER, 5)
		if stand == "vlek":
			v.ov(m.x + 9, m.y - 12.4, 4.6, 3.4, R.BLAUW, 8, {"kant": false, "lijn": false})
			for q: Array in [[4, -15], [14, -11], [5, -9], [13, -16], [8, -8], [9, -7]]: v.zet(int(m.x) + q[0], int(m.y) + q[1], R.BLAUW, 8)
			v.zet(int(m.x) + 10, int(m.y) - 14, R.BLAUW, 5)
	v.omlijn(6)
	return v.plaat(M.REGISTER, func(x: int, y: int) -> float: return minf(1.3, Zaal.licht(x, y)))

# ------------------------------------------------------------------ de rij

static func _paal(v: Vel, x: float) -> void:
	var y := float(M.PAALRIJ)
	v.ov(x, y - 1, 6.4, 2.6, R.KOPER, 4)
	v.ov(x, y - 2.4, 5.0, 1.8, R.KOPER, 2, {"lijn": false})
	v.blok(x - 1.5, y - 33, x + 1.5, y - 2, R.KOPER, func(xx: int, _y: int) -> int: return 5 if xx < x - 0.6 else 2 if xx < x + 0.6 else 3, {"kant": false})
	v.blok(x - 3, y - 32, x + 3, y - 29, R.KOPER, 3)
	v.ov(x, y - 36, 3.4, 3.4, R.KOPER, 2, {"bol": true})

## Een koord van rood fluweel, dat doorhangt van (x0, y0) naar (x1, y1).
static func _koord(v: Vel, x0: float, y0: float, x1: float, y1: float, diep: float) -> void:
	var p := []
	for i in 13:
		var t := i / 12.0
		p.append([lerpf(x0, x1, t), lerpf(y0, y1, t) + diep * 4.0 * t * (1.0 - t)])
	v.st(p, 4.0, R.ROOD, func(x: int, y: int) -> int: return 4 + (1 if posmod(x + y, 4) == 0 else 0), {})
	for q: Array in [[x0, y0], [x1, y1]]: v.ov(q[0], q[1], 2.2, 2.0, R.KOPER, 2)

static func paaltjes(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var i: int = p.get("van", 0)
	var a: float = M.PAALTJES[i] + 0.5
	var z: float = M.PAALTJES[i + 1] + 0.5
	_paal(v, a)
	_paal(v, z)
	_koord(v, a + 2, M.PAALRIJ - 30, z - 2, M.PAALRIJ - 30, 8.0)
	v.omlijn(6)
	return v.plaat(Vector2i(M.PAALTJES[i], M.PAALRIJ), Zaal.licht)

## Het koord dat de doorgang dichtmaakt. stand: "dicht", "wieg0" en "wieg1" (het wiebelt), "los": het hangt aan een paaltje omlaag, met zijn eind op de grond.
static func koord(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var a: float = M.PAALTJES[1] + 0.5
	var z: float = M.PAALTJES[2] + 0.5
	var y := M.PAALRIJ - 30.0
	match p.get("stand", "dicht"):
		"los":
			v.slinger([[z - 1, y], [z - 4, y + 8], [z - 5, y + 20], [z - 7, y + 29], [z - 14, y + 32], [z - 19, y + 30], [z - 15, y + 27.6]], 4.0, R.ROOD, func(x: int, yy: int) -> int: return 4 + (1 if posmod(x + yy, 4) == 0 else 0), {})
			v.ov(z - 1, y, 2.2, 2.0, R.KOPER, 2)
			v.ov(z - 14, y + 27.4, 2.2, 1.8, R.KOPER, 2)
		"wieg0": _koord(v, a + 2, y, z - 2, y, 12.0)
		"wieg1": _koord(v, a + 2, y, z - 2, y, 5.0)
		_: _koord(v, a + 2, y, z - 2, y, 8.5)
	v.omlijn(6)
	return v.plaat(Vector2i(M.PAALTJES[1], M.PAALRIJ), Zaal.licht)

# ------------------------------------------------------------------ op de vloer

## Het bordje met het nummer dat aan de beurt is: een koperen standaard met een leeg vlak. stand "draait": het wijst even opzij.
static func nummertje(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.NUMMER) + Vector2(0.5, 0)
	var q: Array = M.NUMMERBORD
	v.ov(m.x, m.y - 1.6, 10.0, 3.6, R.KOPER, 4)
	v.ov(m.x, m.y - 3.4, 7.6, 2.4, R.KOPER, 2, {"lijn": false})
	v.blok(m.x - 1.5, q[3], m.x + 1.5, m.y - 3, R.KOPER, func(xx: int, _y: int) -> int: return 5 if xx < m.x - 0.6 else 2 if xx < m.x + 0.6 else 3, {"kant": false})
	v.ov(m.x, m.y - 14, 2.6, 2.6, R.KOPER, 2, {"bol": true})
	if p.get("stand", "") == "draait":
		v.vh([[m.x - 6, q[1] - 6], [m.x + 6, q[1] - 3], [m.x + 6, q[3] + 2], [m.x - 6, q[3] + 5]], R.PETROL, 4)
		v.vh([[m.x - 4, q[1] - 2], [m.x + 4, q[1]], [m.x + 4, q[3] - 1], [m.x - 4, q[3] + 1]], R.PAPIER, 2, {"lijn": false})
	else:
		v.blok(q[0] - 4, q[1] - 4, q[2] + 4, q[3] + 4, R.PETROL, 4, {"rond": 5.0})
		v.blok(q[0] - 1, q[1] - 1, q[2] + 1, q[3] + 1, R.KOPER, 2, {"rond": 3.0, "lijn": false})
		v.blok(q[0], q[1], q[2], q[3], R.PAPIER, 1, {"rond": 2.0, "kant": false, "lijn": false})
		v.ov(m.x, q[1] - 6, 2.4, 2.4, R.KOPER, 2, {"bol": true})
	v.omlijn(6)
	return v.plaat(M.NUMMER, func(x: int, y: int) -> float: return minf(0.8, Zaal.stil(x, y)))

## Een plant die al heel lang staat te wachten: zijn stam hangt scheef, met een pluk slappe bladeren eraan. stand "recht": hij schrikt en gaat rechtop staan; "zakt" halverwege.
static func plant(p := {}) -> Art.Plaat:
	var stand: String = p.get("stand", "scheef")
	var v := Vel.new(270, 360)
	var m := Vector2(M.PLANT)
	var slap: float = {"scheef": 1.0, "zakt": 0.5, "recht": 0.0}[stand]
	var pot := m + Vector2(0, -21)
	var top := pot + Vector2(1, -32).lerp(Vector2(21, -29), slap)
	var midden := pot + Vector2(-1, -16).lerp(Vector2(-5, -25), slap)
	# een stokje dat hem recht moest houden, met een touwtje
	if slap > 0.2: v.st([[pot.x + 6, pot.y], [pot.x + 9, pot.y - 27]], 1.6, R.HOUT, 2)
	var stam := Vel.vloeiend([[pot.x - 1, pot.y + 2], [midden.x, midden.y + 6 - 4 * slap], [lerpf(pot.x, top.x, 0.55 + 0.1 * slap), lerpf(midden.y, top.y, 0.8) - 3 * slap], [top.x, top.y]])
	v.st(stam, 3.4, R.KAFT, func(x: int, y: int) -> int: return 4 + int((x + y * 2) % 5 == 0), {})
	# de pluk: achterste bladeren eerst
	for q: Array in [[-17, -6, 3, 2], [15, -9, 3, 2], [-9, -16, -3, 2], [8, -17, 3, 2], [-19, 3, 5, 1], [19, 2, -5, 1], [-12, 11, 5, 1], [13, 10, -5, 1], [0, -19, 1, 0]]:
		var naar := Vector2(q[0], q[1])
		if slap > 0.0: naar = naar.lerp(Vector2(q[0] * 0.66 + 3.0, absf(q[0]) * 0.35 + 9.0 + (q[1] + 19) * 0.34), slap)
		v.blad(top.x, top.y, top.x + naar.x, top.y + naar.y, 3.1, (q[2] as float) * (-1.0 if slap < 0.5 else -0.9), R.GROEN, 4 if q[3] == 2 else 3)
	v.ov(top.x, top.y, 2.4, 2.2, R.GROEN, 4)
	# de pot: koperkleurig aardewerk, met een brede rand
	v.vh([[m.x - 11, m.y - 18], [m.x + 11, m.y - 18], [m.x + 8, m.y - 1], [m.x + 5, m.y], [m.x - 5, m.y], [m.x - 8, m.y - 1]], R.PETROL, func(x: int, _y: int) -> int:
		var u := (x + 0.5 - m.x) / 11.0
		return 5 if u < -0.5 else 3 if u > 0.15 and u < 0.5 else 4)
	v.blok(m.x - 12.5, m.y - 22, m.x + 12.5, m.y - 17, R.PETROL, 3, {"rond": 1.4})
	for x in range(int(m.x) - 9, int(m.x) + 9): v.zet(x, int(m.y) - 11, R.KOPER, 3) if v.vol(x, int(m.y) - 11) else null
	v.omlijn(6)
	return v.plaat(M.PLANT, Zaal.licht)

## Een prullenbak van ijzerdraad vol verfrommelde formulieren. beeld 1 en 2: er springt een prop uit.
static func prullenbak(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.PRULLEN)
	var k: int = p.get("beeld", 0)
	for q: Array in [[-6, -20, 5.0], [1, -23, 5.4], [7, -20, 4.6], [-1, -18, 5.0]]: _prop(v, m.x + q[0], m.y + q[1], q[2])
	if k > 0: _prop(v, m.x + [0, 3, 9][k], m.y + [0, -35, -41][k], 4.6)
	v.vh([[m.x - 11, m.y - 18], [m.x + 11, m.y - 18], [m.x + 8, m.y], [m.x - 8, m.y]], R.IJZER, func(x: int, y: int) -> int: return 3 if posmod(x + y, 4) == 0 or posmod(x - y, 4) == 0 else 6)
	v.blok(m.x - 12, m.y - 20, m.x + 12, m.y - 17, R.KOPER, 3, {"rond": 1.0})
	v.blok(m.x - 8.5, m.y - 2, m.x + 8.5, m.y, R.KOPER, 4, {"rond": 1.0})
	v.omlijn(6)
	return v.plaat(M.PRULLEN, Zaal.licht)

static func _prop(v: Vel, x: float, y: float, r: float) -> void:
	v.vh([[x - r, y - 0.2 * r], [x - 0.6 * r, y - 0.9 * r], [x + 0.2 * r, y - r], [x + 0.9 * r, y - 0.5 * r], [x + r, y + 0.4 * r], [x + 0.3 * r, y + r], [x - 0.7 * r, y + 0.8 * r]], R.PAPIER, func(xx: int, yy: int) -> int:
		return 2 + int(absf((xx - x) * 0.8 + (yy - y)) < 0.9) * 2 - int((xx - x) + (y - yy) > r * 0.6), {})

## Stofjes in het licht, acht beeldjes. Voetpunt: links boven in het beeld.
static func stof(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var img := Image.create_empty(270, 330, false, Image.FORMAT_RGBA8)
	for i in 30:
		var x := 60.0 + Ruis.punt(i, 1, 9) * 196.0
		var y := 8.0 + Ruis.punt(i, 2, 9) * 296.0
		var fase := posmod(k + i * 3, 8)
		if fase > 5: continue
		var f := (k + i * 3) / 8.0 * TAU
		var q := Vector2i(int(x + 2.4 * sin(f)), int(y - fase))
		var in_licht := Zaal.banen(q.x, q.y) > 0.4 if q.y < Zaal.vloerrij(q.x) else Zaal.deurlicht(q.x, q.y) > 0.4
		if in_licht: img.set_pixel(q.x, q.y, Color(Color("#FFF8DC"), 0.85 if fase in [2, 3] else 0.5))
	var r := img.get_used_rect()                        # alleen wat er echt is: dat scheelt geheugen
	return Art.Plaat.new(img.get_region(r), r.position.x, r.position.y)
