# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Pauw, hoort bij pauw.gd: een blauw hoofd met witte vlekken om zijn ogen en een gouden kroontje, een witte geplooide kraag, en de rode livrei met epauletten en knopen. Schrikt hij, dan staat
## zijn waaier ineens achter hem, en vult die het hele portret.
const P := preload("res://kern/dieren/pauw.gd")

func maten() -> Dictionary:
	return {"oog": [12.0, 48.0, 4.8, 5.6], "mond": [63.0, 8.0], "hoed": [32.0, 18.0], "hals": [84.0, 13.0], "wang": [16.0, 60.0], "trek": []}

func lijf() -> void:
	if gevoel == "schrik": _waaier()
	d.bol(44, 124, 33, 38, P.LIVREI, {"e": 2.5, "rand": 0.5})
	d.hoeken([[35, 84], [53, 84], [51, 97], [37, 97]], P.GOUD_D, {"op": true, "rond": 2.0})
	d.hoeken([[36.5, 84], [51.5, 84], [49.5, 97], [38.5, 97]], P.WIT, {"op": true, "rond": 2.0})
	for s: float in [-1.0, 1.0]:                  # epauletten met franje
		d.bol(44 + s * 26.0, 93.5, 8.6, 4.6, P.GOUD, {"e": 2.4, "rand": 0.45, "val": 1, "hoek": s * 14.0})
		for i in 3: d.lijn(44 + s * (24.0 + i * 3.6), 94.0, 44 + s * (24.0 + i * 3.6), 96.5, P.GOUD_D)
	d.hoeken([[32.5, 58], [55.5, 58], [57.5, 78], [60, 90], [28, 90], [30.5, 78]], C["b"], {"glad": 1, "rond": 6.0})
	d.bol(44, 84, 13, 9, P.TURKOOIS.lerp(C["b"], 0.3), {"op": true, "plat": 0.3})
	for i in 7:                                   # de kraag
		var u := i - 3.0
		d.bol(44 + u * 5.6, 89.5 - absf(u) * 1.3, 4.2, 4.6, P.WIT, {"rand": 0.35, "val": 1})
	d.hoeken([[39, 91], [49, 91], [50, 98], [38, 98]], P.WIT, {"rand": 0.4, "rond": 2.0})

## De waaier achter zijn hoofd: twee rijen veren, met op elke punt een oog.
func _waaier() -> void:
	var m := Vector2(44, 92)
	for laag in 2:
		var n: int = [11, 8][laag]
		var straal: float = [84.0, 62.0][laag]
		for i in n:
			var a: float = ((float(i) / (n - 1)) * 2.0 - 1.0) * float([1.45, 1.36][laag])
			var r := Vector2(sin(a), -cos(a))
			var l := straal * (1.0 - 0.34 * absf(sin(a)))             # het portret is hoger dan breed
			var t := m + r * (l - 11.0)
			d.hoeken([[m.x - r.y * 3, m.y + r.x * 3], [t.x - r.y * 10.5, t.y + r.x * 10.5], [t.x - r.y * 7.0 + r.x * 8.0, t.y + r.x * 7.0 + r.y * 8.0], [t.x + r.x * 11.0, t.y + r.y * 11.0], [t.x + r.y * 7.0 + r.x * 8.0, t.y - r.x * 7.0 + r.y * 8.0], [t.x + r.y * 10.5, t.y - r.x * 10.5], [m.x + r.y * 3, m.y - r.x * 3]],
				P.VEER if laag == 0 else P.VEER_D, {"rond": 3.0, "rand": 0.4})
			d.bol(t.x, t.y, 6.4, 7.0, P.GOUD, {"toon": Doek.GEWOON, "hoek": rad_to_deg(a)})
			d.bol(t.x, t.y, 4.8, 5.4, P.TURKOOIS, {"toon": Doek.GEWOON, "hoek": rad_to_deg(a)})
			d.bol(t.x, t.y + 0.5, 2.7, 3.1, P.NACHT, {"toon": Doek.GEWOON, "hoek": rad_to_deg(a)})

func kop(m: Dictionary) -> void:
	_kroon()
	d.bol(44, 48, 19.5, 18.5, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 58, 15.5, 11.0, C["b"], {"e": 2.3, "plat": 0.5})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 12.0, 42.0, 7.4, 4.0, P.WIT, {"op": true, "hoek": s * 10.0})
		d.bol(44 + s * 12.6, 54.5, 6.6, 3.8, P.WIT, {"op": true, "hoek": s * -8.0})
	_ogen(m)
	_mond(m)

## Vijf steeltjes met een gouden druppel: wijd als hij schrikt, plat als hij zich schaamt.
func _kroon() -> void:
	var wijd: float = {"schrik": 1.35, "blij": 1.15, "lacht": 1.2, "sip": 0.7, "boos": 0.9}.get(gevoel, 1.0)
	var hoog: float = {"sip": 0.72, "schrik": 1.05, "boos": 0.86}.get(gevoel, 1.0)
	for i: int in [0, 4, 1, 3, 2]:
		var a := (i - 2) * 0.36 * wijd
		var t := Vector2(44 + sin(a) * 24.0, 34.0 - cos(a) * 21.0 * hoog)
		d.lijn(44 + (i - 2) * 2.0, 34, t.x, t.y, P.VEER_D, 1, false)
		d.lijn(45 + (i - 2) * 2.0, 34, t.x + 1, t.y, P.VEER_D.darkened(0.2), 1, false)
		d.bol(t.x, t.y, 4.2, 4.6, P.GOUD if i % 2 == 0 else P.DRUP, {"rand": 0.4})

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var e: Color = C["e"]
	var zak := open_ * 1.1
	if gevoel == "schrik": zak = 4.0 + mond * 3.0
	if zak > 1.0:
		d.hoeken([[37, y], [51, y], [49, y + 3 + zak], [44, y + 6 + zak], [39, y + 3 + zak]], e.darkened(0.14), {"glad": 1, "rond": 2.5, "val": 1})
		d.stip(44, y + 1.0 + zak * 0.5, 4.8, 1.2 + zak * 0.5, MOND_D)
		if zak > 3.0: d.stip(44, y + 1.4 + zak * 0.84, 3.0, 1.1 + zak * 0.14, TONG)
	else: d.hoeken([[38.5, y + 1], [49.5, y + 1], [44, y + 7.5]], e.darkened(0.14), {"glad": 1, "rond": 2.0, "val": 1})
	d.hoeken([[44, y - 9.5], [48.5, y - 5.5], [52.5, y + 0.5], [48.5, y + 3.0], [44, y + 5.5], [39.5, y + 3.0], [35.5, y + 0.5], [39.5, y - 5.5]], e, {"glad": 1, "rond": 4.0, "val": 2, "rand": 0.35})
	for s: float in [-1.0, 1.0]: d.px(int(43.5 + s * 3.0), int(y - 3.5 + d.dy), e.darkened(0.42))
	if zak <= 1.0:
		var k := e.darkened(0.42)
		match gevoel:
			"sip": d.boog(44, y + 3.5, 6.0, 2.6, k)
			"boos": d.boog(44, y + 3.0, 6.0, 1.4, k)
			"denkt": d.lijn(39, y + 2.5, 50, y + 0.5, k)
			"blij": d.boog(44, y + 1.0, 7.0, -3.2, k)
			_: d.boog(44, y + 2.0, 6.5, -2.0, k)

## Een lakei kijkt langs zijn snavel naar beneden.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel in ["neutraal", "denkt"] and not dicht: _ooglid(x, y, rx, ry, s, -ry * 0.34, 0.4, C["d"])

## Nadenken: een witte handschoen tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[58, 97], [57, 90], [70, 88], [75, 97]], P.LIVREI, {"rand": 0.5, "rond": 3.0})
	d.hoeken([[55, 91], [55, 86], [68, 84], [70, 90]], P.GOUD, {"rand": 0.45, "rond": 2.0})
	d.bol(59, 80, 6.8, 6.2, P.WIT, {"e": 2.4, "rand": 0.5, "val": 1})
	d.hoeken([[53, 80], [51, 71], [55, 70], [58, 78]], P.WIT, {"rand": 0.5, "rond": 2.0})
	for i in 2: d.lijn(58 + i * 4, 77, 57 + i * 4, 81, P.WIT.darkened(0.22))
