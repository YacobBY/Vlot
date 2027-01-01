# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Lieveheersbeest, hoort bij lieveheersbeest.gd: een donkere kop met grote witte ogen onder een blauwe chauffeurspet, haar rode schild met stippen als een grote ronde kraag erachter, en onderin het stuur met haar twee handschoenen.
const Beest := preload("res://kern/dieren/lieveheersbeest.gd")

func maten() -> Dictionary:
	return {"oog": [12.0, 57.5, 5.0, 6.0], "mond": [72.5, 7.5], "hoed": [42.0, 21.0], "hals": [86.0, 14.0], "wang": [19.5, 69.0], "trek": []}

func lijf() -> void:
	var wijd: float = {"lacht": 3.0, "blij": 2.0, "schrik": 4.0, "sip": -2.0}.get(gevoel, 0.0)
	d.bol(44, 66, 40.0 + wijd * 0.8, 38.0 + wijd * 0.6, Beest.ROOD, {"e": 2.3, "rand": 0.3})
	for s: float in [-1.0, 1.0]:
		for q: Array in [[24.5, 36.5, 5.2, 4.6], [35.0, 53.0, 4.6, 5.8], [34.0, 73.0, 5.4, 5.6], [24.0, 89.0, 4.6, 4.4]]: d.bol(44 + s * (q[0] + wijd * 0.7), q[1] - wijd * 0.4, q[2], q[3], Beest.STIP, {"op": true, "e": 2.0})
	d.bol(44, 104, 24, 24, C["d"], {"e": 2.4, "rand": 0.4})

func kop(m: Dictionary) -> void:
	_sprieten()
	d.bol(44, 58, 25.0, 21.0, C["d"], {"e": 2.3, "val": 4})
	d.bol(44, 66, 24.0, 13.0, C["d"], {"e": 2.3, "plat": 0.4})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * m["wang"][0], m["wang"][1], 3.8, 2.3, Color("#E8818C"))
	_ogen(m)
	_mond(m)
	for i in range(int(64 + d.dy) * Doek.B, mini(int(92 + d.dy), Doek.H) * Doek.B):           # haar mond is van binnen helder rood: anders zie je hem niet op haar donkere kop
		if d.kl[i] in [Art.rgb(MOND), Art.rgb(MOND_D)]: d.kl[i] = Art.rgb(Color("#C9485A"))
	_pet()

func _sprieten() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = {"perk": [22, 12], "hang": [33, 44], "plat": [34, 30]}.get(oor, [27, 19])
		if oor == "scheef": q = [22, 10] if s > 0.0 else [31, 28]
		var a := Vector2(44 + s * 15, 42)
		var b := Vector2(44 + s * q[0], q[1])
		var k := Vector2(a.x + s * 4, minf(a.y - 12, b.y + 8))
		for i in 15:
			var t := i / 14.0
			var w := a.lerp(k, t).lerp(k.lerp(b, t), t)
			d.bol(w.x, w.y, 1.7, 1.7, Beest.SPRIET, {"e": 2.0})
		d.bol(b.x, b.y, 3.6, 3.6, Beest.STIP, {"e": 2.0, "rand": 0.3})

## Een oog: een grote witte bol met een donkere pupil, want haar kop is zelf al donker.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var r := 9.4 if gevoel != "schrik" else 10.4
	if dicht or gevoel == "lacht":
		if gevoel == "lacht": d.boog(x, y + 2.5, 7.0, 5.5, WIT, 2)
		else: d.boog(x, y + 1.5, 6.6, -2.6, WIT, 2)
		return
	d.stip(x, y, r, r + 0.4, WIT.darkened(0.14))
	d.stip(x + 0.4, y - 0.4, r - 0.8, r - 0.4, WIT)
	match gevoel:
		"schrik":
			d.stip(x, y, 3.0, 3.4, OOG)
			d.stip(x + 1.0, y - 1.2, 1.1, 1.1, GLANS)
		"denkt":
			d.stip(x + 2.2, y - 2.6, 4.8, 5.4, OOG)
			d.stip(x + 3.6, y - 4.6, 1.7, 1.7, GLANS)
		_:
			var laag := 1.6 if gevoel in ["sip", "boos"] else 0.6
			d.stip(x - s * 1.0, y + laag, rx + 0.4, ry + 0.3, OOG)
			d.stip(x - s * 1.0 + 1.8, y + laag - 2.0, 2.0, 2.0, GLANS)
			if gevoel == "blij": d.stip(x - s * 1.0 - 1.7, y + laag + 2.6, 1.2, 1.2, GLANS)
			if gevoel == "sip": _ooglid(x, y, r, r + 0.4, s, -3.0, 2.6, (C["d"] as Color).lightened(0.10))
			elif gevoel == "boos": _ooglid(x, y, r, r + 0.4, s, -3.6, -3.4, (C["d"] as Color).lightened(0.10))

func _wenkbrauwen(_q: Array) -> void: pass
func _mondkleur() -> Color: return Color("#F6B8B4")

## Haar pet. Van schrik wipt hij op.
func _pet() -> void:
	var op := -7.0 if gevoel == "schrik" else 0.0
	d.hoeken([[22, 36 + op], [19, 27 + op], [25, 19 + op], [44, 16 + op], [63, 19 + op], [69, 27 + op], [66, 36 + op]], Beest.PET, {"glad": 2, "rond": 6.0, "rand": 0.4})
	d.hoeken([[23, 33 + op], [65, 33 + op], [66, 42 + op], [22, 42 + op]], Beest.PET_D, {"rond": 3.0, "glad": 1, "rand": 0.3})
	d.bol(44, 43.5 + op, 22.0, 5.0, Beest.PET_D, {"e": 2.6, "val": 3, "rand": 0.5, "yvan": 40.5 + op})
	d.boog(44, 42.0 + op, 17.0, 2.0, Beest.PET, 1)
	d.bol(44, 33.5 + op, 5.4, 5.8, Beest.GOUD, {"e": 2.0, "rand": 0.6})
	d.stip(44, 33.5 + op, 2.2, 2.6, Beest.GOUD.darkened(0.24))

## Voor haar langs: het stuur, met een handschoen links en rechts.
func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	var op: float = {"blij": -1.0, "lacht": -3.0, "schrik": -2.0, "sip": 3.0}.get(gevoel, 0.0)
	var draai: float = {"blij": -0.20, "lacht": 0.35, "denkt": 0.25, "boos": -0.1}.get(gevoel, 0.0)
	var m := Vector2(44, 110 + op)
	for i in 41:
		var h := PI * (1.0 + i / 40.0)
		d.bol(m.x + cos(h) * 27.0, m.y + sin(h) * 24.0, 3.6, 3.6, Beest.STUUR, {"e": 2.0, "plat": 0.2, "rand": 0.45 if i % 40 == 0 else 0.0})
	for s: float in [-0.10, 0.10]: d.bol(m.x + cos(-PI / 2 + draai + s) * 27.0, m.y + sin(-PI / 2 + draai + s) * 24.0, 3.5, 3.5, Beest.STUUR_D, {"op": true, "e": 2.0})
	d.bol(44, 103 + op, 7.0, 6.0, Beest.NAAF, {"rand": 0.5})
	for s: float in [-1.0, 1.0]:
		if gevoel == "denkt" and s > 0.0: continue
		var h := -PI / 2 + s * 1.02 + draai * 0.6
		_hand(m.x + cos(h) * 27.5, m.y + sin(h) * 24.0, s)

func _hand(x: float, y: float, s: float) -> void:
	d.hoeken([[x + s * 3, y + 2], [x + s * 9, y - 1], [x + s * 16, 100], [x + s * 4, 100]], C["d"], {"rond": 3.0, "rand": 0.3})
	d.bol(x, y, 7.0, 6.4, Beest.WANT, {"e": 2.3, "rand": 0.55})
	for i in 2: d.lijn(x - s * 3.5 + i * 2.6 * -s * -1.0, y - 3, x - s * 3.5 + i * 2.6 * s, y + 1, Beest.WANT.darkened(0.24))

## Nadenken: een vinger van haar handschoen tegen haar kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[57, 99], [70, 99], [66, 87], [57, 88]], C["d"], {"rond": 3.0, "rand": 0.4})
	d.bol(58.5, 84.5, 6.8, 5.8, Beest.WANT, {"e": 2.3, "rand": 0.55, "val": 1})
	for i in 2: d.lijn(56 + i * 4, 81, 56 + i * 4, 83, Beest.WANT.darkened(0.24))
