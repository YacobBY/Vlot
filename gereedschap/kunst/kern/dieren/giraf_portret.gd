# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Giraf, hoort bij giraf.gd: een smal geel gezicht met bruine vlakken op zijn hals, twee hoorntjes, oren opzij, lange wimpers, wenkbrauwen die altijd sorry zeggen, en de blauwe sjaal
## die zo lang is dat hij de hele onderkant vult.
const G := preload("res://kern/dieren/giraf.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 50.0, 4.9, 6.2], "mond": [75.0, 6.0], "hoed": [34.0, 17.0], "hals": [84.0, 12.0], "wang": [15.5, 60.5], "trek": ["blos", "wimper"]}

func _plek(punten: Array, kleur: Color = G.VLAK) -> void: d.hoeken(punten, kleur, {"op": true, "rond": 1.5})

func lijf() -> void:
	d.hoeken([[33, 62], [55, 62], [56, 78], [58, 97], [30, 97], [32, 78]], C["b"], {"glad": 1, "rond": 5.0})
	_plek([[30, 74], [37, 74], [40, 80], [36, 85], [30, 84]])
	_plek([[41.5, 77], [48, 78], [50, 84], [45, 88], [39, 86]], G.VLAK_D)
	_plek([[51, 75], [58, 74], [58, 82], [52, 83]])
	_plek([[52.5, 85.5], [59, 84], [59, 91], [52, 91]], G.VLAK_D)
	_wikkels()

## De sjaal: drie wikkels op elkaar, en een slip die naar voren hangt.
func _wikkels() -> void:
	d.bol(44, 102.0, 29, 9.5, G.SJAAL_D, {"e": 2.6, "rand": 0.45})
	d.bol(44, 92.0, 22, 6.6, G.SJAAL, {"e": 2.6, "rand": 0.45, "val": 2})
	for q: Array in [[92.0, 22.0, 0.0]]:                       # gebreid: schuine steekjes
		for i in 9:
			var x: float = 44 + (i - 4) * (float(q[1]) * 0.22) + q[2]
			d.lijn(x, q[0] - 1.5, x + 1.5, q[0] + 1.5, G.SJAAL.darkened(0.16))
	d.hoeken([[58, 90], [68, 87], [74, 92], [76, 99], [61, 99]], G.SJAAL, {"rond": 2.5, "rand": 0.5, "val": 1, "glad": 1})
	_plek([[58, 95.0], [78, 92.5], [78, 95.5], [58, 98.0]], G.STREEP)

func kop(m: Dictionary) -> void:
	d.dy -= 4.0                                   # zijn kop zit hoog: dan zie je zijn hals
	if oor != "hang": _oren()
	_hoorns()
	d.bol(44, 46, 18.0, 17.5, C["b"], {"e": 2.3, "val": 3})
	d.hoeken([[27, 46], [61, 46], [58.5, 62], [58, 76], [30, 76], [29.5, 62]], C["b"], {"glad": 2, "rond": 5.0, "val": 4})
	# een vlakje langs elke kaak
	for s: float in [-1.0, 1.0]: _plek([[44 + s * 18.5, 52], [44 + s * 15.5, 54], [44 + s * 15.8, 58], [44 + s * 18.5, 60]], G.VLAK.lerp(C["b"], 0.25))
	_ogen(m)
	var zak := open_ * 0.8 if gevoel != "schrik" else 3.0 + mond * 2.0
	d.bol(44, 77.5 + zak, 11.5, 6.5, C["l"], {"e": 2.4, "rand": 0.3})
	d.bol(44, 70.0, 16.0, 10.0, C["l"], {"e": 2.4, "plat": 0.1, "val": 1})
	for s: float in [-1.0, 1.0]:
		d.stip(44 + s * 6.5, 66.5, 1.5, 2.3, Color("#9A6B58"))
		d.boog(44 + s * 6.5, 64.0, 2.4, 1.2, (C["l"] as Color).darkened(0.12))
	_mond(m)
	d.dy += 4.0

func voor(_m: Dictionary) -> void:
	d.dy -= 4.0
	if oor == "hang": _oren()
	d.dy += 4.0

## Twee hoorntjes met donkere knoppen, en een plukje ertussen.
func _hoorns() -> void:
	var op := {"schrik": -1.5, "sip": 1.0}.get(gevoel, 0.0) as float
	d.hoeken([[40, 33], [38.5, 25 + op], [42, 27 + op], [43, 21 + op], [45.5, 26 + op], [49, 23.5 + op], [48.5, 33]], G.KUIF, {"rond": 2.0, "rand": 0.3})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 5.0, 33], [44 + s * 7.4, 18 + op], [44 + s * 12.0, 18 + op], [44 + s * 12.0, 33]], C["b"], {"rond": 2.5, "rand": 0.3})
		d.bol(44 + s * 10.0, 15.0 + op, 5.0, 5.2, G.KNOP, {"rand": 0.4, "val": 2})

## Oren als spitse bladeren: [hoek van rechtop naar opzij, lengte].
const OREN := {"rust": [84.0, 25.0], "perk": [62.0, 25.0], "hang": [126.0, 25.0], "plat": [102.0, 24.0], "scheef": [86.0, 25.0]}
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = OREN[oor]
		if oor == "scheef" and s > 0.0: q = [58.0, 25.0]
		var w := Vector2(s * sin(deg_to_rad(q[0])), -cos(deg_to_rad(q[0])))
		var dw := Vector2(-w.y, w.x)
		var v := Vector2(44 + s * 15.0, 40.0 if oor != "hang" else 44.0)
		var l: float = q[1]
		var pt := func(a: float, b: float) -> Array: return [(v + w * a * l + dw * b).x, (v + w * a * l + dw * b).y]
		d.hoeken([pt.call(-0.1, -3.6), pt.call(0.25, -7.2), pt.call(0.62, -6.4), pt.call(1.0, 0.0), pt.call(0.62, 6.4), pt.call(0.25, 7.2), pt.call(-0.1, 3.6)], C["b"], {"glad": 2, "rond": 3.0, "rand": 0.35, "val": 1})
		d.hoeken([pt.call(0.08, -2.0), pt.call(0.30, -4.0), pt.call(0.60, -3.4), pt.call(0.84, 0.0), pt.call(0.60, 3.4), pt.call(0.30, 4.0), pt.call(0.08, 2.0)], C["e"], {"glad": 2, "op": true, "rond": 2.5, "plat": 0.3})

## Zijn wenkbrauwen staan aan de binnenkant altijd een beetje hoog: sorry.
func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"neutraal": [-4.0, 2.6], "denkt": [-5.0, 2.2], "sip": [-5.5, 4.4], "schrik": [-7.5, 3.0], "boos": [-2.5, -2.6], "blij": [-5.5, 1.6], "lacht": [-4.5, 2.0]}.get(gevoel, [-4.0, 2.6])
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * q[0]
		var y: float = q[1] - q[3] + st[0] - (2.5 if gevoel == "denkt" and s > 0.0 else 0.0)
		d.lijn(x - s * 4.2, y - st[1] * 0.5, x + s * 4.6, y + st[1] * 0.5, G.KUIF, 2)

## Nadenken: een hoef tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[20, 97], [25, 88], [35, 86], [37, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.hoeken([[25, 88], [27, 81], [35, 80], [38, 87], [34, 91]], G.HOEF, {"rand": 0.5, "rond": 2.5, "glad": 1, "val": 1})
