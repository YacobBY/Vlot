# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/specht_portret.gd"
## Het portret van Kraai, hoort bij kraai.gd: een kop vol veren die alle kanten op staan, gouden ogen waar altijd iets in blinkt, en om zijn hals de ketting van doppen.
const K := preload("res://kern/dieren/kraai.gd")
const LIJN := Color("#C6B7BF")

func maten() -> Dictionary:
	return {"oog": [12.5, 51.0, 6.6, 6.9], "mond": [64.0, 8.0], "hoed": [36.0, 21.0], "hals": [84.0, 17.0], "wang": [19.0, 62.5], "trek": []}

## Een plukje: een druppel van (x, y) de kant op van `hoek`, met een spitse punt.
func _pluk(x: float, y: float, hoek: float, l: float, b: float, kleur: Color, o := {}) -> void:
	var w := Vector2(sin(deg_to_rad(hoek)), -cos(deg_to_rad(hoek)))
	var dw := Vector2(-w.y, w.x)
	var v := Vector2(x, y)
	var p := func(a: float, c: float) -> Array: return [(v + w * a + dw * c).x, (v + w * a + dw * c).y]
	d.hoeken([p.call(-4.0, -b), p.call(l * 0.40, -b * 0.95), p.call(l, 0.3), p.call(l * 0.40, b * 0.95), p.call(-4.0, b)], kleur, {"glad": 1, "rond": 2.8, "rand": 0.35}.merged(o, true))

func lijf() -> void:
	for s: float in [-1.0, 1.0]:
		for i in 3: _pluk(44 + s * (27 + i * 3.0), 88 + i * 5.0, s * (46.0 + i * 22.0), 11.0, 4.6, K.Z_D)
		d.bol(44 + s * 27, 110, 14, 27, K.Z_D, {"rand": 0.4, "hoek": s * -8.0})
	d.bol(44, 120, 26, 44, K.Z, {"e": 2.3, "rand": 0.3})
	d.bol(44, 120, 17, 30, K.BUIK_K, {"op": true, "e": 2.2})
	for q: Array in [[36, 95, 168.0], [44, 97, 184.0], [52, 95, 196.0]]: _pluk(q[0], q[1], q[2], 8.0, 3.2, K.Z_L, {"op": true})

func _ketting() -> void:
	var zw: float = {"blij": 1.0, "lacht": -1.0, "schrik": -2.0}.get(gevoel, 0.0)
	var was := Vector2.ZERO
	for i in 13:
		var u := (i - 6) / 6.0
		var q := Vector2(44 + u * 24.0, 88.0 - u * u * 11.0 + (zw if i % 2 else 0.0))
		if i > 0: d.lijn(was.x, was.y, q.x, q.y, K.KOORD, 1)
		was = q
	for i: int in [-2, 2, -1, 1, 0]:
		var u := i * 0.40
		_dop(44 + u * 24.0, 91.0 - u * u * 11.0 + (zw if i % 2 else -zw * 0.5), K.DOPPEN[i + 2])

## Een flessendop met een kartelrand en een lichtje.
func _dop(x: float, y: float, kleur: Color) -> void:
	var rand: Array = []
	for i in 24:
		var a := TAU * i / 24.0
		var r := 5.9 if i % 2 == 0 else 5.0
		rand.append([x + cos(a) * r, y + sin(a) * r])
	d.hoeken(rand, kleur, {"rond": 2.0, "rand": 0.55})
	d.stip(x, y, 3.2, 3.2, kleur.lightened(0.34))
	d.px(int(x + 1.5), int(y - 2.0 + d.dy), Color.WHITE)
	d.px(int(x + 0.5), int(y - 2.0 + d.dy), Color.WHITE)

func kop(m: Dictionary) -> void:
	var zak := d.dy
	d.dy = roundf(zak * 0.35)
	_ketting()
	d.dy = zak
	_veren()
	d.bol(44, 52, 25.0, 22.0, K.Z, {"e": 2.3, "val": 4})
	d.bol(44, 61, 24.0, 13.0, K.Z, {"e": 2.2, "plat": 0.4})
	for q: Array in [[30, 39, -18.0], [58, 39, 14.0], [25, 60, -120.0], [63, 60, 118.0]]: _pluk(q[0], q[1], q[2], 7.0, 3.0, K.Z_L, {"op": true})
	_ogen(m)
	_lok()
	_mond(m)

## De veren om zijn kop: op zijn hoede staan ze overeind, is hij sip dan vallen ze.
func _veren() -> void:
	var op: float = {"perk": 1.25, "hang": 0.55, "plat": 0.75, "scheef": 1.0}.get(oor, 1.0)
	if gevoel == "schrik": op = 1.5
	for i in 11:
		var u := (i - 5) / 5.0
		var h: float = u * (96.0 if oor != "hang" else 118.0) + [3.0, -7.0, 5.0][i % 3] + (9.0 if oor == "scheef" else 0.0)
		var r := Vector2(sin(deg_to_rad(h)) * 21.0, -cos(deg_to_rad(h)) * 18.0)
		_pluk(44 + r.x, 51 + r.y, h + [-9.0, 6.0, 12.0][i % 3], (12.5 + [4.0, 0.0, 2.5, -1.0][i % 4]) * op, 5.0, K.Z_L if i % 3 == 1 else K.Z)

## Die ene veer die voor zijn oog hangt.
func _lok() -> void:
	var h: float = {"schrik": -30.0, "blij": 196.0, "lacht": 198.0}.get(gevoel, 206.0)
	if gevoel == "schrik": return _pluk(36, 32, h, 12.0, 3.0, K.Z_L)
	_pluk(37, 33, h, 15.0, 3.2, K.Z_L)

## Zijn blosjes zijn donker: roze op zwart is schmink.
func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	if gevoel in ["blij", "lacht", "boos"]:
		for s: float in [-1.0, 1.0]: d.stip(44 + s * float(m["wang"][0]), m["wang"][1], 4.0, 2.2, Color("#96606C"))
	for s: float in [-1.0, 1.0]: _oog(44 + s * float(q[0]), q[1], q[2], q[3], s)
	_wenkbrauwen(q)

func _mond(m: Dictionary) -> void: _dolk(float(m["mond"][0]), 8.2, 17.0, K.BEK, K.BEK_D, 1.15)
func mondlijn() -> Color: return LIJN.darkened(0.15)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht and gevoel != "lacht": return d.boog(x, y + 1.5, rx * 0.92, -2.4, LIJN, 2)
	if gevoel == "lacht": return d.boog(x, y + 2.0, rx * 0.98, 5.0, LIJN, 2)
	var wijd := 1.6 if gevoel == "schrik" else 0.0
	d.stip(x, y, rx + 1.2 + wijd, ry + 1.2 + wijd, K.Z_D)
	d.stip(x, y, rx + 0.2 + wijd, ry + 0.2 + wijd, K.GOUD)
	for ix in range(floori(x - rx * 0.7), ceili(x + rx * 0.7)): d.px(ix, int(y + ry - 1.0 + wijd + d.dy), K.GOUD_D)
	var pr: float = {"schrik": 2.0, "blij": rx * 0.80, "sip": rx * 0.66}.get(gevoel, rx * 0.68)
	var kijkt: Vector2 = {"denkt": Vector2(1.4, -1.8), "sip": Vector2(0.3, 1.2), "schrik": Vector2.ZERO, "blij": Vector2(0.0, 0.2)}.get(gevoel, Vector2(0.5, 0.3))
	var q := Vector2(x, y) + kijkt
	d.stip(q.x, q.y, pr, pr * 1.05, Color("#2B2329"))
	if gevoel == "blij":                           # er fonkelt iets
		d.lijn(q.x + 0.5, q.y - 3.5, q.x + 0.5, q.y + 1.5, GLANS)
		d.lijn(q.x - 2.0, q.y - 1.0, q.x + 3.0, q.y - 1.0, GLANS)
		d.px(int(q.x - 2.5), int(q.y + 2.5 + d.dy), GLANS)
	elif gevoel != "schrik":
		d.stip(q.x + pr * 0.38, q.y - pr * 0.40, maxf(pr * 0.36, 1.0), maxf(pr * 0.36, 1.0), GLANS)
		d.px(int(q.x - pr * 0.45), int(q.y + pr * 0.5 + d.dy), K.GOUD)
	match gevoel:
		"sip": _ooglid(x, y, rx + 1.0, ry + 1.0, s, -ry * 0.30, 3.2, K.Z_L)
		"boos": _ooglid(x, y, rx + 1.0, ry + 1.0, s, -ry * 0.24, -3.6, K.Z_L)
		"denkt": if s < 0.0: _ooglid(x, y, rx + 1.0, ry + 1.0, s, -ry * 0.20, 0.0, K.Z_L)

func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"denkt": [[], [-4.0, -2.0]], "sip": [[-3.6, 3.2], [-3.6, 3.2]], "boos": [[-2.2, -3.2], [-2.2, -3.2]], "schrik": [[-6.0, 1.0], [-6.0, 1.0]]}.get(gevoel, [[], []])
	for i in 2:
		if (st[i] as Array).is_empty(): continue
		var s: float = [-1.0, 1.0][i]
		var x := 44 + s * float(q[0])
		var y := float(q[1]) - float(q[3])
		d.lijn(x - s * 5.0, y + st[i][0] - st[i][1] * 0.5, x + s * 5.0, y + st[i][0] + st[i][1] * 0.5, LIJN, 2)

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 84], [59, 77], [67, 78], [80, 99], [56, 99]], K.Z_D, {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: _pluk(57 + i * 4.0, 82 + i * 0.5, -22.0 + i * 12.0, 6.0, 2.2, K.Z_L)
