# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de drie dwergmuizen, hoort bij dwergmuizen.gd: een deftige heer met een bolhoed, een snor en een witte das. Alleen komt er soms een tweede kop uit zijn jas.
## Bij neutraal zie je daarvan alleen een neusje tussen de knopen. Denkt de bovenste na, dan zegt de middelste het voor; schrikt hij, dan schrikt die mee, en zakt de snor af.
const Muizen := preload("res://kern/dieren/dwergmuizen.gd")

func maten() -> Dictionary:
	return {"oog": [11.5, 45.0, 4.6, 5.4], "mond": [64.5, 6.0], "hoed": [33.0, 20.0], "hals": [78.0, 16.0], "wang": [18.0, 53.0], "trek": []}

# ------------------------------------------------------------------------------ de jas, en wie erin zit

func lijf() -> void:
	d.bol(44, 118, 33, 40, Muizen.JAS, {"e": 2.5})
	d.bol(44, 71, 13.5, 12, C["b"], {"e": 2.3, "plat": 0.2})                          # zijn hals
	d.lijn(44, 84, 44, 97, Muizen.JAS_D, 2)
	for s: float in [-1.0, 1.0]:                                                     # de kraag
		d.hoeken([[44 + s * 12, 67], [44 + s * 23, 74], [44 + s * 17, 90], [44 + s * 8, 84], [44 + s * 6, 76]], Muizen.JAS_D, {"glad": 1, "rond": 2.5, "rand": 0.5})
	var hoe: String = {"neutraal": "neus", "boos": "neus"}.get(gevoel, gevoel)
	if slaapt: hoe = "neus"
	if hoe == "neus":
		d.bol(45, 92.5, 4.6, 3.6, Muizen.VOER, {"toon": Doek.VLAK})
		d.stip(44, 92.5, 2.4, 1.9, Color("#E08A84"))
		d.px(43, 91, Color("#F6C0B4"))
	else: _tweede(44, 90, hoe)
	d.bol(44, 80.0, 7.0, 4.6, Muizen.DAS, {"rand": 0.4})
	for s: float in [-1.0, 1.0]: d.hoeken([[44, 80], [44 + s * 8, 76.5], [44 + s * 9.5, 81], [44 + s * 7, 84.5]], Muizen.DAS, {"rond": 2.0, "rand": 0.4})
	d.stip(44, 80.5, 1.9, 1.9, Muizen.GOUD)

## De middelste muis, met zijn kop tussen de knopen door.
func _tweede(x: float, y: float, hoe: String) -> void:
	var was := d.dy
	d.dy = 0.0
	d.bol(x, y + 3, 15.5, 11.5, Muizen.VOER, {"e": 2.2, "rand": 0.4})
	d.bol(x, y + 3.5, 12.0, 9.5, C["b"], {"e": 2.2, "rand": 0.35})
	d.bol(x, y + 7.0, 6.0, 4.5, C["l"], {"e": 2.2, "plat": 0.2})
	for s: float in [-1.0, 1.0]:
		var ox := x + s * 5.6
		match hoe:
			"schrik":
				d.stip(ox, y + 1.5, 3.4, 3.6, OOG)
				d.stip(ox, y + 1.5, 2.5, 2.7, WIT)
				d.stip(ox, y + 1.8, 1.1, 1.2, OOG)
			"lacht", "blij": d.boog(ox, y + 2.5, 2.8, 2.6, OOG, 1)
			"sip":
				d.stip(ox, y + 2.2, 2.2, 2.2, OOG)
				d.lijn(ox - 2.5, y - 0.5 + (1.0 if s < 0 else 0.0), ox + 2.5, y - 0.5 + (1.0 if s > 0 else 0.0), (C["d"] as Color).darkened(0.24))
			_:
				d.stip(ox, y + 1.8, 2.3, 2.7, OOG)
				d.px(int(ox + 0.6), int(y + 0.4), GLANS)
	d.stip(x, y + 4.6, 1.5, 1.2, Color("#E08A84"))
	if hoe == "denkt" and mond > 0: d.stip(x, y + 7.4, 1.6 + mond * 0.4, 0.8 + mond * 0.6, MOND_D)             # hij zegt het voor
	elif hoe == "schrik": d.stip(x, y + 7.6, 1.6, 1.6, MOND_D)
	elif hoe == "sip": d.boog(x, y + 7.8, 2.4, 1.2, _mondkleur())
	else: d.boog(x, y + 6.8, 2.6, -1.2, _mondkleur())
	d.dy = was

# ------------------------------------------------------------------------------ de bovenste

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "hang")
		var q: Array = {"perk": [26.0, 30.0], "hang": [27.5, 41.0], "plat": [28.0, 36.0]}.get(st, [27.0, 34.0])
		d.bol(44 + s * q[0], q[1], 12.0, 12.0, C["b"], {"rand": 0.4})
		d.bol(44 + s * (q[0] + 0.6), q[1] + 1.0, 7.6, 7.8, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 47, 21.5, 17.5, C["b"], {"e": 2.3, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11, 57, 11, 9, C["b"], {"e": 2.3, "plat": 0.5})
	var zak := open_ if gevoel != "schrik" else 2.0 + mond * 2.4
	d.bol(44, 63.5 + zak * 0.7, 9.5, 7.0, C["l"], {"e": 2.3, "plat": 0.1, "rand": 0.2})
	d.bol(44, 57.5, 11.5, 7.5, C["l"], {"e": 2.3, "plat": 0.1})
	_ogen(m)
	_mond(m)
	_krulsnor()
	d.stip(44, 53.0, 3.4, 2.6, Color("#E08A84"))
	d.lijn(43, 51, 45, 51, Color("#F6C0B4"))
	_hoed()

## Een krulsnor, met lijm. Bij schrik laat hij aan een kant los.
func _krulsnor() -> void:
	var los := gevoel == "schrik"
	var k := Muizen.SNOR
	for s: float in [-1.0, 1.0]:
		var z := 0.0
		if los: z = 5.0 if s < 0 else 1.0
		elif gevoel == "sip": z = 2.5
		elif gevoel in ["blij", "lacht"]: z = -1.0
		d.hoeken([[44, 55.5], [44 + s * 6, 54.5 + z * 0.3], [44 + s * 12, 57.5 + z * 0.7], [44 + s * 16.5, 55.0 + z], [44 + s * 18.0, 50.5 + z], [44 + s * 21.0, 53.0 + z], [44 + s * 19.5, 59.0 + z], [44 + s * 13, 62.0 + z * 0.8], [44 + s * 6, 60.5 + z * 0.4], [44, 59.0]], k, {"glad": 2, "rond": 2.5, "rand": 0.3, "val": 1})
		d.lijn(44 + s * 5, 57 + z * 0.3, 44 + s * 12, 59.5 + z * 0.7, k.lightened(0.14))

## De bolhoed, die over zijn oren zakt.
func _hoed() -> void:
	var op: float = {"schrik": -2.0, "lacht": -0.5, "blij": 0.0, "sip": 2.5, "boos": 2.0}.get(gevoel, 1.0)
	if slaapt: op = 3.0
	var scheef: float = {"denkt": 7.0, "schrik": -8.0, "blij": 4.0}.get(gevoel, 0.0)
	d.bol(44, 20.5 + op, 18.5, 16.0, Muizen.HOED, {"e": 2.35, "hoek": scheef, "ytot": 33.0 + op, "rand": 0.3})
	d.hoeken([[25.0, 25.0 + op - scheef * 0.3], [63.0, 25.0 + op + scheef * 0.3], [63.6, 31.5 + op + scheef * 0.3], [24.4, 31.5 + op - scheef * 0.3]], Muizen.JAS, {"op": true, "rond": 2.0})
	d.bol(44, 33.0 + op, 29.0, 4.6, Muizen.HOED, {"e": 2.0, "hoek": scheef, "rand": 0.4, "val": 3})
	d.boog(44, 35.6 + op, 20.0, -1.4, Muizen.HOED_D)

## Een wenkbrauw hoger dan de andere: zo kijkt een heer.
func _wenkbrauwen(q: Array) -> void:
	super(q)
	if gevoel != "neutraal" or dicht: return
	var k := (C["d"] as Color).darkened(0.3)
	d.lijn(44 + q[0] - 4, q[1] - q[3] - 2.0, 44 + q[0] + 4, q[1] - q[3] - 3.0, k, 2)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel == "neutraal" and not dicht and s < 0: _ooglid(x, y, rx, ry, s, -ry * 0.36, 0.3, (C["b"] as Color).darkened(0.14))

## Nadenken: de gouden knop van zijn stok tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.lijn(66, 76, 74, 98, Muizen.STOK, 3, false)
	d.lijn(67, 76, 75, 98, Muizen.STOK.darkened(0.16), 2, false)
	d.bol(64.5, 73, 4.6, 4.4, Muizen.GOUD, {"rand": 0.5, "val": 1})
	d.bol(70, 88, 5.0, 4.4, Muizen.POOT, {"rand": 0.5, "val": 1})
	d.hoeken([[66, 90], [76, 88], [80, 98], [66, 98]], Muizen.JAS_D, {"rond": 2.0, "rand": 0.4})
