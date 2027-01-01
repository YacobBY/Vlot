# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Haas, hoort bij haas.gd: een smal gezicht met witte wangen en twee grote tanden. Het waait bij hem altijd: zijn oren en zijn sjaal gaan allebei dezelfde kant op.
## Is hij sip, dan is de wind weg, en hangt alles naar beneden.
const Haas := preload("res://kern/dieren/haas.gd")

func maten() -> Dictionary:
	return {"oog": [12.0, 56.0, 4.9, 5.9], "mond": [73.0, 7.0], "hoed": [41.0, 19.0], "hals": [86.0, 15.0], "wang": [18.0, 66.0], "lip": 68.0, "trek": ["blos", "tand"]}

func lijf() -> void:
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	_slip()
	d.dy = 0.0
	d.bol(44, 120, 24, 37, C["b"], {"e": 2.4})
	d.bol(44, 116, 13, 28, C["l"], {"e": 2.4, "plat": 0.3})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	d.bol(44, 84, 20, 6.6, Haas.SJAAL, {"e": 2.5, "val": 2, "rand": 0.3})
	d.boog(44, 86.5, 15, -2.0, Haas.SJAAL.darkened(0.2))

## De slippen van zijn sjaal: achter zijn schouder langs, met de wind mee.
func _slip() -> void:
	var hangt := gevoel == "sip"
	for i in 2:
		var a := Vector2(28, 84)
		var b: Vector2 = [Vector2(3, 69), Vector2(5, 92)][i]
		var k1: Vector2 = [Vector2(19, 92), Vector2(20, 83)][i]
		var k2: Vector2 = [Vector2(12, 74), Vector2(12, 94)][i]
		if hangt: b = [Vector2(19, 99), Vector2(25, 99)][i]; k1 = Vector2(22, 86); k2 = Vector2(20, 92)
		if gevoel in ["blij", "lacht", "schrik"] and i == 0: b.y -= 6.0; k2.y -= 4.0
		_lint(a, k1, k2, b, 4.6, Haas.SJAAL, 1.0)
		if not hangt: _lint(a, k1, k2, b, 4.6, Haas.SJAAL_L, 0.16)

## Een lint langs een bocht; `vanaf` < 1: alleen het laatste stuk, voor de streep en de franje.
func _lint(a: Vector2, k1: Vector2, k2: Vector2, b: Vector2, breed: float, kleur: Color, deel: float) -> void:
	var een: Array = []
	var twee: Array = []
	for i in 11:
		var t := 1.0 - deel + deel * i / 10.0
		var q := a.bezier_interpolate(k1, k2, b, t)
		var n := (a.bezier_interpolate(k1, k2, b, t + 0.03) - q).normalized().orthogonal() * breed * lerpf(0.7, 1.0, t)
		een.append([q.x + n.x, q.y + n.y])
		twee.push_front([q.x - n.x, q.y - n.y])
	d.hoeken(een + twee, kleur, {"rond": 2.4, "rand": 0.4, "val": 1 if deel > 0.9 else 0})

func kop(m: Dictionary) -> void:
	if oor != "hang": _oren()
	for s: float in [-1.0, 1.0]:                                                            # plukjes aan zijn wangen
		d.hoeken([[44 + s * 15, 56], [44 + s * 25, 62], [44 + s * 22, 66], [44 + s * 26, 70], [44 + s * 20, 73], [44 + s * 21, 78], [44 + s * 8, 78]], C["l"], {"glad": 1, "val": 3, "rond": 3.0})
	d.bol(44, 55.5, 21.5, 20.5, C["b"], {"e": 2.3, "val": 3})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 2, 64], [44 + s * 12, 64.5], [44 + s * 24, 60], [44 + s * 24, 72], [44 + s * 14, 79], [44, 79]], C["l"], {"op": true, "glad": 1})
	for q: Array in [[-3.0, 35.0, -30.0], [1.0, 33.5, -8.0], [4.5, 35.5, 14.0]]: d.bol(44 + q[0], q[1], 2.6, 5.2, C["d"], {"hoek": q[2] - (24.0 if oor != "hang" else 0.0), "rand": 0.3})      # een kuifje
	_ogen(m)
	_snuit(44, 71, 11.5, 8.5, C["l"])
	_neus(44, 66.0, 4.0, 2.8, Color("#B5665F"))
	_mond(m)
	for s: float in [-1.0, 1.0]: for i in 2: d.px(int(43.5 + s * (7.0 + i * 2.5)), int(71.0 + i + d.dy), C["d"])      # sproetjes waar zijn snorharen zitten

func voor(_m: Dictionary) -> void:
	if oor == "hang": _oren()

## Waar zijn oren heen waaien: [voet x, voet y, punt x, punt y, hoe ver hij doorbuigt], eerst links en dan rechts.
const OREN := {
	"rust": [[35, 42, 8, 17, -5.0], [53, 39, 28, 7, -6.0]], "perk": [[34, 41, 16, 9, -4.0], [54, 39, 43, 6, -4.0]], "scheef": [[35, 42, 8, 17, -5.0], [54, 39, 60, 6, 2.0]],
	"plat": [[34, 44, 4, 33, -4.0], [51, 39, 18, 17, -6.0]], "hang": [[24, 43, 10, 79, 5.0], [64, 43, 78, 79, -5.0]],
}
func _oren() -> void:
	for i in [1, 0]:
		var q: Array = OREN[oor][i]
		if gevoel == "schrik": q = [[35, 41, 24, 8, -2.0], [53, 41, 64, 8, 2.0]][i]
		_oor(Vector2(q[0], q[1]), Vector2(q[2], q[3]), q[4])

func _oor(a: Vector2, b: Vector2, bocht: float) -> void:
	var k := a.lerp(b, 0.5) + (b - a).normalized().orthogonal() * bocht
	for laag in 2:
		var een: Array = []
		var twee: Array = []
		for i in 13:
			var t := (i / 12.0) if laag == 0 else 0.14 + 0.62 * i / 12.0
			var q := a.lerp(k, t).lerp(k.lerp(b, t), t)
			var n := (a.lerp(k, t + 0.02).lerp(k.lerp(b, t + 0.02), t + 0.02) - q).normalized().orthogonal()
			var w: float = lerpf(5.4, 8.0, sin(minf(t * 1.35, 1.0) * PI * 0.5)) * sqrt(maxf(1.0 - pow(maxf(t - 0.62, 0.0) / 0.40, 2.0), 0.0)) if laag == 0 else 4.2 * sin(i / 12.0 * PI * 0.92 + 0.12)
			een.append([q.x + n.x * w, q.y + n.y * w])
			twee.push_front([q.x - n.x * w, q.y - n.y * w])
		if laag == 0:
			d.hoeken(een + twee, C["b"], {"rond": 3.6, "rand": 0.4, "val": 1 if oor == "hang" else 0})
			var punt: Array = een.slice(9) + twee.slice(0, 4)
			d.hoeken(punt, Haas.PUNT, {"op": true, "rond": 3.0, "plat": 0.2})
		else: d.hoeken(een + twee, C["e"], {"op": true, "rond": 2.6, "plat": 0.4})
