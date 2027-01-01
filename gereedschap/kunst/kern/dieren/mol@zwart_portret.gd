# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Mol, hoort bij mol@zwart.gd: een ronde zwarte kop, zijn ogen altijd dicht, een lange neus met een roze puntje dat draait naar wat hij hoort, snorharen, een slaapmasker op zijn voorhoofd en de kraag van zijn pyjama.
const M := preload("res://kern/dieren/mol@zwart.gd")
const LICHT := Color("#B9B1CF")

func maten() -> Dictionary:
	return {"oog": [15.5, 52.0, 5.6, 4.0], "mond": [78.0, 6.0], "hoed": [32.0, 20.0], "hals": [86.0, 20.0], "wang": [21.0, 63.0], "trek": []}

func lijf() -> void:
	d.bol(44, 118, 32, 32, M.PYJ, {"e": 2.4})
	for i in 7: d.hoeken([[13 + i * 9.4, 80], [16 + i * 9.4, 80], [14 + i * 10.2, 99], [10.4 + i * 10.2, 99]], M.PYJ_L, {"op": true})
	for s: float in [-1.0, 1.0]: d.hoeken([[44, 90], [44 + s * 15, 82], [44 + s * 21, 88], [44 + s * 8, 96]], M.PYJ_L, {"rand": 0.5, "rond": 1.5, "glad": 1})

func neus() -> Vector2: return {"blij": Vector2(0, -2.0), "lacht": Vector2(0, -2.5), "sip": Vector2(0, 3.0), "schrik": Vector2(0, -3.0), "denkt": Vector2(6.5, -4.0), "boos": Vector2(-2.0, 0.0)}.get(gevoel, Vector2(0.0, 0.0))

func kop(m: Dictionary) -> void:
	# een kop als een molshoop: van boven smal, van onderen breed, met plukjes opzij
	for s: float in [-1.0, 1.0]:
		for q: Array in [[29.0, 62.0, 58.0], [30.0, 69.0, 84.0], [27.5, 75.0, 112.0]]: d.bol(44 + s * (float(q[0]) - 2.0), q[1], 2.2, 5.6, C["b"], {"hoek": s * float(q[2]), "rand": 0.4, "e": 1.5})
	d.bol(44, 47, 22.0, 20.0, C["b"], {"e": 2.2, "val": 2})
	d.bol(44, 62, 28.5, 21.0, C["b"], {"e": 2.2})
	d.bol(44, 55, 21, 14, C["b"], {"op": true, "plat": 0.7})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 20.0, 66.0, 4.6, 2.8, Color("#8A5A74"), {"op": true, "toon": 1})
	_op_zijn_kop()
	_ogen(m)
	_mond(m)
	# zijn neus: lang, recht naar je toe, en hij draait. Hoe dichter bij de punt, hoe lichter
	var n := neus()
	d.bol(44 + n.x * 0.25, 65.5 + n.y * 0.3, 13.0, 9.5, C["l"], {"op": true, "e": 2.1, "plat": 0.1})
	d.bol(44 + n.x * 0.6, 67.0 + n.y * 0.6, 9.2, 7.2, M.SNUIT, {"op": true, "e": 2.1, "plat": 0.1})
	d.bol(44 + n.x, 67.6 + n.y, 5.0, 4.0, M.ROZE_D, {"e": 2.0, "rand": 0.6})
	d.lijn(43.0 + n.x, 65.4 + n.y, 45.5 + n.x, 65.4 + n.y, Color("#FFD3C8"))
	for s: float in [-1.0, 1.0]:
		for q: Array in [[66.0, -4.0], [69.5, 0.0], [73.0, 4.0]]: d.lijn(44 + n.x * 0.6 + s * 12.5, float(q[0]) + n.y * 0.5, 44 + s * 31.0, float(q[0]) + float(q[1]), Color("#A59DBD"), 1, false)

## Zijn handen als schepjes, op de rand van het beeld.
func voor(_m: Dictionary) -> void:
	var dy := d.dy
	d.dy = 0.0
	for s: float in [-1.0, 1.0]:
		if s > 0.0 and gevoel == "denkt": continue
		var q := Vector2(44 + s * 26.0, 93.0 - (3.0 if gevoel in ["blij", "lacht"] else 0.0) - (7.0 if gevoel == "schrik" else 0.0))
		_hand(q, s * 10.0)
	d.dy = dy

func _hand(q: Vector2, draai: float) -> void:
	d.bol(q.x, q.y, 8.4, 8.0, M.ROZE, {"e": 2.3, "rand": 0.5, "hoek": draai, "val": 1})
	for i in 5:
		var h := draai - 50.0 + i * 25.0
		var w := Vector2(sin(deg_to_rad(h)), -cos(deg_to_rad(h)))
		d.bol(q.x + w.x * 9.0, q.y + w.y * 8.8, 1.8, 3.4, M.NAGEL, {"hoek": h, "rand": 0.4})

## Zijn slaapmasker, op zijn voorhoofd geschoven.
func _op_zijn_kop() -> void:
	var op: float = {"schrik": -3.5, "blij": -1.0, "lacht": -1.5, "sip": 2.0, "boos": 1.5}.get(gevoel, 0.0)
	d.hoeken([[17.5, 41 + op], [20, 35 + op], [68, 35 + op], [70.5, 41 + op]], M.MASKER_D, {"op": true, "rond": 1.0})
	var l: Array = [[22, 33], [33, 29.5], [44, 30.5], [55, 29.5], [66, 33], [68, 39], [62, 45], [53, 45.5], [47, 41], [41, 41], [35, 45.5], [26, 45], [20, 39]]
	d.hoeken(l.map(func(q: Array) -> Array: return [q[0], float(q[1]) + op]), M.MASKER, {"glad": 2, "rond": 4.0, "rand": 0.5, "val": 1})
	for i in range(0, 4): d.lijn(float(l[i][0]) + 0.5, float(l[i][1]) + 2.0 + op, float(l[i + 1][0]) + 0.5, float(l[i + 1][1]) + 2.0 + op, M.MASKER_L, 2)

## Altijd dicht. Alleen als hij schrikt gaan ze open, en ook dan ziet hij niets.
func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * float(q[0])
		var y: float = q[1]
		if gevoel == "schrik" and not dicht:
			d.boog(x, y - 5.0, 5.0, 2.6, LICHT, 2)
			d.stip(x, y + 1.0, 2.2, 2.6, C["d"].darkened(0.3))
			d.px(int(x), int(y + d.dy), LICHT)
		elif gevoel in ["blij", "lacht"]: d.boog(x, y + 1, 5.6, 4.4, LICHT, 2)
		elif dicht: d.lijn(x - 5, y + 1, x + 5, y + 1, LICHT, 2)
		elif gevoel == "sip": d.lijn(x - s * 5, y - 1, x + s * 5, y + 3, LICHT, 2)
		elif gevoel == "boos": d.lijn(x - s * 5, y + 3, x + s * 5, y - 1, LICHT, 2)
		elif gevoel == "denkt": d.boog(x, y - 1.0 - s, 5.6, -2.6, LICHT, 2)
		else: d.boog(x, y - 0.5, 5.6, -3.6, LICHT, 2)

func _mond(m: Dictionary) -> void:
	var y: float = float(m["mond"][0]) + neus().y * 0.3
	var o: float = [0.0, 1.8, 3.6][clampi(mond, 0, 2)]
	if gevoel == "schrik": o = 2.4 + mond * 1.1
	if o > 0.0:
		d.bol(44, y + o * 0.5, 4.2 + o * 0.4, 1.2 + o * 0.8, Color("#7C4150"), {"op": true, "toon": 1})
		if o > 2.0: d.bol(44, y + o * 1.0, 2.8, o * 0.36, TONG, {"op": true})
		return
	var h: float = {"blij": -3.6, "lacht": -4.4, "sip": 2.6, "boos": 1.6, "denkt": -0.8}.get(gevoel, -2.0)
	d.boog(44, y + (0.0 if h < 0.0 else 2.0), 6.0, h, LICHT.darkened(0.18), 2)

## Nadenken is luisteren: zijn hand achter zijn oor (dat hij niet heeft).
func _poot() -> void:
	_hand(Vector2(77.0, 60.0), 8.0)
	d.hoeken([[70, 68], [84, 67], [90, 84], [90, 99], [72, 99]], M.PYJ, {"glad": 1, "rand": 0.5, "rond": 3.0, "val": 1})
	d.hoeken([[69, 67], [85, 65.5], [86, 70], [70, 71.5]], M.PYJ_L, {"op": true, "rond": 1.5})
