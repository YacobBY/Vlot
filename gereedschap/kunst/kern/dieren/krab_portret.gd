# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Krab, hoort bij krab.gd: een breed koraalrood schild, twee ogen op korte steeltjes, een krulsnor, en een wit jasje met een kam in de borstzak. Links en rechts steekt een gepoetste schaar omhoog.
## Zijn snor en zijn steeltjes vertellen hoe het met hem gaat: de punten krullen op, of hangen.
const Krab := preload("res://kern/dieren/krab.gd")

## Waar zijn ogen zijn, per gevoel: [afstand tot het midden, rij] voor links en rechts.
const STEEL := {
	"neutraal": [[13.0, 29.0], [13.0, 29.0]], "blij": [[14.0, 27.0], [14.0, 27.0]], "lacht": [[14.5, 27.5], [14.5, 27.5]], "sip": [[21.0, 39.0], [21.0, 39.0]],
	"schrik": [[12.5, 18.0], [12.5, 18.0]], "denkt": [[15.0, 33.0], [12.0, 25.0]], "boos": [[11.5, 32.0], [11.5, 32.0]],
}

func maten() -> Dictionary:
	return {"oog": [13.0, 29.0, 5.0, 6.0], "mond": [69.0, 8.5], "hoed": [40.0, 20.0], "hals": [84.0, 20.0], "wang": [25.0, 58.0], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 118, 31, 42, Krab.JAS, {"e": 2.6, "rand": 0.25})
	d.lijn(37, 85, 37, 97, Krab.JAS_D.darkened(0.06), 1)
	for y: float in [88.5, 94.5]: d.stip(41.0, y, 1.9, 1.9, Krab.KNOOP)
	# zijn borstzak, met een kam
	for i in 5: d.lijn(53 + i * 2, 86, 53 + i * 2, 89, Krab.KAM)
	d.lijn(53, 88, 61, 88, Krab.KAM, 2)
	d.hoeken([[51, 90], [64, 90], [64, 98], [51, 98]], Krab.JAS, {"rand": 0.4, "rond": 1.0})
	d.lijn(51, 90, 63, 90, Krab.BIES)
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	d.bol(44, 80, 24, 7.0, Krab.JAS, {"e": 2.6, "val": 2, "rand": 0.3})
	d.boog(44, 85.5, 22.0, -2.2, Krab.BIES, 1)

## Zijn scharen steken voor hem omhoog.
func voor(_m: Dictionary) -> void:
	var l: float = {"blij": -2.0, "lacht": -4.0, "schrik": -6.0, "sip": 8.0}.get(gevoel, 0.0)
	var wijd: float = {"schrik": 26.0, "lacht": 20.0, "boos": 2.0, "sip": 2.0}.get(gevoel, 11.0)
	d.dy = 0.0
	_schaar(8.5, 86.0 + l, -1.0, wijd)
	if gevoel != "denkt": _schaar(79.5, 86.0 + l, 1.0, wijd)

## Een schaar die omhoog steekt: een bolle hand, en twee kromme vingers met een blanke punt. `wijd` = hoe ver hij open is, in graden.
func _schaar(x: float, y: float, s: float, wijd: float) -> void:
	for t: float in [-1.0, 1.0]:
		var h := deg_to_rad(t * (wijd - 8.0))
		var groot := 1.0 if t * s > 0.0 else 0.88
		var om := func(l: Array) -> Array:
			var uit: Array = []
			for q: Array in l:
				var v := Vector2((float(q[0]) - 4.0) * t, q[1]).rotated(h) * groot + Vector2(x + 4.0 * t, y)
				uit.append([v.x, v.y])
			return uit
		d.hoeken(om.call([[1.5, 1.0], [9.0, 0.0], [11.2, -8.0], [9.4, -16.0], [2.4, -23.0], [4.4, -15.0], [4.6, -9.5], [2.4, -5.0]]), C["b"], {"glad": 1, "rond": 3.2, "rand": 0.45})
		d.hoeken(om.call([[11.4, -11.0], [9.4, -16.0], [2.4, -23.0], [4.4, -15.0], [4.2, -11.5]]), Krab.STAAL, {"glad": 1, "rond": 2.4, "rand": 0.45})
	d.bol(x, y + 3.5, 10.5, 9.0, C["b"], {"e": 2.3, "rand": 0.25})
	d.bol(x + 2.5, y + 1.0, 3.0, 2.4, C["e"], {"op": true, "plat": 0.5})
	d.bol(x - s * 1.0, y + 18.0, 8.0, 9.5, Krab.JAS, {"e": 2.6, "rand": 0.4})
	d.bol(x - s * 0.6, y + 10.5, 9.0, 2.8, Krab.JAS_D, {"e": 2.8, "rand": 0.3})

func kop(m: Dictionary) -> void:
	var st: Array = STEEL[gevoel]
	for s: float in [-1.0, 1.0]:
		var q: Array = st[0] if s < 0.0 else st[1]
		var a := Vector2(44 + s * 11.0, 47)
		var b := Vector2(44 + s * float(q[0]), float(q[1]))
		d.hoeken([[a.x - 6.2, a.y + 3], [b.x - 4.4, b.y], [b.x + 4.4, b.y], [a.x + 6.2, a.y + 3]], C["b"], {"rond": 3.0, "rand": 0.3})
	# zijn schild: breed, met een punt aan elke kant
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 22, 46], [44 + s * 39.5, 53], [44 + s * 30, 62], [44 + s * 20, 64]], C["b"], {"glad": 0, "rond": 3.0})
	d.bol(44, 58.5, 32.0, 18.5, C["b"], {"e": 2.3, "val": 4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11.0, 46.0, 6.4, 5.4, C["b"], {"plat": 0.5})
	d.bol(44, 70.0, 20.0, 7.0, C["l"], {"op": true, "houd": false, "e": 2.3, "plat": 0.1})
	for q: Array in [[44.0, 43.6, 2.6, 1.8], [25.5, 49.5, 2.4, 1.8], [62.5, 49.5, 2.4, 1.8], [18.5, 55.0, 1.6, 1.4], [69.5, 55.0, 1.6, 1.4]]: d.stip(q[0], q[1], q[2], q[3], C["e"])
	for s: float in [-1.0, 1.0]:
		d.stip(44 + s * m["wang"][0], m["wang"][1] + 4.0, 4.2, 2.3, C["e"])
		var q: Array = st[0] if s < 0.0 else st[1]
		_oogbol(44 + s * float(q[0]), float(q[1]), s, m["oog"])
	_mond(m)
	_krulsnor()

## Een oogbol op een steeltje; is het oog dicht, dan is het een rood bolletje met een boogje.
func _oogbol(x: float, y: float, s: float, q: Array) -> void:
	var r := 9.8 if gevoel != "schrik" else 10.8
	var toe := dicht and gevoel != "lacht" or gevoel == "lacht"
	d.bol(x, y, r, r, C["b"] if toe else Krab.OOGWIT, {"e": 2.0, "rand": 0.5, "plat": 0.25})
	var donker := Color("#3D2A2A")
	if toe:
		if gevoel == "lacht": d.boog(x, y + 2.0, 6.0, 5.0, donker, 2)
		else: d.boog(x, y + 1.5, 5.6, -2.6, donker, 2)
		return
	match gevoel:
		"schrik":
			d.stip(x, y, 3.4, 3.8, donker)
			d.stip(x + 1.2, y - 1.4, 1.1, 1.1, GLANS)
		"denkt":
			d.stip(x + 1.8, y - 2.0, 4.8, 5.4, donker)
			d.stip(x + 3.2, y - 4.0, 1.7, 1.7, GLANS)
		_:
			var laag := 1.4 if gevoel in ["sip", "boos"] else 0.4
			d.stip(x, y + laag, q[2], q[3], donker)
			if gevoel == "blij":
				d.stip(x + 1.8, y - 1.8, 2.1, 2.1, GLANS)
				d.stip(x - 1.7, y + 3.0, 1.2, 1.2, GLANS)
			else:
				d.stip(x + 1.7, y - 1.6 + laag, 1.8, 1.8, GLANS)
				d.px(int(x - 2.0), int(y + 3.2 + d.dy), donker.lightened(0.35))
			if gevoel == "sip": _lid(x, y, r - 1.0, s, -1.6, 2.6)
			elif gevoel == "boos": _lid(x, y, r - 1.0, s, -2.2, -3.2)

## Een zwaar ooglid over de hele bol: `scheef` > 0 hangt aan de buitenkant.
func _lid(x: float, y: float, r: float, s: float, af: float, scheef: float) -> void:
	var kleur: Color = (C["b"] as Color).darkened(0.10)
	for ix in range(floori(x - r), ceili(x + r)):
		var t := (ix + 0.5 - x) / r * s
		var grens := y + af + scheef * t
		for iy in range(floori(y - r), ceili(y + r)):
			if pow((ix + 0.5 - x) / r, 2) + pow((iy + 0.5 - y) / r, 2) > 1.0: continue
			if iy + 0.5 < grens - 1.0: d.px(ix, iy + int(d.dy), kleur)
			elif iy + 0.5 < grens: d.px(ix, iy + int(d.dy), kleur.darkened(0.42))

## Zijn krulsnor. Blij: de krullen staan hoog. Sip: de punten hangen naar beneden.
func _krulsnor() -> void:
	var y := 62.5
	var op: float = {"blij": 2.0, "lacht": 2.5, "schrik": 4.0, "denkt": 1.0}.get(gevoel, 0.0)
	var k := Krab.SNOR
	for s: float in [-1.0, 1.0]:
		if gevoel == "sip":
			d.hoeken([[44, y - 2], [44 + s * 8, y - 2.5], [44 + s * 15, y + 2], [44 + s * 19, y + 9], [44 + s * 15.5, y + 9.5], [44 + s * 12, y + 4.5], [44 + s * 7, y + 2.5], [44, y + 2]], k, {"glad": 1, "rond": 1.5, "plat": 0.4})
			continue
		d.hoeken([[44, y - 1.5], [44 + s * 7, y - 3.0], [44 + s * 13, y], [44 + s * 17.5, y - 1.5 - op], [44 + s * 20, y - 1.0 - op], [44 + s * 17, y + 3.5], [44 + s * 9, y + 4.5], [44, y + 2.5]], k, {"glad": 1, "rond": 1.5, "plat": 0.4})
		# het krulletje
		for i in 11:
			var h := -0.3 + i * 0.44
			var r := 3.9 - i * 0.17
			d.stip(44 + s * (17.0 + cos(h) * r), y - 3.0 - op - sin(h) * r, 1.15, 1.15, k)
	d.lijn(44, y - 1, 44, y + 1, k.darkened(0.25), 1)

func _wenkbrauwen(_q: Array) -> void: pass
func _mondkleur() -> Color: return Color("#8C3A34")

## Nadenken: met een punt van zijn schaar aan zijn snor.
func _poot() -> void:
	d.dy = 0.0
	_schaar(69.0, 88.0, 1.0, 3.0)
