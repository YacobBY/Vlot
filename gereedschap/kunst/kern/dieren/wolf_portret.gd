# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Wolf, hoort bij wolf.gd: een breed grijs gezicht met zachte wangen, en zijn bril zo ver op zijn neus dat hij eroverheen kijkt. Een rood vest, de centimeter om zijn nek, en onderin zijn breiwerk.
const W := preload("res://kern/dieren/wolf.gd")

func maten() -> Dictionary:
	return {"oog": [13.0, 50.5, 4.7, 5.5], "mond": [78.0, 8.0], "hoed": [36.0, 23.0], "hals": [86.0, 20.0], "wang": [25.5, 66.0], "lip": 73.0, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 122, 41, 41, W.VEST, {"e": 2.5})
	d.hoeken([[30, 84], [58, 84], [47, 99], [41, 99]], C["l"], {"glad": 1, "op": true, "rond": 2.0})
	for s: float in [-1.0, 1.0]:                                                            # de centimeter
		d.hoeken([[44 + s * 17, 80], [44 + s * 23, 81], [44 + s * 22, 99], [44 + s * 15.5, 99]], W.LINT, {"rand": 0.4, "rond": 1.5, "op": true})
		for i in 4: d.lijn(44 + s * 19 - 2, 86 + i * 3, 44 + s * 19 + (0 if i % 2 else 1), 86 + i * 3, W.LINT.darkened(0.42))
	_kraag()

## Zijn kraag van haar: plukken rondom.
func _kraag() -> void:
	for i: int in [0, 6, 1, 5, 2, 4, 3]:
		var u := (i - 3) / 3.0
		var v := Vector2(44 + u * 24.0, 79.0 - absf(u) * 4.0)
		var h := u * -52.0
		var w := Vector2(sin(deg_to_rad(-h)), cos(deg_to_rad(h)))
		var dw := Vector2(-w.y, w.x)
		var p := func(a: float, c: float) -> Array: return [(v + w * a + dw * c).x, (v + w * a + dw * c).y]
		d.hoeken([p.call(-5.0, -7.0), p.call(4.0, -6.4), p.call(13.5, 0.0), p.call(4.0, 6.4), p.call(-5.0, 7.0)], C["l"] if absf(u) < 0.5 else C["b"], {"glad": 1, "rond": 3.0, "rand": 0.35, "val": 2})

func kop(m: Dictionary) -> void:
	_oren()
	for q: Array in [[-5.0, 31.5, -30.0, 6.0], [0.0, 29.5, -4.0, 7.5], [5.0, 31.5, 22.0, 6.0]]: d.bol(44 + q[0], q[1], 3.4, q[3], W.GRIJS_D if q[0] == 0.0 else C["b"], {"hoek": q[2], "rand": 0.3, "e": 2.0})
	for s: float in [-1.0, 1.0]:                                                            # wangen met zachte plukken
		d.hoeken([[44 + s * 18, 48], [44 + s * 31, 56], [44 + s * 28, 61], [44 + s * 34, 67], [44 + s * 29, 70], [44 + s * 31, 77], [44 + s * 20, 79], [44 + s * 8, 82]], C["l"], {"glad": 1, "val": 3, "rond": 3.5})
	d.bol(44, 51.5, 27.0, 21.5, C["b"], {"e": 2.4, "val": 3})
	d.hoeken([[38, 30], [50, 30], [48, 42], [44, 47], [40, 42]], W.GRIJS_D, {"op": true, "glad": 1, "rond": 3.0})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 2, 62], [44 + s * 12, 61], [44 + s * 24, 61], [44 + s * 31, 57], [44 + s * 30, 70], [44 + s * 18, 82], [44, 83]], C["l"], {"op": true, "glad": 1})
		d.bol(44 + s * 12.5, 41.0 - {"schrik": 3.0, "blij": 1.0, "lacht": 1.0, "boos": -1.5}.get(gevoel, 0.0), 5.2, 2.5, C["l"], {"op": true, "hoek": s * ({"sip": 26.0, "boos": -16.0}.get(gevoel, 10.0) as float), "plat": 0.4})      # lichte wenkbrauwen
	d.bol(44, 62, 9.0, 9.0, C["b"], {"op": true, "e": 2.2})                                     # de rug van zijn neus
	_ogen(m)
	_snuit(44, 75.0, 13.5, 8.5, C["l"])
	_neus(44, 69.0, 6.0, 4.0, W.NEUSZ)
	_mond(m)
	_bril()

## Grote ronde oren met een donkere punt: [afstand, rij van de voet, hoek, lengte].
const OREN := {"rust": [20.0, 42.0, 14.0, 25.0], "perk": [19.0, 41.0, 8.0, 27.0], "hang": [23.0, 44.0, 76.0, 22.0], "plat": [23.0, 42.0, 52.0, 23.0], "scheef": [20.0, 42.0, 14.0, 25.0]}
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = OREN[oor]
		if oor == "scheef" and s > 0.0: q = [21.0, 42.0, 34.0, 25.0]
		var w := Vector2(s * sin(deg_to_rad(q[2])), -cos(deg_to_rad(q[2])))
		var dw := Vector2(-w.y, w.x)
		var v := Vector2(44 + s * float(q[0]), q[1])
		var l: float = q[3]
		var p := func(a: float, c: float) -> Array: return [(v + w * a + dw * c).x, (v + w * a + dw * c).y]
		d.hoeken([p.call(-8.0, -12.5), p.call(l * 0.40, -11.5), p.call(l * 0.82, -5.0), p.call(l, 0.0), p.call(l * 0.82, 5.0), p.call(l * 0.40, 11.5), p.call(-8.0, 12.5)], C["b"], {"glad": 2, "rond": 4.0, "rand": 0.35})
		d.hoeken([p.call(l * 0.66, -14.0), p.call(l + 4.0, -14.0), p.call(l + 4.0, 14.0), p.call(l * 0.66, 14.0), p.call(l * 0.52, 0.0)], W.GRIJS_D, {"op": true})
		d.hoeken([p.call(-5.0, -7.0), p.call(l * 0.34, -6.4), p.call(l * 0.66, 0.0), p.call(l * 0.34, 6.4), p.call(-5.0, 7.0)], C["e"], {"glad": 1, "op": true, "rond": 3.0, "plat": 0.3})

func voor(_m: Dictionary) -> void: _brei()

func _wenkbrauwen(_q: Array) -> void: pass                     # dat doen zijn lichte vlekjes

## Op het puntje van zijn neus: twee ronde glazen, en pootjes die langs zijn wangen omhoog gaan. Van schrik wipt hij op.
func _bril() -> void:
	var op: float = {"schrik": -3.0, "sip": 1.5, "lacht": -0.5}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:
		var x := 44 + s * 13.5
		var y := 64.5 + op
		d.lijn(x + s * 7.5, y - 2.0, 44 + s * 29.0, 50.0, W.GOUD.darkened(0.12))
		for iy in range(floori(y + d.dy - 7.0), ceili(y + d.dy + 7.0)):
			for ix in range(floori(x - 7.0), ceili(x + 7.0)):
				if Vector2(ix + 0.5 - x, iy + 0.5 - y - d.dy).length() > 6.8 or ix < 0 or iy < 0 or ix >= Doek.B or iy >= Doek.H: continue
				var i := iy * Doek.B + ix
				if d.kl[i] >= 0: d.kl[i] = Art.rgb(Color.hex((d.kl[i] << 8) | 255).lerp(Color("#DDF0F6"), 0.45))
		for i in 60:
			var a := TAU * i / 60.0
			d.px(floori(x + cos(a) * 7.4), floori(y + sin(a) * 7.4 + d.dy), W.GOUD if sin(a) < 0.5 else W.GOUD.darkened(0.2))
			d.px(floori(x + cos(a) * 8.0), floori(y + sin(a) * 8.0 + d.dy), W.GOUD.darkened(0.08) if sin(a) < 0.5 else W.GOUD.darkened(0.28))
		d.lijn(x + 1.5, y - 4.5, x + 4.0, y - 2.0, Color.WHITE)
		d.lijn(x + 0.5, y - 2.5, x + 2.0, y - 1.0, Color.WHITE)
	d.boog(44, 62.5 + op, 6.5, 1.8, W.GOUD, 2)

## Zijn breiwerk steekt onderin het beeld: twee naalden en het begin van een sok.
func _brei() -> void:
	var zak := d.dy
	d.dy = [0.0, -1.0, 1.0][mond] if not dicht else 0.0
	d.hoeken([[56, 93], [60, 88], [88, 80], [88, 82.5], [62, 91]], W.NAALD, {"rond": 1.0, "rand": 0.45})
	d.hoeken([[78, 96], [76, 90], [55, 78.5], [54.5, 81], [73, 92.5]], W.NAALD, {"rond": 1.0, "rand": 0.45})
	d.hoeken([[57, 90.5], [79, 90.5], [80, 99], [56, 99]], W.OKER, {"rond": 2.0, "rand": 0.4, "val": 1})
	d.hoeken([[57, 94.5], [80, 94.5], [80, 97], [57, 97]], W.BLAUW, {"rond": 1.0, "op": true})
	d.dy = zak

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[22, 90], [34, 88], [34, 99], [18, 99]], W.VEST, {"rand": 0.5, "rond": 3.0})
	d.bol(32, 86, 8.0, 6.6, C["b"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(30 + i * 4, 81, 30 + i * 4, 84, (C["b"] as Color).darkened(0.28))

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht and gevoel == "schrik": y -= 4.0                      # dan is zijn bril opgewipt, en zaten ze erachter
	super(x, y, rx, ry, s)
	if not dicht and gevoel in ["neutraal", "blij"]: _ooglid(x, y, rx, ry, s, -ry * 0.42, 1.0, (C["b"] as Color).darkened(0.10))      # zware oogleden: hij is nergens boos om
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#35303C"))
