# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Zeester, hoort bij zeester.gd: een ster met een gezicht, in haar zinken emmer, met twee punten over de rand. Haar punten doen wat bij een ander de oren doen: omhoog als ze blij is, slap als ze sip is.
const Z := preload("res://kern/dieren/zeester.gd")

func maten() -> Dictionary:
	return {"oog": [10.0, 47.5, 5.0, 6.2], "mond": [61.0, 7.0], "hoed": [30.0, 14.0], "hals": [84.0, 20.0], "wang": [17.0, 56.5], "trek": ["blos", "wimper"]}

## Het water en de achterste rand van de emmer.
func lijf() -> void:
	d.bol(44, 82, 42.0, 7.0, Z.ZINK_L, {"e": 2.1, "rand": 0.6})
	d.bol(44, 82.2, 38.5, 5.0, Z.WATER, {"op": true, "e": 2.1, "toon": 1})

func _bij(hoek: float, r: float) -> Vector2: return Vector2(44, 51) + Vector2(cos(deg_to_rad(hoek)), -sin(deg_to_rad(hoek))) * r

func kop(m: Dictionary) -> void:
	# de drie punten die je ziet: [hoek, lengte] van boven, rechts en links
	var st: Array = {"blij": [[92, 40], [30, 42], [150, 42]], "lacht": [[90, 41], [37, 41], [143, 41]], "sip": [[62, 37], [-12, 40], [190, 41]], "schrik": [[90, 42], [47, 40], [133, 40]], "boos": [[90, 39], [3, 41], [177, 41]], "denkt": [[74, 41], [24, 41], [160, 41]]}.get(gevoel, [[90, 40], [17, 42], [163, 42]])
	var p: Array = []
	var q0 := _bij(-24.0, 23.0)
	p.append([q0.x, q0.y])
	for i in 3:
		var arm: Array = [st[1], st[0], st[2]][i]
		var top := _bij(arm[0], arm[1])
		var as_ := (top - Vector2(44, 51)).normalized()
		var dw := as_.orthogonal()
		for w: Array in [[0.90, 3.4], [1.0, 1.4], [1.0, -1.4], [0.90, -3.4]]:                 # een afgeronde punt
			var q := Vector2(44, 51) + as_ * float(arm[1]) * float(w[0]) + dw * float(w[1]) * -1.0
			p.append([q.x, q.y])
		if i < 2:
			var volgende: Array = [st[1], st[0], st[2]][i + 1]
			var k := _bij((float(arm[0]) + float(volgende[0])) * 0.5, 21.5)
			p.append([k.x, k.y])
	var q1 := _bij(204.0, 23.0)
	p.append([q1.x, q1.y])
	p.append([30, 84])
	p.append([58, 84])
	d.hoeken(p, C["b"], {"glad": 2, "rond": 7.0})
	d.bol(44, 52, 22.0, 20.0, C["b"], {"op": true, "e": 2.1, "plat": 0.9, "houd": true})
	for i in 3:                                                                              # noppen, van groot naar klein naar de punt toe
		var arm: Array = [st[1], st[0], st[2]][i]
		for j in 3:
			var q := _bij(arm[0], float(arm[1]) * (0.56 + j * 0.14))
			d.bol(q.x, q.y, 2.2 - j * 0.45, 2.0 - j * 0.4, C["e"], {"op": true, "plat": 0.6})
	for q: Array in [[28, 40], [60, 40], [33, 69], [56, 70], [44, 74]]: d.bol(q[0], q[1], 1.5, 1.4, C["e"], {"op": true, "plat": 0.6})
	_ogen(m)
	_mond(m)

func _mondkleur() -> Color: return Color("#8C4036")

## De voorkant van de emmer, en haar twee punten over de rand.
func voor(_m: Dictionary) -> void:
	var dy := d.dy
	d.dy = 0.0
	var l: Array = []
	for i in 17:
		var x := lerpf(2.0, 86.0, i / 16.0)
		l.append([x, 82.0 + 6.4 * sqrt(maxf(0.0, 1.0 - pow((x - 44.0) / 42.0, 2)))])
	d.hoeken(l + [[83, 101], [5, 101]], Z.ZINK, {"rond": 3.0, "val": 0})
	for i in 16: d.lijn(l[i][0], l[i][1], l[i + 1][0], l[i + 1][1], Z.ZINK_L, 2)
	for i in 16: if i in range(1, 15): d.lijn(l[i][0], float(l[i][1]) + 5.5, l[i + 1][0], float(l[i + 1][1]) + 5.5, Z.ZINK_D)
	for s: float in [-1.0, 1.0]:
		var t := 1.5 if gevoel == "sip" else 0.0
		d.hoeken([[44 + s * 9, 73], [44 + s * 19, 72], [44 + s * 28, 79], [44 + s * 32.5, 91 + t], [44 + s * 31, 95 + t], [44 + s * 27, 94 + t], [44 + s * 19, 86], [44 + s * 10, 84]], C["b"], {"glad": 2, "rond": 5.0, "rand": 0.4, "val": 1})
		for q: Array in [[18.0, 77.5, 2.0], [23.5, 82.5, 1.6], [27.5, 88.0, 1.2]]: d.bol(44 + s * q[0], q[1], q[2], q[2] * 0.9, C["e"], {"op": true, "plat": 0.6})
	d.dy = dy

## Nadenken: een punt tegen haar wang.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[86, 84], [84, 72], [74, 65], [62, 63.5], [59, 66], [62, 69], [70, 72], [74, 84]], C["b"], {"glad": 2, "rond": 5.0, "rand": 0.5, "val": 1})
	for q: Array in [[79, 75, 2.0], [72, 69, 1.6], [66, 66.5, 1.2]]: d.bol(q[0], q[1], q[2], q[2] * 0.9, C["e"], {"op": true, "plat": 0.6})
