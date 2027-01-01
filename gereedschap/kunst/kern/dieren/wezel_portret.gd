# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Puntkomma, hoort bij wezel.gd: een klein kopje op een lange hals, een wit befje, bezorgde wenkbrauwen, en een jasje dat hem te ruim zit (de kraag staat van zijn hals af).
const Wezel := preload("res://kern/dieren/wezel.gd")

func maten() -> Dictionary:
	return {"oog": [11.0, 50.5, 4.9, 5.9], "mond": [66.0, 6.2], "hoed": [36.0, 16.0], "hals": [84.0, 17.0], "wang": [17.0, 59.5], "lip": 62.0, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 117, 34, 34, Wezel.JAS, {"e": 2.6})
	d.hoeken([[33, 60], [55, 60], [57, 98], [31, 98]], C["b"], {"rond": 5.0})                              # de hals
	d.hoeken([[37, 60], [51, 60], [52, 98], [36, 98]], C["l"], {"op": true, "rond": 4.0})
	for s: float in [-1.0, 1.0]:
		# de kraag: ruim om zijn hals, met een donkere binnenkant
		d.hoeken([[44 + s * 13, 80], [44 + s * 19, 82], [44 + s * 20, 90], [44 + s * 13, 90]], Wezel.JAS_D.darkened(0.12), {"op": true, "rond": 2.0})
		d.hoeken([[44 + s * 14.5, 79], [44 + s * 23, 83], [44 + s * 25, 90], [44 + s * 15, 91], [44 + s * 3, 97], [44 + s * 7, 90], [44 + s * 12.5, 85]], Wezel.JAS_L.lerp(Wezel.JAS, 0.45), {"rand": 0.5, "rond": 2.0, "val": 1})
	# een pen in zijn borstzak
	d.hoeken([[65, 92], [73, 91], [74, 99], [66, 99]], Wezel.JAS_D, {"op": true, "rond": 1.0})
	d.hoeken([[67.4, 84], [70.4, 84], [71.0, 93], [68.0, 93]], Wezel.PEN, {"rand": 0.4, "rond": 1.0})
	d.hoeken([[67.2, 83.5], [70.6, 83.5], [70.8, 86], [67.4, 86]], Wezel.GOUD, {"rond": 1.0})

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [21.0, 34.5], "hang": [25, 47], "plat": [25, 43]}.get(st, [23.0, 39.0])
		d.bol(44 + s * q[0], q[1], 7.0, 7.0, C["b"], {"rand": 0.4})
		d.bol(44 + s * q[0], q[1] + 1, 3.9, 3.9, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 49, 24, 19, C["b"], {"e": 2.35, "val": 4})
	d.bol(44, 58, 21.5, 14, C["b"], {"e": 2.3, "plat": 0.9, "val": 3})
	d.hoeken([[44, 56], [50, 57.5], [58, 57], [68, 59], [64, 68], [55, 75], [33, 75], [24, 68], [20, 59], [30, 57], [38, 57.5]], C["l"], {"op": true, "glad": 1})
	_ogen(m)
	_snuit(44, 64.0, 10.5, 7.8, C["l"])
	_neus(44, 58.6, 4.4, 3.2, Color("#4F3632"))
	_mond(m)

## Hij is altijd een beetje bezorgd, ook als er niets is.
func _wenkbrauwen(q: Array) -> void:
	if not gevoel in ["neutraal", "blij", "lacht"]: return super(q)
	var kleur := (C["d"] as Color).darkened(0.18)
	var st: Array = {"blij": [-6.0, 1.6], "lacht": [-5.0, 1.6]}.get(gevoel, [-5.0, 2.6])
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * q[0]
		var y: float = q[1] - q[3] + st[0]
		d.lijn(x - s * 3.6, y - st[1] * 0.5, x + s * 3.6, y + st[1] * 0.5, kleur, 2)

## Nadenken: een mouw tegen zijn kin. Zijn hand komt er niet uit.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[52, 84], [64, 80], [75, 98], [57, 98]], Wezel.JAS, {"rand": 0.6, "rond": 4.0, "glad": 1})
	d.bol(56.5, 80, 7.0, 6.2, Wezel.JAS, {"rand": 0.6, "val": 1})
	d.hoeken([[50.5, 76.5], [57, 73.5], [60, 76], [53, 80]], Wezel.JAS_D, {"rand": 0.3, "rond": 1.5, "glad": 1})
	d.bol(54.5, 75.4, 3.4, 2.6, C["b"], {"rand": 0.5})

func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	d.bol(44, 93.0, 3.4, 3.4, Wezel.GOUD, {"rand": 0.9})
	d.px(44, 91, Color("#FFF0B8"))
