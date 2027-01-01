# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Enzo, hoort bij vleermuis.gd. Hier staat zijn kop rechtop, ook als hij in het spel hangt: zo lees je elk gevoel. Oren zo groot als zijn kop (een recht op, een opzij: hij hoort altijd
## net iets), en op zijn sjaal drie stippen op een rij.
const Enzo := preload("res://kern/dieren/vleermuis.gd")

func maten() -> Dictionary:
	return {"oog": [12.0, 59.5, 5.4, 6.4], "mond": [72.0, 5.6], "hoed": [43.0, 18.0], "hals": [85.0, 18.0], "wang": [18.5, 68.5], "lip": 69.0, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 116, 24, 32, C["b"], {"e": 2.4})
	d.hoeken([[33, 70], [55, 70], [57, 90], [31, 90]], C["b"], {"rond": 4.0})                              # zijn hals, onder de sjaal
	d.bol(44, 116, 14, 28, C["l"], {"e": 2.4, "plat": 0.3})
	for s: float in [-1.0, 1.0]:                          # zijn vleugels, gevouwen als een jas
		d.hoeken([[44 + s * 15, 86], [44 + s * 25, 82], [44 + s * 34, 88], [44 + s * 37, 99], [44 + s * 13, 99]], Enzo.VEL, {"glad": 1, "rand": 0.4, "rond": 4.0})
		d.lijn(44 + s * 25, 86, 44 + s * 27, 97, Enzo.VEL_D)
		d.lijn(44 + s * 20, 88, 44 + s * 20, 97, Enzo.VEL_D)

## Een oor als een groot blad met een punt. as = [voet x, voet y, top x, top y, halve breedte], allemaal vanaf het midden.
func _oor(s: float) -> void:
	var st := oor
	if st == "scheef": st = "perk" if s > 0 else "plat"
	var q: Array = {"perk": [15.0, 50.0, 29.0, 4.0, 14.5], "hang": [18.0, 54.0, 42.5, 62.0, 10.5], "plat": [17.0, 52.0, 42.5, 31.0, 12.0]}.get(st, [15.0, 50.0, 26.0, 5.0, 14.5] if s < 0 else [17.0, 51.0, 41.5, 17.0, 13.5])
	var a := Vector2(44 + s * q[0], q[1])
	var b := Vector2(44 + s * q[2], q[3])
	var langs := (b - a).normalized()
	var dwars := Vector2(-langs.y, langs.x)
	var l := a.distance_to(b)
	for laag in 2:
		var f := 1.0 if laag == 0 else 0.60
		var p: Array = []
		for t: Array in [[0.0, 0.80], [0.22, 1.0], [0.45, 0.86], [0.72, 0.46], [1.0, 0.0], [1.0, 0.0], [0.72, -0.46], [0.45, -0.86], [0.22, -1.0], [0.0, -0.80]]:
			var w: Vector2 = a + langs * l * (float(t[0]) * (0.80 if laag == 1 else 1.0) + (0.10 if laag == 1 else 0.0)) + dwars * (float(q[4]) * float(t[1]) * f)
			p.append([w.x, w.y])
		if laag == 0: d.hoeken(p, C["b"], {"glad": 1, "rond": 4.0, "rand": 0.45})
		else: d.hoeken(p, C["e"], {"glad": 1, "op": true, "rond": 3.0, "plat": 0.3})
	var buiten := dwars if dwars.x * s > 0.0 else -dwars                       # ribbels, zoals in een vleermuisoor
	var ribbel := (C["e"] as Color).darkened(0.13)
	for i in 4:
		var w := a + langs * l * (0.34 + i * 0.12)
		var b_: float = float(q[4]) * (0.52 - i * 0.10)
		d.lijn(w.x + buiten.x * b_, w.y + buiten.y * b_, w.x + buiten.x * b_ * 0.25 + langs.x, w.y + buiten.y * b_ * 0.25 + langs.y, ribbel)

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: _oor(s)
	d.bol(44, 59, 25.5, 20.5, C["b"], {"e": 2.3, "val": 4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 13, 68, 12, 9, C["b"], {"e": 2.3, "plat": 0.6})
	for i: float in [-1.0, 1.0]: d.bol(44 + i * 2.6, 39.5 - absf(i), 2.4, 5.0, C["b"], {"hoek": i * 20.0})      # een kuifje
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 10.5, 62, 11.0, 13.0, C["l"], {"op": true, "e": 2.0})
	d.hoeken([[39, 40], [49, 40], [47, 58], [44, 63], [41, 58]], C["b"], {"op": true, "glad": 1})
	_ogen(m)
	d.bol(44, 72, 10, 6.8, C["l"], {"plat": 0.2})
	if open_ > 2.0: d.bol(44, 76 + open_ * 0.4, 7.0, 4.6, C["l"], {"plat": 0.2})
	_neus(44, 67.4, 3.8, 2.7, Color("#B5607C"))
	_mond(m)

## Een klein tandje, als zijn mond open is.
func _mond_zelf(m: Dictionary, laag: float) -> void:
	super(m, laag)
	if gevoel in ["schrik", "sip", "boos"] or (mond == 0 and gevoel != "lacht"): return
	var y := int(m["mond"][0] + d.dy + (-1 if gevoel == "blij" else (-2 if gevoel == "lacht" else 0)))
	for q: Array in [[41, 0], [42, 0], [41, 1]]: d.px(q[0], y + q[1], WIT)

## Zijn wenkbrauwen staan hoog: hij hoorde net iets.
func _wenkbrauwen(q: Array) -> void:
	if not gevoel in ["neutraal", "blij"]: return super(q)
	var kleur := (C["d"] as Color).darkened(0.22)
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * q[0]
		var y: float = q[1] - q[3] - (6.0 if s > 0.0 else 4.6)
		d.lijn(x - s * 3.4, y - 0.8, x + s * 3.4, y + 0.6, kleur, 2)

func voor(_m: Dictionary) -> void:
	d.dy = roundf(d.dy * 0.35)
	d.bol(44, 88.0, 25, 6.6, Enzo.SJAAL, {"e": 2.8, "rand": 0.5, "val": 2})
	d.hoeken([[22, 86], [32, 88], [27, 99], [15, 99]], Enzo.SJAAL, {"rand": 0.5, "rond": 2.5, "val": 1})
	d.bol(26.5, 88.0, 5.0, 5.0, Enzo.SJAAL_D, {"rand": 0.5})
	for i in 3: d.stip(38.5 + i * 8.0, 88.5, 2.3, 2.3, Enzo.STIP)

## Nadenken is bij hem luisteren: de punt van een vleugel achter zijn oor.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[62, 99], [60, 84], [66, 70], [71, 52], [76, 60], [84, 62], [80, 72], [82, 84], [78, 99]], Enzo.VEL, {"glad": 1, "rand": 0.5, "rond": 3.0, "val": 1})
	for q: Array in [[72, 56], [81, 64], [79, 78]]: d.lijn(66, 88, q[0], q[1], Enzo.VEL_D)
