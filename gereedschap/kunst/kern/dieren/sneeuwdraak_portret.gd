# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de sneeuwdraak, hoort bij sneeuwdraak.gd: een rond wit gezicht met hoorns van ijs en waaiertjes als oren, grote ogen die een beetje wegkijken, een neus die net iets te roze is, en twee vleugeltjes die amper boven zijn schouders
## uitkomen. Er dwarrelt altijd wat sneeuw.
const S := preload("res://kern/dieren/sneeuwdraak.gd")

func maten() -> Dictionary:
	return {"oog": [13.0, 50.0, 5.6, 6.8], "mond": [73.0, 7.0], "hoed": [30.0, 18.0], "hals": [86.0, 16.0], "wang": [22.0, 62.0], "trek": ["blos"]}

func lijf() -> void:
	var h: float = {"blij": -10.0, "lacht": -14.0, "schrik": -18.0, "sip": 14.0}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:                                                                            # de vleugeltjes
		for i in 3:
			var w := s * (34.0 + i * 24.0 + h)
			var v := Vector2(sin(deg_to_rad(w)), -cos(deg_to_rad(w)))
			d.bol(44 + s * 24 + v.x * 9.0, 92 + v.y * 9.0, 4.0, 9.5 - i, S.IJS if i % 2 == 0 else S.IJS_L, {"hoek": w, "rand": 0.5, "e": 1.7})
	d.bol(44, 118, 30, 32, C["b"], {"e": 2.3})
	d.hoeken([[34, 76], [54, 76], [58, 99], [30, 99]], S.SNEEUW_D, {"glad": 1, "rond": 5.0})

func kop(m: Dictionary) -> void:
	var op: float = {"schrik": -2.0, "sip": 2.5}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:                                                                            # hoorns
		d.hoeken([[44 + s * 9, 36], [44 + s * 17, 34], [44 + s * 22, 24 + op], [44 + s * 22.5, 13 + op], [44 + s * 17, 21 + op]], S.IJS, {"glad": 2, "rond": 2.5, "rand": 0.5, "val": 1})
		for i in 2: d.lijn(44 + s * (13.5 + i * 3.0), 31 - i * 5.5 + op, 44 + s * (18.0 + i * 2.6), 30.0 - i * 5.5 + op, S.IJS_D)
		var hoog: float = {"blij": -8.0, "lacht": -10.0, "schrik": -16.0, "sip": 18.0}.get(gevoel, 0.0)
		for i in 3:                                                                                         # waaiertjes als oren
			var w := s * (58.0 + i * 24.0 + hoog)
			var v := Vector2(sin(deg_to_rad(w)), -cos(deg_to_rad(w)))
			d.bol(44 + s * 23 + v.x * 8.0, 52 + v.y * 8.0, 3.6, 8.4 - absf(i - 1.0), S.IJS_L if i == 1 else S.IJS, {"hoek": w, "rand": 0.45, "e": 1.6})
	d.bol(44, 50, 25.0, 21.5, C["b"], {"e": 2.25, "val": 3})
	if open_ > 0.5: d.bol(44, 76.0 + open_ * 0.8, 13.0, 6.0, C["b"], {"e": 2.1, "val": 1})                     # zijn onderkaak
	d.bol(44, 66, 19.5, 13.0, C["b"], {"e": 2.3, "val": 1})
	d.bol(44, 58, 19, 12, C["b"], {"op": true, "plat": 0.7})
	for q: Array in [[29, 39, 5.0, 2.8, -24.0], [60, 41, 3.2, 2.0, 20.0]]: d.bol(q[0], q[1], q[2], q[3], C["d"], {"op": true, "hoek": q[4], "toon": 1})                        # waar de ballen op elkaar geplakt zijn
	_ogen(m)
	_mond(m)
	# zijn neus: het puntje roze van de verkoudheid, en twee kleine neusgaten
	d.bol(44, 62.0, 8.0, 4.2, S.ROOD, {"op": true, "e": 2.0, "toon": 1})
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 10.0, 65.5, 44 + s * 11.5, 64.0, Color("#8496B2"), 2)
	if gevoel in ["sip", "denkt"]: d.bol(55.0, 69.0, 1.6, 2.4, S.IJS, {"rand": 0.6})                        # een druppeltje

func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]: _kijker(44 + s * float(q[0]), q[1], q[2], q[3], s)
	var st: Array = {"denkt": [[-3.6, -1.6], [-1.6, 0.8]], "sip": [[-2.0, 3.4], [-2.0, 3.4]], "boos": [[-1.0, -3.2], [-1.0, -3.2]], "schrik": [[-4.6, 1.4], [-4.6, 1.4]], "neutraal": [[-2.6, 1.6], [-2.6, 1.6]]}.get(gevoel, [[], []])
	for i in 2:
		if (st[i] as Array).is_empty(): continue
		var s: float = [-1.0, 1.0][i]
		var x: float = 44 + s * float(q[0])
		var y: float = float(q[1]) - float(q[3]) - 1.0 + st[i][0]
		d.lijn(x - s * 4.5, y - st[i][1] * 0.5, x + s * 4.5, y + st[i][1] * 0.5, Color("#9FB3CB"), 2)

## Hij kijkt een beetje opzij: recht aankijken durft hij niet.
func _kijker(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if gevoel == "lacht": return d.boog(x, y + 2, rx, 5.0, S.INKT, 2)
	if dicht: return d.boog(x, y + 1.5, rx, -3.2, S.INKT, 2)
	if gevoel == "schrik":
		d.stip(x, y, rx + 2.0, ry + 1.6, S.INKT)
		d.stip(x, y, rx + 1.0, ry + 0.6, Color("#FDFEFF"))
		d.stip(x, y, 2.4, 2.8, S.INKT)
		return
	d.stip(x, y, rx, ry, S.INKT)
	var k: Vector2 = {"denkt": Vector2(1.8, -2.4), "blij": Vector2(1.4, -2.0), "sip": Vector2(1.8, 1.6)}.get(gevoel, Vector2(2.2, 0.0))
	d.stip(x + k.x, y + k.y - 0.6, 2.3, 2.6, GLANS)
	d.stip(x - 1.8, y + ry * 0.5, 1.3, 1.2, Color("#6E87A8"))
	var af: float = {"boos": -ry * 0.30, "denkt": -ry * 0.60, "sip": -ry * 0.30, "neutraal": -ry * 0.72}.get(gevoel, -ry * 1.8)
	if af > -ry * 1.1: _ooglid(x, y, rx + 0.8, ry + 0.8, s, af, {"sip": 3.0, "boos": -3.0}.get(gevoel, 0.6), S.SNEEUW_D)

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var o: float = [0.0, 2.4, 4.8][clampi(mond, 0, 2)]
	if gevoel == "schrik": o = 3.0 + mond * 1.2
	if o > 0.0:
		d.bol(44, y + o * 0.5, 5.6 + o * 0.6, 1.4 + o * 0.9, S.KEEL, {"op": true, "toon": 1})
		if o > 2.0: d.bol(44, y + 1.0 + o * 0.9, 3.8, o * 0.38, TONG, {"op": true})
		return
	var h: float = {"blij": -4.0, "lacht": -4.6, "sip": 2.6, "boos": 1.4, "denkt": 0.0}.get(gevoel, -1.8)
	if gevoel == "denkt": d.lijn(41, y + 1, 48, y, Color("#7F8CA6"), 2)
	else: d.boog(44, y + (0.0 if h < 0.0 else 2.0), 6.4, h, Color("#7F8CA6"), 2)

## Wat dwarrelende sneeuw.
func voor(_m: Dictionary) -> void:
	var dy := d.dy
	d.dy = 0.0
	for q: Array in [[9, 20, 1], [78, 14, 0], [82, 38, 1], [5, 48, 0], [14, 70, 0], [72, 4, 0], [20, 8, 0], [80, 64, 0]]:
		d.px(q[0], q[1], S.IJS_D if int(q[2]) == 0 else S.IJS_L)
		if int(q[2]) == 1: for w: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]: d.px(int(q[0]) + w.x, int(q[1]) + w.y, S.IJS_D)
	d.dy = dy

func _poot() -> void:
	d.dy = 0.0
	d.bol(62, 88, 8.0, 7.0, C["b"], {"e": 2.2, "rand": 0.5, "val": 1})
	for i in 3: d.bol(57.0 + i * 4.6, 82.4 - (1.0 if i == 1 else 0.0), 1.7, 2.3, S.IJS, {"rand": 0.4})
