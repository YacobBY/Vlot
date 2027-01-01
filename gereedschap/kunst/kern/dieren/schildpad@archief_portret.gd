# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad_portret.gd"
## Portret van Schildpad van het archief, hoort bij schildpad@archief.gd: een brede oude kop met een zilveren knotje en een lila omslagdoek, kippige ogen zonder bril, en achter haar haar schild, een kast vol laatjes. Haar
## bril ligt erop. Iedereen ziet hem, behalve zij.
const A := preload("res://kern/dieren/schildpad@archief.gd")

func maten() -> Dictionary:
	return {"oog": [11.5, 53.0, 4.6, 5.2], "mond": [68.0, 8.0], "hoed": [34.0, 18.0], "hals": [85.5, 15.0], "wang": [20.5, 63.5], "trek": ["blos"]}

const LADEN := [[13, 66], [75, 66], [5, 84], [83, 84], [22, 82], [66, 82], [27, 62], [61, 62]]

func lijf() -> void:
	d.bol(44, 98, 42.5, 50, C["s"], {"e": 2.15})
	for q: Array in LADEN:                                                         # laatjes: licht hout, een kaartje, een knopje
		d.hoeken([[q[0] - 9.5, q[1] - 7.5], [q[0] + 9.5, q[1] - 7.5], [q[0] + 9.5, q[1] + 7.5], [q[0] - 9.5, q[1] + 7.5]], C["s1"], {"op": true, "rond": 2.0, "rand": 0.8})
		d.hoeken([[q[0] - 5.0, q[1] - 4.5], [q[0] + 5.0, q[1] - 4.5], [q[0] + 5.0, q[1] + 0.5], [q[0] - 5.0, q[1] + 0.5]], A.KAART, {"op": true, "rond": 1.0, "rand": 0.5})
		d.bol(q[0], q[1] + 4.0, 1.9, 1.7, A.KNOP, {"op": true, "rand": 0.7})
	d.bol(44, 113, 43.5, 26, C["r"], {"e": 2.3, "rand": 0.4, "val": 1})
	d.bol(44, 118, 32, 25, C["b"], {"e": 2.3, "rand": 0.5})
	d.hoeken([[34, 60], [54, 60], [55, 80], [60, 97], [28, 97], [33, 80]], C["b"], {"glad": 2, "rond": 6.0, "rand": 0.4})
	for i in 2: d.boog(44, 79.5 + i * 3.6, 9.5 + i * 0.9, -2.2, C["d"])
	_omslagdoek()

func _omslagdoek() -> void:
	d.hoeken([[22, 88], [33, 84], [44, 88], [55, 84], [66, 88], [72, 99], [16, 99]], A.SJAAL_, {"glad": 1, "rond": 4.0, "rand": 0.5, "val": 1})
	for q: Array in [[24, 92], [32, 89.5], [39, 92], [50, 92], [57, 89.5], [64, 92], [28, 96], [36, 96], [52, 96], [60, 96]]:      # gehaakt
		d.boog(q[0], q[1], 2.6, 1.6, A.SJAAL_D)
	d.bol(44, 91.5, 5.0, 4.0, A.SJAAL_D, {"rand": 0.5, "val": 1})

func kop(m: Dictionary) -> void:
	if gevoel == "schrik": d.dy += 8.0
	# het knotje, hoog op haar hoofd
	var op: float = {"schrik": -3.0, "blij": -0.5, "lacht": -1.0, "sip": 1.0}.get(gevoel, 0.0)
	d.bol(44, 22 + op, 11.0, 9.5, A.HAAR, {"rand": 0.5})
	for q: Array in [[44, 20, 7.5, 3.4], [44, 24, 8.5, 3.6]]: d.boog(q[0], q[1] + op, q[2], q[3], A.HAAR_D)
	d.hoeken([[31, 15 + op], [33, 13.5 + op], [60, 26 + op], [59, 28 + op]], A.STEEL, {"rand": 0.6, "rond": 1.0})      # met een potlood erdoor
	d.bol(44, 45, 24.5, 18, A.HAAR, {"e": 2.3, "rand": 0.3})
	d.bol(44, 60.5, 25.0, 15.0, C["b"], {"e": 2.05, "val": 4})
	d.bol(44, 51.5, 21.5, 18.5, C["b"], {"e": 2.15})
	d.bol(44, 61, 24.0, 13.5, C["b"], {"e": 2.05, "op": true, "plat": 0.6})
	# haar scheiding: twee golven boven haar voorhoofd
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44, 31], [44 + s * 12, 30], [44 + s * 22, 36], [44 + s * 24.5, 48], [44 + s * 20.5, 43], [44 + s * 11, 37.5], [44, 37]], A.HAAR, {"glad": 1, "rond": 3.0, "rand": 0.35})
		d.lijn(44 + s * 6, 33.5, 44 + s * 15, 35.5, A.HAAR_D)
		d.lijn(44 + s * 13, 33.0, 44 + s * 20, 38.0, A.HAAR_D)
		d.lijn(43.5 + s * 18.5, 69, 43.5 + s * 16.5, 72, C["d"])
		d.boog(44 + s * 11.5, 61.0, 4.4, -1.4, C["d"])
	_ogen(m)
	if open_ > 2.0: d.bol(44, 69.5 + open_ * 0.45, 9.5, 6.0, C["l"], {"e": 2.0, "plat": 0.1})
	d.bol(44, 65.5, 14.5, 9.0, C["l"], {"e": 2.0, "plat": 0.05})
	d.bol(44, 60.0, 5.5, 4.0, C["l"], {"e": 2.0, "toon": Doek.GEWOON})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 2.5, 60.5, 1.0, 1.1, (C["d"] as Color).darkened(0.35))
	_mond(m)

## Ze tuurt: bij denken en boos knijpt ze haar ogen tot spleetjes.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if dicht or not gevoel in ["denkt", "boos", "neutraal"]: return
	var lid := (C["d"] as Color).lerp(C["b"], 0.45)
	_ooglid(x, y, rx + 0.5, ry + 0.5, s, -ry * (0.62 if gevoel == "neutraal" else 0.30), 0.8, lid)
	if gevoel == "denkt":
		for iy in range(floori(y + ry * 0.35), ceili(y + ry + 1.5)):
			for ix in range(floori(x - rx - 0.5), ceili(x + rx + 0.5)):
				if pow((ix + 0.5 - x) / (rx + 0.6), 2) + pow((iy + 0.5 - y) / (ry + 0.6), 2) <= 1.05: d.px(ix, iy + int(d.dy), lid)

func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"sip": [-3.6, 3.0], "schrik": [-5.5, 1.0], "boos": [-2.4, -3.0], "denkt": [-3.4, -1.0]}.get(gevoel, [-3.8, 1.4])
	for s: float in [-1.0, 1.0]:
		var y: float = float(q[1]) - float(q[3]) + st[0]
		d.lijn(44 + s * (float(q[0]) - 4.0), y - st[1] * 0.5, 44 + s * (float(q[0]) + 4.0), y + st[1] * 0.5, A.HAAR_D, 2)

## Haar bril, op het schild achter haar: een glas ligt, een pootje steekt omhoog.
func voor(_m: Dictionary) -> void:
	var dy := d.dy
	d.dy = 0.0
	for q: Array in [[69.5, 54.0], [79.5, 58.5]]:
		d.bol(q[0], q[1], 5.6, 4.6, A.MONTUUR, {"hoek": 24.0, "toon": 3})
		d.bol(q[0], q[1], 4.1, 3.2, A.GLAS_, {"hoek": 24.0, "toon": 3})
		d.px(int(q[0] + 1), int(q[1] - 2), Color.WHITE)
	d.lijn(74, 55.5, 75.5, 56.5, A.MONTUUR, 2)
	d.lijn(84.5, 59.0, 86.5, 51.0, A.MONTUUR, 1, false)
	d.dy = dy
