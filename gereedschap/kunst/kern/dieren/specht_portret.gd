# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Specht, hoort bij specht.gd: een wit gezicht met een zwarte snor, een grote rode kuif, een rechte beitel van een snavel, een potlood achter zijn oor en de band van zijn leren schort.
## Zijn kuif doet wat hij voelt: recht overeind van schrik, plat als hij sip is. De snavel (`_dolk`) is naar die van ekster_portret.gd. Ook de grondvorm van kraai_portret.gd.
const S := preload("res://kern/dieren/specht.gd")
const KEEL := Color("#8E3A48")

func maten() -> Dictionary:
	return {"oog": [12.5, 53.0, 5.2, 6.4], "mond": [66.0, 7.0], "hoed": [38.0, 20.0], "hals": [85.0, 15.0], "wang": [18.5, 64.0], "trek": ["blos"]}

func lijf() -> void:
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 28, 110, 13, 29, S.ZWART, {"rand": 0.4, "hoek": s * -8.0})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 29, 90, 5.5, 6.5, S.WIT_, {"op": true, "hoek": s * -24.0})
	d.bol(44, 122, 26, 47, S.BUIK, {"e": 2.15, "rand": 0.3})
	# zijn schort: de band over zijn schouders en de bovenrand
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 17, 80], [44 + s * 22, 83], [44 + s * 17, 95], [44 + s * 11, 95]], S.LEER_D, {"op": true, "rond": 1.5, "rand": 0.4})
	d.hoeken([[27, 90.5], [61, 90.5], [64, 99], [24, 99]], S.LEER, {"rand": 0.5, "rond": 2.5, "val": 1})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 14.0, 93.0, 1.6, 1.6, S.GEEL)
	for i in 6: d.px(32 + i * 5, 95, S.LEER_L)

func kop(m: Dictionary) -> void:
	_rodekuif()
	d.bol(44, 34, 17, 10, S.ROOD)
	d.bol(44, 79, 17, 13, S.BUIK, {"e": 2.3})
	d.bol(44, 53, 24.0, 22.0, S.WIT_, {"e": 2.3, "val": 4})
	# het rood loopt tot zijn wenkbrauwen, met een punt in het midden
	d.hoeken([[16, 50], [18, 38], [28, 28], [44, 26], [60, 28], [70, 38], [72, 50], [64, 43], [55, 40.5], [44, 46], [33, 40.5], [24, 43]], S.ROOD, {"op": true, "glad": 1, "rond": 4.0})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 7, 65], [44 + s * 14, 69], [44 + s * 25, 66], [44 + s * 24, 71], [44 + s * 15, 75], [44 + s * 7, 71]], S.ZWART, {"op": true, "glad": 1, "rond": 2.0})      # zijn snor
	_ogen(m)
	_mond(m)
	_potlood()

## Vijf pieken achter zijn kop.
func _rodekuif() -> void:
	var st: Array = {
		"rust": [[-13, 32, -26.0, 13.0], [-7, 27, -14.0, 17.0], [0, 24, -2.0, 19.0], [7, 27, 10.0, 16.0], [13, 32, 24.0, 12.0]],
		"perk": [[-14, 31, -22.0, 15.0], [-7, 26, -10.0, 19.0], [0, 22, 1.0, 21.0], [7, 26, 12.0, 18.0], [14, 31, 24.0, 14.0]],
		"hang": [[-15, 36, -74.0, 12.0], [-8, 31, -58.0, 13.0], [0, 30, 50.0, 12.0], [8, 31, 62.0, 13.0], [15, 36, 78.0, 11.0]],
		"plat": [[-14, 34, -52.0, 13.0], [-7, 29, -38.0, 14.0], [0, 27, 20.0, 13.0], [7, 29, 38.0, 14.0], [14, 34, 54.0, 12.0]],
		"scheef": [[-13, 32, -14.0, 13.0], [-7, 27, 2.0, 16.0], [0, 24, 14.0, 18.0], [7, 27, 26.0, 16.0], [13, 32, 38.0, 12.0]],
	}[oor]
	for i: int in [0, 4, 1, 3, 2]:
		var q: Array = st[i]
		var l: float = float(q[3]) * (1.14 if gevoel == "schrik" else 1.0)
		var w := Vector2(sin(deg_to_rad(q[2])), -cos(deg_to_rad(q[2])))
		var dw := Vector2(-w.y, w.x)
		var v := Vector2(44 + float(q[0]), q[1])
		var p := func(a: float, b: float) -> Array: return [(v + w * a + dw * b).x, (v + w * a + dw * b).y]
		d.hoeken([p.call(-6.0, -6.0), p.call(l * 0.35, -6.0), p.call(l * 0.75, -3.4), p.call(l, 0.4), p.call(l * 0.72, 3.6), p.call(l * 0.35, 6.0), p.call(-6.0, 6.0)], S.ROOD if i % 2 == 0 else S.ROOD_D, {"glad": 1, "rond": 3.5, "rand": 0.35})

func _potlood() -> void:
	d.hoeken([[66.0, 44.5], [68.5, 38.5], [84, 30.5], [87, 36.5]], S.GEEL, {"rand": 0.5, "rond": 1.5})
	d.hoeken([[66.0, 44.5], [68.5, 38.5], [60.5, 45.0]], S.HOUT, {"rond": 1.0, "rand": 0.3})
	d.stip(62.4, 43.9, 1.6, 1.3, S.ZWART)
	d.hoeken([[81.5, 31.8], [84.5, 37.8], [88.0, 36.0], [85.5, 30.0]], S.GUM, {"rand": 0.4, "rond": 1.5})

func _mond(m: Dictionary) -> void: _dolk(float(m["mond"][0]), 7.0, 17.0, S.SNAVEL, S.SNAVEL_D, 1.15)
func mondlijn() -> Color: return Color("#8A8494")

## Een rechte snavel van voren: y = waar hij opengaat, b = halve breedte, l = hoe ver de punt naar beneden komt, zakt = hoe ver hij opengaat.
func _dolk(y: float, b: float, l: float, boven: Color, onder: Color, zakt: float) -> void:
	var zak := open_ * zakt
	if gevoel == "schrik": zak = 3.4 + mond * 2.8
	if zak > 1.0:
		d.hoeken([[44 - b * 0.96, y], [44 + b * 0.96, y], [44 + b * 0.72, y + l * 0.42 + zak], [44.8, y + l * 0.72 + zak], [43.2, y + l * 0.72 + zak], [44 - b * 0.72, y + l * 0.42 + zak]], onder, {"glad": 1, "rond": 2.0, "val": 1})
		d.hoeken([[44 - b * 0.74, y], [44 + b * 0.74, y], [44 + b * 0.54, y + l * 0.34 + zak], [44, y + l * 0.50 + zak], [44 - b * 0.54, y + l * 0.34 + zak]], KEEL, {"glad": 1, "rond": 2.0})
		if zak > 3.2: d.hoeken([[44 - b * 0.36, y + l * 0.2 + zak * 0.4], [44 + b * 0.36, y + l * 0.2 + zak * 0.4], [44 + b * 0.22, y + l * 0.26 + zak], [44 - b * 0.22, y + l * 0.26 + zak]], TONG, {"glad": 1, "rond": 1.5})
	var kort := minf(zak * 1.1, l * 0.55)
	d.hoeken([[44, y - b * 1.25], [44 + b * 0.72, y - b * 0.66], [44 + b * 1.04, y + 0.5], [44 + b * 0.60, y + l * 0.48 - kort * 0.6], [45.2, y + l - kort], [42.8, y + l - kort], [44 - b * 0.60, y + l * 0.48 - kort * 0.6], [44 - b * 1.04, y + 0.5], [44 - b * 0.72, y - b * 0.66]], boven, {"glad": 1, "rond": 3.2, "val": 1})
	d.lijn(45, y - b * 0.7, 46, y + l * 0.35 - kort * 0.5, boven.lightened(0.38))
	for s: float in [-1.0, 1.0]: d.lijn(43.5 + s * b * 0.42, y - b * 0.34, 43.5 + s * b * 0.42, y - b * 0.34 + 1, boven.darkened(0.45))
	if zak <= 1.0:                               # zijn mondhoeken
		var hoek: float = {"blij": -3.0, "sip": 2.6, "boos": 1.6, "denkt": 0.0}.get(gevoel, -1.4)
		for s: float in [-1.0, 1.0]: d.lijn(44 + s * (b * 1.02), y + 1.0, 44 + s * (b * 1.02 + 3.6), y + 1.0 + hoek, mondlijn())

## Nadenken: de punt van zijn vleugel tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 84], [59, 78], [67, 79], [79, 99], [56, 99]], S.ZWART, {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.stip(59.5 + i * 3.6, 81.5 + i * 0.6, 1.5, 2.2, S.WIT_)

func _wenkbrauwen(q: Array) -> void:
	var was: Color = C["d"]
	C["d"] = S.ROOD_D                             # op dat rood zie je zijn wenkbrauwen anders niet
	super(q)
	C["d"] = was

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var was: Color = C["b"]
	C["b"] = S.WIT_.darkened(0.03)                # zijn oogleden zijn wit
	super(x, y, rx, ry, s)
	C["b"] = was
	_donkerder(x, y, rx, ry, Color("#2F2A33"))

## Het gewone bruin van de ogen wordt `naar`.
func _donkerder(x: float, y: float, rx: float, ry: float, naar: Color) -> void:
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(naar)
