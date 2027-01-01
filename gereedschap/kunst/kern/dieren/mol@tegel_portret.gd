# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol@zwart_portret.gd"
## Portret van Mol de tegelzetter, hoort bij mol@tegel.gd: dezelfde kop als mol@zwart, maar met een bril met dikke glazen waar hij niets aan heeft (zijn ogen zijn erachter ook dicht), een potlood, een werkhemd en een schort.
const T := preload("res://kern/dieren/mol@tegel.gd")

func lijf() -> void:
	d.bol(44, 118, 32, 32, T.HEMD, {"e": 2.4})
	d.hoeken([[30, 88], [58, 88], [62, 101], [26, 101]], T.SCHORT, {"rand": 0.5, "rond": 2.0, "glad": 1})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 13, 90], [44 + s * 10, 89], [44 + s * 17, 80], [44 + s * 20, 81]], T.SCHORT_D, {"rand": 0.5, "rond": 1.0})

## Geen masker: een potlood in zijn vacht.
func _op_zijn_kop() -> void:
	var op: float = {"schrik": -3.0, "blij": -1.0, "sip": 1.5}.get(gevoel, 0.0)
	d.hoeken([[56, 36 + op], [75, 25 + op], [77, 28 + op], [58, 39.5 + op]], Color("#E9B44C"), {"rand": 0.5, "rond": 1.0, "val": 1})
	d.hoeken([[75, 25 + op], [80, 22.5 + op], [77, 28 + op]], Color("#F3DDBB"), {"rand": 0.4, "rond": 0.5})
	d.px(79, int(23 + op + d.dy), Color("#4A4661"))

func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]:                                                                            # eerst de glazen, dan zijn ogen erachter
		var x: float = 44 + s * float(q[0])
		var y: float = float(q[1]) + (-1.5 if gevoel == "schrik" else 0.0)
		d.lijn(x + s * 9, y - 1, 44 + s * 28.5, y - 4, T.MONTUUR, 2)
		d.stip(x, y, 10.6, 9.8, T.MONTUUR)
		d.stip(x, y, 8.6, 7.8, T.GLAS_)
		d.stip(x - 3.4, y - 3.6, 2.4, 1.6, Color.WHITE)
		d.lijn(x + 4.0, y + 4.6, x + 6.0, y + 2.4, Color.WHITE)
		_oog_erachter(x, y, s)
	d.boog(44, float(q[1]) - 1.0, 5.0, 2.4, T.MONTUUR, 2)

func _oog_erachter(x: float, y: float, s: float) -> void:
	var k := Color("#4A4661")
	if gevoel == "schrik" and not dicht:
		d.stip(x, y, 3.4, 3.8, k)
		d.px(int(x + 1), int(y - 1 + d.dy), Color.WHITE)
	elif gevoel in ["blij", "lacht"]: d.boog(x, y + 1.5, 5.0, 4.0, k, 2)
	elif dicht: d.lijn(x - 4.5, y + 1, x + 4.5, y + 1, k, 2)
	elif gevoel == "sip": d.lijn(x - s * 4.5, y - 1, x + s * 4.5, y + 2.5, k, 2)
	elif gevoel == "boos": d.lijn(x - s * 4.5, y + 2.5, x + s * 4.5, y - 1, k, 2)
	else: d.boog(x, y - 0.5 - (s if gevoel == "denkt" else 0.0), 5.0, -3.2, k, 2)

func _poot() -> void:
	_hand(Vector2(77.0, 62.0), 8.0)
	d.hoeken([[70, 70], [84, 69], [90, 86], [90, 99], [72, 99]], T.HEMD, {"glad": 1, "rand": 0.5, "rond": 3.0, "val": 1})
