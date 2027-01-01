# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van het kuiken met de rugzak, hoort bij kuiken@rugzak.gd: een rond geel gezicht met een kuifje en een klein snaveltje, de banden van zijn rugzak over zijn schouders, en achter hem de kaartjes die eruit steken.
const R := preload("res://kern/dieren/kuiken@rugzak.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 51.0, 5.2, 6.4], "mond": [65.0, 6.0], "hoed": [30.0, 18.0], "hals": [86.0, 18.0], "wang": [19.5, 63.0], "trek": ["blos", "wimper"]}

func lijf() -> void:
	for q: Array in [[14, 46, -14.0], [70, 43, 12.0], [25, 38, -5.0], [60, 36, 6.0]]:                       # de kaartjes, met streepjes
		var w := deg_to_rad(q[2])
		var h: Array = []
		for p_: Vector2 in [Vector2(-9, 0), Vector2(9, 0), Vector2(9, 40), Vector2(-9, 40)]:
			var v := Vector2(q[0], q[1]) + p_.rotated(w)
			h.append([v.x, v.y])
		d.hoeken(h, R.KAART, {"rand": 0.5, "rond": 1.0, "val": 1})
		for i in 3:
			var a := Vector2(q[0], q[1]) + Vector2(-5.5, 4.5 + i * 3.6).rotated(w)
			var b := Vector2(q[0], q[1]) + Vector2(5.5 if i != 1 else 2.0, 4.5 + i * 3.6).rotated(w)
			d.lijn(a.x, a.y, b.x, b.y, R.KAART_D)
	d.hoeken([[8, 66], [80, 66], [84, 101], [4, 101]], R.TAS, {"rond": 6.0, "rand": 0.5, "val": 1})
	d.hoeken([[6, 64], [82, 64], [82, 73], [6, 73]], R.TAS_D, {"rond": 4.0, "rand": 0.5, "val": 1})
	d.hoeken([[31, 66], [57, 66], [62, 90], [26, 90]], C["b"], {"glad": 1, "rond": 5.0, "val": 2})
	d.bol(44, 108, 29, 30, C["b"], {"e": 2.3})
	d.bol(44, 104, 15, 14, C["l"], {"op": true, "plat": 0.4})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 19, 81], [44 + s * 24, 83], [44 + s * 21, 101], [44 + s * 16, 101]], R.RIEM, {"op": true, "rand": 0.5, "rond": 1.0})

func kop(m: Dictionary) -> void:
	var op: float = {"schrik": 1.35, "blij": 1.1, "sip": 0.7}.get(gevoel, 1.0)
	for q: Array in [[-24.0, 11.0], [20.0, 12.0], [-3.0, 15.0]]:                                            # zijn kuifje
		var w := Vector2(sin(deg_to_rad(q[0])), -cos(deg_to_rad(q[0])))
		d.bol(44 + w.x * float(q[1]) * 0.8, 33 + w.y * float(q[1]) * 0.8 * op, 3.2, float(q[1]) * 0.8 * op, C["b"], {"hoek": q[0], "rand": 0.4, "e": 1.6})
	d.bol(44, 53, 25.0, 23.0, C["b"], {"e": 2.25, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11.0, 65.0, 13.0, 10.0, C["b"], {"op": true, "e": 2.1, "plat": 0.6})
	for s: float in [-1.0, 1.0]:                                                                            # dons opzij
		for q: Array in [[24.5, 60.0, 62.0], [23.5, 67.0, 92.0]]: d.bol(44 + s * (float(q[0]) - 1.0), q[1], 1.9, 4.4, C["b"], {"hoek": s * float(q[2]), "rand": 0.35, "e": 1.5})
	_ogen(m)
	_mond(m)

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var o: float = [0.0, 2.2, 4.6][clampi(mond, 0, 2)]
	if gevoel == "schrik": o = 2.6 + mond * 1.2
	if gevoel in ["blij", "lacht"]: o += 0.9
	if o > 0.0:
		d.hoeken([[36.5, y - 0.5], [51.5, y - 0.5], [48.5, y + 4.0 + o], [44, y + 5.6 + o], [39.5, y + 4.0 + o]], R.SNAVEL_D, {"glad": 1, "rond": 2.0, "rand": 0.5})
		d.hoeken([[39.0, y], [49.0, y], [46.8, y + 2.8 + o], [44, y + 3.8 + o], [41.2, y + 2.8 + o]], R.MOND, {"op": true, "glad": 1})
		if o > 2.0: d.bol(44, y + 2.0 + o, 2.6, 1.4, TONG, {"op": true})
	else: d.hoeken([[38.0, y], [50.0, y], [46.5, y + 4.0], [44, y + 5.0], [41.5, y + 4.0]], R.SNAVEL_D, {"glad": 1, "rond": 2.0, "rand": 0.5})
	var h: float = {"sip": 1.6, "boos": 1.0}.get(gevoel, 0.0)
	d.hoeken([[44, y - 6.0], [49.5, y - 3.6], [53.0, y + 0.4 + h], [48.0, y + 2.2], [44, y + 3.0], [40.0, y + 2.2], [35.0, y + 0.4 + h], [38.5, y - 3.6]], R.SNAVEL_, {"glad": 1, "rond": 2.5, "rand": 0.5, "val": 1})
	d.lijn(42, y - 3.6, 45, y - 4.0, R.SNAVEL_.lightened(0.4))

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[70, 99], [66, 88], [58, 79], [52, 77], [53, 83], [56, 92], [60, 101]], C["b"], {"glad": 2, "rond": 4.0, "rand": 0.5, "val": 1})
