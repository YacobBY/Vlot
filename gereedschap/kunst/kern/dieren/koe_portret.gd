# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Koe, hoort bij koe.gd: een breed roomwit gezicht met een bruine vlek om een oog, een grote roze neus, lange wimpers, korte horens, een kuif, en haar bel aan een rode band.
const Koe := preload("res://kern/dieren/koe.gd")

func maten() -> Dictionary:
	return {"oog": [15.0, 47.5, 5.2, 6.2], "mond": [75.0, 8.5], "hoed": [28.0, 18.0], "hals": [88.0, 20.0], "wang": [21.5, 58.5], "trek": ["blos", "wimper"]}

func lijf() -> void:
	d.bol(44, 126, 38, 42, C["b"], {"e": 2.5})
	d.bol(72, 104, 13, 14, Koe.BRUIN, {"op": true})
	d.bol(17, 100, 9, 9, Koe.BRUIN, {"op": true})
	d.bol(44, 96, 22, 18, C["b"], {"e": 2.5})
	d.hoeken([[23, 83], [65, 83], [66, 88], [58, 91], [30, 91], [22, 88]], Koe.RIEM, {"rond": 2.0, "rand": 0.4, "op": true})

func kop(m: Dictionary) -> void:
	_oren()
	_hoorns()
	d.bol(44, 45, 26.5, 23, C["b"], {"e": 2.5, "val": 3})
	d.hoeken([[20, 49], [68, 49], [64, 71], [24, 71]], C["b"], {"glad": 1, "rond": 5.0, "val": 2})
	d.bol(28, 42.5, 13.5, 15.5, Koe.BRUIN, {"op": true, "hoek": 12.0})
	_koekuif()
	_ogen(m)
	var zak := open_ if gevoel != "schrik" else 2.0 + mond * 2.6
	# haar onderlip, en daaroverheen de grote neus
	d.bol(44, 74.5 + zak, 15.5, 7.0, Koe.ROZE, {"e": 2.4, "rand": 0.3, "val": 1})
	if zak > 1.0:
		d.bol(44, 74.0 + zak * 0.55, 11.5, 2.5 + zak * 0.6, MOND_D, {"toon": Doek.VLAK, "e": 2.4})
		d.bol(44, 75.0 + zak * 0.98, 7.5, 1.2 + zak * 0.24, TONG, {"toon": Doek.VLAK, "op": true})
	d.bol(44, 66.0, 21.5, 9.6, Koe.ROZE, {"e": 2.5, "rand": 0.25})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 8.5, 64.0, 2.6, 2.0, Koe.ROZE.darkened(0.30))
	if zak <= 1.0: _mondlijn(m)
	_belletje()

func _mondlijn(m: Dictionary) -> void:
	var y: float = m["mond"][0] - 2.0
	var k := Color("#A9666A")
	match gevoel:
		"sip": d.boog(44, y + 3, 7.0, 2.6, k, 2)
		"boos": d.boog(44, y + 2, 6.5, 1.2, k, 2)
		"denkt": d.lijn(40, y + 2, 50, y, k, 2)
		"blij": d.boog(44, y - 1.5, 11.0, -4.4, k, 2)
		_: d.boog(44, y - 0.5, 9.0, -3.0, k, 2)

## Een pluk haar die over haar voorhoofd valt, met een paar punten.
func _koekuif() -> void:
	var op: float = {"perk": -3.0, "hang": 2.0}.get(oor, 0.0)
	var k: Color = Koe.BRUIN.lightened(0.14)
	d.hoeken([[30, 27], [36, 20], [44, 17.5], [52, 19.5], [58, 26], [59, 35 + op * 0.5], [55.5, 41 + op], [53, 34], [49.5, 46 + op], [45.5, 36], [40.5, 44 + op], [37.5, 35], [33, 40 + op], [30.5, 34]], k, {"rond": 4.0, "rand": 0.4, "val": 1})
	for q: Array in [[41, 20, 38, 34], [46, 19, 46, 35], [51, 21, 53, 33]]: d.lijn(q[0], q[1], q[2], q[3], k.darkened(0.14))

func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [28.5, 34.0, -24.0], "hang": [27.5, 49.0, 36.0], "plat": [28.5, 43.0, 18.0]}.get(st, [29.0, 39.5, 6.0])      # [opzij, rij, hoek]
		d.bol(44 + s * q[0], q[1], 12.8, 8.0, Koe.BRUIN if s < 0 else C["b"], {"e": 2.0, "hoek": s * q[2], "rand": 0.4})
		d.bol(44 + s * (q[0] + 1.0), q[1] + 0.8, 8.8, 4.6, C["e"], {"e": 2.0, "hoek": s * q[2], "op": true, "plat": 0.4})

func _hoorns() -> void:
	var k := Koe.HOORN.lightened(0.30)
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 12, 28], [44 + s * 22, 31], [44 + s * 29, 21], [44 + s * 28.5, 7], [44 + s * 23.5, 17], [44 + s * 17, 21]], k, {"glad": 1, "rond": 3.0, "rand": 0.4})
		d.bol(44 + s * 28.0, 9.0, 3.4, 4.0, Koe.HOORN_D, {"op": true})

func _belletje() -> void:
	d.dy = 0.0
	d.bol(44, 87, 3.2, 2.6, Koe.RIEM, {"rand": 0.5})
	d.hoeken([[39, 88], [49, 88], [52, 95], [55, 97], [33, 97], [36, 95]], Koe.GOUD, {"glad": 1, "rond": 2.5, "rand": 0.5, "val": 1})
	d.lijn(40, 91, 42, 91, Koe.GOUD.lightened(0.5), 2)

## Nadenken: een hoef tegen haar kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[58, 90], [72, 88], [80, 98], [60, 98]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(63, 87, 9.0, 7.4, Koe.HOEF_K, {"e": 2.6, "rand": 0.5, "val": 1})
	d.lijn(62, 81, 62, 88, Koe.HOEF_K.darkened(0.3))
