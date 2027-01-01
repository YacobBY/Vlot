# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Otter, hoort bij otter.gd: een breed, glad gezicht met een lichte snuit en kin, snorharen, kleine oren laag opzij, natte glans op zijn kop, en een petje dat achter op zijn hoofd staat.
## Het portret van de pontbaas (otter@pont_portret.gd) erft hiervan, en zet `pont` aan: dan krijgt hij een kapiteinspet en een gestreepte trui.
const Otter := preload("res://kern/dieren/otter.gd")

var pont := false

func maten() -> Dictionary:
	return {"oog": [13.0, 53.5, 4.9, 5.9], "mond": [70.5, 9.0], "hoed": [38.0, 20.0], "hals": [84.0, 22.0], "wang": [22.5, 63.0], "lip": 67.0, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 119, 33, 42, C["b"], {"e": 2.5})
	d.bol(44, 118, 15, 40, C["l"], {"e": 2.4, "plat": 0.3})
	if not pont:
		d.hoeken([[66, 82], [72, 84], [40, 98], [30, 98]], Otter.TAS_D, {"op": true, "rand": 0.4, "rond": 1.5})
		return
	d.bol(44, 119, 34, 42, Otter.WIT, {"e": 2.5})
	for y: float in [87.5, 94.5]: d.hoeken([[8, y], [26, y - 2.0], [44, y - 2.6], [62, y - 2.0], [80, y], [80, y + 3.4], [62, y + 1.4], [44, y + 0.8], [26, y + 1.4], [8, y + 3.4]], Otter.MARINE, {"op": true, "rond": 0.1, "plat": 1.0})
	d.bol(44, 80.5, 20, 5.6, Otter.MARINE, {"e": 2.8, "rand": 0.5, "val": 1})

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [25.5, 37.5], "hang": [30.0, 52], "plat": [29.5, 47]}.get(st, [27.5, 43])
		d.bol(44 + s * q[0], q[1], 6.4, 6.4, C["d"], {"rand": 0.4})
		d.bol(44 + s * q[0], q[1] + 1, 3.6, 3.6, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 51.5, 27.5, 20.5, C["b"], {"e": 2.3, "val": 4})
	d.bol(44, 62, 30, 15.5, C["b"], {"e": 2.3, "plat": 1.0, "val": 3})
	d.hoeken([[44, 59], [52, 62], [61, 62], [71, 65], [70, 71], [59, 79], [29, 79], [18, 71], [17, 65], [27, 62], [36, 62]], C["l"], {"op": true, "glad": 1})
	# natte glans
	d.hoeken([[59, 41], [64, 44], [67.5, 50], [66, 51.5], [62, 46.5], [57.5, 43.5]], Otter.GLANS, {"op": true, "glad": 1})
	d.stip(67.4, 54.6, 1.3, 1.3, Otter.GLANS)
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 7.2, 67.0, 10.5, 7.8, C["l"], {"e": 2.2, "plat": 0.15})
	d.bol(44, 72.0 + open_ * 0.35, 10.0, 6.0, C["l"], {"e": 2.3, "plat": 0.15})
	_neus(44, 61.2, 6.0, 4.2, Color("#35231F"))
	_mond(m)
	var k := Color("#A3887A")
	for s: float in [-1.0, 1.0]:
		var x0 := 44 + s * 15 - (1 if s < 0 else 0)
		d.lijn(x0, 65.5, x0 + s * 13, 62.5, k)
		d.lijn(x0, 68.0, x0 + s * 13, 68.5, k)
		d.lijn(x0 - s, 70.5, x0 + s * 10, 74.0, k)
	if pont: _kapiteinspet()
	else: _petje()

## Hij is vrolijk, ook als er niets is: in rust lacht zijn mond al.
func _mond_zelf(m: Dictionary, laag: float) -> void:
	if gevoel == "neutraal" and mond == 0 and not slaapt:
		for x: float in [43.2, 44.2]: d.lijn(x, m["lip"], x, m["mond"][0], _mondkleur())
		d.boog(44, m["mond"][0] - 0.4, m["mond"][1] * 0.95, -3.4, _mondkleur(), 1)
		return
	super(m, laag)

func _wip() -> float: return {"schrik": -5.0, "sip": 1.5, "lacht": -1.5}.get(gevoel, 0.0)

func _petje() -> void:
	var y := 37.0 + _wip()
	d.bol(46, y - 5, 22.5, 12.5, Otter.PET, {"e": 2.3, "hoek": 5.0})
	d.bol(47, y + 0.6, 20.5, 3.6, Otter.PET_D, {"e": 3.2, "op": true, "hoek": 4.0})
	d.bol(50, y + 3.8, 17.5, 4.2, Otter.PET_D, {"e": 2.3, "hoek": 6.0, "rand": 0.5, "val": 2})
	d.bol(47, y - 17.0, 3.0, 2.0, Otter.PET_D, {"rand": 0.4})
	d.hoeken([[45, y - 9], [56, y - 8], [55.4, y - 1.6], [44.4, y - 2.6]], Otter.BRIEF, {"rand": 0.5, "rond": 1.0})
	d.lijn(45.5, y - 8, 50.0, y - 4.6, Color("#C9B9A6"))
	d.lijn(50.0, y - 4.6, 55.0, y - 7.4, Color("#C9B9A6"))

func _kapiteinspet() -> void:
	var y := 36.5 + _wip()
	d.bol(45, y - 9.5, 27.5, 10.5, Otter.WIT, {"e": 2.5, "hoek": 3.0})
	d.bol(45.5, y - 0.6, 22, 5.0, Otter.MARINE, {"e": 3.6, "rand": 0.3, "hoek": 2.0})
	d.bol(46.5, y + 4.0, 18.5, 4.2, Otter.MARINE_D, {"e": 2.3, "hoek": 3.0, "rand": 0.5, "val": 2})
	d.lijn(30, y + 6, 62, y + 7, Otter.GOUD)
	# een anker
	var x := 46
	d.stip(x + 0.5, y - 7.0, 1.6, 1.6, Otter.GOUD)
	d.lijn(x, y - 6, x, y + 0.5, Otter.GOUD, 1)
	d.lijn(x - 2, y - 4, x + 2, y - 4, Otter.GOUD)
	d.boog(x + 0.5, y + 0.5, 4.0, -2.0, Otter.GOUD, 1)

## Nadenken: een poot tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[54, 91], [67, 87], [74, 98], [56, 98]], C["b"] if not pont else Otter.WIT, {"rand": 0.5, "rond": 3.0})
	if pont: d.hoeken([[56, 92], [69, 89], [70.5, 92], [57, 95.5]], Otter.MARINE, {"op": true, "rond": 0.1})
	d.bol(58, 85.5, 7.5, 6.0, C["t"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(56 + i * 4, 81, 56 + i * 4, 83, (C["t"] as Color).darkened(0.28))

## Zijn ogen zijn bijna zwart: het gewone bruin valt weg tegen zijn vacht.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#281915"))
