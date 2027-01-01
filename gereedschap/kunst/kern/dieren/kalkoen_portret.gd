# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Kalkoen, hoort bij kalkoen.gd: een kaal blauw hoofd met wilde witte haren, borstelige wenkbrauwen, een rode lel naast zijn snavel, een gele strik op een wit hemd,
## en achter hem zijn waaier. De waaier doet mee: wijd als hij blij is, laag als hij sip is.
const Kalkoen := preload("res://kern/dieren/kalkoen.gd")
const ROZE := Color("#E9B4B6")

func maten() -> Dictionary:
	return {"oog": [12.5, 46.5, 4.8, 5.4], "mond": [61.0, 9.0], "hoed": [32.0, 20.0], "hals": [80.0, 15.0], "wang": [17.0, 57.5], "trek": []}

# ------------------------------------------------------------------------------ waaier, jas en hemd

func lijf() -> void:
	_waaier()
	d.bol(44, 122, 33, 36, Kalkoen.JAS, {"e": 2.5, "rand": 0.5})
	d.hoeken([[30, 84], [58, 84], [55, 97], [33, 97]], Kalkoen.HEMD, {"op": true, "rond": 3.0})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 13, 82], [44 + s * 19, 87], [44 + s * 14, 92], [44 + s * 11, 99], [44 + s * 7, 99]], Kalkoen.JAS_D, {"rond": 2.0, "rand": 0.4})
	d.hoeken([[35.5, 62], [52.5, 62], [54, 84], [34, 84]], C["b"], {"rond": 5.0})

func _waaier() -> void:
	var wijd: float = {"sip": 0.74, "boos": 1.06, "schrik": 1.10, "blij": 1.04, "lacht": 1.06}.get(gevoel, 1.0) if not slaapt else 0.7
	var op: float = {"sip": 10.0, "schrik": -2.0, "lacht": -1.0}.get(gevoel, 0.0)
	var m := Vector2(44, 76 + op)
	for laag in 2:
		for i in range(laag, 11, 2):
			var a := (i - 5) / 5.0 * 1.72 * wijd
			var r := Vector2(sin(a), -cos(a))
			var dw := Vector2(-r.y, r.x)
			var lang := 41.0 * (1.0 + 0.66 * maxf(cos(a), 0.0)) if absf(a) < 1.2 else 43.0
			lang = lerpf(42.0, 72.0, clampf(cos(a), 0.0, 1.0))
			for q: Array in [[1.0, Kalkoen.PUNT, 0.45], [0.90, Kalkoen.VEER_R, 0.0], [0.80, Kalkoen.VEER, 0.0], [0.60, Kalkoen.VEER_D, 0.0], [0.52, Kalkoen.VEER, 0.0]]:
				var l: float = lang * q[0]
				var b := 10.5 * (0.35 + 0.65 * minf(float(q[0]) + 0.05, 1.0))
				var pt: Array = []
				for k in 9:                                       # een ronde top
					var h := PI * k / 8.0
					var w := m + r * (l - b * 0.9 + sin(h) * b * 0.9) + dw * (cos(h) * b)
					pt.append([w.x, w.y])
				for zij: float in [-1.0, 1.0]: pt.append([m.x + dw.x * zij * 3.0, m.y + dw.y * zij * 3.0])
				if q[1] == Kalkoen.PUNT: d.hoeken(pt, q[1], {"rond": 3.0, "rand": q[2]})
				else:
					pt = pt.map(func(v: Array) -> Array: return [m.x + (v[0] - m.x) * 0.985, m.y + (v[1] - m.y) * 0.985])
					d.hoeken(pt, q[1], {"rond": 3.0, "op": true, "plat": 0.2})

# ------------------------------------------------------------------------------ de kop

func kop(m: Dictionary) -> void:
	_haren()
	d.bol(44, 48, 22, 21, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 56, 20.5, 13, C["b"], {"e": 2.2, "plat": 0.4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 16.5, 57.5, 5.4, 3.6, ROZE, {"op": true, "plat": 0.4})
	d.boog(38, 30.5, 5.0, 1.6, (C["b"] as Color).lightened(0.35))
	_ogen(m)
	_lel()
	_mond(m)

## Wilde witte haren, aan weerskanten van een kaal hoofd.
func _haren() -> void:
	var wild: float = {"schrik": 1.28, "lacht": 1.08, "sip": 0.84, "boos": 1.12}.get(gevoel, 1.0)
	for s: float in [-1.0, 1.0]:
		for q: Array in [[58.0, 17.0, 8.0, 132.0], [51.0, 20.0, 9.0, 108.0], [43.0, 21.0, 9.0, 84.0], [35.0, 18.0, 8.0, 58.0], [47.0, 15.0, 9.0, 96.0]]:
			var h := deg_to_rad(q[3])
			var r := Vector2(s * sin(h), -cos(h))
			var v := Vector2(44 + s * 15.0, q[0])
			var dw := Vector2(-r.y, r.x)
			var l: float = q[1] * wild
			d.hoeken([[v.x + dw.x * q[2] * 0.6, v.y + dw.y * q[2] * 0.6], [v.x + r.x * l * 0.6 + dw.x * q[2] * 0.55, v.y + r.y * l * 0.6 + dw.y * q[2] * 0.55], [v.x + r.x * l, v.y + r.y * l],
				[v.x + r.x * l * 0.6 - dw.x * q[2] * 0.55, v.y + r.y * l * 0.6 - dw.y * q[2] * 0.55], [v.x - dw.x * q[2] * 0.6, v.y - dw.y * q[2] * 0.6]], Kalkoen.HAAR, {"glad": 1, "rond": 2.5, "rand": 0.3})

## Zijn lel: hij begint boven zijn snavel en hangt er aan een kant langs. De strik en de lap onder zijn kin horen erbij.
func _lel() -> void:
	var zak := open_ * 1.1
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 8.0, 76.5, 5.0, 5.0, Kalkoen.LEL, {"rand": 0.4})
		d.bol(44 + s * 15.0, 74.0, 3.8, 4.2, Kalkoen.LEL.lerp(Color("#F09A8A"), 0.35), {"rand": 0.4})
	d.bol(44, 72.0 + zak * 0.5, 6.4, 9.0, Kalkoen.LEL, {"rand": 0.4, "val": 1})
	for s: float in [-1.0, 1.0]: d.hoeken([[44, 84], [44 + s * 11, 79.5], [44 + s * 12.5, 84], [44 + s * 11, 89]], Kalkoen.STRIK, {"rond": 2.0, "rand": 0.5})
	d.bol(44, 84.2, 3.2, 3.2, Kalkoen.STRIK, {"rand": 0.6})

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var e: Color = C["e"]
	var zak := open_ * 1.2
	if gevoel == "schrik": zak = 4.0 + mond * 3.0
	if zak > 1.0:
		d.hoeken([[35, y], [53, y], [50, y + 3 + zak], [44, y + 6 + zak], [38, y + 3 + zak]], e.darkened(0.14), {"glad": 1, "rond": 2.5, "val": 1})
		d.stip(44, y + 1.0 + zak * 0.5, 6.2, 1.2 + zak * 0.5, MOND_D)
		if zak > 3.0: d.stip(44, y + 1.4 + zak * 0.84, 3.9, 1.1 + zak * 0.14, TONG)
	else: d.hoeken([[37, y + 1], [51, y + 1], [44, y + 7]], e.darkened(0.14), {"glad": 1, "rond": 2.0, "val": 1})
	d.hoeken([[44, y - 10], [50, y - 5.5], [55, y + 0.5], [49, y + 2.5], [44, y + 4.5], [39, y + 2.5], [33, y + 0.5], [38, y - 5.5]], e, {"glad": 1, "rond": 4.0, "val": 1})
	d.lijn(45, y - 6, 47, y - 4, e.lightened(0.45))
	for s: float in [-1.0, 1.0]: d.px(int(43.5 + s * 3.5), int(y - 3.0 + d.dy), e.darkened(0.42))
	# de sliert, over zijn snavel heen naar links
	var zw: float = {"blij": 2.0, "lacht": 3.0, "schrik": -2.0, "denkt": -1.0}.get(gevoel, 0.0)
	d.bol(43.0, y - 8.0, 3.8, 2.8, Kalkoen.LEL, {"rand": 0.4, "hoek": -24.0})
	d.bol(37.6, y - 4.6, 3.0, 3.0, Kalkoen.LEL, {"rand": 0.3, "hoek": 20.0})
	d.bol(35.0 - zw * 0.5, y + 3.2, 3.3, 7.0, Kalkoen.LEL, {"rand": 0.4, "hoek": zw * 4.0, "val": 1})
	if zak <= 1.0:                       # de lijn van de snavel lacht of pruilt
		var k := e.darkened(0.42)
		match gevoel:
			"sip": d.boog(45, y + 2.5, 7.0, 2.6, k)
			"boos": d.boog(45, y + 2.0, 7.0, 1.4, k)
			"denkt": d.lijn(39, y + 2.5, 52, y - 0.5, k)
			"blij": d.boog(45, y + 0.5, 8.0, -3.4, k)
			_: d.boog(45, y + 1.5, 7.5, -2.2, k)

## Hij kijkt een beetje van boven op je neer.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel in ["neutraal", "denkt"] and not dicht: _ooglid(x, y, rx, ry, s, -ry * 0.44, -0.6, (C["b"] as Color).darkened(0.16))

## Borstelige witte wenkbrauwen, die harder werken dan die van een ander.
func _wenkbrauwen(q: Array) -> void:
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * q[0]
		var y: float = q[1] - q[3]
		var st: Array = {"sip": [-4.0, 20.0], "schrik": [-8.0, 6.0], "boos": [-1.5, -22.0], "denkt": [-7.5, -6.0] if s > 0 else [-3.0, 8.0], "lacht": [-5.0, 8.0], "blij": [-5.5, 6.0]}.get(gevoel, [-3.2, -6.0])
		d.bol(x + s * 0.5, y + st[0], 7.0, 3.0, Kalkoen.HAAR, {"hoek": s * -float(st[1]), "rand": 0.35, "e": 1.9})
		d.bol(x + s * 5.0, y + st[0] - 1.2 + s * 0.0, 3.0, 2.2, Kalkoen.HAAR, {"hoek": s * -30.0, "rand": 0.25})

## Nadenken: zijn stokje tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.lijn(58, 88, 73, 66, Kalkoen.STOK, 2, false)
	d.lijn(59, 88, 74, 66, Kalkoen.STOK.darkened(0.1), 1, false)
	d.bol(58, 89, 3.0, 2.6, Kalkoen.KURK, {"rand": 0.5})
	d.hoeken([[52, 91], [60, 86], [72, 92], [74, 98], [54, 98]], Kalkoen.HAND, {"glad": 1, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(57 + i * 5, 90 + i * 2, 60 + i * 5, 95 + i * 2, Kalkoen.HAND.darkened(0.3))
