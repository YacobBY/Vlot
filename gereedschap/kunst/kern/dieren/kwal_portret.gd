# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Kwal, hoort bij kwal.gd: een grote koepel als een lampenkap, met vier kringen van licht erin en haar gezicht eronder, een koraalrode rok van golfjes, en daaronder haar slierten.
## Haar licht doet mee: aan als ze blij is, uit (grijs) als ze sip is of schrikt. Haar rok wappert op, of hangt slap.
const Kwal := preload("res://kern/dieren/kwal.gd")

func maten() -> Dictionary:
	var st: String = {"blij": "aan", "lacht": "aan", "sip": "uit", "schrik": "uit"}.get(gevoel, "")
	C = C.merged(Kwal.STEMMING.get(st, {}), true)
	return {"oog": [14.0, 42.5, 5.2, 6.4], "mond": [52.0, 8.0], "hoed": [20.0, 24.0], "hals": [84.0, 18.0], "wang": [24.0, 50.5], "trek": ["blos"]}

## Een sliert die naar beneden golft, en dunner wordt.
func _sliert(x: float, y: float, breed: float, fase: float, kleur: Color) -> void:
	var een: Array = []
	var twee: Array = []
	for i in 10:
		var t := i / 9.0
		var qy := lerpf(y, 101.0, t)
		var qx := x + sin(fase + t * 5.0) * (1.0 + t * 2.6)
		var w := breed * (1.0 - t * 0.45)
		een.append([qx - w, qy])
		twee.push_front([qx + w, qy])
	d.hoeken(een + twee, kleur, {"rond": 2.4, "rand": 0.45})

func lijf() -> void:
	var f: float = {"blij": 0.8, "lacht": 1.4, "sip": 2.6, "schrik": 3.4, "denkt": 0.3, "boos": 2.0}.get(gevoel, 0.0)
	for q: Array in [[14.0, 2.0, 0.0], [74.0, 2.0, 1.2], [24.0, 2.2, 2.2], [64.0, 2.2, 3.1]]: _sliert(q[0], 66.0, q[1], q[2] + f, C["e"])
	for q: Array in [[33.0, 5.0, 0.6], [55.0, 5.0, 2.4], [44.0, 5.6, 1.5]]: _sliert(q[0], 64.0, q[1], q[2] + f, C["l"])

func kop(m: Dictionary) -> void:
	var op: float = {"blij": -2.0, "lacht": -3.0, "schrik": -4.0, "sip": 2.5, "boos": 1.0}.get(gevoel, 0.0)
	# haar rok, achter en voor de koepel langs
	d.bol(44, 66.0 + op * 0.4, 39.0, 6.5, C["d"], {"e": 2.4, "rand": 0.3})
	d.bol(44, 40, 37.0, 33.0, C["b"], {"e": 2.25, "val": 2, "ytot": 68.0})
	d.bol(44, 62, 36.0, 9.0, C["t"], {"op": true, "e": 2.4, "plat": 0.3})
	d.bol(44, 53.5, 35.0, 9.0, C["b"], {"op": true, "e": 2.4, "plat": 0.3})
	for q: Array in [[44.0, 16.5, 8.0, 5.0], [26.0, 24.0, 6.6, 5.4], [62.0, 24.0, 6.6, 5.4]]:       # kringen van licht
		d.bol(q[0], q[1], q[2], q[3], Kwal.LICHT_IN, {"op": true, "e": 2.0, "toon": Doek.VLAK})
		d.bol(q[0], q[1] + 0.5, q[2] * 0.5, q[3] * 0.5, C["t"], {"op": true, "e": 2.0, "toon": Doek.VLAK})
	_ogen(m)
	_mond(m)
	for i in 9:
		var u := (i - 4) / 4.0
		d.bol(44 + u * 36.0, 69.0 - absf(u) * absf(u) * 3.5 + op * absf(u) + sin(i * 2.4) * 0.6, 5.8, 5.2 - absf(u) * 0.6, C["e"], {"e": 2.1, "rand": 0.45, "val": 2})
	if gevoel in ["blij", "lacht"]:                                                              # haar licht is aan
		for q: Array in [[8, 8, 3, 3], [80, 8, 85, 3], [3, 20, -1, 18], [85, 20, 89, 18], [20, 3, 17, -1], [68, 3, 71, -1]]: d.lijn(q[0], q[1], q[2], q[3], Kwal.STRAAL, 1, false)

func _mondkleur() -> Color: return Color("#A5625C")

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#4A3440"))

## Nadenken: met een sliert tegen haar wang.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[70, 99], [74, 84], [68, 72], [60, 66], [57, 70], [64, 77], [66, 87], [61, 99]], C["e"], {"glad": 1, "rand": 0.55, "rond": 2.6, "val": 1})
