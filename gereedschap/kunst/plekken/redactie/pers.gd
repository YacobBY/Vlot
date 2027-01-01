# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De drukpers: een zwaar ijzeren geval met een rood vliegwiel, twee rollen, een bak inkt en een rol papier. Vier beeldjes: alles draait een kwart stukje verder, en er valt een krant in de bak.
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruis := preload("res://kern/ruis.gd")

static func teken(beeld: int) -> Vel:
	var v := Vel.new()
	var k := beeld / 4.0
	# --- het vliegwiel, half achter het frame
	var m := Vector2(20, 224)
	var draai := k * TAU / 6.0
	v._vorm(Rect2(m.x - 38, m.y - 38, 76, 76), func(q: Vector2) -> bool:
		var d := (q - m).length()
		if d > 37.0: return false
		if d > 30.0 or d < 7.0: return true
		var h := fposmod((q - m).angle() - draai + sin(d * 0.09) * 0.35, TAU / 6.0)
		return minf(h, TAU / 6.0 - h) * d < 2.1, R.ROOD, func(x: int, y: int) -> int:
			var d := (Vector2(x + 0.5, y + 0.5) - m).length()
			return 4 if d > 35.0 else (2 if d > 33.0 else 3), {})
	v.ov(m.x, m.y, 4.5, 4.5, R.MESSING, 2, {"bol": true})
	# --- het frame van gietijzer
	v.vh([[10, 292], [10, 284], [19, 277], [25, 214], [19, 176], [24, 152], [80, 152], [85, 176], [79, 214], [85, 277], [94, 284], [94, 292], [72, 292], [66, 268], [52, 256], [38, 268], [32, 292]], R.IJZER, func(x: int, y: int) -> int: return 4 + int(Ruis.wolk(x, y, 9.0, 3) > 0.62))
	v.st([[29, 274], [32, 220], [27, 180], [31, 158]], 1.6, R.IJZER, 2, {"lijn": false, "kant": false})
	v.st([[75, 274], [72, 220], [77, 180], [73, 158]], 1.6, R.IJZER, 6, {"lijn": false, "kant": false})
	for q: Array in [[16, 287], [88, 287], [28, 158], [76, 158]]: v.ov(q[0], q[1], 2.2, 2.2, R.MESSING, 2, {"bol": true})
	# --- de bak met inkt bovenop, en de kleine inktrollen
	v.blok(28, 139, 76, 151, R.NOOT, 3, {"rond": 2.0})
	v.blok(31, 137, 73, 142, R.INKT, 7, {"kant": false})
	for x in range(33, 71): if (x * 3 + beeld * 5) % 17 < 4: v.zet(x, 138, R.INKT, 3)
	for q: Array in [[37, 159, 5.0, 1.0], [47, 156, 5.5, -1.0], [58, 156, 5.5, 1.0], [68, 159, 5.0, -1.0]]: _rol(v, q[0], q[1], q[2], R.INKT, 5, k * q[3], 3)
	# --- het papier: van de rol, tussen de walsen door, naar de vouwtrechter
	var baan := [[14, 252], [25, 232], [31, 210], [36, 199], [52, 197], [69, 195], [75, 206], [75, 218]]
	v.st(baan, 4.0, R.PAPIER, 2)
	# --- de walsen
	_tandkrans(v, 52, 180, 17.5, k, 0.0)
	_tandkrans(v, 52, 214, 17.5, -k, 0.5)
	_rol(v, 52, 180, 14.5, R.STAAL, 2, k, 4)
	_rol(v, 52, 214, 14.5, R.STAAL, 2, -k, 4)
	for i in 9:                                                             # streepjes die over het papier meelopen
		var t := (i + k) / 9.0
		var q := _op(baan, t)
		if q.distance_to(Vector2(52, 180)) > 18.0 and q.distance_to(Vector2(52, 214)) > 18.0: v.ov(q.x, q.y, 1.5, 1.5, R.PAPIER, 5, {"lijn": false, "kant": false, "op": true})
	# --- de rol papier onderaan
	v.ov(16, 264, 15.5, 15.5, R.PAPIER, 1, {"bol": true})
	for d: float in [12.0, 9.0, 6.0]:
		for i in 60:
			var q := Vector2(16, 264) + Vector2.from_angle(i * TAU / 60.0) * (d + fposmod(i / 60.0 - k, 1.0) * 3.0)
			v.zet(int(q.x), int(q.y), R.PAPIER, 4)
	v.ov(16, 264, 3.0, 3.0, R.NOOT, 3)
	# --- de trechter, en een bak met kranten ervoor
	v.vh([[64, 216], [86, 216], [79, 232], [71, 232]], R.MESSING, 3)
	var val: float = [238.0, 245.0, 252.0, 300.0][beeld]
	if val < 260.0: v.vh([[66, val], [84, val - 2], [85, val + 5], [67, val + 7]], R.PAPIER, 1)
	for i in 7:
		var y := 268 - i * 2
		var x := 62 + Ruis.heel(i, 1, 4) % 4
		v.blok(x, y - 2, x + 29, y, R.PAPIER, 2 if i % 2 else 1, {"kant": false})
	v.blok(58, 262, 96, 276, R.NOOT, func(_x: int, y: int) -> int: return 4 if y in [266, 271] else 3)
	# --- een naambordje zonder naam, een rode hendel en een oliekannetje
	v.blok(36, 239, 64, 251, R.MESSING, 3, {"rond": 2.0})
	v.blok(38, 241, 62, 249, R.MESSING, 1, {"lijn": false, "kant": false})
	for q: Array in [[39, 242], [60, 242], [39, 247], [60, 247]]: v.zet(q[0], q[1], R.MESSING, 5)
	# gietijzeren krullen en een kroonlijst
	for s: int in [-1, 1]:
		v.slinger([[52 + s * 4, 129], [52 + s * 14, 126], [52 + s * 22, 131], [52 + s * 18, 136], [52 + s * 13, 132]], 2.4, R.IJZER, 3)
	v.ov(52, 130, 5.0, 6.0, R.MESSING, 2, {"bol": true})
	v.st([[84, 196], [93, 176]], 2.6, R.STAAL, 2)
	v.ov(94, 173, 4.0, 4.0, R.ROOD, 2, {"bol": true})
	v.omlijn()
	return v

## Een rand van tanden om een wals: die van boven en onder grijpen in elkaar.
static func _tandkrans(v: Vel, x: float, y: float, r: float, k: float, schuif: float) -> void:
	v._vorm(Rect2(x - r - 1, y - r - 1, r * 2 + 2, r * 2 + 2), func(q: Vector2) -> bool:
		var d := (q - Vector2(x, y)).length()
		if d > r: return false
		if d < r - 2.4: return true
		return fposmod((q - Vector2(x, y)).angle() / TAU * 20.0 - k + schuif, 1.0) < 0.56, R.MESSING, 4, {})

static func _rol(v: Vel, x: float, y: float, r: float, rij: Array, toon: int, k: float, gaten: int) -> void:
	v.ov(x, y, r, r, rij, toon, {"bol": true})
	v.ov(x, y, r * 0.72, r * 0.72, rij, toon + 1, {"lijn": false, "kant": false})
	for i in gaten:
		var a := (i + k) * TAU / gaten
		v.ov(x + cos(a) * r * 0.48, y + sin(a) * r * 0.48, r * 0.14 + 0.5, r * 0.14 + 0.5, rij, toon + 4, {"lijn": false, "kant": false})
	v.ov(x, y, r * 0.2 + 0.6, r * 0.2 + 0.6, R.MESSING, 2, {"lijn": false})

static func _op(punten: Array, t: float) -> Vector2:
	var lang := 0.0
	for i in punten.size() - 1: lang += Vector2(punten[i][0], punten[i][1]).distance_to(Vector2(punten[i + 1][0], punten[i + 1][1]))
	var over := lang * clampf(t, 0.0, 0.999)
	for i in punten.size() - 1:
		var a := Vector2(punten[i][0], punten[i][1])
		var b := Vector2(punten[i + 1][0], punten[i + 1][1])
		if over <= a.distance_to(b): return a.lerp(b, over / a.distance_to(b))
		over -= a.distance_to(b)
	return Vector2(punten[-1][0], punten[-1][1])
