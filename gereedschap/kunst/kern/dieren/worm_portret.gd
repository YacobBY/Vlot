# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Worm, hoort bij worm.gd: zijn kop met een hoge hoed en een geel strikje, op een hals met ringetjes die uit zijn appel komt. Van de appel zie je de bovenkant, met een blad.
## Zijn hoed doet mee met het gevoel: hij springt op van schrik, en zakt over zijn ogen als hij sip is.
const Worm := preload("res://kern/dieren/worm.gd")

func maten() -> Dictionary:
	return {"oog": [10.5, 52.5, 4.8, 5.8], "mond": [66.0, 6.5], "hoed": [36.0, 18.0], "hals": [80.0, 13.0], "wang": [16.5, 62.5], "trek": ["blos"]}

func lijf() -> void:
	# de appel
	d.hoeken([[52, 82], [55, 82], [58, 70], [63, 62], [59, 60], [53, 69]], Worm.STEEL, {"glad": 1, "rond": 2.0, "rand": 0.4})
	d.bol(74, 72, 13.5, 7.0, Worm.BLAD, {"hoek": -24.0, "e": 1.9, "rand": 0.5})
	d.lijn(64, 76, 83, 68, Worm.BLAD_L, 1)
	d.bol(44, 114, 43, 36, Worm.ROOD, {"e": 2.4, "rand": 0.4})
	var rood := Art.rgb(Worm.ROOD)
	for y in range(76, Doek.H):                                                              # de gele ster bovenop, met een oranje rand
		for x in Doek.B:
			if d.kl[y * Doek.B + x] != rood: continue
			var u := (x + 0.5 - 44.0) / 40.0
			var ster := 96.0 - u * u * 10.0 + sin(u * 11.0) * 3.0 + sin(u * 23.0 + 1.0) * 1.6 - y
			if ster > 3.0: d.kl[y * Doek.B + x] = Art.rgb(Worm.GEEL)
			elif ster > 0.0: d.kl[y * Doek.B + x] = Art.rgb(Worm.ORANJE)
	# het gaatje waar hij uit komt
	d.bol(44, 88, 21.5, 7.0, Worm.VLEES, {"e": 2.0, "rand": 0.5})
	d.bol(44, 88.5, 18.5, 5.4, Worm.DIEP, {"e": 2.0, "toon": Doek.VLAK})
	# zijn hals, met ringetjes
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.5)
	for i in 4: d.bol(44, 89.0 - i * 5.5, 15.0 - i * 0.5, 5.4, C["b"] if i % 2 == 1 else C["d"], {"e": 2.6, "ytot": 92.5 - d.dy})
	d.dy = 0.0

func kop(m: Dictionary) -> void:
	d.bol(44, 53, 20.5, 23.5, C["b"], {"e": 2.25, "val": 3})
	d.bol(44, 61, 21.0, 15.0, C["b"], {"e": 2.3, "plat": 0.45})
	for s: float in [-1.0, 1.0]:                                                            # zijn ringetjes, tot aan zijn wangen
		for q: Array in [[41.0, 8.0, 20.5], [50.5, 6.0, 20.5], [70.0, 7.5, 17.5]]:
			d.hoeken([[44 + s * q[2], q[0]], [44 + s * q[2], q[0] + 4.5], [44 + s * (q[2] - q[1]), q[0] + 3.4], [44 + s * (q[2] - q[1]), q[0] + 2.0]], C["d"], {"op": true, "glad": 1})
	_ogen(m)
	_mond(m)

## Zijn hoge hoed, en zijn strikje.
func voor(_m: Dictionary) -> void:
	var op: float = {"schrik": -5.0, "sip": 3.0, "lacht": -1.0}.get(gevoel, 0.0)
	var hoek: float = {"blij": 7.0, "lacht": 10.0, "denkt": -8.0, "sip": 6.0, "schrik": -6.0}.get(gevoel, 4.0)
	var om := func(x: float, y: float) -> Array:
		var q := Vector2(x, y).rotated(deg_to_rad(hoek))
		return [44.0 + q.x, 36.0 + op + q.y]
	d.hoeken([om.call(-13, 1), om.call(-13.5, -10), om.call(-15, -25), om.call(15, -25), om.call(13.5, -10), om.call(13, 1)], Worm.HOED, {"rond": 4.0, "rand": 0.3})
	d.hoeken([om.call(-13.6, 0), om.call(-13.8, -7), om.call(13.8, -7), om.call(13.6, 0)], Worm.LINT, {"rond": 2.0, "op": true})
	var m: Array = om.call(0, 1)
	d.bol(m[0], m[1], 21.5, 4.4, Worm.HOED, {"hoek": hoek, "rand": 0.5, "val": 3, "e": 2.5})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.7)
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 2, 78], [44 + s * 13, 72.5], [44 + s * 14.5, 78], [44 + s * 13, 84.5], [44 + s * 2, 80]], Worm.LINT, {"glad": 1, "rond": 3.0, "rand": 0.5})
		d.lijn(44 + s * 5, 78, 44 + s * 9, 77 - 1, Worm.LINT.darkened(0.24))
	d.bol(44, 79, 3.6, 4.0, Worm.LINT, {"e": 2.3, "rand": 0.6})
	d.dy = 0.0

func _mondkleur() -> Color: return Color("#6E2A50")

## Zijn ogen zijn paarsbruin, met wit erom.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if not dicht and gevoel in ["neutraal", "blij", "sip", "boos"]:                          # met wit erom, net als op zijn lijf
		d.stip(x, y, rx + 2.6, ry + 2.0, (C["d"] as Color).darkened(0.1))
		d.stip(x, y, rx + 2.0, ry + 1.4, WIT)
	super(x, y, rx, ry, s)
	for i in range(int(y + d.dy - ry - 4) * Doek.B, int(y + d.dy + ry + 5) * Doek.B): if d.kl[i] == Art.rgb(OOG): d.kl[i] = Art.rgb(Color("#3A2136"))

## Nadenken: met het puntje van zijn staart aan zijn kin.
func _poot() -> void:
	d.dy = 0.0
	for i in 6:
		var t := i / 5.0
		var q := Vector2(70, 97).lerp(Vector2(76, 84), t).lerp(Vector2(76, 84).lerp(Vector2(61, 73), t), t)
		d.bol(q.x, q.y, 5.6 - i * 0.45, 5.2 - i * 0.4, C["b"] if i % 2 == 1 else C["d"], {"e": 2.1, "rand": 0.4})
