# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Aalscholver, de lichtwachter, hoort bij aalscholver.gd: een smalle zwarte kop met een kuifje in zijn nek, een witte wang, geel vel om een lange haaksnavel, en groene ogen met een zwaar ooglid. Zijn
## handlamp staat naast hem.
const A := preload("res://kern/dieren/aalscholver.gd")
const GROEN := Color("#5FC7A4")
const GROEN_D := Color("#37917A")

func maten() -> Dictionary:
	return {"oog": [11.0, 45.0, 6.4, 6.6], "mond": [58.0, 8.0], "hoed": [30.0, 16.0], "hals": [84.0, 11.0], "wang": [15.0, 58.0], "trek": []}

func lijf() -> void:
	d.bol(44, 122, 30, 30, C["b"], {"e": 2.4})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 25, 112, 13, 20, A.GLANS, {"rand": 0.5, "hoek": s * -18.0})
		for i in 3: d.boog(44 + s * (22 + i * 4), 96 + i * 1.5, 4.0, 1.8, A.ZWART_D)
	d.hoeken([[37, 54], [51, 54], [52, 72], [57, 86], [60, 99], [28, 99], [31, 86], [36, 72]], C["b"], {"glad": 2, "rond": 4.0})
	_lampje(16)

## Zijn handlamp: koper, met een vlammetje achter glas.
func _lampje(x: float) -> void:
	d.boog(x, 76, 4.5, 5.0, A.KOPER_D, 2)
	d.hoeken([[x - 7.5, 82], [x - 4, 77], [x + 4, 77], [x + 7.5, 82]], A.KOPER, {"glad": 1, "rond": 1.5})
	d.hoeken([[x - 6, 82], [x + 6, 82], [x + 7, 94], [x - 7, 94]], A.LICHT_, {"glad": 1, "rond": 1.0, "rand": 0.3})
	d.stip(x, 88.5, 2.6, 4.2, Color("#F7B94C"))
	d.stip(x, 89.5, 1.3, 2.4, Color("#FFFBEA"))
	for s: float in [-1.0, 1.0]: d.lijn(x + s * 6.2, 83, x + s * 7.0, 93, A.KOPER_D)
	d.hoeken([[x - 8.5, 93.5], [x + 8.5, 93.5], [x + 9.5, 99], [x - 9.5, 99]], A.KOPER, {"glad": 1, "rond": 1.5})

func kop(m: Dictionary) -> void:
	var op: float = {"schrik": 6.0, "blij": 2.0, "sip": -3.0, "boos": -2.0}.get(gevoel, 0.0)
	for i in 5:                                                                                    # zijn kuifje
		var h: float = [-58.0, 52.0, -32.0, 28.0, -4.0][i] * (1.0 - op * 0.10)
		var l: float = [7.0, 6.5, 9.0, 8.5, 9.5][i] + op * 0.6
		var w := Vector2(sin(deg_to_rad(h)), -cos(deg_to_rad(h)))
		d.bol(43 + w.x * l * 0.9, 31 + w.y * l * 0.9, 2.5, l, C["b"], {"hoek": h, "rand": 0.4, "e": 1.5})
	d.bol(44, 46, 20.0, 19.0, C["b"], {"e": 2.2, "val": 3})
	d.bol(44, 58, 16.0, 12.0, C["b"], {"e": 2.1, "plat": 0.4})
	d.bol(44, 33, 11.0, 3.2, A.GLANS, {"op": true, "e": 2.0})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 10.5, 60.5, 7.0, 5.8, A.WIT_, {"op": true, "e": 2.1, "hoek": s * 24.0, "plat": 0.3})
	d.bol(44, 55.5, 9.0, 5.6, A.GEEL, {"op": true, "e": 2.1, "plat": 0.3})
	_ogen(m)
	_mond(m)

func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]: _kijker(44 + s * float(q[0]), q[1], q[2], q[3], s)
	var st: Array = {"denkt": [[-3.4, -2.0], []], "sip": [[-3.0, 3.2], [-3.0, 3.2]], "boos": [[-2.0, -3.4], [-2.0, -3.4]], "schrik": [[-5.0, 1.0], [-5.0, 1.0]]}.get(gevoel, [[], []])
	for i in 2:
		if (st[i] as Array).is_empty(): continue
		var s: float = [-1.0, 1.0][i]
		var x: float = 44 + s * float(q[0])
		var y: float = float(q[1]) - float(q[3]) + st[i][0]
		d.lijn(x - s * 5.0, y - st[i][1] * 0.5, x + s * 5.0, y + st[i][1] * 0.5, A.GLANS_L, 2)

## Een groen oog met een kleine zwarte pupil, en een ooglid dat vindt dat het lang duurde.
func _kijker(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if gevoel == "lacht": return d.boog(x, y + 2, rx, 5.0, A.GLANS_L, 2)
	if dicht: return d.boog(x, y + 1.5, rx, -2.8, A.GLANS_L, 2)
	var g := 1.2 if gevoel == "schrik" else 0.0
	d.stip(x, y, rx + 1.0 + g, ry + 1.0 + g, A.ZWART_D)
	d.stip(x, y, rx + g, ry + g, GROEN_D)
	d.stip(x, y - 0.6, rx - 0.6 + g, ry - 1.0 + g, GROEN)
	var pr: float = {"schrik": 2.0, "blij": 4.8, "sip": 4.2}.get(gevoel, 3.9)
	var k: Vector2 = {"denkt": Vector2(1.6, -1.8), "sip": Vector2(0.2, 1.4)}.get(gevoel, Vector2(0.3, 0.6))
	d.stip(x + k.x, y + k.y, pr, pr * 1.08, A.INKT)
	d.stip(x + k.x + pr * 0.36, y + k.y - pr * 0.36, maxf(pr * 0.34, 1.0), maxf(pr * 0.34, 1.0), GLANS)
	var af: float = {"neutraal": -ry * 0.30, "boos": -ry * 0.20, "denkt": -ry * 0.55, "sip": -ry * 0.24}.get(gevoel, -ry * 1.6)
	if af > -ry * 1.1: _ooglid(x, y, rx + 1.0, ry + 1.0, s, af, {"sip": 3.0, "boos": -3.4}.get(gevoel, 0.0), C["b"].lightened(0.10))

## Een lange snavel recht naar je toe, met een haak aan het eind.
func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var zak := open_ * 1.1 if gevoel != "schrik" else 3.0 + mond * 2.8
	if zak > 1.0:
		d.hoeken([[37.0, y], [51.0, y], [49.0, y + 7 + zak], [45.5, y + 13 + zak], [42.5, y + 13 + zak], [39.0, y + 7 + zak]], A.SNAVEL_D, {"glad": 1, "rond": 2.0, "val": 1})
		d.hoeken([[39.0, y], [49.0, y], [47.4, y + 5 + zak], [44, y + 9 + zak], [40.6, y + 5 + zak]], A.KEEL, {"glad": 1, "rond": 2.0})
		if zak > 3.5: d.hoeken([[42.0, y + 3 + zak * 0.4], [46.0, y + 3 + zak * 0.4], [45.2, y + 5.5 + zak], [42.8, y + 5.5 + zak]], TONG, {"glad": 1, "rond": 1.0})
	var kort := minf(zak * 0.9, 7.0)
	d.hoeken([[44, y - 8], [48.6, y - 4], [50.6, y + 1], [48.8, y + 9 - kort * 0.5], [47.2, y + 15 - kort], [45.4, y + 18.5 - kort], [42.6, y + 18.5 - kort], [40.8, y + 15 - kort], [39.2, y + 9 - kort * 0.5], [37.4, y + 1], [39.4, y - 4]], A.SNAVEL_, {"glad": 1, "rond": 3.0, "val": 1, "rand": 0.4})
	d.hoeken([[41.0, y + 14 - kort], [47.0, y + 14 - kort], [46.0, y + 19.5 - kort], [44, y + 21.5 - kort], [42.0, y + 19.5 - kort]], A.SNAVEL_D, {"glad": 1, "rond": 2.0, "rand": 0.4})
	d.lijn(45, y - 5, 45.6, y + 9 - kort, A.SNAVEL_.lightened(0.4))
	for s: float in [-1.0, 1.0]: d.lijn(43.5 + s * 3.0, y - 2, 43.5 + s * 3.0, y, A.SNAVEL_D.darkened(0.3))
	if zak <= 1.0:
		var h: float = {"blij": -2.4, "sip": 2.4, "boos": 1.6, "denkt": 0.0, "neutraal": 0.8}.get(gevoel, 0.0)
		for s: float in [-1.0, 1.0]: d.lijn(44 + s * 7.0, y + 2.0, 44 + s * 11.0, y + 2.0 + h, A.ZWART_D)

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 84], [58, 77], [65, 78], [77, 97], [56, 97]], A.GLANS, {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(57 + i * 4, 84 + i * 1.5, 61 + i * 4, 92 + i * 1.5, A.ZWART_D)
