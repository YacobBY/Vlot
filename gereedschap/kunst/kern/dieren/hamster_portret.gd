# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Hamster, hoort bij hamster.gd: bijna alleen maar wangen. Goudgeel, met een scheef bakkersmutsje, meel op zijn neus en de banden van zijn geruite schort.
## Hoe blijer hij is, hoe boller zijn wangen; is hij sip, dan zakken ze.
const Hamster := preload("res://kern/dieren/hamster.gd")

func maten() -> Dictionary:
	return {"oog": [13.5, 50.5, 5.0, 6.2], "mond": [68.5, 6.0], "hoed": [31.0, 20.0], "hals": [86.0, 20.0], "wang": [25.0, 66.0], "lip": 64.0, "trek": ["blos", "tand"]}

func lijf() -> void:
	d.bol(44, 115, 30, 42, C["b"], {"e": 2.4})
	d.bol(44, 116, 19, 27, Hamster.SCHORT, {"e": 2.8, "rand": 0.5})
	for x: float in [34.0, 44.0, 54.0]: d.lijn(x - 1, 89, x - 1, 97, Hamster.SCHORT_L, 1)
	for x: float in [35.0, 45.0, 55.0]: d.lijn(x - 1, 89, x - 1, 97, Hamster.SCHORT_L, 1)
	d.lijn(25, 93, 63, 93, Hamster.SCHORT_L, 2)
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 19, 84], [44 + s * 23, 84], [44 + s * 17, 97], [44 + s * 13, 97]], Hamster.SCHORT_D, {"rond": 1.5, "rand": 0.3})

func kop(m: Dictionary) -> void:
	_oren()
	var vol: float = {"blij": 1.0, "lacht": 2.0, "sip": -1.5, "schrik": 0.5}.get(gevoel, 0.0)
	var zak: float = 2.5 if gevoel == "sip" else 0.0
	d.bol(44, 48, 25, 21, C["b"], {"e": 2.3, "val": 3})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 22, 57, 13.5, 14, C["d"], {"e": 2.2, "plat": 0.2})
		d.bol(44 + s * 19.5, 66 + zak, 17.5 + vol, 14.5 + vol * 0.7, C["l"], {"e": 2.25, "rand": 0.25, "val": 2})
	d.bol(44, 66, 15, 13, C["l"], {"e": 2.3, "plat": 0.4})
	d.hoeken([[22, 40], [66, 40], [66, 52], [56, 57], [49, 60], [39, 60], [32, 57], [22, 52]], C["b"], {"op": true, "glad": 1, "plat": 0.5, "rond": 2.0})
	_ogen(m)
	_meel()
	_neus(44, 60.5, 4.2, 3.2, Color("#E08A84"))
	for s: float in [-1.0, 1.0]:
		var k := (C["l"] as Color).darkened(0.24)
		d.lijn(44 + s * 12 - (1 if s < 0 else 0), 63, 44 + s * 19, 61.5, k)
		d.lijn(44 + s * 12 - (1 if s < 0 else 0), 66, 44 + s * 18, 66.5, k)
	_mond(m)
	_muts()

## Een witte veeg over zijn neus, en een paar spatten.
func _meel() -> void:
	d.hoeken([[35, 53], [39, 50.5], [43, 52.5], [47, 49.5], [51, 52], [55, 55], [51, 58.5], [46, 57.5], [41, 60], [37, 57.5]], Hamster.MEEL, {"glad": 1, "op": true, "toon": Doek.VLAK})
	for q: Array in [[33, 48], [57, 50], [59, 60], [60, 61], [30, 59], [24, 74], [25, 75], [26, 74], [64, 73], [38, 47]]: d.px(q[0], q[1] + int(d.dy), Hamster.MEEL)
	d.stip(67, 62, 2.4, 1.6, Hamster.MEEL)

func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "hang")
		var q: Array = {"perk": [20.5, 24.5], "hang": [25.5, 35.0], "plat": [25.0, 31.0]}.get(st, [22.5, 27.5])
		d.bol(44 + s * q[0], q[1], 8.6, 8.8, (C["d"] as Color).lerp(C["b"], 0.4), {"rand": 0.4})
		d.bol(44 + s * (q[0] + 0.6), q[1] + 1.2, 5.0, 5.2, C["e"], {"op": true, "plat": 0.4})

## Het mutsje staat scheef, en is ook al een bolletje deeg.
func _muts() -> void:
	var op: float = {"schrik": -1.5, "lacht": 1.5}.get(gevoel, 1.0)
	for q: Array in [[37.0, 15.0, 9.0, 8.0], [58.0, 14.0, 8.6, 8.0], [47.0, 10.0, 11.0, 9.0], [47.5, 18.0, 13.0, 8.0]]: d.bol(q[0], q[1] + op, q[2], q[3], Hamster.MUTS, {"rand": 0.3})
	for q: Array in [[41, 15, 41, 21], [48, 14, 49, 21], [54, 15, 56, 20]]: d.lijn(q[0], q[1] + op, q[2], q[3] + op, Color("#DDD6E0"))
	d.hoeken([[32.5, 22.5 + op], [60.0, 19.0 + op], [61.5, 27.5 + op], [33.5, 31.0 + op]], Hamster.SCHORT, {"rond": 2.5, "rand": 0.45, "val": 2})
	for i in 4: d.hoeken([[35.5 + i * 6.6, 22.3 + op - i * 0.85], [38.6 + i * 6.6, 21.9 + op - i * 0.85], [39.6 + i * 6.6, 29.8 + op - i * 0.85], [36.5 + i * 6.6, 30.2 + op - i * 0.85]], Hamster.SCHORT_L, {"op": true})

## Nadenken: zijn houten lepel tegen zijn wang.
func _poot() -> void:
	d.dy = 0.0
	var hout := Color("#D0A06A")
	d.hoeken([[66, 74], [69, 74], [63, 98], [59, 98]], hout, {"rond": 1.5, "rand": 0.5})
	d.bol(68.5, 69, 5.2, 7.4, hout, {"hoek": 14.0, "rand": 0.5, "val": 1})
	d.bol(68.8, 68.6, 3.0, 5.0, hout.darkened(0.14), {"hoek": 14.0, "op": true, "plat": 0.5})
	d.bol(62, 91, 6.4, 5.4, Hamster.POOT, {"e": 2.4, "rand": 0.5, "val": 1})
	for i in 2: d.lijn(60 + i * 4, 88, 60 + i * 4, 91, Hamster.POOT.darkened(0.24))
