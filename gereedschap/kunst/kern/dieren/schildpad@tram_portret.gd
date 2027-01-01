# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Schildpad van de tram, hoort bij schildpad@tram.gd: een smalle oude kop op een lange rimpelnek, zware oogleden met wimpers, een zilveren knotje, een wijnrode pet met een gouden bies, en een wit kraagje met
## een blauw strikje. Ze heeft geen oren: haar oogleden, haar nek en haar pet doen het werk. Schrikt ze, dan zakt haar kop in haar kraag.
const T := preload("res://kern/dieren/schildpad@tram.gd")

func maten() -> Dictionary:
	return {"oog": [11.0, 52.0, 5.2, 5.6], "mond": [67.5, 7.5], "hoed": [38.0, 20.0], "hals": [84.0, 13.0], "wang": [18.5, 62.5], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 108, 43, 36, T.SCHILD, {"e": 2.2})                                       # haar schild, achter haar schouders
	for q: Array in [[9, 86, 9, 10], [79, 86, 9, 10]]:
		d.bol(q[0], q[1], q[2], q[3], T.PLAAT, {"op": true, "e": 2.1, "rand": 0.4})
		d.bol(q[0] + 1.0, q[1] - 2.0, q[2] * 0.5, q[3] * 0.4, T.PLAAT_L, {"op": true, "plat": 0.4})
	d.bol(44, 122, 37, 38, T.RAND, {"e": 2.3, "rand": 0.4})
	d.bol(44, 122, 34, 36, T.ROOD, {"e": 2.5, "rand": 0.5})
	for s: float in [-1.0, 1.0]:                                                       # epauletten
		d.bol(44 + s * 25, 90.5, 8.0, 3.4, T.GOUD, {"rand": 0.6, "hoek": s * 16.0})
		for i in 4: d.lijn(44 + s * (19.5 + i * 3.6), 92.5 + i * 1.0, 44 + s * (20.0 + i * 3.8), 95.5 + i * 1.0, T.GOUD_D)

func kop(m: Dictionary) -> void:
	if gevoel == "schrik": d.dy += 8.0
	# de rimpelnek
	d.hoeken([[35, 60], [53, 60], [54, 78], [56, 92], [32, 92], [34, 78]], C["b"], {"glad": 2, "rond": 5.0, "rand": 0.4})
	for i in 4: d.boog(44, 76.5 + i * 3.6, 8.6 + i * 0.4, -2.0, C["d"])
	# het haar en het knotje
	d.bol(66, 50, 7.5, 7.5, T.ZILVER, {"rand": 0.5})
	d.boog(66.5, 49, 5.0, 2.4, T.ZILVER_D)
	d.boog(66.5, 52.5, 4.0, 2.0, T.ZILVER_D)
	d.bol(44, 46, 23.5, 16, T.ZILVER, {"e": 2.3, "rand": 0.3})
	# haar kop: smal van boven, zachte wangen
	d.bol(44, 60.0, 22.0, 13.5, C["b"], {"e": 2.1, "val": 3})
	d.bol(44, 50.5, 20.5, 18, C["b"], {"e": 2.15})
	d.bol(44, 60.5, 21.0, 12.5, C["b"], {"e": 2.05, "op": true, "plat": 0.6})
	for s: float in [-1.0, 1.0]:
		d.lijn(43.5 + s * 16.0, 68, 43.5 + s * 14.0, 71, C["d"])
		d.lijn(43.5 + s * 19.0, 55, 43.5 + s * 17.0, 56.5, C["d"])
	_ogen(m)
	if open_ > 2.0: d.bol(44, 68.5 + open_ * 0.45, 8.5, 5.4, C["l"], {"e": 2.0, "plat": 0.1})
	d.bol(44, 64.8, 13.0, 7.8, C["l"], {"e": 2.0, "plat": 0.05})
	d.bol(44, 59.5, 5.0, 3.6, C["l"], {"e": 2.0, "toon": Doek.GEWOON})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 2.3, 60.0, 0.9, 1.0, (C["d"] as Color).darkened(0.25))
	_mond(m)

## Zware oogleden met wimpers: ze kijkt op je neer, maar vriendelijk.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var lid := (C["d"] as Color).lerp(C["b"], 0.35)
	var af: float = {"neutraal": -ry * 0.46, "blij": -ry * 0.66, "sip": -ry * 0.24, "denkt": -ry * 0.66, "boos": -ry * 0.24}.get(gevoel, -ry * 1.3)
	if dicht and gevoel != "lacht":                                                # haar hele ooglid
		d.stip(x, y - 0.5, rx + 0.5, ry, lid)
		d.boog(x, y + 2.5, rx * 1.1, -2.6, OOG, 2)
		for i in 3: d.lijn(x + s * (1.5 + i * 2.0), y + 4.0 - i * 0.8, x + s * (2.5 + i * 2.6), y + 6.6 - i * 1.0, OOG)
		return
	if gevoel in ["schrik", "lacht"]: return
	_ooglid(x, y, rx + 0.5, ry + 0.5, s, af, {"sip": 2.6, "boos": -2.6}.get(gevoel, 0.6), lid)
	for ix in range(floori(x - rx - 0.5), ceili(x + rx + 0.5)):                       # de lijn van haar wimpers
		var t := (ix + 0.5 - x) / rx * s
		d.px(ix, floori(y + af + float({"sip": 2.6, "boos": -2.6}.get(gevoel, 0.6)) * t * 0.8 + d.dy) - 1, OOG)
	for i in 3: d.lijn(x + s * (rx - 0.5), y + af + i * 1.3, x + s * (rx + 2.6), y + af - 2.2 + i * 1.5, OOG)

func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"sip": [-4.0, 3.0], "schrik": [-5.0, 1.0], "boos": [-3.0, -3.0], "denkt": [-5.0, 0.6]}.get(gevoel, [-4.2, 1.2])
	for s: float in [-1.0, 1.0]:
		if gevoel == "denkt" and s < 0: continue
		var x: float = 44 + s * float(q[0])
		var y: float = float(q[1]) - float(q[3]) + st[0]
		d.lijn(x - s * 4.0, y - st[1] * 0.5, x + s * 4.4, y + st[1] * 0.5, T.ZILVER_D, 2)

func _mondkleur() -> Color: return Color("#6E5A44")

func voor(_m: Dictionary) -> void:
	var dy := d.dy
	_pet()
	# het kraagje en haar strikje: die blijven waar ze zijn
	d.dy = 0.0
	for s: float in [-1.0, 1.0]: d.hoeken([[44, 87], [44 + s * 12, 83], [44 + s * 15, 87], [44 + s * 12, 94], [44 + s * 3, 93]], T.WIT, {"rand": 0.4, "rond": 2.0, "val": 1, "glad": 1})
	for s: float in [-1.0, 1.0]: d.hoeken([[44, 89.5], [44 + s * 8, 86], [44 + s * 8.5, 93], [44, 90.5]], Color("#466A8C"), {"rand": 0.6, "rond": 1.5})
	d.bol(44, 90, 2.4, 2.6, Color("#33506C"), {"rand": 0.4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 15.5, 95.5, 2.0, 2.0, T.GOUD, {"rand": 0.9})
	d.dy = dy

func _pet() -> void:
	var h: float = {"denkt": 5.0, "schrik": -4.0, "lacht": -3.0}.get(gevoel, 0.0)
	var op: float = {"schrik": -5.0, "blij": -1.0, "lacht": -1.5}.get(gevoel, 0.0)
	var as_ := Vector2(44, 38 + op)
	var zet := func(l: Array) -> Array: return l.map(func(q: Array) -> Array:
		var w := as_ + Vector2(q[0], q[1]).rotated(deg_to_rad(h))
		return [w.x, w.y])
	d.hoeken(zet.call([[-21, -6], [-27, -12], [-27, -18], [-20, -23], [-8, -25.5], [8, -25.5], [20, -23], [27, -18], [27, -12], [21, -6]]), T.ROOD, {"glad": 2, "rond": 5.0, "val": 0})
	d.hoeken(zet.call([[-20, -20.5], [0, -23.5], [20, -20.5], [0, -18.5]]), T.ROOD_L, {"op": true, "glad": 1, "plat": 0.6})
	d.hoeken(zet.call([[-21.5, -9], [21.5, -9], [22, 2], [-22, 2]]), T.ROOD_D, {"rand": 0.5, "rond": 2.5})
	d.hoeken(zet.call([[-21.5, -8.5], [21.5, -8.5], [21.6, -5.8], [-21.6, -5.8]]), T.GOUD, {"op": true, "rond": 1.0})
	d.hoeken(zet.call([[-22, 0], [-12, -2], [12, -2], [22, 0], [17, 5.4], [0, 7.4], [-17, 5.4]]), T.KLEP, {"glad": 1, "rond": 3.0, "val": 2})
	var a: Array = zet.call([[6, 1.6], [15, 2.4]])
	d.lijn(a[0][0], a[0][1], a[1][0], a[1][1], T.KLEP.lightened(0.3), 1)
	var e: Array = zet.call([[0, -7.5]])
	d.bol(e[0][0], e[0][1], 5.6, 5.6, T.GOUD, {"rand": 0.9})
	d.bol(e[0][0], e[0][1], 2.8, 2.8, T.GOUD_D, {"op": true, "plat": 0.4})
	d.px(int(e[0][0] + 1), int(e[0][1] - 3 + d.dy), Color("#FFF6D0"))

## Nadenken: een witte handschoen tegen haar kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[54, 84], [64, 80], [75, 98], [58, 98]], T.ROOD, {"rand": 0.6, "rond": 3.0, "glad": 1})
	d.hoeken([[51.5, 82.5], [62, 78], [64.5, 82], [54, 87]], T.GOUD, {"rand": 0.5, "rond": 1.0})
	d.bol(55.5, 76.5, 6.4, 5.6, T.WIT, {"rand": 0.5, "val": 1})
	for i in 2: d.lijn(52.5 + i * 4, 73.5, 52.5 + i * 4, 76, T.WIT.darkened(0.2))
