# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Alles bij de start wat los is: het spandoek, het lint, de boeien, de drie boten, de vlaggen, de tribune, de stoel van de scheidsrechter, de megafoon, en wat er beweegt op het water en in de verte.
## Elke boot heeft een leeg naambordje, want een boot is alles wat drijft en een naam heeft.
const Vel := preload("res://plekken/loketten/vel.gd")
const R := preload("res://plekken/loketten/rijen.gd")
const K := preload("rijen.gd")
const M := preload("maten.gd")
const Rivier := preload("rivier.gd")
const Ruis := preload("res://kern/ruis.gd")
const Palet := preload("res://kern/palet.gd")
const Art := preload("res://kern/art.gd")

static func _vlak(l: float) -> Callable: return func(_x: int, _y: int) -> float: return l

static func midden(q: Array) -> Vector2i: return Vector2i((q[0] + q[2]) / 2, (q[1] + q[3]) / 2)

# ------------------------------------------------------------------ de poort

## Het spandoek tussen de palen: leeg en licht. De ene helft van de rand is rood, de andere blauw.
static func spandoek(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = M.DOEK
	for s: Array in [[q[0] - 4, q[1] - 4, M.PAAL_L.x + 3, q[1] - 7], [q[0] - 4, q[3] + 4, M.PAAL_L.x + 3, q[3] + 7], [q[2] + 4, q[1] - 4, M.PAAL_R.x - 3, q[1] - 7], [q[2] + 4, q[3] + 4, M.PAAL_R.x - 3, q[3] + 7]]:
		v.st([[s[0], s[1]], [s[2], s[3]]], 1.4, R.NOOT, 4, {"kant": false})
	for y in range(q[1] - 5, q[3] + 15): for x in range(q[0] - 5, q[2] + 5):
		var rij: Array = R.ROOD if x < 136 else R.BLAUW
		var j: int = y - q[3]
		if j >= 5:                                                                    # een rand van vlaggetjes onderaan
			var u := posmod(x - q[0] + 5, 13)
			if absf(u - 6.0) < 6.5 - (j - 5) * 0.72: v.zet(x, y, rij if (x - q[0] + 5) / 13 % 2 == 0 else R.PAPIER, 3 if (x - q[0] + 5) / 13 % 2 == 0 else 1)
			continue
		var in_: bool = x >= q[0] and x < q[2] and y >= q[1] and y < q[3]
		if in_: v.zet(x, y, R.PAPIER, 1 + int(x == q[2] - 1) + int(y == q[1]))
		else: v.zet(x, y, rij, 3 + int(y > q[3] + 2) - int(y < q[1] - 3))
	v.omlijn(6)
	return v.plaat(midden(q), _vlak(0.5))

## Het lint over het water, rood met wit, met een losse lus aan elke paal.
static func streep(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var punten := []
	for i in 31:
		var t := i / 30.0
		punten.append([lerpf(M.PAAL_L.x + 2, M.PAAL_R.x - 2, t), M.LINT + 26.0 * t * (1.0 - t) + 1.2 * sin(t * 15.0)])
	v.st(punten, 5.0, R.ROOD, func(x: int, y: int) -> int: return 3, {})
	for y in range(M.LINT - 6, M.LINT + 16): for x in range(M.PAAL_L.x, M.PAAL_R.x): if v.vol(x, y) and posmod(x + y / 2, 16) < 7: v.zet(x, y, R.PAPIER, 1 + int(not v.vol(x, y + 1)))
	for q: Array in [[M.PAAL_L.x, 1], [M.PAAL_R.x, -1]]:
		v.blok(q[0] - 4, M.LINT - 3, q[0] + 4, M.LINT + 3, R.ROOD, 3)
		v.slinger([[q[0] - q[1] * 2, M.LINT + 2], [q[0] - q[1] * 7, M.LINT + 8], [q[0] - q[1] * 5, M.LINT + 15]], 3.4, R.ROOD, 4)
	v.omlijn(6)
	return v.plaat(Vector2i(136, M.LINT), _vlak(0.5))

## Twee lijnen boeien tussen de boten, van dichtbij tot aan de einder: zo zijn er drie banen. beeld 0 tot 3: ze deinen om de beurt. weg: die is even onder water.
static func boeien(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var weg: int = p.get("weg", -1)
	for kant: int in [0, 1]:
		var van := Vector2(88, 268) if kant == 0 else Vector2(186, 270)
		var naar := Vector2(147, 130) if kant == 0 else Vector2(156, 130)
		for i in range(10, -1, -1):
			var t := 1.0 - pow(0.74, i)
			var m := van.lerp(naar, t)
			var r := maxf(1.0, 6.4 * (1.0 - t) + 0.4)
			var dy: float = [0.0, 1.0, 0.0, -1.0][(k + i) % 4] * minf(1.0, r / 3.0)
			if kant == 1 and i == weg: dy = r * 2.0
			var rij: Array = (R.ROOD if kant == 0 else R.BLAUW) if i % 2 == 0 else R.PAPIER
			var wl := m.y + r * 0.45
			v._vorm(Rect2(m.x - r, m.y - r * 1.6 + dy, r * 2.0, r * 2.6), func(q: Vector2) -> bool: return q.y < wl and ((q - Vector2(m.x, m.y - r * 0.3 + dy)) / Vector2(r, r * 1.1)).length() < 1.0, rij, 3 if i % 2 == 0 else 1, {"bol": r > 2.0, "lijn": false})
			if r > 2.6 and dy < r: v.blok(m.x - 1, m.y - r * 1.9 + dy, m.x + 1, m.y - r * 1.2 + dy, R.GOUD, 3)
			if r > 2.6:
				for x in range(int(m.x - r - 1), int(m.x + r + 2)): if posmod(x + k, 4) != 0: v.zet(x, int(wl), K.WATER, 1)
				for j in range(2, int(r * 1.5)): if (j + k) % 3 != 0: for x in range(int(m.x - r * 0.7), int(m.x + r * 0.7)): v.kleur(x, int(wl) + j, Color(rij[5], 0.45))
	return v.plaat(Vector2i(135, 190), _vlak(0.5))

## Slingers van de palen naar buiten beeld: drie beeldjes. lampjes: in de avond branden er lampjes tussen de vlaggetjes.
static func slingers(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	for q: Array in [[M.PAAL_L.x - 2, M.PAALTOP + 3, -8, 84, R.ROOD], [M.PAAL_R.x + 2, M.PAALTOP + 3, 278, 88, R.BLAUW]]:
		var vorig := Vector2(q[0], q[1])
		for i in range(0, 61):
			var t := i / 60.0
			var w := Vector2(lerpf(q[0], q[2], t), lerpf(q[1], q[3], t) + 30.0 * t * (1.0 - t))
			v.st([[vorig.x, vorig.y], [w.x, w.y]], 1.0, R.NOOT, 4, {"kant": false, "lijn": false})
			vorig = w
		for i in 7:
			var t := (i + 0.5) / 7.0
			var w := Vector2(lerpf(q[0], q[2], t), lerpf(q[1], q[3], t) + 30.0 * t * (1.0 - t))
			var zwaai: float = [0.0, 1.6, -1.2][(k + i) % 3]
			v.vh([[w.x - 4.4, w.y], [w.x + 4.4, w.y + 1], [w.x + zwaai, w.y + 11]], q[4] if i % 2 == 0 else R.PAPIER, 3 if i % 2 == 0 else 1)
	v.omlijn(6)
	if p.get("lampjes", false): for q: Array in [[M.PAAL_L.x - 2, M.PAALTOP + 3, -8, 84], [M.PAAL_R.x + 2, M.PAALTOP + 3, 278, 88]]:
		for i in range(1, 7):
			var t := i / 7.0
			for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]: v.kleur(int(lerpf(q[0], q[2], t)) + d.x, int(lerpf(q[1], q[3], t) + 30.0 * t * (1.0 - t)) + 1 + d.y, Palet.LICHT)
	return v.plaat(Vector2i(135, 60), _vlak(0.5))

## Een stormlamp op een van de palen van de steiger. aan: hij brandt.
static func lantaarn(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.LAMP)
	var aan: bool = p.get("aan", false)
	v.blok(m.x - 5, m.y - 3, m.x + 5, m.y, R.IJZER, 4, {"rond": 1.0})
	v.blok(m.x - 4, m.y - 14, m.x + 4, m.y - 3, R.BLAUW, 3, {"kant": false})
	for y in range(int(m.y) - 13, int(m.y) - 3): for x in range(int(m.x) - 3, int(m.x) + 3):
		if aan: v.kleur(x, y, Palet.LICHT if Vector2(x + 0.5 - m.x, y + 0.5 - m.y + 7.0).length() < 3.4 else Palet.LICHT_D)
		elif x == int(m.x) and y > m.y - 8: v.zet(x, y, R.PAPIER, 2)
	for x: int in [-5, 4]: v.blok(m.x + x, m.y - 14, m.x + x + 1, m.y - 3, R.IJZER, 3, {"kant": false, "lijn": false})
	v.vh([[m.x - 5, m.y - 14], [m.x + 5, m.y - 14], [m.x + 2, m.y - 18], [m.x - 2, m.y - 18]], R.IJZER, 3)
	v.slinger([[m.x - 4, m.y - 15], [m.x - 4, m.y - 22], [m.x + 4, m.y - 22], [m.x + 4, m.y - 15]], 1.2, R.IJZER, 3, {"kant": false, "lijn": false})
	v.omlijn(6)
	return v.plaat(M.LAMP, _vlak(0.6))

# ------------------------------------------------------------------ de boten

## Golfjes langs de waterlijn, en het spiegelbeeld eronder. Na omlijn().
static func _op_het_water(v: Vel, x0: int, x1: int, y: int, k: int, diep := 13) -> void:
	for j in range(1, diep):
		for x in range(x0 - 2, x1 + 3):
			var bron := y - int(j * 1.25) - 1
			var gx := x + int(1.6 * sin((y + j) * 1.3 + k * 2.0))
			if (j + k) % 4 == 3 or Ruis.punt(x / 5, j, 3 + k) < j / 26.0 or v.vol(x, y + j): continue
			if not v.vol(gx, bron): continue
			var i := bron * v.b + gx
			if v._rij[i] < 0: continue
			var rij: Array = v._rijen[v._rij[i]]
			v.kleur(x, y + j, Color(rij[clampi(v._toon[i] + 2, 0, 9)], 0.5))
	for x in range(x0 - 4, x1 + 5):
		var h := posmod(x * 3 + k * 5 + Ruis.heel(x / 6, 1, 4) % 7, 11)
		if h < 7: v.zet(x, y + int(h < 2), K.WATER, 0 if h < 5 else 2)
		if h == 9 and (x < x0 or x > x1): v.zet(x, y + 2, K.WATER, 1)

static func _naam(v: Vel, x: float, y: float, b: float) -> void:
	v.blok(x - b * 0.5, y - 3.5, x + b * 0.5, y + 3.5, R.PAPIER, 1)
	for s: float in [x - b * 0.5 + 1, x + b * 0.5 - 2]: v.zet(int(s), int(y), R.NOOT, 5)

## Wit email, rond: links in de schaduw, onderaan donkerder, en een glans rechtsboven. u en w lopen van -1 tot 1 over de kuip.
static func _email(u: float, w: float, x: int, y: int) -> int:
	var l := 1.0 + 2.5 * pow(clampf(-u * 0.95 - 0.02, 0.0, 1.0), 1.25) + 2.0 * pow(clampf(w, 0.0, 1.0), 2.0) + 1.3 * pow(clampf((u - 0.72) * 3.6, 0.0, 1.0), 2.0)
	l -= 1.1 * clampf(1.25 - Vector2((u - 0.40) / 0.17, (w + 0.30) / 0.52).length(), 0.0, 1.0)
	return Vel.trap(maxf(0.0, l), x, y)

## Jouw badkuip, met een douche als mast, koperen kranen en pootjes. beeld 0 en 1: hij dobbert. stand "eend": er zit ook nog een badeend in; "eenden": drie. droog: zonder water eronder (hal.gd).
static func badkuip(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.BAD) + Vector2(0, k)
	# de mast: een douche, met de sproeier naar links
	v.slinger([[m.x + 30, m.y - 30], [m.x + 30, m.y - 92], [m.x + 24, m.y - 101], [m.x + 14, m.y - 100]], 2.6, R.GOUD, func(x: int, _y: int) -> int: return 4 if x < m.x + 29.5 else 2)
	v.vh([[m.x + 9, m.y - 92], [m.x + 20, m.y - 93], [m.x + 17, m.y - 99], [m.x + 12, m.y - 99]], R.GOUD, 3)
	for i in int({"eend": 1, "eenden": 3}.get(p.get("stand", ""), 0)):
		var e := m + [Vector2(0, 0), Vector2(17, 2), Vector2(33, 1)][i] as Vector2
		v.ov(e.x - 21, e.y - 37, 7.0, 5.6, R.GOUD, 2, {"bol": true})
		v.ov(e.x - 17, e.y - 45, 5.0, 5.0, R.GOUD, 2, {"bol": true})
		v.vh([[e.x - 13, e.y - 46], [e.x - 7, e.y - 44], [e.x - 13, e.y - 42]], R.KOPER, 3)
		v.blok(e.x - 17, e.y - 47, e.x - 15, e.y - 45, R.NOOT, 9, {"kant": false, "lijn": false})
	# de kuip
	var romp := [[m.x - 38, m.y - 33], [m.x + 37, m.y - 30], [m.x + 35, m.y - 16], [m.x + 29, m.y - 5], [m.x + 20, m.y + 1], [m.x - 20, m.y + 1], [m.x - 30, m.y - 6], [m.x - 36, m.y - 18]]
	v.vh(romp, R.MARMER, func(x: int, y: int) -> int: return _email((x + 0.5 - m.x) / 38.0, (y + 0.5 - m.y + 16.0) / 17.0, x, y))
	v.st([[m.x - 41, m.y - 36], [m.x - 30, m.y - 33.4], [m.x + 20, m.y - 31.4], [m.x + 38, m.y - 31]], 4.6, R.MARMER, 1)
	for y in range(int(m.y) - 30, int(m.y) - 27): for x in range(int(m.x) - 35, int(m.x) + 36): if v.vol(x, y): v.tint(x, y, 1)
	for kant: int in [-1, 1]:                                                        # de pootjes, net boven water
		v.ov(m.x + kant * 23, m.y - 2, 4.6, 4.2, R.GOUD, 3, {"bol": true})
		v.zet(int(m.x) + kant * 23, int(m.y) - 1, R.GOUD, 6)
	v.blok(m.x + 31, m.y - 41, m.x + 34, m.y - 33, R.GOUD, 3)                          # de kraan
	v.st([[m.x + 27, m.y - 40], [m.x + 38, m.y - 41]], 2.6, R.GOUD, 2)
	v.st([[m.x - 38, m.y - 39], [m.x - 12, m.y - 30], [m.x + 2, m.y - 22]], 2.6, R.HOUT, 3)      # een lange borstel is de roeispaan
	v.vh([[m.x - 1, m.y - 25], [m.x + 12, m.y - 18], [m.x + 9, m.y - 11], [m.x - 4, m.y - 18]], R.HOUT, 2)
	for i in 6: v.st([[m.x - 2 + i * 2.2, m.y - 16 + i * 1.2], [m.x - 4 + i * 2.2, m.y - 12 + i * 1.2]], 1.2, R.PAPIER, 2, {"kant": false, "lijn": false})
	_naam(v, m.x - 15, m.y - 13, 24)
	v.omlijn(6)
	if not p.get("droog", false): _op_het_water(v, int(m.x) - 26, int(m.x) + 26, int(M.BAD.y) + 1, k, 15)
	return v.plaat(M.BAD, _vlak(0.5))

## Jouw vlag, aan de douche: een witte doek met een groene zoom. Uil borduurt er de naam van je boot op, dus het midden is leeg. nat: hij hangt slap, en druipt.
## stof "zakdoek": de zakdoek van Puntkomma voor bijzondere dagen, die nog nooit nat was. beeld 0 en 1 gaan gelijk op met de badkuip.
static func vlag(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.MAST) + Vector2(1, k)
	if p.get("nat", false):
		v.vh([[m.x, m.y - 10], [m.x + 8, m.y - 6], [m.x + 10, m.y + 6], [m.x + 7, m.y + 18 + k], [m.x + 3, m.y + 11], [m.x, m.y + 14]], R.PAPIER, func(x: int, _y: int) -> int: return 4 + int(posmod(x, 4) == 1) * 2)
		v.st([[m.x + 8, m.y - 5], [m.x + 9.4, m.y + 6], [m.x + 6.6, m.y + 17 + k], [m.x + 3, m.y + 10.4], [m.x + 1, m.y + 13]], 1.6, R.GROEN, 5, {"kant": false, "lijn": false})
	else:
		var golf := func(x: float) -> float: return 1.9 * sin(x * 0.27 + k * 2.2) * clampf(x / 20.0, 0.0, 1.0)
		for x in range(0, 30): for y in range(-14, 14):
			var j: float = y + 0.5 - golf.call(x + 0.5) + 10.0
			if j < 0.0 or j >= 19.0: continue
			var zoom := x > 27 or j < 2.0 or j >= 17.0
			if p.get("stof", "") == "zakdoek":                                          # een ruitje, zoals op een echte zakdoek
				if x > 21 or j >= 18.0: continue
				var ruit := int(posmod(x, 7) < 2) + int(posmod(int(j), 6) < 2)
				v.zet(int(m.x) + x, int(m.y) + y, R.BLAUW if ruit > 0 else R.PAPIER, ([1, 2, 4][ruit] as int) + int(cos(x * 0.27 + k * 2.2) > 0.35))
				continue
			v.zet(int(m.x) + x, int(m.y) + y, R.GROEN if zoom else R.PAPIER, (3 if zoom else 1) + int(cos(x * 0.27 + k * 2.2) > 0.35))
	v.omlijn(6)
	if p.get("nat", false): for q: Array in [[7, 22], [1, 18], [8, 31]]: v.zet(int(m.x) + q[0], int(m.y) + q[1] + k * 4, K.WATER, 2); v.zet(int(m.x) + q[0], int(m.y) + q[1] + 1 + k * 4, K.WATER, 4)
	return v.plaat(M.MAST, _vlak(0.5))

## Het bad van onderen, zoals je het ziet als iemand het boven zijn hoofd tilt: vier pootjes, en daartussen een geel papier. Het water loopt eruit. Voetpunt: middenonder.
static func bad_onder(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.BAD) + Vector2(0, -24)
	v.blok(m.x - 41, m.y - 21, m.x + 41, m.y + 19, R.MARMER, 2, {"rond": 17.0})              # de rand, die er aan alle kanten onderuit steekt
	v.blok(m.x - 37, m.y - 18, m.x + 37, m.y + 15, R.MARMER, func(x: int, y: int) -> int: return _email((x + 0.5 - m.x) / 38.0, (y + 0.5 - m.y) / 17.0, x, y), {"rond": 14.0})
	for q: Array in [[-27, -11], [27, -11], [-27, 9], [27, 9]]:
		v.ov(m.x + q[0], m.y + q[1], 5.0, 4.6, R.GOUD, 3, {"bol": true})
		for i in 3: v.ov(m.x + q[0] + (i - 1) * 3.0, m.y + q[1] + 4.4, 1.7, 1.9, R.GOUD, 2 + i % 2, {"lijn": false})
	v.vh([[m.x - 18, m.y - 13], [m.x + 17, m.y - 14], [m.x + 19, m.y + 9], [m.x - 16, m.y + 11]], R.ZANDSTEEN, 1)
	for i in 5: v.slinger([[m.x - 12, m.y - 9 + i * 3.8], [m.x - 4, m.y - 10 + i * 3.8], [m.x + 4, m.y - 9 + i * 3.8], [m.x + 12 - i % 2 * 6, m.y - 10 + i * 3.8]], 1.0, R.ROOD if i == 0 else R.KAFT, 4 if i == 0 else 5, {"kant": false, "lijn": false})
	for q: Array in [[-18, -13, 24], [17, -14, -24], [19, 9, 24], [-16, 11, -24]]: v.ovs(m.x + q[0], m.y + q[1], 4.0, 1.8, q[2], R.ROOD, 3, {"kant": false, "lijn": false})
	v.omlijn(6)
	for i in 11:                                                                      # druppels
		var x := int(m.x - 34 + i * 6.8)
		var y := int(m.y + 22 + fposmod(Ruis.punt(i, 2, 5) * 20.0 + k * 9.0, 20.0))
		for j in 3: v.zet(x, y + j, K.WATER, 1 + j)
	return v.plaat(M.BAD, _vlak(0.4))

## Het bad ondersteboven: de pootjes in de lucht, en onderop geplakt, met plakband, een heel oud papier. beeld 0 en 1: het dobbert.
static func bad_om(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.BAD) + Vector2(0, k)
	for kant: int in [-1, 1]:
		for q: Array in [[24, -25, 0], [15, -30, 1]]:
			v.st([[m.x + kant * q[0], m.y + q[1]], [m.x + kant * (q[0] + 3), m.y + q[1] - 7]], 3.6, R.GOUD, 4 if q[2] else 3)
			v.ov(m.x + kant * (q[0] + 3.4), m.y + q[1] - 9, 3.8, 3.2, R.GOUD, 3 if q[2] else 2, {"bol": true})
	v.vh([[m.x - 36, m.y + 1], [m.x - 35, m.y - 9], [m.x - 30, m.y - 20], [m.x - 20, m.y - 28], [m.x + 20, m.y - 29], [m.x + 29, m.y - 22], [m.x + 34, m.y - 11], [m.x + 35, m.y + 1]], R.MARMER, func(x: int, y: int) -> int: return _email((x + 0.5 - m.x) / 36.0, (y + 0.5 - m.y + 15.0) / 16.0, x, y))
	v.vh([[m.x - 14, m.y - 24], [m.x + 13, m.y - 26], [m.x + 15, m.y - 9], [m.x - 12, m.y - 6]], R.KAFT, 1)
	for i in 4: v.st([[m.x - 9, m.y - 20.5 + i * 3.4], [m.x + 9 - i % 2 * 4, m.y - 21.8 + i * 3.4]], 1.0, R.KAFT, 5, {"kant": false, "lijn": false})
	for q: Array in [[-14, -24, 20], [13, -25, -20], [14, -9, 20], [-12, -7, -20]]: v.ovs(m.x + q[0], m.y + q[1], 3.6, 1.7, q[2], R.ROOD, 3, {"kant": false, "lijn": false})
	v.omlijn(6)
	_op_het_water(v, int(m.x) - 34, int(m.x) + 33, int(M.BAD.y) + 1, k, 13)
	return v.plaat(M.BAD, _vlak(0.5))

## De boot van Raaf: een grote zwarte band, rond als een O. Hij is zijn eigen naam, dus er staat niets op; op de voorkant is plaats voor een letter. Raaf zit er middenin, dus het zijn twee dingen:
## `bootraaf` is de hele band, en staat achter hem; `bootraaf_voor` (deel "voor") is alleen de voorkant, en staat voor hem. beeld 0 en 1: hij dobbert.
static func band(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var voor: bool = p.get("deel", "") == "voor"
	var m := Vector2(M.RAAF) + Vector2(0, k)
	for y in range(int(m.y) - 32, int(m.y) + 3): for x in range(int(m.x) - 42, int(m.x) + 43):
		var q := Vector2(x + 0.5 - m.x, y + 0.5 - m.y)
		# de band van opzij en een beetje van boven: de bovenkant is een ring, en daaronder de zijkant
		var boven := Vector2(q.x / 40.0, (q.y + 18.0) / 12.0).length()                 # de buitenrand van de ring
		var gat := Vector2(q.x / 21.0, (q.y + 18.6) / 5.2).length()
		var onder := Vector2(q.x / 38.0, (q.y + 10.0) / 12.0).length()
		if gat < 1.0: 
			if not voor and q.y < -18.0: v.zet(x, y, R.IJZER, 8)                         # de binnenkant, aan de overkant
			continue
		if boven >= 1.0 and (onder >= 1.0 or q.y < -18.0): continue
		if voor and q.y < -17.0: continue
		var t := 4
		if boven < 1.0:                                                              # de ring zelf: licht op de bolling, en blokjes profiel langs de rand
			t = 3 - int(absf(boven - 0.80) < 0.09) + int(boven > 0.93) * 2
			if boven > 0.90 and posmod(int(atan2(q.y + 18.0, q.x) * 15.0 + 60.0), 2) == 0: t = 6
		else:                                                                        # de zijkant, met profiel onderaan
			t = 5 + int(q.y > -4.0) + int(q.x < -24.0)
			if q.y > -6.0 and posmod(x + int(q.y), 6) < 2: t = 7
			if absf(q.x - 22.0) < 3.0 and q.y < -5.0: t -= 1
		v.zet(x, y, R.IJZER, t)
	if not voor:                                                                      # het ventiel
		v.st([[m.x - 27, m.y - 22], [m.x - 30, m.y - 29]], 2.4, R.GOUD, 3)
	v.omlijn(8)
	_op_het_water(v, int(m.x) - 32, int(m.x) + 31, int(M.RAAF.y) + 1, k, 11)
	return v.plaat(M.RAAF, _vlak(0.3))

## Het vlaggetje van Raaf, op een stokje in zijn band. nat: het hangt slap, en druipt. beeld 0 en 1 gaan gelijk op met de band.
static func vlagraaf(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.SPRIET) + Vector2(0, k)
	v.st([[m.x - 3, m.y], [m.x + 2, m.y - 38]], 2.0, R.HOUT, 3)
	var t := Vector2(m.x + 2.6, m.y - 37)
	if p.get("nat", false): v.vh([[t.x, t.y], [t.x + 7, t.y + 4], [t.x + 8, t.y + 14], [t.x + 5, t.y + 23 + k], [t.x + 1, t.y + 15], [t.x - 1, t.y + 18]], R.LILA, func(x: int, _y: int) -> int: return 6 + int(posmod(x, 4) == 1))
	else:
		var boven := []
		var onder := []
		for i in 8:
			var g := 1.6 * sin(i * 0.9 + k * 2.2) * (i / 7.0)
			boven.append([t.x + i * 2.8, t.y + g + i * 0.5])
			onder.push_front([t.x - 2 + i * 2.8, t.y + 15 + g - i * 0.5])
		v.vh(boven + onder, R.LILA, func(x: int, _y: int) -> int: return 4 + int(sin((x - t.x) / 2.8 * 0.9 + k * 2.2) > 0.3))
		v.blad(t.x + 3, t.y + 11, t.x + 13, t.y + 4, 2.4, 0.6, R.IJZER, 7, {"lijn": false})      # een veer
	v.omlijn(6)
	if p.get("nat", false): for q: Array in [[6, 27], [1, 21], [7, 35]]: v.zet(int(t.x) + q[0], int(t.y) + q[1] + k * 4, K.WATER, 2); v.zet(int(t.x) + q[0], int(t.y) + q[1] + 1 + k * 4, K.WATER, 4)
	return v.plaat(M.SPRIET, _vlak(0.5))

## De fles met een briefje die in elk spel van de reeks een keer voorbijdrijft, buiten bereik. beeld 0 en 1: hij dobbert.
static func fles(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.FLES) + Vector2(0, k)
	v.st([[m.x - 7, m.y - 1], [m.x + 3, m.y - 5]], 7.0, R.GROEN, func(_x: int, y: int) -> int: return 3 + int(y > m.y - 2) - int(y < m.y - 6))
	v.st([[m.x + 4, m.y - 5.4], [m.x + 9, m.y - 7.4]], 3.4, R.GROEN, 3)
	v.st([[m.x + 9.6, m.y - 7.6], [m.x + 12, m.y - 8.6]], 3.0, R.KAFT, 3)
	v.st([[m.x - 5, m.y - 2], [m.x + 2, m.y - 4.8]], 3.0, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.zet(int(m.x) - 2, int(m.y) - 3, R.ROOD, 3)
	v.omlijn(6)
	for x in range(int(m.x) - 14, int(m.x) + 10): for y in range(M.FLES.y + 1, M.FLES.y + 6): v.wis(x, y)      # wat onder water zit zie je niet
	_op_het_water(v, int(m.x) - 11, int(m.x) + 6, M.FLES.y, k, 6)
	return v.plaat(M.FLES, _vlak(0.4))

## Het touw waarmee jouw bad aan de band van Raaf vastzit, met een knoop in het midden: dan vertrekken jullie precies tegelijk.
static func knoop(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	v.slinger([[77, 242], [84, 249], [93, 249], [100, 240]], 2.8, R.ZANDSTEEN, func(x: int, y: int) -> int: return 2 + int(posmod(x + y, 4) == 0), {})
	for q: Array in [[76, 240], [101, 238]]: v.ov(q[0], q[1], 3.4, 3.2, R.ZANDSTEEN, 2)
	v.ov(88.5, 249, 4.4, 3.8, R.ZANDSTEEN, 2, {"bol": true})
	v.st([[86, 252], [83, 257]], 2.0, R.ZANDSTEEN, 3)
	v.st([[91, 252], [94, 257]], 2.0, R.ZANDSTEEN, 3)
	v.omlijn(6)
	return v.plaat(Vector2i(88, 250), _vlak(0.5))

## Een leeg bordje op twee pootjes, op de rand van de steiger. nr 2 en 3. half: het klapt net om, en je ziet het bijna van opzij (tak-tak-tak).
static func bordje(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var q: Array = (M.BORD2 if p.nr == 2 else M.BORD3).duplicate()
	var rij: Array = R.ROOD if p.nr == 2 else R.PETROL
	for x: int in [q[0] + 6, q[2] - 9]: v.blok(x, (q[1] + q[3]) / 2, x + 3, M.DEK + 4, R.KAFT, 4)
	if p.get("half", false):
		var my: int = (q[1] + q[3]) / 2
		q[1] = my - 2
		q[3] = my + 2
	v.blok(q[0] - 4, q[1] - 4, q[2] + 4, q[3] + 4, rij, 3, {"rond": 2.0})
	v.blok(q[0], q[1], q[2], q[3], R.PAPIER, 1, {"kant": false})
	for s: Array in [[q[0] - 2, q[1] - 2], [q[2] + 1, q[1] - 2], [q[0] - 2, q[3] + 1], [q[2] + 1, q[3] + 1]]: v.zet(s[0], s[1], R.PAPIER, 2)
	v.omlijn(6)
	return v.plaat(midden(q), _vlak(0.5))

## De boot van Otter: een lange plank, met pakjes die nog bezorgd moeten worden. beeld 0 en 1: hij dobbert. stand "wiebel": het bovenste pakje wiebelt.
static func plank(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.OTTER) + Vector2(0, k)
	var w: float = 3.0 if p.get("stand", "") == "wiebel" else 0.0
	v.vh([[m.x - 41, m.y - 10], [m.x + 40, m.y - 11], [m.x + 44, m.y - 4], [m.x - 45, m.y - 3]], R.HOUT, func(x: int, y: int) -> int: return 1 + int(Ruis.punt(floori((x + y * 11) / 9.0), y, 6) < 0.3))
	for y in range(int(m.y) - 4, int(m.y) + 1): for x in range(int(m.x) - 45, int(m.x) + 44): v.zet(x, y, R.HOUT, 3 + (y - int(m.y) + 4) / 2 + int(Ruis.punt(x / 7, y, 8) < 0.2))
	for x: int in [-37, 36]: v.ov(m.x + x, m.y - 7, 1.6, 1.2, R.NOOT, 5, {"kant": false, "lijn": false})
	_pakje(v, m.x - 36, m.y - 24, 18, 17, 0)
	_pakje(v, m.x - 18, m.y - 20, 14, 13, 1)
	_pakje(v, m.x - 31 + w, m.y - 37 - w * 0.5, 16, 13, 2)
	v.st([[m.x - 38, m.y - 6], [m.x - 33, m.y - 25], [m.x - 20, m.y - 25], [m.x - 2, m.y - 6]], 1.4, R.ZANDSTEEN, 3, {"kant": false})      # een touwtje eroverheen
	v.omlijn(6)
	_op_het_water(v, int(m.x) - 40, int(m.x) + 39, int(M.OTTER.y) + 1, k, 9)
	return v.plaat(M.OTTER, _vlak(0.5))

static func _pakje(v: Vel, x: float, y: float, b: float, h: float, nr: int) -> void:
	v.blok(x, y, x + b, y + h, R.KAFT, 3 + nr % 2)
	v.blok(x + b * 0.5 - 1, y, x + b * 0.5 + 1, y + h, [R.ROOD, R.PETROL, R.GROEN][nr], 3, {"kant": false, "lijn": false})
	v.blok(x, y + h * 0.4, x + b, y + h * 0.4 + 2, [R.ROOD, R.PETROL, R.GROEN][nr], 3, {"kant": false, "lijn": false})
	v.blok(x + b - 6, y + 2, x + b - 2, y + 6, R.PAPIER, 1, {"kant": false, "lijn": false})

# ------------------------------------------------------------------ aan de kant

## De houten tribune, met drie rijen publiek onder een zonnescherm. beeld 0 en 1: om en om veren ze op. stand "juicht": alles tegelijk.
static func tribune(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var juicht: bool = p.get("stand", "") == "juicht"
	var m := M.TRIBUNE
	var x0 := m.x - 40
	var x1 := m.x + 28
	for x: int in [x0 + 3, x1 - 4]: v.blok(x, m.y - 88, x + 3, m.y - 6, R.HOUT, 4)
	v.blok(x0, m.y - 62, x1, m.y - 14, R.NOOT, 6)
	for rij in 3:
		var y: int = m.y - 46 + rij * 14
		for i in 5:
			var nr := rij * 5 + i
			var x := x0 + 9.0 + i * 13.0 + (5.0 if rij == 1 else 0.0)
			if x > x1 - 4: continue
			_toeschouwer(v, x, y - (3.0 if juicht else 2.0 if (nr + k) % 2 == 0 else 0.0), Ruis.heel(nr, 3, 17) % 6, nr, juicht or nr % 4 == 1)
		v.blok(x0 - 1, y + 1, x1 + 1, y + 5, R.HOUT, 2)
		for x in range(x0, x1): for j in 9: if y + 5 + j < m.y - 12 and v.vol(x, y + 5 + j) and rij == 2: v.zet(x, y + 5 + j, R.NOOT, 6)
	v.blok(x0 - 1, m.y - 14, x1 + 1, m.y - 9, R.HOUT, 3)
	for x: int in [x0 + 4, m.x - 6, x1 - 5]: v.blok(x, m.y - 9, x + 3, m.y + 2, R.HOUT, 4)
	v.st([[x0 + 6, m.y], [m.x - 5, m.y - 8]], 1.8, R.HOUT, 4)
	v.st([[m.x - 4, m.y], [x1 - 4, m.y - 8]], 1.8, R.HOUT, 4)
	for y in range(m.y - 92, m.y - 74):                                              # het scherm: half rood, half blauw
		var d := (y - m.y + 92) / 12.0
		for x in range(int(x0 - 2 - 2 * d), int(x1 + 2 + 3 * d)):
			var baan := floori((x - x0 + 8) / 8.0)
			var f := fposmod((x - x0 + 8) / 8.0, 1.0) - 0.5
			if d > 1.0 and f * f * 4.0 + pow((d - 1.0) / 0.5, 2.0) > 1.0: continue
			v.zet(x, y, (R.ROOD if baan < 5 else R.BLAUW) if baan % 2 == 0 else R.PAPIER, (3 if baan % 2 == 0 else 1) + int(d > 0.7))
	v.omlijn(6)
	return v.plaat(M.TRIBUNE, _vlak(0.7))

## Een kopje in het publiek: eend, muis, konijn, kikker, beer of egel, soms met een vlaggetje.
static func _toeschouwer(v: Vel, x: float, y: float, soort: int, nr: int, zwaait: bool) -> void:
	var rij: Array = [R.GOUD, R.LILA, R.PAPIER, R.GROEN, R.NOOT, R.KAFT][soort]
	var t: int = [2, 3, 2, 3, 3, 4][soort]
	if zwaait:
		var kant := 1.0 if nr % 2 else -1.0
		v.st([[x + kant * 3, y - 4], [x + kant * 6, y - 15]], 1.0, R.NOOT, 5, {"kant": false, "lijn": false})
		v.vh([[x + kant * 6, y - 16], [x + kant * 12, y - 14], [x + kant * 6, y - 11]], R.ROOD if nr % 3 else R.BLAUW, 3)
	match soort:
		1: for kant: int in [-1, 1]: v.ov(x + kant * 3.8, y - 10, 2.8, 2.8, rij, t + 1)
		2: for kant: int in [-1, 1]: v.ov(x + kant * 2.0, y - 13, 1.4, 4.4, rij, t)
		3: for kant: int in [-1, 1]: v.ov(x + kant * 2.6, y - 10, 2.0, 2.0, rij, t)
		4: for kant: int in [-1, 1]: v.ov(x + kant * 3.6, y - 9.4, 1.8, 1.8, rij, t + 1)
		5: for i in 5: v.st([[x - 4 + i * 2, y - 8], [x - 5 + i * 2.5, y - 12]], 1.2, R.NOOT, 5, {"kant": false, "lijn": false})
	v.ov(x, y - 1, 5.0, 4.4, [R.PETROL, R.ROOD, R.BLAUW, R.GOUD, R.PRUIM][nr % 5], 4)
	v.ov(x, y - 6, 4.6, 4.2, rij, t, {"bol": true})
	for kant: int in [-1, 1]: v.zet(floori(x + kant * 1.8 - 0.4), int(y) - 7, R.NOOT, 9)
	if soort == 0: v.blok(x - 1.6, y - 6, x + 1.6, y - 4, R.KOPER, 3, {"kant": false, "lijn": false})
	else: v.zet(floori(x - 0.4), int(y) - 5, R.ROZE if soort != 3 else R.GROEN, 4 if soort != 3 else 6)

## De hoge stoel van de scheidsrechter: wit hout, met een laddertje.
static func stoel(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := M.STOEL
	for q: Array in [[-13, -9, -17, 0], [10, -9, 15, 0]]: v.st([[m.x + q[0], m.y - 52], [m.x + q[2], m.y]], 3.0, R.PAPIER, 3)
	for i in 4: v.blok(m.x - 15 + i % 2, m.y - 44 + i * 12, m.x + 14, m.y - 41 + i * 12, R.PAPIER, 2)
	v.st([[m.x - 15, m.y - 12], [m.x + 12, m.y - 48]], 1.8, R.PAPIER, 4, {"lijn": false})
	for q: int in [-16, 13]: v.blok(m.x + q, m.y - 86, m.x + q + 3, m.y - 52, R.PAPIER, 2)                 # de rugleuning
	for i in 3: v.blok(m.x - 13, m.y - 84 + i * 8, m.x + 13, m.y - 79 + i * 8, [R.ROOD, R.PAPIER, R.BLAUW][i], 3 if i != 1 else 1)
	v.vh([[m.x - 18, m.y - 54], [m.x + 18, m.y - 54], [m.x + 20, m.y - 49], [m.x - 20, m.y - 49]], R.PAPIER, 1)
	v.omlijn(6)
	return v.plaat(M.STOEL, _vlak(0.6))

## De megafoon, op een kist. stand "toetert": met streepjes geluid.
static func megafoon(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.TOETER)
	var t := p.get("stand", "") == "toetert" as bool
	v.blok(m.x - 17, m.y - 20, m.x + 17, m.y, R.KAFT, 3)
	for y: int in [-19, -13, -7]: v.blok(m.x - 17, m.y + y, m.x + 17, m.y + y + 5, R.KAFT, func(x: int, yy: int) -> int: return 3 + int(Ruis.punt(x / 7, yy, 4) < 0.2), {})
	for x: int in [-15, 11]: v.blok(m.x + x, m.y - 20, m.x + x + 4, m.y, R.KAFT, 4)
	v.vh([[m.x - 20, m.y - 42], [m.x + 9, m.y - 31], [m.x + 9, m.y - 25], [m.x - 20, m.y - 18]], R.ROOD, func(_x: int, y: int) -> int: return 2 + int(y > m.y - 30) + int(y > m.y - 24))
	v.ov(m.x - 20, m.y - 30, 4.4, 13.0, R.PAPIER, 1)
	v.ov(m.x - 20, m.y - 30, 2.8, 10.4, R.ROOD, 6, {"kant": false})
	v.blok(m.x + 8, m.y - 32, m.x + 15, m.y - 24, R.GOUD, 3, {"rond": 1.0})
	v.ov(m.x + 16, m.y - 28, 2.4, 5.0, R.GOUD, 2)
	v.slinger([[m.x - 3, m.y - 25], [m.x - 1, m.y - 18], [m.x + 5, m.y - 18], [m.x + 6, m.y - 25]], 2.4, R.IJZER, 4)
	v.omlijn(6)
	if t: for q: Array in [[-28, -41, -38, -49], [-30, -30, -42, -30], [-28, -19, -38, -12]]: v.st([[m.x + q[0], m.y + q[1]], [m.x + q[2], m.y + q[3]]], 2.0, R.PAPIER, 0, {"kant": false})
	return v.plaat(M.TOETER, _vlak(0.6))

static func paal(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	Rivier.paal(v, p.x, M.DEK)
	v.omlijn(6)
	return v.plaat(Vector2i(p.x, M.DEK), _vlak(0.6))

## Een tros touw met een reddingsboei, links vooraan.
static func touw(_p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.TOUW)
	for i in 4: v.ov(m.x + 4, m.y - 3 - i * 3.2, 19.0 - i * 1.4, 6.0, R.ZANDSTEEN, func(x: int, y: int) -> int: return 3 + int(posmod(x + y, 4) == 0), {})
	v.ov(m.x + 4, m.y - 14, 8.0, 2.8, R.ZANDSTEEN, 7, {"kant": false})
	v.slinger([[m.x + 18, m.y - 3], [m.x + 30, m.y - 1], [m.x + 38, m.y - 4], [m.x + 46, m.y - 2]], 2.8, R.ZANDSTEEN, func(x: int, y: int) -> int: return 3 + int(posmod(x + y, 4) == 0), {})
	for y in range(int(m.y) - 48, int(m.y) - 8): for x in range(int(m.x) - 26, int(m.x) + 14):       # de boei staat tegen de tros
		var d := Vector2((x + 0.5 - m.x + 6) / 1.0, (y + 0.5 - m.y + 28) / 1.0)
		if d.length() > 18.0 or d.length() < 9.0: continue
		var hoek := fposmod(d.angle() / TAU * 4.0 + 0.5, 1.0)
		var t := 1 + int(d.length() > 16.4 and d.y > 0.0) + int(d.length() < 10.6 and d.y < 0.0) + int(d.x < -6.0)
		v.zet(x, y, R.ROOD if hoek < 0.42 else R.PAPIER, t + (2 if hoek < 0.42 else 0))
	v.omlijn(6)
	return v.plaat(M.TOUW, _vlak(0.7))

# ------------------------------------------------------------------ wat er beweegt

## Glinstering op het water: vier beeldjes. maan: alleen de baan maanlicht, voor in de avond.
static func glans(p := {}) -> Art.Plaat:
	var k: int = p.get("beeld", 0)
	var maan: bool = p.get("maan", false)
	var v := Vel.new(270, 360)
	for i in 300 if not maan else 420:
		var f := Ruis.punt(i, 2, 41)
		var y := int(M.VP.y + 3 + f * f * 158.0)
		var s := (y - M.VP.y) / 164.0
		var x := int(Ruis.punt(i, 1, 41) * 270.0)
		if maan or i % 3 == 0: x = int(M.ZON.x - (y - M.VP.y) * 0.10 + (Ruis.punt(i, 5, 41) - 0.5) * (12.0 + 90.0 * s) * (0.55 if maan else 1.0))
		var fase := posmod(k + i, 4)
		if fase > 1: continue
		for j in int(2 + 9 * s * (1.0 if fase == 0 else 0.6)):
			if not Rivier.is_water(x + j, y): continue
			if maan: v.kleur(x + j, y, Color("#FFF3CF"))
			else: v.zet(x + j, y, K.WATER, 0 if i % 3 == 0 else 1)
	return v.plaat(Vector2i(0, 0), _vlak(0.3))

## De wieken van de molen in de verte: vier beeldjes.
static func wieken(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.MOLEN) + Vector2(0, -21)
	for i in 4:
		var a := TAU * (i / 4.0 + float(p.get("beeld", 0)) / 16.0)
		var d := Vector2.UP.rotated(a)
		var n := d.orthogonal()
		v.st([[m.x, m.y], [m.x + d.x * 15, m.y + d.y * 15]], 1.0, R.NOOT, 2, {"kant": false, "lijn": false})
		v.vh([[m.x + d.x * 4, m.y + d.y * 4], [m.x + d.x * 15, m.y + d.y * 15], [m.x + d.x * 15 + n.x * 3.4, m.y + d.y * 15 + n.y * 3.4], [m.x + d.x * 4 + n.x * 3.4, m.y + d.y * 4 + n.y * 3.4]], R.PAPIER, 2, {"kant": false, "lijn": false})
	return v.plaat(M.MOLEN, _vlak(0.4))

# ------------------------------------------------------------------ wat je aan het loket rijmde

## Een tinnen soldaatje op de rand van het bad. stand "staat", "groet" (bij de start) of "valt" (en dan plonst hij in het water).
static func soldaatje(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.SOLDAAT)
	var stand: String = p.get("stand", "staat")
	var a: float = 1.9 if stand == "valt" else 0.0
	if stand == "valt": m += Vector2(-12, 6)
	var w := func(x: float, y: float) -> Array:
		var q := m + Vector2(x, y).rotated(-a)
		return [q.x, q.y]
	v.vh([w.call(-4, 0), w.call(4, 0), w.call(3, -2), w.call(-3, -2)], R.IJZER, 3)                 # zijn voetstuk
	for x: float in [-1.5, 1.5]: v.st([w.call(x, -2), w.call(x, -7)], 1.8, R.BLAUW, 5, {"lijn": false})
	v.vh([w.call(-3.4, -6), w.call(3.4, -6), w.call(3, -13), w.call(-3, -13)], R.ROOD, 3)
	v.st([w.call(-2.6, -12), w.call(2.6, -7)], 1.2, R.PAPIER, 1, {"kant": false, "lijn": false})
	v.st([w.call(3, -12), w.call(5.6, -9) if stand != "groet" else w.call(6.4, -13.4)], 1.6, R.ROOD, 4, {"lijn": false})
	if stand == "groet": v.st([w.call(6.4, -13.4), w.call(2.6, -17.6)], 1.6, R.ROOD, 4, {"lijn": false})
	v.st([w.call(-3, -12), w.call(-4.6, -8)], 1.6, R.ROOD, 4, {"lijn": false})
	v.st([w.call(-5.4, -4), w.call(-5.4, -20)], 1.0, R.IJZER, 2, {"kant": false, "lijn": false})     # zijn geweer
	var kop: Array = w.call(0, -15.6)
	v.ov(kop[0], kop[1], 2.5, 2.5, R.ROZE, 1, {"kant": false})
	v.vh([w.call(-2.6, -17), w.call(2.6, -17), w.call(2.8, -23), w.call(-2.8, -23)], R.NOOT, 7)        # een hoge zwarte muts
	v.zet(floori(kop[0] + 0.6), floori(kop[1]), R.NOOT, 8)
	v.omlijn(7)
	return v.plaat(M.SOLDAAT, _vlak(0.4))

## Een tomaat die in het bad meerolt: twee beeldjes.
static func tomaat(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.TOMAAT) + Vector2(k * 6, 0)
	v.ov(m.x, m.y - 5, 6.4, 5.6, R.ROOD, 3, {"bol": true})
	for i in 5:
		var d := Vector2.UP.rotated(TAU * i / 5.0 + k * 0.9) * 3.4
		v.st([[m.x + (k * 2 - 1) * 1.6, m.y - 9], [m.x + (k * 2 - 1) * 1.6 + d.x, m.y - 9 + d.y * 0.5]], 1.2, R.GROEN, 4, {"kant": false, "lijn": false})
	v.omlijn(6)
	return v.plaat(M.TOMAAT, _vlak(0.4))

## Een raket zo groot als een potlood, op de steiger. stand "staat", "sist" (vonken) of "vliegt" (met een vlam; het spel tilt hem op).
static func raket(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var m := Vector2(M.RAKET)
	var stand: String = p.get("stand", "staat")
	if stand == "vliegt":
		v.vh([[m.x - 2.6, m.y - 4], [m.x + 2.6, m.y - 4], [m.x + 1, m.y + 6], [m.x, m.y + 11], [m.x - 1.4, m.y + 5]], R.GOUD, 2, {"kant": false})
		v.vh([[m.x - 1.4, m.y - 4], [m.x + 1.4, m.y - 4], [m.x, m.y + 4]], R.PAPIER, 0, {"kant": false, "lijn": false})
	for kant: int in [-1, 1]: v.vh([[m.x + kant * 2, m.y - 11], [m.x + kant * 6, m.y - 2], [m.x + kant * 2, m.y - 4]], R.ROOD, 3)
	v.blok(m.x - 2.6, m.y - 20, m.x + 2.6, m.y - 3, R.PAPIER, 1)
	v.blok(m.x - 2.6, m.y - 15, m.x + 2.6, m.y - 12, R.ROOD, 3, {"kant": false, "lijn": false})
	v.vh([[m.x - 3, m.y - 20], [m.x + 3, m.y - 20], [m.x, m.y - 27]], R.ROOD, 3)
	v.omlijn(6)
	if stand == "sist": for q: Array in [[-7, 1], [8, 0], [-4, 4], [5, 4], [0, 5], [-10, -3], [11, -4]]: v.zet(int(m.x) + q[0], int(m.y) + q[1], R.GOUD, 1); v.zet(int(m.x) + q[0] + 1, int(m.y) + q[1] + 1, R.KOPER, 2)
	return v.plaat(M.RAKET, _vlak(0.4))

# ------------------------------------------------------------------ spat

## Druppels als kleine peertjes: [x, y, straal] vanaf `m`, met `duw` (waar ze heen vliegen) voor het staartje.
static func _druppels(v: Vel, m: Vector2, lijst: Array, duw: Vector2) -> void:
	for q: Array in lijst:
		var c := m + Vector2(q[0], q[1])
		if q[2] > 1.2: v.st([[c.x, c.y], [c.x - duw.x * q[2], c.y - duw.y * q[2]]], q[2] * 1.1, K.WATER, 3, {"kant": false, "lijn": false})
		v.ov(c.x, c.y, q[2], q[2], K.WATER, 2, {"kant": false, "lijn": false})
		v.zet(floori(c.x + q[2] * 0.2), floori(c.y - q[2] * 0.4), K.WATER, 0)

## De spat van Raaf: vier beeldjes, van zijn band in een boog naar jouw vlag.
static func spat(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var van := Vector2(84, 240)
	var naar := Vector2(M.MAST) + Vector2(12, -2)
	match k:
		0:
			v.vh([[van.x - 9, van.y + 3], [van.x - 7, van.y - 9], [van.x - 2, van.y - 2], [van.x + 2, van.y - 16], [van.x + 5, van.y - 3], [van.x + 12, van.y - 11], [van.x + 11, van.y + 3]], K.WATER, 2)
			_druppels(v, van, [[4, -22, 2.0], [13, -17, 1.6], [-4, -14, 1.4]], Vector2(0.6, -1.4))
		3:
			for i in 9:                                                               # hij landt: een ster van water op de vlag
				var d := Vector2.RIGHT.rotated(TAU * i / 9.0 + 0.2)
				v.st([[naar.x + d.x * 5, naar.y + d.y * 5], [naar.x + d.x * (12 + i % 3 * 4), naar.y + d.y * (10 + i % 3 * 3)]], 2.6 - i % 2, K.WATER, 2, {"kant": false, "lijn": false})
			v.ov(naar.x, naar.y, 7.0, 6.4, K.WATER, 2, {"bol": true})
			_druppels(v, naar, [[-12, 14, 1.8], [-4, 20, 1.5], [6, 16, 2.0], [14, 21, 1.4], [18, 6, 1.5]], Vector2(0.0, 1.2))
		_:
			for i in 17:                                                              # onderweg, in een boog
				var t := [0.10, 0.48][k - 1] + 0.36 * Ruis.punt(i, 1, 91) as float
				var c := van.lerp(naar, t) + Vector2(0, -150.0 * t * (1.0 - t)) + Vector2(Ruis.punt(i, 2, 91) - 0.5, Ruis.punt(i, 3, 91) - 0.5) * 15.0
				var richt := (naar - van) / 60.0 + Vector2(0, -150.0 * (1.0 - 2.0 * t)) / 60.0
				_druppels(v, c, [[0, 0, 1.2 + 2.2 * Ruis.punt(i, 4, 91)]], richt * 0.7)
	v.omlijn(6)
	return v.plaat(Vector2i(136, 200), _vlak(0.2))

## Het water slaat terug: vier beeldjes. Bij de band komt uit zichzelf een golf omhoog, en die valt over het vlaggetje van Raaf heen.
static func golf(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(88, 262)
	var hoog: float = [14.0, 44.0, 64.0, 30.0][k]
	var top := m + Vector2([0.0, 3.0, -3.0, -6.0][k], -hoog)
	var punten := [[m.x - 17, m.y + 2], [m.x - 11, m.y - hoog * 0.36], [top.x - 6, top.y + 6], [top.x + 1, top.y], [top.x + 9, top.y + 5], [m.x + 12, m.y - hoog * 0.34], [m.x + 19, m.y + 2]]
	v.vh(Vel.vloeiend(punten), K.WATER, func(x: int, y: int) -> int: return 2 + int(x < m.x - 4) + int(y > m.y - 6) - int(x > m.x + 4 and posmod(x + y / 3, 7) < 2))
	if k in [1, 2]:                                                                   # de krul bovenaan, met schuim
		v.slinger([[top.x + 6, top.y + 8], [top.x + 1, top.y + 1], [top.x - 7, top.y + 1], [top.x - 12, top.y + 8], [top.x - 9, top.y + 13]], 6.0 if k == 2 else 4.6, K.WATER, 2)
		for i in 9: v.ov(top.x - 12 + i * 2.3, top.y + 1 + absf(i - 4.0) * 1.3, 2.0, 2.0, K.WATER, 0, {"kant": false, "lijn": false})
	_druppels(v, top, [[[-8, -4, 1.3], [7, -3, 1.2]], [[-15, -3, 1.6], [11, -4, 1.5], [-3, -8, 1.3]], [[-18, 16, 2.0], [-15, 27, 1.7], [-8, 19, 1.5], [13, 2, 1.5]], [[-16, -18, 1.6], [-8, -25, 1.8], [2, -14, 1.5], [9, -20, 1.6], [-13, 4, 1.7]]][k], Vector2(0.0, 1.1 if k > 1 else -1.0))
	v.omlijn(6)
	_op_het_water(v, int(m.x) - 17, int(m.x) + 18, int(m.y) + 2, k, 5)
	return v.plaat(Vector2i(88, 262), _vlak(0.2))

## Een enorme plons, als er iemand in springt: vijf beeldjes. De laatste is alleen nog een kring.
static func plons(p := {}) -> Art.Plaat:
	var v := Vel.new(270, 360)
	var k: int = p.get("beeld", 0)
	var m := Vector2(M.PLONS)
	if k == 4:
		for r: float in [30.0, 20.0]: for i in 90:
			var a := TAU * i / 90.0
			if posmod(i * 7 + int(r), 9) > 2: v.zet(int(m.x + cos(a) * r), int(m.y + sin(a) * r * 0.30), K.WATER, 0 if sin(a) > 0.0 else 2)
		return v.plaat(M.PLONS, _vlak(0.2))
	var hoog: float = [20.0, 54.0, 66.0, 34.0][k]
	var wijd: float = [15.0, 21.0, 27.0, 31.0][k]
	var n := 7
	var voet := wijd * [0.8, 0.52, 0.56, 0.9][k] as float
	var rand := [[m.x - voet, m.y + 3], [m.x - lerpf(voet, wijd, 0.45), m.y - hoog * 0.24]]
	for i in n:                                                                       # een kroon van tongen water, onderaan smal en bovenaan wijd
		var u := (i + 0.5) / n * 2.0 - 1.0
		var h := hoog * (1.0 - 0.50 * u * u) * (0.80 + 0.32 * Ruis.punt(i, 2, 95))
		rand.append([m.x + u * wijd * 1.24, m.y - h])
		if i < n - 1: rand.append([m.x + (u + 1.0 / n) * wijd * 0.92, m.y - h * (0.52 if k < 3 else 0.30)])
	rand.append_array([[m.x + lerpf(voet, wijd, 0.45), m.y - hoog * 0.24], [m.x + voet, m.y + 3], [m.x, m.y + 5]])
	v.vh(rand, K.WATER, func(x: int, y: int) -> int: return 2 - int(y < m.y - hoog * 0.55) + int(x < m.x - wijd * 0.4) - int(posmod(x * 2 + y / 5, 9) < 2))
	for i in 15:
		var u := Ruis.punt(i, 5, 95) * 2.0 - 1.0
		_druppels(v, m, [[u * wijd * [1.1, 1.3, 1.6, 1.9][k], -hoog * (0.55 + 0.75 * Ruis.punt(i, 6, 95)) + (14.0 if k == 3 else 0.0), 1.2 + 1.5 * Ruis.punt(i, 7, 95)]], Vector2(u * 0.5, -1.0 if k < 2 else 1.1))
	v.omlijn(6)
	_op_het_water(v, int(m.x - wijd), int(m.x + wijd), int(m.y) + 2, k, 7)
	return v.plaat(M.PLONS, _vlak(0.2))
