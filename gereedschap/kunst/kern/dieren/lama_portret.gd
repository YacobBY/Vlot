# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Lama, hoort bij lama.gd: een lichtbruin gezicht in een wolk van wol, banaanoren, een rood halster met kwastjes, en achter haar het mandje met de twee oren. Die oren hebben hun eigen mening:
## bij schrik staan ze recht omhoog, als Lama sip is hangen ze, en als ze nadenkt buigen ze naar haar toe.
const L := preload("res://kern/dieren/lama.gd")

func maten() -> Dictionary:
	return {"oog": [12.0, 55.0, 4.9, 6.2], "mond": [75.5, 5.5], "hoed": [38.0, 18.0], "hals": [86.0, 16.0], "wang": [15.5, 64.5], "lip": 71.0, "trek": ["blos", "wimper"]}

func _vlok(x: float, y: float, r: float, o := {}) -> void: d.bol(x, y, r, r, L.WOL, {"rand": 0.16}.merged(o, true))

func lijf() -> void:
	_mandje()
	d.bol(40, 124, 30, 40, L.WOL, {"e": 2.4})
	for q: Array in [[16, 97, 8], [23, 88, 8], [64, 97, 8], [60, 88, 8], [30, 80, 8], [55, 80, 8], [31, 94, 8], [41, 89, 9], [52, 95, 8]]: _vlok(q[0], q[1], q[2])

## Het mandje op haar rug, rechts achter haar, met wie erin woont.
func _mandje() -> void:
	var st: Array = {"neutraal": [6.0, 40.0, 1.0], "blij": [-4.0, 14.0, 1.06], "sip": [-62.0, 78.0, 0.9], "schrik": [-6.0, 8.0, 1.2], "denkt": [-34.0, -14.0, 1.0], "boos": [-20.0, 30.0, 0.6], "lacht": [-14.0, 26.0, 1.1]}.get(gevoel, [6.0, 40.0, 1.0])
	for i in 2:
		var h := deg_to_rad(float(st[i]))
		var v := Vector2(70.0 + i * 10.0, 72.0)
		var hoog := 15.0 * float(st[2])
		var k := v + Vector2((-0.06 + 0.16 * i) * hoog, -hoog)
		var w := Vector2(sin(h), -cos(h))
		var t := k + w * 15.0 * float(st[2])
		var m := k.lerp(t, 0.5)
		d.hoeken([[v.x - 4.0, v.y], [k.x - 4.8, k.y], [k.x + 4.8, k.y], [v.x + 4.0, v.y]], L.WIE, {"rond": 2.5, "rand": 0.35})
		d.bol(m.x, m.y, 5.0, 9.5 * float(st[2]), L.WIE, {"hoek": rad_to_deg(h), "rand": 0.35})
		d.bol(k.x, k.y, 4.4, 4.6, L.WIE, {"plat": 0.4})
		d.bol(t.x - w.x * 1.0, t.y - w.y * 1.0, 3.8, 4.0, L.WIE_D, {"hoek": rad_to_deg(h), "op": true})
		d.bol(m.x - w.x * 2.0, m.y - w.y * 2.0, 2.3, 6.0, C["e"], {"hoek": rad_to_deg(h), "op": true, "plat": 0.4})
		d.bol(k.x, k.y + 3.0, 2.3, 4.6, C["e"], {"op": true, "plat": 0.4})
	d.bol(74, 72.0, 13.0, 4.4, L.DEKJE, {"rand": 0.3})
	for q: Array in [[68, 70.5], [75, 71.5], [81, 70.0]]: d.stip(q[0], q[1], 1.4, 1.1, L.ROOD)
	d.hoeken([[58, 74], [90, 74], [88, 99], [60, 99]], L.MAND, {"rond": 3.0, "rand": 0.4})
	for r in 3:
		d.lijn(58, 81 + r * 6, 88, 81 + r * 6, L.MAND_D)
		for i in 6: d.lijn(60 + i * 5 + (r % 2) * 2, 78 + r * 6, 60 + i * 5 + (r % 2) * 2, 80 + r * 6, L.MAND_D.lerp(L.MAND, 0.35))
	d.hoeken([[56, 71.5], [90, 71.5], [90, 76.5], [56, 76.5]], L.MAND_D.lerp(L.MAND, 0.3), {"rond": 2.0, "rand": 0.4})
	# het raampje: er brandt licht
	d.hoeken([[72, 80], [84, 80], [84, 92], [72, 92]], L.MAND_D.darkened(0.25), {"toon": Doek.VLAK})
	d.hoeken([[73.2, 81.2], [82.8, 81.2], [82.8, 90.8], [73.2, 90.8]], Color("#FFE7A3"), {"toon": Doek.VLAK})
	d.lijn(77.5, 81, 77.5, 90, L.MAND_D.darkened(0.25), 1)
	d.lijn(73.5, 85.5, 82.0, 85.5, L.MAND_D.darkened(0.25), 1)

func kop(m: Dictionary) -> void:
	if oor != "hang": _oren()
	for q: Array in [[-19, 50, 7.5], [19, 50, 7.5], [-20, 60, 7.5], [20, 60, 7.5], [-16, 69, 7.0], [16, 69, 7.0], [-15, 40, 8.0], [15, 40, 8.0]]: _vlok(44 + q[0], q[1], q[2])
	d.bol(44, 54, 17.5, 17.0, C["b"], {"e": 2.3, "val": 2})
	d.hoeken([[29, 54], [59, 54], [56.5, 70], [54, 79], [34, 79], [31.5, 70]], C["b"], {"glad": 2, "rond": 5.0, "val": 3})
	_ogen(m)
	var zak := open_ * 0.8 if gevoel != "schrik" else 2.4 + mond * 2.0
	var licht: Color = (C["l"] as Color).lerp(C["b"], 0.25)
	d.bol(44, 76.0 + zak, 8.5, 5.4, licht, {"e": 2.3, "rand": 0.3})
	d.bol(44, 70.5, 12.0, 8.0, licht, {"e": 2.4, "plat": 0.1, "val": 1})
	_halster()
	d.hoeken([[39.5, 65.0], [48.5, 65.0], [46.5, 69.0], [44, 71.0], [41.5, 69.0]], Color("#8A5E50"), {"glad": 1, "rond": 2.0})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 3.2, 67.0, 1.1, 1.2, Color("#5E3C34"))
	_mond(m)
	_pluk()

## Een rood halster over haar neus, met aan elke kant een geel bolletje en een kwastje.
func _halster() -> void:
	d.boog(44, 64.0, 16.0, 3.0, L.ROOD, 3)
	for s: float in [-1.0, 1.0]:
		var zw: float = {"schrik": 2.5, "lacht": 1.5, "blij": 1.0}.get(gevoel, 0.0)
		d.hoeken([[44 + s * 15.0, 67], [44 + s * 19.0, 67], [44 + s * (20.5 + zw), 78 - zw], [44 + s * (14.5 + zw), 78 - zw]], L.ROOD if s < 0.0 else L.BLAUW, {"rond": 1.5, "rand": 0.4})
		for i in 2: d.lijn(44 + s * (16.0 + zw + i * 2.4), 73, 44 + s * (16.0 + zw + i * 2.4), 76 - zw, (L.ROOD if s < 0.0 else L.BLAUW).darkened(0.2))
		d.bol(44 + s * 17.0, 65.5, 3.7, 3.7, L.GEEL, {"rand": 0.4})

## Het plukje wol op haar kop.
func _pluk() -> void:
	var op: float = {"schrik": -3.0, "sip": 1.5}.get(gevoel, 0.0)
	for q: Array in [[-9, 36, 6.5], [9, 36, 6.5], [-5, 30, 7.0], [5, 30, 7.0], [0, 38, 7.0], [0, 27, 6.5]]: _vlok(44 + q[0], q[1] + op, q[2], {"val": 1})

## Banaanoren: krom, met de punten naar elkaar toe. [hoek onder, hoek boven, hoogte].
const OREN := {"rust": [20.0, -14.0], "perk": [12.0, -20.0], "hang": [104.0, 128.0], "plat": [62.0, 50.0], "scheef": [20.0, -14.0]}
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = OREN[oor]
		if oor == "scheef" and s > 0.0: q = [46.0, 62.0]
		var h1 := deg_to_rad(q[0])
		var h2 := deg_to_rad(q[1])
		var v := Vector2(44 + s * 13.0, 36.0)
		var w1 := Vector2(s * sin(h1), -cos(h1))
		var w2 := Vector2(s * sin(h2), -cos(h2))
		var k := v + w1 * 13.0
		var t := k + w2 * 13.0
		d.bol((v.x + k.x) * 0.5, (v.y + k.y) * 0.5, 5.6, 9.6, C["b"], {"hoek": s * q[0], "rand": 0.35})
		d.bol((k.x + t.x) * 0.5, (k.y + t.y) * 0.5, 5.0, 9.0, C["b"], {"hoek": s * q[1], "rand": 0.35})
		d.bol(k.x, k.y, 4.8, 5.0, C["b"], {"plat": 0.4})
		d.bol((v.x + k.x) * 0.5, (v.y + k.y) * 0.5, 2.7, 6.4, C["e"], {"hoek": s * q[0], "op": true, "plat": 0.4})
		d.bol((k.x + t.x) * 0.5 - w2.x, (k.y + t.y) * 0.5 - w2.y, 2.3, 5.6, C["e"], {"hoek": s * q[1], "op": true, "plat": 0.4})

func voor(_m: Dictionary) -> void:
	if oor == "hang": _oren()

## Nadenken: een hoefje tegen haar kin.
func _poot() -> void:
	d.dy = 0.0
	d.bol(17, 97, 10, 9, L.WOL, {"rand": 0.3})
	d.hoeken([[15, 93], [22, 84], [31, 88], [25, 99]], C["b"], {"rand": 0.45, "rond": 3.0})
	d.hoeken([[21, 85], [26, 76], [35, 78], [36, 85], [31, 90]], L.HOEF, {"rand": 0.5, "rond": 2.5, "glad": 1, "val": 1})
