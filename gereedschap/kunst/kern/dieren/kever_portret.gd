# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Kever, hoort bij kever.gd: een breed blauw hoofd met een groot bruin gewei, korte voelsprieten, zware wenkbrauwen, zijn glanzende schild als schouders, en een touw over zijn borst.
## Zijn gewei doet mee met het gevoel: wijd open als hij blij is of schrikt, en dichtgeknepen als hij sip of boos is.
const Kever := preload("res://kern/dieren/kever.gd")

func maten() -> Dictionary:
	return {"oog": [13.0, 57.0, 5.0, 6.0], "mond": [73.0, 8.0], "hoed": [42.0, 22.0], "hals": [86.0, 18.0], "wang": [21.5, 68.5], "trek": ["wenkbrauw"]}

func lijf() -> void:
	d.bol(44, 92, 41.0, 31.0, Kever.BLAUW, {"e": 2.5, "rand": 0.3})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 27, 66], [44 + s * 32, 70], [44 + s * 38, 99], [44 + s * 32, 99]], Kever.GROENIG, {"op": true, "glad": 1})
	d.bol(44, 104, 25, 24, C["t"], {"e": 2.5, "rand": 0.4})
	d.bol(44, 104, 15, 20, C["l"], {"e": 2.4, "op": true})
	for i in 15:                                                                            # het touw over zijn schouder
		var t := i / 14.0
		d.bol(lerpf(19.0, 70.0, t), lerpf(79.0, 99.0, t) + sin(t * PI) * 3.0, 3.6, 2.7, Kever.TOUW if i % 2 == 0 else Kever.TOUW_D, {"hoek": 64.0, "rand": 0.4})

func kop(m: Dictionary) -> void:
	_sprieten()
	_gewei()
	d.bol(44, 57, 27.5, 21.5, C["b"], {"e": 2.4, "val": 4})
	d.bol(44, 66, 27.0, 12.5, C["b"], {"e": 2.4, "plat": 0.4})
	d.bol(44, 73.0, 15.0, 7.0, (C["b"] as Color).lerp(Kever.BLAUW_L, 0.55), {"op": true, "e": 2.4})
	d.bol(44, 42.5, 9.0, 3.6, Kever.BLAUW_L, {"op": true, "e": 2.0, "toon": Doek.GEWOON})         # zijn kop glimt
	for s: float in [-1.0, 1.0]: d.stip(44 + s * m["wang"][0], m["wang"][1], 3.8, 2.3, C["e"])
	_ogen(m)
	_mond(m)

## Zijn korte voelsprieten, opzij van zijn kop, met een kammetje aan het eind.
func _sprieten() -> void:
	var op: float = {"perk": -5.0, "hang": 8.0, "plat": 3.0, "scheef": -2.0}.get(oor, 0.0)
	for s: float in [-1.0, 1.0]:
		var l: Array = [Vector2(44 + s * 24, 58), Vector2(44 + s * 32, 57 + op * 0.3), Vector2(44 + s * 37.5, 49 + op)]
		for i in 2: for j in 7:
			var q := (l[i] as Vector2).lerp(l[i + 1], j / 6.0)
			d.bol(q.x, q.y, 1.5, 1.5, C["d"], {"e": 2.0})
		for j in 3: d.bol(44 + s * (36.0 - j * 0.6), 50.5 + op + j * 2.6, 2.6, 1.3, Kever.GEWEI_L, {"e": 2.0, "rand": 0.5})

func _gewei() -> void:
	var w: float = {"blij": 3.0, "lacht": 5.0, "schrik": 7.0, "sip": -4.0, "boos": -5.0}.get(gevoel, 0.0)
	var zak := 6.0 if gevoel == "sip" else 0.0
	for s: float in [-1.0, 1.0]:
		var v := w + (4.0 if gevoel == "denkt" and s > 0.0 else 0.0)
		var l: Array = [Vector2(44 + s * 14, 46), Vector2(44 + s * (27 + v * 0.5), 32 + zak * 0.4), Vector2(44 + s * (28 + v), 17 + zak), Vector2(44 + s * (15 + v * 1.3), 5.5 + zak)]
		var tand: Vector2 = (l[1] as Vector2).lerp(l[2], 0.55)
		var vork: Vector2 = l[2]
		d.hoeken([[tand.x, tand.y - 4.5], [tand.x - s * 15.5, tand.y - 6.5], [tand.x - s * 14.5, tand.y - 3.0], [tand.x - s * 1.0, tand.y + 5.0]], Kever.GEWEI, {"glad": 1, "rond": 2.5, "rand": 0.4})
		d.hoeken([[vork.x - s * 2.0, vork.y + 1.0], [vork.x + s * 1.0, vork.y - 9.0], [vork.x + s * 4.0, vork.y - 8.0], [vork.x + s * 3.5, vork.y + 2.0]], Kever.GEWEI, {"glad": 1, "rond": 2.5, "rand": 0.4})
		_kaak(l, 5.0, 2.0)
		var top: Vector2 = l[3]
		d.bol(top.x + s * 2.4, top.y + 1.6, 5.4, 4.4, Kever.GEWEI_L, {"op": true, "e": 2.0})
		d.bol(tand.x - s * 11.0, tand.y - 4.6, 3.6, 2.8, Kever.GEWEI_L, {"op": true, "e": 2.0})
		d.bol(vork.x + s * 2.4, vork.y - 7.4, 2.8, 3.0, Kever.GEWEI_L, {"op": true, "e": 2.0})

## Een kromme vorm door vier punten, van dik naar dun.
func _kaak(l: Array, ra: float, rb: float) -> void:
	var een: Array = []
	var twee: Array = []
	for i in 19:
		var u := i / 18.0 * 3.0
		var a := mini(int(u), 2)
		var q := (l[a] as Vector2).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, 3)], u - a)
		var n := ((l[a] as Vector2).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, 3)], minf(u - a + 0.04, 1.02)) - q).normalized().orthogonal() * lerpf(ra, rb, pow(i / 18.0, 1.3))
		een.append([q.x + n.x, q.y + n.y])
		twee.push_front([q.x - n.x, q.y - n.y])
	d.hoeken(een + twee, Kever.GEWEI, {"rond": 3.4, "rand": 0.4})

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var lijn := Color("#1B2748")
	if gevoel == "lacht":
		d.boog(x, y + 2.5, 7.0, 5.5, lijn, 2)
		return
	if dicht:
		d.boog(x, y + 1.5, 6.6, -2.6, lijn, 2)
		return
	var r := 8.8 if gevoel != "schrik" else 9.8
	d.stip(x, y, r + 0.6, r + 0.9, (C["b"] as Color).darkened(0.42))
	d.stip(x, y, r, r + 0.3, WIT)
	match gevoel:
		"schrik":
			d.stip(x, y, 3.0, 3.4, lijn)
			d.stip(x + 1.0, y - 1.2, 1.1, 1.1, GLANS)
		"denkt":
			d.stip(x + 2.2, y - 2.4, 4.8, 5.4, lijn)
			d.stip(x + 3.6, y - 4.4, 1.7, 1.7, GLANS)
		_:
			var laag := 1.4 if gevoel in ["sip", "boos"] else 0.5
			d.stip(x - s * 0.8, y + laag, rx, ry, lijn)
			d.stip(x - s * 0.8 + 1.7, y + laag - 2.0, 1.9, 1.9, GLANS)
			if gevoel == "blij": d.stip(x - s * 0.8 - 1.7, y + laag + 2.6, 1.2, 1.2, GLANS)
			var lid := (C["b"] as Color).darkened(0.14)
			if gevoel == "sip": _ooglid(x, y, r, r + 0.3, s, -3.0, 2.6, lid)
			elif gevoel == "boos": _ooglid(x, y, r, r + 0.3, s, -3.4, -3.4, lid)

func _wenkbrauwen(q: Array) -> void: super([q[0], float(q[1]) - 3.6, float(q[2]) + 0.6, q[3]])
func _mondkleur() -> Color: return Color("#1B2748")

## Nadenken: met een werkhandschoen aan zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[55, 99], [73, 99], [70, 88], [57, 88]], C["t"], {"rond": 3.0, "rand": 0.5})
	d.bol(60, 84.5, 8.4, 6.8, Kever.WANT, {"e": 2.4, "rand": 0.55, "val": 1})
	for i in 3: d.lijn(56 + i * 4, 80, 56 + i * 4, 83, Kever.WANT.darkened(0.26))
