# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Twee dingen die de dieren van Hup op hun kop krijgen: de muts van Mier (die van het slakkenhuis: mint, lila boord, gele bol), en de boot van papier als hoed.
const MINT := Color("#93D1BC")
const WIT := Color("#FFFDF6")
const LILA := Color("#BBA4E0")
const LILA_D := Color("#9C85C6")
const GEEL := Color("#FBCB5E")
const PAPIER := Color("#F7F3EB")
const PAPIER_D := Color("#DAD9E4")

## De muts op een ronde kop. t = het stelsel waar de boord midden in zit, r = hoe wijd.
static func muts(d, t: Transform3D, r := 4.6, hoog := 1.0) -> void:
	d._T = t
	d._bol(Vector3(0, 1.4, 0), Vector3(r * 0.97, r * 1.12 * hoog, r * 0.97), MINT, "muts")
	d._kleur(Vector3(0, 2.9, 0), Vector3(12, 0.42, 12), WIT, "muts")
	d._bus(Vector3(0, 0, 0), 1.35, r * 1.08, r * 1.06, LILA, "boord", 1.0)
	for i in 7: d._kleur(Vector3.ZERO, Vector3(12, 12, 0.34), LILA_D, "boord", Vector3(0, i * PI / 7.0, 0))
	d._bol(Vector3(0, 1.4 + r * 1.12 * hoog + 1.0, 0), Vector3(1.9, 1.8, 1.9), GEEL, "pompon")
	d._ruim.append(t * Vector3(0, r * 1.3 * hoog + 6.0, 0))

## Een vlak van papier in het beeld van een rond dier (`z` uit _kijk). De punten staan in het stelsel van de kijker.
static func vlak(z: Dictionary, sx: float, sy: float, punten: Array, k: Color, groep: int) -> void:
	var n: Vector3 = ((punten[1] as Vector3) - punten[0]).cross((punten[2] as Vector3) - punten[0]).normalized()
	if n.x + n.y + n.z < 0.0: n = -n
	var px := func(q: Vector3) -> Vector2: return Vector2((q.x - q.z) * sx, (q.x + q.z - 2.0 * q.y) * sy)
	for i in range(1, punten.size() - 1):
		var a: Vector2 = px.call(punten[0])
		var c: Vector2 = px.call(punten[i])
		var e: Vector2 = px.call(punten[i + 1])
		var opp := (c - a).cross(e - a)
		if absf(opp) < 1e-4: continue
		var r := Rect2(a, Vector2.ZERO).expand(c).expand(e)
		for y in range(maxi(0, floori(r.position.y) - int(z["y0"])), mini(z["h"], ceili(r.end.y) - int(z["y0"]) + 1)):
			for x in range(maxi(0, floori(r.position.x) - int(z["x0"])), mini(z["b"], ceili(r.end.x) - int(z["x0"]) + 1)):
				var q := Vector2(x + int(z["x0"]) + 0.5, y + int(z["y0"]) + 0.5)
				var u := (c - q).cross(e - q) / opp
				var v := (e - q).cross(a - q) / opp
				var t := 1.0 - u - v
				if u < -0.002 or v < -0.002 or t < -0.002: continue
				var p: Vector3 = (punten[0] as Vector3) * u + (punten[i] as Vector3) * v + (punten[i + 1] as Vector3) * t
				var diep := (p.x + p.y + p.z) / 3.0
				var j: int = y * int(z["b"]) + x
				if diep <= z["t"][j]: continue
				z["t"][j] = diep
				z["kl"][j] = k
				z["gr"][j] = groep
				z["n"][j] = n
				z["plooi"][j] = 0.0

## De boot als hoed. m = de bovenkant van de kop, in het stelsel van de kijker; om = hoe scheef; b en h = halve breedte en hoogte.
static func papierhoed(z: Dictionary, sx: float, sy: float, m: Vector3, om := 0.2, b := 9.4, h := 10.5) -> void:
	var u := Vector3(0.7071, 0, -0.7071)
	var v := Vector3(0.7071, 0, 0.7071)
	var c := cos(om)
	var s := sin(om)
	var q := func(x: float, y: float, d: float) -> Vector3: return m + u * (x * c - y * s) + Vector3(0, x * s + y * c, 0) + v * d
	for k: float in [-1.0, 1.0]:
		vlak(z, sx, sy, [q.call(0, h, 0), q.call(b * 0.86 * k, 0.8, 0), q.call(0, 0.4, 4.0)], PAPIER if k > 0.0 else PAPIER_D, 90)
		vlak(z, sx, sy, [q.call(b * k, 2.6, 0.6), q.call(0, 2.2, 5.0), q.call(0, -1.8, 5.3), q.call(b * 0.9 * k, -1.4, 0.6)], PAPIER if k > 0.0 else PAPIER_D, 91)
