# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Rups, hoort bij rups.gd: een rond groen hoofd met zware oogleden en wallen, twee voelsprieten, en een geruit servet, want er kan altijd iets te eten komen.
## Alleen van schrik gaan haar ogen helemaal open.
const Rups := preload("res://kern/dieren/rups.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 56.0, 7.0, 7.4], "mond": [71.5, 7.5], "hoed": [40.0, 20.0], "hals": [86.0, 15.0], "wang": [21.0, 67.5], "trek": []}

func lijf() -> void:
	for i in 2:                                                                             # de eerste ringetjes van haar lijf, en twee laarsjes
		d.bol(44, 104 - i * 9, 21.0 - i * 2.0, 11.0, Rups.GROEN[i % 2], {"e": 2.3, "rand": 0.5})
	var op: float = {"blij": -6.0, "lacht": -9.0, "schrik": -11.0, "sip": 5.0}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:
		if gevoel == "denkt" and s > 0.0: continue
		d.hoeken([[44 + s * 14, 90], [44 + s * 24, 88 + op], [44 + s * 28, 95 + op], [44 + s * 16, 99]], Rups.GROEN[0], {"glad": 1, "rond": 3.0, "rand": 0.5})
		d.bol(44 + s * 27.5, 91 + op, 6.4, 6.0, Rups.LAARS, {"e": 2.3, "rand": 0.5})

func kop(m: Dictionary) -> void:
	_sprieten()
	d.bol(44, 56, 26.5, 22.0, C["b"], {"e": 2.3, "val": 4})
	d.bol(44, 65, 26.0, 13.5, C["b"], {"e": 2.3, "plat": 0.45})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * m["wang"][0], m["wang"][1], 4.0, 2.4, C["e"])
	_ogen(m)
	_mond(m)

## Haar voelsprieten, per stand van de oren: [opzij, rij].
func _sprieten() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = {"perk": [17, 10], "hang": [33, 42], "plat": [31, 27]}.get(oor, [23, 14])
		if oor == "scheef": q = [14, 9] if s > 0.0 else [30, 25]
		if gevoel == "schrik": q = [12, 6]
		_spriet(Vector2(44 + s * 8, 38), Vector2(44 + s * q[0], q[1]), s)

func _spriet(a: Vector2, b: Vector2, s: float) -> void:
	var k := Vector2(a.x + s * 2, lerpf(a.y, b.y, 0.9) - 4)
	var een: Array = []
	var twee: Array = []
	for i in 13:
		var t := i / 12.0
		var q := a.lerp(k, t).lerp(k.lerp(b, t), t)
		var n := ((k - a).lerp(b - k, t)).normalized().orthogonal() * 2.0
		een.append([q.x + n.x, q.y + n.y])
		twee.push_front([q.x - n.x, q.y - n.y])
	d.hoeken(een + twee, Rups.SPRIET, {"rond": 2.0, "rand": 0.3})
	d.bol(b.x, b.y, 3.9, 3.9, Rups.KNOP, {"e": 2.0, "rand": 0.4})

## Een oog met een zwaar ooglid: open [0 = dicht, 1 = helemaal], en `scheef` > 0 = zielig, < 0 = boos.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var lijn := Color("#4A5A2A")
	var lid: Color = (C["b"] as Color).darkened(0.17)
	if gevoel == "lacht":
		d.boog(x, y + 3.0, rx, 5.5, lijn, 2)
		return
	if dicht:
		d.stip(x, y, rx + 0.5, ry + 0.3, lid)
		d.boog(x, y + 4.0, rx + 0.4, -2.6, lijn, 2)
		return
	d.stip(x, y, rx + 0.6, ry + 0.6, lid.darkened(0.22))
	d.stip(x, y, rx, ry, WIT)
	if gevoel == "schrik":
		d.stip(x, y, 2.6, 3.0, OOG)
		d.px(int(x + 0.5), int(y - 1.5 + d.dy), GLANS)
		return
	var blik := Vector2(1.6, -0.6) if gevoel == "denkt" else Vector2(0, 1.4)
	d.stip(x + blik.x, y + blik.y, 4.6, 5.2, OOG)
	d.stip(x + blik.x + 1.6, y + blik.y + 0.4, 1.6, 1.6, GLANS)
	if gevoel == "blij": d.stip(x + blik.x - 1.6, y + blik.y + 2.8, 1.1, 1.1, GLANS)
	var af: float = {"blij": -2.6, "denkt": -2.4, "sip": 0.4, "boos": -0.4}.get(gevoel, -0.4)
	var scheef: float = {"sip": 2.6, "boos": -3.0}.get(gevoel, 0.6)
	for ix in range(floori(x - rx - 1), ceili(x + rx + 1)):
		var t := (ix + 0.5 - x) / rx * s
		var grens := y + af + scheef * t
		for iy in range(floori(y - ry - 1), ceili(y + ry + 1)):
			if pow((ix + 0.5 - x) / (rx + 0.6), 2) + pow((iy + 0.5 - y) / (ry + 0.6), 2) > 1.0: continue
			if iy + 0.5 < grens - 1.0: d.px(ix, iy + int(d.dy), lid)
			elif iy + 0.5 < grens + 0.6: d.px(ix, iy + int(d.dy), lijn)
	d.boog(x, y + ry + 2.2, rx * 0.72, -1.4, lid, 1)                                           # wallen

func _wenkbrauwen(_q: Array) -> void: pass
func _mondkleur() -> Color: return Color("#5C6E2E")

## Haar servet, als een slab onder haar kin.
func voor(_m: Dictionary) -> void:
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.5)
	d.hoeken([[24, 78], [64, 78], [62, 88], [44, 99], [26, 88]], Rups.SERVET, {"glad": 1, "rond": 3.0, "rand": 0.35, "val": 2})
	var wit := Art.rgb(Rups.SERVET)
	var rood := Art.rgb(Rups.RUIT)
	for y in range(76, Doek.H):
		for x in range(20, 68):
			var i := y * Doek.B + x
			if d.kl[i] == wit and (x / 4 + (y - int(d.dy)) / 4) % 2 == 0: d.kl[i] = rood
	d.dy = 0.0

## Nadenken: met een laarsje aan haar kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[58, 99], [72, 99], [68, 88], [58, 88]], Rups.GROEN[0], {"rond": 3.0, "rand": 0.5})
	d.bol(59.5, 84.5, 7.0, 6.0, Rups.LAARS, {"e": 2.3, "rand": 0.5, "val": 1})
