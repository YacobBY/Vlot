# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Mier, hoort bij mier.gd: een breed hoofd onder een klein groen hoedje, wenkbrauwen die altijd weten hoe het moet, en haar handen in haar zij.
## Haar voelsprieten doen mee met het gevoel: recht omhoog van schrik, slap langs haar hoofd als ze sip is, en naar voren als ze boos is.
const Mier := preload("res://kern/dieren/mier.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 57.5, 5.0, 6.0], "mond": [70.5, 7.0], "hoed": [42.0, 22.0], "hals": [86.0, 12.0], "wang": [20.0, 67.5], "trek": ["blos"]}

func lijf() -> void:
	for s: float in [-1.0, 1.0]:                                                            # handen in de zij, op dunne mierenarmen
		_buis([Vector2(44 + s * 8, 89), Vector2(44 + s * 27, 88), Vector2(44 + s * 15, 101)], 3.0, 2.9, C["t"])
	d.bol(44, 91, 12.0, 15.5, C["b"], {"e": 2.2, "rand": 0.4})
	d.bol(44, 104, 10.0, 11, C["d"], {"rand": 0.4})

func _mondkleur() -> Color: return Color("#6B2A22")

func kop(m: Dictionary) -> void:
	_sprieten()
	d.bol(44, 58, 25.5, 20.5, C["b"], {"e": 2.25, "val": 4})
	d.bol(44, 66, 26.0, 13.0, C["b"], {"e": 2.2, "plat": 0.45, "val": 2})
	_ogen(m)
	_mond(m)
	_hoedje()

## Waar de knik en de punt van een voelspriet zitten, per stand: [opzij, rij, opzij, rij], eerst links en dan rechts.
const SPRIET := {
	"rust": [[19, 13, 32, 10], [19, 13, 32, 10]], "perk": [[16, 13, 26, 7], [16, 13, 26, 7]], "scheef": [[20, 17, 34, 18], [15, 11, 23, 6]], "hang": [[26, 26, 35, 48], [26, 26, 35, 48]], "plat": [[20, 20, 35, 24], [20, 20, 35, 24]],
}
func _sprieten() -> void:
	for i in 2:
		var s := -1.0 if i == 0 else 1.0
		var q: Array = SPRIET[oor][i]
		if gevoel == "schrik": q = [11, 14, 15, 7]
		_buis([Vector2(44 + s * 9, 34), Vector2(44 + s * q[0], q[1]), Vector2(44 + s * q[2], q[3])], 1.9, 1.5, C["d"])
		d.bol(44 + s * q[2], q[3], 3.6, 3.4, C["b"], {"rand": 0.4})

## Een buis door drie punten.
func _buis(p: Array, ra: float, rb: float, kleur: Color) -> void:
	var een: Array = []
	var twee: Array = []
	var k: Vector2 = (p[1] as Vector2) * 1.5 - ((p[0] as Vector2) + (p[2] as Vector2)) * 0.25      # zo gaat de bocht door het middelste punt
	for i in 13:
		var t := i / 12.0
		var q := (p[0] as Vector2).lerp(k, t).lerp(k.lerp(p[2], t), t)
		var n := ((p[0] as Vector2).lerp(k, t + 0.03).lerp(k.lerp(p[2], t + 0.03), t + 0.03) - q).normalized().orthogonal() * lerpf(ra, rb, t)
		een.append([q.x + n.x, q.y + n.y])
		twee.push_front([q.x - n.x, q.y - n.y])
	d.hoeken(een + twee, kleur, {"rond": 2.4, "rand": 0.4})

## Een klein bolhoedje met een licht lint, een beetje scheef. Van schrik wipt het omhoog.
func _hoedje() -> void:
	var op := -7.0 if gevoel == "schrik" else 0.0
	var om := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(5.0))
		return [45.0 + q.x, 38.5 + op + q.y]
	d.hoeken([om.call(-15, 0), om.call(-15.5, -9), om.call(-11, -17.5), om.call(11, -17.5), om.call(15.5, -9), om.call(15, 0)], Mier.HOED, {"glad": 2, "rond": 5.0})
	d.hoeken([om.call(-15.5, -1), om.call(-15.6, -6), om.call(15.6, -6), om.call(15.5, -1)], Mier.BAND, {"rond": 2.0, "op": true})
	d.bol(45, 39 + op, 22.5, 4.0, Mier.HOED, {"hoek": 5.0, "rand": 0.45, "val": 3, "e": 2.5})

## Ze kijkt altijd een beetje streng, ook als er niets is.
func _wenkbrauwen(q: Array) -> void:
	if gevoel != "neutraal": return super(q)
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * q[0]
		var y: float = q[1] - q[3]
		d.lijn(x - s * 6.0 + 0.5, y - 1.0, x + s * 5.0 + 0.5, y - 4.0, (C["d"] as Color).darkened(0.28), 2)
