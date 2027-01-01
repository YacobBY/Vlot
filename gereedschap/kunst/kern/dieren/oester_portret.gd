# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Oester, hoort bij oester.gd: een zacht gezichtje in een open schelp. Achter haar het parelmoer, onder haar de andere helft, met een gouden slotje.
## Hoe ze zich voelt zie je aan haar schelp: wijd open als ze lacht of schrikt, en als ze sip of boos is zakt de bovenste helft over haar voorhoofd.
const Oester := preload("res://kern/dieren/oester.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 55.0, 5.2, 6.4], "mond": [68.0, 6.5], "hoed": [36.0, 20.0], "hals": [84.0, 20.0], "wang": [20.0, 64.0], "trek": ["blos"]}

## De punten van een geschulpte waaier om (44, y), met stralen rx en ry, van links naar rechts.
func _waaier(y: float, rx: float, ry: float, schulp: float) -> Array:
	var p: Array = []
	const N := 9
	for i in N * 4 + 1:
		var u := i / (N * 4.0)
		var h := PI + PI * u
		var bult: float = absf(sin(u * N * PI)) * schulp
		p.append([44 + cos(h) * (rx + bult), y + sin(h) * (ry + bult)])
	return p

func lijf() -> void:
	var op: float = {"lacht": 4.0, "schrik": 5.0, "blij": 2.0}.get(gevoel, 0.0)
	# de bovenste helft, achter haar: eerst de rand, dan het parelmoer met een zachte glans
	d.hoeken(_waaier(70.0, 39.0, 56.0 + op, 2.6) + [[83, 92], [5, 92]], Oester.SCHELP_L, {"rond": 4.0, "rand": 0.45})
	d.hoeken(_waaier(70.0, 34.5, 50.5 + op, 1.8) + [[78, 92], [10, 92]], Oester.MOER, {"rond": 4.0, "rand": 0.15})
	for i in 7:
		var h := PI + PI * (i + 1) / 8.0
		d.lijn(44 + cos(h) * 20.0, 66 + sin(h) * 30.0, 44 + cos(h) * 33.0, 68 + sin(h) * (48.0 + op), Oester.SCHELP_L.lerp(Oester.MOER, 0.35))
	for i in 3:                                                                              # een zachte glans, als een boogje van licht
		var h := PI + 0.62 + i * 0.16
		d.lijn(44 + cos(h) * 29.0, 68 + sin(h) * (43.0 + op), 44 + cos(h + 0.13) * 29.0, 68 + sin(h + 0.13) * (43.0 + op), Color.WHITE, 2)

func kop(m: Dictionary) -> void:
	for i: int in [-2, 2, -1, 1, 0]: d.bol(44 + i * 9.0, 39.5 + absf(i) * 2.6, 6.2, 5.6, C["e"], {"rand": 0.4, "e": 2.0})
	d.bol(44, 57, 25.5, 19.0, C["b"], {"e": 2.3, "val": 3, "rand": 0.3})
	d.bol(44, 66, 27.5, 13.0, C["b"], {"e": 2.25, "plat": 0.45, "val": 2})
	_ogen(m)
	_mond(m)

## Wat voor haar langs gaat: de onderste helft met haar slotje, en als ze dicht wil de bovenste.
func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	var y: float = {"sip": 80.0, "schrik": 84.0, "lacht": 84.0}.get(gevoel, 82.0)
	var rand: Array = []
	for i in 37:
		var u := i / 36.0
		rand.append([1.0 + u * 86.0, y - 5.0 * absf(u - 0.5) * absf(u - 0.5) * 4.0 - absf(sin(u * 9.0 * PI)) * 2.6])
	d.hoeken(rand + [[84, 99], [4, 99]], Oester.SCHELP, {"rond": 3.0, "rand": 0.5, "val": 2})
	for i in 9: d.bol(5.5 + i * 9.6, y + 1.4 - pow(absf(i - 4) / 4.0, 2.0) * 5.0, 5.0, 2.8, Oester.SCHELP_L, {"e": 2.0, "rand": 0.2})
	for i in 8: d.lijn(10.5 + i * 9.6, y + 4.5 - pow(absf(i - 3.5) / 4.0, 2.0) * 5.0, 14.0 + i * 8.6, 97, Oester.SCHELP_D)
	_slotje(44.0, y + 4.0)
	var zak: float = {"sip": 31.0, "boos": 39.0}.get(gevoel, 0.0)
	if zak <= 0.0: return
	# de bovenste helft zakt over haar heen: dezelfde waaier als achter haar, nu van buiten gezien
	d.hoeken(_waaier(70.0, 39.0, 56.0, 2.6), Oester.SCHELP, {"rond": 4.0, "rand": 0.5, "ytot": zak})
	var half_: float = 39.0 * sqrt(1.0 - pow((70.0 - zak) / 56.0, 2.0))
	for k: int in [-3, -2, -1, 0, 1, 2, 3]: d.lijn(44 + k * half_ * 0.27, zak - 2.0 - absf(k) * 1.1, 44 + k * 4.0, 17 + absf(k) * 1.4, Oester.SCHELP_D)
	for i in 8: d.bol(44 + (i - 3.5) / 3.5 * half_, zak + 1.0 - pow(absf(i - 3.5) / 3.5, 2.0) * 4.0, half_ * 0.17, 3.4, Oester.SCHELP_L, {"e": 2.0, "rand": 0.45, "val": 2})

## Een gouden hangslotje.
func _slotje(x: float, y: float) -> void:
	for i in 20:
		var h := PI + PI * i / 19.0
		for dik in 2: d.px(floori(x + cos(h) * (4.6 - dik)), floori(y + 2.0 + sin(h) * (5.0 - dik)), Oester.GOUD_D, false)
	d.hoeken([[x - 7, y + 2], [x + 7, y + 2], [x + 7, y + 13], [x - 7, y + 13]], Oester.GOUD, {"glad": 0, "rond": 2.5, "rand": 0.55, "val": 1})
	d.stip(x, y + 6.0, 1.8, 1.8, Oester.GOUD_D.darkened(0.25))
	d.lijn(x - 0.5, y + 7, x - 0.5, y + 10, Oester.GOUD_D.darkened(0.25), 1)

func _mondkleur() -> Color: return Color("#A55B62")

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#44304A"))

## Nadenken: haar flapje voor haar mond. Ze zegt niets.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[62, 99], [60, 86], [55, 76], [58, 70], [67, 72], [75, 82], [76, 99]], C["b"], {"glad": 1, "rond": 3.0, "rand": 0.55, "val": 1})
	for q: Array in [[56.5, 73.0], [61.5, 69.5], [67.5, 71.0]]: d.bol(q[0], q[1], 3.4, 3.2, C["e"], {"rand": 0.4})
