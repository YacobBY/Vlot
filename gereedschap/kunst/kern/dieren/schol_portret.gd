# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Schol, hoort bij schol.gd: een breed, plat gezicht met oranje stippen en een zoom van vinnen, een platte pet, en zijn twee ogen scheef naast elkaar. Zijn mond staat ook scheef: hij praat plat.
## Zijn pet doet mee: hij vliegt op van schrik, en zakt over zijn ogen als hij sip is.
const Schol := preload("res://kern/dieren/schol.gd")

func maten() -> Dictionary:
	return {"oog": [14.0, 47.0, 5.2, 6.0], "mond": [70.0, 11.0], "hoed": [30.0, 24.0], "hals": [88.0, 20.0], "wang": [26.0, 62.0], "trek": ["blos"]}

## De zoom van vinnen: een waaier aan elke kant, met een geschulpte rand en stralen. Hij gaat wijd open als Schol blij is, en hangt als hij sip is.
func _zoom(s: float) -> void:
	var wijd: float = {"blij": 2.5, "lacht": 3.5, "schrik": 4.0, "sip": -3.0, "boos": 1.0}.get(gevoel, 0.0)
	var zak: float = {"sip": 7.0, "schrik": -4.0, "blij": -2.0, "lacht": -3.0}.get(gevoel, 0.0)
	var rand: Array = []
	const N := 7
	for i in N * 2 + 1:
		var u := i / (N * 2.0)
		var a := lerpf(-0.86, 0.95, u)
		var bult := 1.6 if i % 2 == 1 else 0.0
		rand.append([44 + s * (cos(a) * (40.0 + wijd) + bult), 66.0 + zak * 0.5 + sin(a) * 38.0])
	d.hoeken([[44, 32]] + rand + [[44, 99]], C["e"], {"rond": 3.0, "rand": 0.5})
	for i in N:
		var q: Array = rand[i * 2 + 1]
		d.lijn(lerpf(44.0, q[0], 0.66), lerpf(64.0, q[1], 0.66), lerpf(44.0, q[0], 0.95), lerpf(64.0, q[1], 0.95), C["t"])

func lijf() -> void:
	for s: float in [-1.0, 1.0]: _zoom(s)
	d.bol(44, 72, 30.5, 48, C["b"], {"e": 2.25, "rand": 0.3})
	for q: Array in [[24, 86, 4.2, 3.6], [58, 89, 4.8, 4.0], [40, 93, 3.4, 2.8], [68, 79, 3.2, 2.8]]: d.bol(q[0], q[1], q[2], q[3], Schol.STIP, {"op": true, "e": 2.0, "plat": 0.4})

func kop(m: Dictionary) -> void:
	d.bol(44, 54, 30.5, 31.0, C["b"], {"e": 2.25, "plat": 0.3})
	d.bol(45, 69.5, 19.0, 10.5, C["l"], {"op": true, "houd": false, "e": 2.3, "plat": 0.2})
	for q: Array in [[17.5, 52, 2.6, 2.4], [70, 47, 3.0, 2.6], [23, 37, 2.4, 2.0], [67, 63, 2.4, 2.2], [20, 69, 2.6, 2.4], [45, 33.5, 2.2, 1.8]]: d.bol(q[0], q[1], q[2], q[3], Schol.STIP, {"op": true, "e": 2.0, "plat": 0.4})
	_ogen(m)
	_mond(m)
	_pet()

## Scheef: het ene oog hoger dan het andere, allebei op een bult.
func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]:
		d.stip(44 + s * m["wang"][0], m["wang"][1] - s * 2.5, 4.2, 2.3, BLOS.lerp(C["b"], 0.15))
		var x: float = 44 + s * float(q[0]) + 1.0
		var y: float = float(q[1]) - s * 4.0
		d.bol(x, y + 0.5, 11.5, 11.0, C["b"], {"rand": 0.55, "val": 2})
		if not dicht and not gevoel in ["lacht", "schrik"]:
			d.stip(x, y, 8.6, 8.4, Color("#FFF9EA"))
		_oog(x, y, q[2], q[3], s)
	_wenkbrauwen(q)

func _wenkbrauwen(q: Array) -> void:
	if gevoel in ["neutraal", "blij", "lacht"]: return
	var k := (C["d"] as Color).darkened(0.25)
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * float(q[0]) + 1.0
		var y: float = float(q[1]) - s * 4.0 - 10.5
		var st: float = {"sip": 3.0, "schrik": 1.0, "boos": -3.5, "denkt": 0.5}[gevoel]
		d.lijn(x - s * 5.0, y - st * 0.5, x + s * 5.0, y + st * 0.5, k, 2)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#3A2C26"))

## Een platte pet met een klep, een beetje scheef.
func _pet() -> void:
	var op: float = {"schrik": -8.0, "lacht": -2.0, "blij": -1.0, "sip": 4.0, "boos": 2.0}.get(gevoel, 0.0)
	var y := 20.0 + op
	d.hoeken([[14, y + 9], [12, y + 1], [22, y - 9], [44, y - 14], [64, y - 11], [75, y - 3], [74, y + 6], [60, y + 9], [30, y + 11]], Schol.PET, {"glad": 1, "rond": 5.0, "rand": 0.35, "val": 2})
	for q: Array in [[30, 9, 36, -11], [46, 9, 45, -13], [61, 7, 55, -12]]: d.lijn(q[0], y + q[1], q[2], y + q[3], Schol.PET_D)
	d.hoeken([[18, y + 8], [32, y + 5.5], [48, y + 5], [62, y + 5], [68, y + 7.5], [58, y + 12.5], [42, y + 14], [26, y + 13]], Schol.PET_D, {"glad": 1, "rond": 3.0, "rand": 0.4, "val": 2})
	d.bol(45, y - 14.0, 3.0, 2.0, Schol.PET_D, {"rand": 0.4})

func _mondkleur() -> Color: return Color("#7E5640")

## Een scheve mond: rechts hoger dan links, en hij praat uit die hoek.
func _mond_zelf(m: Dictionary, _laag: float) -> void:
	var y: float = m["mond"][0]
	var k := _mondkleur()
	if mond == 0 and gevoel != "lacht":
		match gevoel:
			"sip": d.boog(44, y + 3.0, 9.0, 3.6, k, 2)
			"boos": d.lijn(35, y + 3.0, 54, y - 1.0, k, 2)
			"schrik": d.stip(47, y, 3.4, 3.0, MOND_D)
			"denkt": d.lijn(40, y + 2.0, 53, y - 2.0, k, 2)
			_:
				var diep := 4.2 if gevoel == "blij" else 2.6
				for x in range(33, 56):
					var t := (x - 33) / 22.0
					for dik in 2: d.px(x, roundi(y + 1.5 - t * 4.5 + sin(t * PI) * diep) + dik + int(d.dy), k)
		return
	var hoog := 2.2 + open_ * 0.62
	if gevoel == "schrik":
		d.stip(46, y + 1.0 + mond, 4.0 + mond * 1.2, 3.0 + mond * 1.5, MOND_D)
		d.stip(46, y + 2.5 + mond * 1.9, 2.4 + mond * 0.6, 1.0 + mond * 0.4, TONG)
		return
	if gevoel in ["sip", "boos"]:                                                            # dan hangen zijn mondhoeken, ook als hij praat
		for x in range(35, 55):
			var t := (x - 35) / 19.0
			var onder := y + 4.0 - (t * 3.0 if gevoel == "boos" else 0.0)
			var h := sin(t * PI) * hoog * 1.15
			for iy in range(floori(onder - h), ceili(onder + 0.5)): d.px(x, iy + int(d.dy), MOND_D if iy < onder - h * 0.30 or absf(t - 0.5) > 0.32 else TONG)
		return
	for x in range(34, 57):
		var t := (x - 34) / 22.0
		var boven := y + 0.5 - t * 4.5
		var h := sin(pow(t, 0.75) * PI) * hoog * 1.25
		for iy in range(floori(boven - h * 0.25), ceili(boven + h)): d.px(x, iy + int(d.dy), MOND_D if iy < boven + h * 0.58 else TONG)

## Nadenken: met een vin tegen zijn wang.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[60, 99], [62, 86], [68, 75], [75, 72], [76, 80], [82, 78], [80, 88], [74, 99]], C["t"], {"rand": 0.5, "rond": 2.6, "val": 1})
	for q: Array in [[66, 96, 72, 77], [70, 97, 78, 82]]: d.lijn(q[0], q[1], q[2], q[3], C["d"])
