# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Stokstaart, hoort bij stokstaart.gd: een groene pet, donkere kringen om zijn ogen, oortjes opzij en het fluitje aan zijn rode koord. Hij kijkt nooit naar jou maar altijd ergens naast;
## alleen als hij schrikt of blij is kijkt hij je aan.
const S := preload("res://kern/dieren/stokstaart.gd")

func maten() -> Dictionary:
	return {"oog": [12.0, 54.0, 5.2, 6.0], "mond": [73.5, 5.0], "hoed": [40.0, 20.0], "hals": [84.0, 13.0], "wang": [18.0, 65.0], "lip": 67.5, "trek": []}

func lijf() -> void:
	d.hoeken([[31, 64], [57, 64], [60, 82], [66, 98], [22, 98], [28, 82]], C["b"], {"glad": 1, "rond": 6.0})
	d.hoeken([[36, 70], [52, 70], [54, 84], [57, 98], [31, 98], [34, 84]], C["l"], {"glad": 1, "op": true, "rond": 3.0, "plat": 0.3})
	for s: float in [-1.0, 1.0]:                  # het koord, met het fluitje
		d.lijn(44 + s * 14.5, 80, 44 + s * 2.0, 91, S.KOORD, 2)
		d.lijn(44 + s * 14.5, 79, 44 + s * 16.5, 76, S.KOORD, 2)
	d.hoeken([[42, 89], [54, 88], [54, 92], [43, 94]], S.FLUIT, {"rand": 0.45, "rond": 2.0})
	d.bol(42.5, 92.5, 4.8, 4.4, S.FLUIT, {"rand": 0.45})
	d.stip(45.0, 90.2, 1.6, 1.0, Color("#8E6A2E"))
	d.bol(42.5, 93.0, 1.5, 1.4, Color("#8E6A2E"), {"toon": Doek.VLAK})

func kop(m: Dictionary) -> void:
	var af := 3.0 if oor == "hang" else (-1.0 if oor == "perk" else 0.0)
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 21.0, 52 + af, 5.0, 6.4, S.DONKER, {"rand": 0.4, "hoek": s * 12.0})
		d.bol(44 + s * 20.6, 52.5 + af, 2.4, 3.6, C["e"].darkened(0.12), {"op": true, "plat": 0.4})
	d.bol(44, 54, 20.0, 18.5, C["b"], {"e": 2.3, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11.0, 66.0, 9.0, 7.6, C["l"], {"op": true, "plat": 0.3})
	d.hoeken([[38, 38], [50, 38], [49, 56], [51, 62], [37, 62], [39, 56]], C["b"].lerp(C["l"], 0.35), {"op": true, "glad": 1, "rond": 2.0})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 12.2, 54.0, 7.6, 8.4, S.MASKER, {"op": true, "hoek": s * -14.0, "plat": 0.5})
	_ogen(m)
	var zak := open_ * 0.8 if gevoel != "schrik" else 2.0 + mond * 2.0
	d.bol(44, 73.0 + zak, 7.0, 5.0, C["l"], {"e": 2.3, "rand": 0.3})
	d.bol(44, 67.5, 9.0, 6.8, C["l"], {"e": 2.3, "plat": 0.1, "val": 1})
	_neus(44, 63.0, 4.8, 3.6, Color("#4A352C"))
	_mond(m)
	_pet()

## De pet: bij schrik vliegt hij omhoog, als hij sip is zakt hij over zijn ogen.
func _pet() -> void:
	var op: float = {"schrik": -5.0, "sip": 3.0, "blij": -1.0, "lacht": -1.5, "boos": 1.5}.get(gevoel, 0.0)
	d.bol(44, 27.0 + op, 24.5, 12.5, S.PET, {"e": 2.5, "rand": 0.4})
	d.bol(44, 15.5 + op, 3.4, 2.2, S.PET_D, {"rand": 0.4})
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 3, 17 + op, 44 + s * 14.0, 31 + op, S.PET.darkened(0.12))
	d.hoeken([[22, 32 + op], [66, 32 + op], [65, 39.5 + op], [44, 41.5 + op], [23, 39.5 + op]], S.PET_L, {"rond": 2.5, "rand": 0.35})
	d.hoeken([[22.5, 38.5 + op], [34, 37.5 + op], [54, 37.5 + op], [65.5, 38.5 + op], [63, 44.0 + op], [54, 46.5 + op], [34, 46.5 + op], [25, 44.0 + op]], S.PET_D, {"glad": 1, "rond": 3.0, "rand": 0.45, "val": 2})
	d.bol(52.0, 31.0 + op, 3.6, 3.6, S.FLUIT, {"rand": 0.5})
	d.px(53, int(30 + op + d.dy), S.PET_L)

## Hij kijkt ernaast: het wit van zijn oog zit aan de verkeerde kant.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht or not gevoel in ["neutraal", "denkt", "boos"]: return super(x, y, rx, ry, s)
	var kant := -1.0 if gevoel != "denkt" else 1.0
	d.stip(x, y, rx + 0.6, ry + 0.4, OOG)
	d.stip(x, y, rx - 0.4, ry - 0.6, WIT)
	d.stip(x + kant * 1.9, y + (0.3 if gevoel != "denkt" else -1.4), rx - 1.7, ry - 1.6, OOG)
	d.stip(x + kant * 1.9 + 1.0, y - 1.8 + (0.0 if gevoel != "denkt" else -0.8), 1.3, 1.3, GLANS)
	if gevoel == "boos": _ooglid(x, y, rx, ry, s, -ry * 0.5, -1.6, S.MASKER.darkened(0.15))

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[62, 97], [57, 86], [63, 83], [72, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(56.0, 82.0, 5.8, 5.0, S.DONKER, {"e": 2.4, "rand": 0.5, "val": 1})
	for i in 2: d.lijn(54 + i * 3, 79, 54 + i * 3, 81, S.DONKER.darkened(0.3))
