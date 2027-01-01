# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Kikvors, hoort bij kikvors.gd: een kop die bijna te breed is voor het vak, vol wratten, met gouden ogen onder zware oogleden, borstelige grijze wenkbrauwen, een mond van oor tot oor, en een wijnrood vest met gouden knopen.
## Zijn keel doet mee: die zwelt als hij praat, en staat bol als hij boos is.
const Kikvors := preload("res://kern/dieren/kikvors.gd")
const DONKER := Color("#352A22")

func maten() -> Dictionary:
	return {"oog": [20.0, 35.0, 6.4, 4.8], "mond": [62.0, 27.0], "hoed": [22.0, 24.0], "hals": [86.0, 30.0], "wang": [32.0, 55.0], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 124, 45, 46, C["b"], {"e": 2.6})
	for q: Array in [[6.0, 90.0, 2.6], [83.0, 91.0, 2.2]]: d.bol(q[0], q[1], q[2], q[2], C["e"], {"rand": 0.3})
	d.bol(44, 118, 20, 32, C["l"], {"op": true, "e": 2.4, "plat": 0.2})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 38, 84], [44 + s * 30, 78], [44 + s * 20, 86], [44 + s * 1.0, 96], [44 + s * 1.0, 100], [44 + s * 40, 100]], Kikvors.VEST, {"rond": 3.0, "rand": 0.5})
		d.hoeken([[44 + s * 30, 78], [44 + s * 24, 79], [44 + s * 1.0, 92], [44 + s * 1.0, 96], [44 + s * 20, 86]], Kikvors.VEST_D, {"rond": 1.5, "rand": 0.3})
	d.bol(44, 95.0, 2.6, 2.6, Kikvors.GOUD, {"rand": 0.5})

func kop(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	# zijn keel
	var bol := 2.0 + open_ * 0.75 + {"boos": 4.0, "blij": 2.0, "lacht": 1.5, "sip": -2.0, "schrik": -1.0}.get(gevoel, 0.0) as float
	d.bol(44, y + 9.0 + bol * 0.5, 27.0 + bol * 0.9, 10.0 + bol, (C["l"] as Color).lightened(0.12), {"e": 2.3, "val": 2, "rand": 0.25})
	for i in 2: d.boog(44, y + 12.0 + bol * 0.7 + i * 4.0, 15.0 - i * 4.0, -2.0, (C["l"] as Color).darkened(0.10))
	# de bobbels van zijn ogen, en zijn brede kop
	for s: float in [-1.0, 1.0]: d.bol(44 + s * m["oog"][0], m["oog"][1] - 1.0, 14.5, 13.0, C["b"], {"rand": 0.25})
	d.bol(44, 50, 36.0, 18.0, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 57, 41.0, 13.5, C["b"], {"e": 2.4, "plat": 0.5, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * m["oog"][0], m["oog"][1], 13.0, 11.5, C["b"], {"plat": 0.9})
	d.bol(44, 69.5, 34.0, 7.0, C["l"], {"op": true, "houd": false, "e": 2.3, "plat": 0.2})
	for q: Array in [[44.0, 34.0, 2.6, 2.3], [38.5, 29.0, 1.6, 1.4], [50.5, 41.0, 1.9, 1.7], [9.5, 49.0, 2.6, 2.4], [78.0, 47.5, 2.8, 2.5], [14.5, 42.0, 1.7, 1.5], [70.5, 54.5, 1.9, 1.7], [18.5, 55.5, 1.8, 1.6], [33.5, 46.5, 1.6, 1.4], [5.5, 57.0, 1.7, 1.6], [82.0, 56.0, 1.8, 1.7]]:
		d.bol(q[0], q[1], q[2], q[3], C["e"], {"rand": 0.75, "e": 2.0, "toon": Doek.LICHT})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 5.0, 50.5, 1.4, 1.1, (C["d"] as Color).darkened(0.2))
	_ogen(m)
	_mond(m)

## Een gouden oog met een liggende pupil, en een zwaar lid.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var b: Color = C["b"]
	if dicht and gevoel != "lacht" or gevoel == "lacht":
		d.bol(x, y, 9.8, 8.6, C["t"], {"e": 2.0, "rand": 0.45, "plat": 0.4})
		if gevoel == "lacht": d.boog(x, y + 2.5, 7.0, 5.0, DONKER, 2)
		else: d.boog(x, y + 1.5, 7.0, -3.0, DONKER, 2)
		return
	var r := 9.4 if gevoel != "schrik" else 10.6
	d.stip(x, y, r + 1.0, r - 0.4, (C["d"] as Color).darkened(0.32))
	d.stip(x, y, r, r - 1.4, Kikvors.IRIS)
	d.stip(x - 1.0, y + r * 0.62, r * 0.66, 1.4, Kikvors.IRIS.darkened(0.13))
	match gevoel:
		"schrik":
			d.stip(x, y, 3.6, 3.2, DONKER)
			d.stip(x + 1.2, y - 1.2, 1.1, 1.1, GLANS)
			return
		"denkt":
			d.stip(x + 2.0, y - 2.2, rx - 0.6, ry - 0.4, DONKER)
			d.stip(x + 4.0, y - 3.6, 1.5, 1.4, GLANS)
		_:
			d.stip(x, y + (1.0 if gevoel in ["sip", "boos"] else 0.4), rx, ry, DONKER)
			d.stip(x + 2.4, y - (0.6 if gevoel in ["sip", "boos"] else 1.6), 1.8, 1.6, GLANS)
			if gevoel == "blij": d.stip(x - 2.4, y + 2.4, 1.1, 1.0, GLANS)
	var af: Array = {"neutraal": [-2.6, 0.8], "blij": [-4.8, 0.6], "sip": [-1.6, 3.4], "denkt": [-5.4, 0.6], "boos": [-1.8, -3.4]}[gevoel]
	_ooglid(x, y, r + 0.6, r - 0.6, s, af[0], af[1], b.lerp(C["d"], 0.45))

## Borstelige grijze wenkbrauwen, die precies zeggen wat hij ervan vindt.
func _wenkbrauwen(q: Array) -> void:
	for s: float in [-1.0, 1.0]:
		var st: Array = {"neutraal": [-8.5, 1.0], "blij": [-11.0, 1.6], "lacht": [-10.0, 1.6], "sip": [-8.5, 5.0], "schrik": [-13.5, 2.0], "denkt": [-12.0, 1.0] if s > 0.0 else [-8.5, -1.0], "boos": [-7.5, -4.5]}[gevoel]
		var x: float = 44 + s * float(q[0])
		var y: float = float(q[1]) + st[0]
		var p: Array = []
		for w: Array in [[-10.0, 0.5], [-9.0, -2.4], [-3.0, -3.0], [3.0, -3.4], [8.0, -4.6], [12.0, -3.4], [9.0, 0.2], [3.0, 1.8], [-4.0, 2.2]]: p.append([x + s * w[0], y + w[1] - st[1] * 0.5 * (-w[0] / 10.0)])
		d.hoeken(p, Kikvors.BRAUW, {"rond": 1.8, "rand": 0.5, "glad": 1})
		for i in 3: d.lijn(x + s * (-5.0 + i * 5.0), y - 1.6 + st[1] * 0.04 * (-5.0 + i * 5.0), x + s * (-3.0 + i * 5.0), y + 0.6, Kikvors.BRAUW.darkened(0.16))

func _mondkleur() -> Color: return Kikvors.LIJN

func _mond_zelf(m: Dictionary, _laag: float) -> void:
	var y: float = m["mond"][0]
	var b: float = m["mond"][1]
	var k := Kikvors.LIJN
	if gevoel == "lacht": return _lach(44, y - 3.5, b * 1.02, open_ + 4.5)
	if mond == 0:
		match gevoel:
			"sip": d.boog(44, y + 3.0, b * 0.95, 4.6, k, 2)
			"boos": d.boog(44, y + 1.0, b * 0.92, 2.2, k, 2)
			"denkt": d.lijn(22, y + 2.0, 68, y - 1.5, k, 2)
			"schrik": d.stip(44, y + 1.5, 7.0, 3.0, MOND_D)
			"blij": d.boog(44, y - 4.0, b * 1.16, -7.4, k, 2)
			_: d.boog(44, y - 1.0, b * 1.08, -3.8, k, 2)
		if gevoel in ["neutraal", "blij"]: for s: float in [-1.0, 1.0]: d.lijn(44 + s * b * 1.08, y - (1.0 if gevoel == "neutraal" else 4.0), 44 + s * (b * 1.08 + 3.0), y - (3.5 if gevoel == "neutraal" else 7.0), k)
		return
	match gevoel:
		"schrik":
			d.stip(44, y + 1.5 + mond, 9.0 + mond * 3.0, 3.0 + mond * 2.0, MOND_D)
			d.stip(44, y + 3.0 + mond * 2.0, 5.0 + mond, 1.0 + mond * 0.5, TONG)
		"sip", "boos":
			d.stip(44, y + 1.0 + open_ * 0.45, b * 0.72, 1.4 + open_ * 0.55, MOND_D)
			d.stip(44, y + 1.0 + open_ * 0.9, b * 0.44, 0.8 + open_ * 0.2, TONG)
		_: _lach(44, y - 2.0, b * (0.94 if gevoel != "denkt" else 0.6), open_ + 2.0)

## Nadenken: een hand met ronde vingertoppen tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[58, 92], [72, 88], [82, 99], [60, 99]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(62, 88, 8.0, 6.0, C["t"], {"rand": 0.5, "val": 1})
	for i in 4:
		d.hoeken([[53.5 + i * 5.0, 86], [57.5 + i * 5.0, 86], [56.5 + i * 5.2, 78], [53.5 + i * 5.2, 78]], C["t"], {"rand": 0.35, "rond": 1.5})
		d.bol(55.0 + i * 5.2, 77.0 + absf(i - 1.5) * 1.2, 2.9, 3.0, C["t"], {"rand": 0.5})
