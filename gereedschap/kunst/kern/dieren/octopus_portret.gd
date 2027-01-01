# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Octopus, hoort bij octopus.gd: een grote bolle kop met grote ogen, en armen die van alle kanten iets omhoog houden: een kopje thee, een boek, een ganzenveer en een rol touw.
## Hij verkleurt met zijn gevoel, in dezelfde kleuren als zijn lijf (STEMMING).
const Octopus := preload("res://kern/dieren/octopus.gd")

var leeg := false                 ## niets in zijn armen (octopus@leeg_portret.gd)

func maten() -> Dictionary:
	var st: String = {"schrik": "schrik", "sip": "sip", "blij": "blij", "lacht": "blij"}.get(gevoel, "")
	C = C.merged(Octopus.STEMMING.get(st, {}), true)
	return {"oog": [13.5, 59.0, 5.8, 7.2], "mond": [73.0, 8.0], "hoed": [30.0, 22.0], "hals": [86.0, 18.0], "wang": [22.5, 68.5], "trek": ["blos"]}

## Een arm: een vloeiende lijn die dunner wordt, met zuignapjes langs de binnenkant.
func _arm(l: Array, ra: float, rb: float, zuig: float) -> void:
	var een: Array = []
	var twee: Array = []
	var nap: Array = []
	var n := l.size() - 1
	const N := 16
	for i in N + 1:
		var u := float(i) / N * n
		var a := mini(int(u), n - 1)
		var f := u - a
		var q := (l[a] as Vector2).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], f)
		var v := (l[a] as Vector2).cubic_interpolate(l[a + 1], l[maxi(a - 1, 0)], l[mini(a + 2, n)], minf(f + 0.05, 1.0)) - q
		if v.length() < 0.01: v = (l[a + 1] as Vector2) - (l[a] as Vector2)
		var w := v.normalized().orthogonal()
		var r := lerpf(ra, rb, float(i) / N)
		een.append([q.x + w.x * r, q.y + w.y * r])
		twee.push_front([q.x - w.x * r, q.y - w.y * r])
		if i % 3 == 1: nap.append([q + w * r * 0.42 * zuig, r * 0.30])
	d.hoeken(een + twee, C["b"], {"rond": 3.0, "rand": 0.5})
	for q: Array in nap: d.stip(q[0].x, q[0].y, maxf(q[1], 0.9), maxf(q[1], 0.9), C["l"])

func lijf() -> void:
	var op: float = {"blij": -3.0, "lacht": -4.0, "schrik": -7.0, "sip": 9.0, "denkt": -1.0}.get(gevoel, 0.0)
	# achter: het boek links, de ganzenveer rechts
	_arm([Vector2(30, 92), Vector2(13, 84 + op * 0.3), Vector2(7, 66 + op), Vector2(12, 50 + op)], 6.5, 3.2, 1.0)
	if not leeg: _boek(13.0, 41.0 + op)
	if gevoel != "denkt":
		_arm([Vector2(58, 92), Vector2(75, 84 + op * 0.3), Vector2(81, 66 + op), Vector2(76, 50 + op)], 6.5, 3.2, -1.0)
		if not leeg: _veer(Vector2(75.5, 53.0 + op), 16.0)
	d.bol(44, 112, 25, 32, C["b"], {"e": 2.4})

func _boek(x: float, y: float) -> void:
	for s: float in [-1.0, 1.0]: d.hoeken([[x, y - 8.5], [x + s * 11.5, y - 11], [x + s * 11.5, y + 7.5], [x, y + 10]], Octopus.KAFT, {"rond": 1.5, "rand": 0.5})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[x, y - 7.0], [x + s * 9.8, y - 9.2], [x + s * 9.8, y + 5.6], [x, y + 8]], Octopus.BLAD, {"rond": 1.2})
		for i in 3: d.lijn(x + s * 2.5, y - 3.4 + i * 3.4, x + s * 7.8, y - 4.6 + i * 3.4, Color("#CDBB9C"))
	d.lijn(x, y - 7, x, y + 8, Color("#D8C6A6"))

## Een ganzenveer, met de punt omlaag. `schuin` = hoe ver hij naar rechts helt.
func _veer(m: Vector2, schuin: float) -> void:
	var h := deg_to_rad(schuin)
	var op := Vector2(sin(h), -cos(h))
	var dw := Vector2(-op.y, op.x)
	var p: Array = []
	for q: Array in [[0.0, 0.8], [8.0, 4.6], [20.0, 5.0], [31.0, 1.0], [35.0, -2.2], [29.0, -4.0], [18.0, -4.4], [7.0, -3.4], [0.0, -0.8]]:
		var w: Vector2 = m + op * q[0] + dw * q[1]
		p.append([w.x, w.y])
	d.hoeken(p, Octopus.VEER, {"glad": 1, "rond": 2.4, "rand": 0.45})
	var t := m + op * 31.0
	d.bol(t.x, t.y, 4.6, 5.4, Octopus.VEER_D, {"op": false, "hoek": schuin, "rand": 0.35})
	for i in 3:
		var a := m + op * (8.0 + i * 6.0)
		var b := a + dw * 4.0 + op * 3.0
		d.lijn(a.x, a.y, b.x, b.y, Octopus.VEER_D)
	var c := m + op * 30.0
	var e := m - op * 9.0
	d.lijn(m.x, m.y, c.x, c.y, Color("#C9D6DE"))
	d.hoeken([[m.x - 1.2, m.y], [m.x + 1.2, m.y], [e.x + 0.4, e.y], [e.x - 0.4, e.y]], Octopus.PUNT, {"rond": 0.5})

func kop(m: Dictionary) -> void:
	d.bol(44, 33, 29.0, 29.5, C["b"], {"e": 2.25})
	d.bol(44, 62, 26.0, 20.0, C["b"], {"e": 2.3, "plat": 0.4, "val": 3})
	d.hoeken([[16, 40], [72, 40], [70, 62], [18, 62]], C["b"], {"glad": 1, "toon": Doek.GEWOON, "op": true})
	for q: Array in [[27.0, 17.0, 4.6, 3.4], [56.0, 12.0, 3.4, 2.4], [30.0, 9.0, 2.2, 1.6], [21.0, 31.0, 3.0, 2.6], [38.0, 9.0, 2.4, 1.6]]: d.bol(q[0], q[1], q[2], q[3], C["e"], {"op": true, "e": 2.0})
	d.bol(58.0, 17.5, 5.6, 2.6, (C["b"] as Color).lerp(Color.WHITE, 0.5), {"op": true, "hoek": 24.0, "e": 2.0, "toon": Doek.VLAK})
	d.bol(66.5, 25.0, 1.8, 2.4, (C["b"] as Color).lerp(Color.WHITE, 0.5), {"op": true, "e": 2.0, "toon": Doek.VLAK})
	_ogen(m)
	_mond(m)

## Voor hem langs: het kopje thee links, en het touw rechts.
func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	var op: float = {"blij": -2.0, "lacht": -3.0, "schrik": -5.0, "sip": 5.0}.get(gevoel, 0.0)
	_arm([Vector2(66, 99), Vector2(76, 96), Vector2(80, 88 + op), Vector2(74, 82 + op)], 5.6, 3.0, 1.0)
	if not leeg: _touw(78.0, 88.0 + op)
	_arm([Vector2(26, 99), Vector2(12, 98), Vector2(7, 92 + op), Vector2(12, 87 + op)], 5.6, 3.0, -1.0)
	if not leeg: _kopje(13.0, 80.0 + op)

func _kopje(x: float, y: float) -> void:
	d.boog(x - 9.0, y + 1.0, 3.0, 0.0, Octopus.WIT)
	d.bol(x - 9.5, y, 4.0, 4.0, Octopus.WIT, {"rand": 0.5})
	d.bol(x - 9.0, y, 1.9, 1.9, C["b"], {"op": true})
	d.hoeken([[x - 10, y - 6], [x + 10, y - 6], [x + 8, y + 4], [x + 4, y + 7.5], [x - 4, y + 7.5], [x - 8, y + 4]], Octopus.WIT, {"glad": 1, "rond": 3.0, "rand": 0.4})
	d.lijn(x - 7, y + 0.5, x + 7, y + 0.5, Octopus.BLAUW, 2)
	d.bol(x, y - 5.6, 9.4, 2.8, Octopus.WIT, {"e": 2.0, "rand": 0.4})
	d.stip(x, y - 5.4, 7.6, 1.8, Octopus.THEE)
	# damp
	for i in 2:
		for k in 8: d.px(int(x - 3 + i * 6 + sin(k * 0.9 + i) * 1.4), int(y - 10 - k), Color("#FFFFFF"), true)

## Een rol touw: gedraaide strengen in een kring, en een eindje met een knoop.
func _touw(x: float, y: float) -> void:
	for laag in 2:
		for i in 20:
			var h := TAU * i / 20.0
			var q := Vector2(x + 1.6 - laag * 3.2 + cos(h) * 7.6, y + sin(h) * 8.4)
			d.bol(q.x, q.y, 3.3, 1.75, Octopus.TOUW, {"hoek": rad_to_deg(h) + 90.0 + 48.0, "rand": 0.85, "plat": 0.3})

func _mondkleur() -> Color: return (C["b"] as Color).darkened(0.46)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#3B2744"))

## Nadenken: met het topje van een arm aan zijn kin, en de ganzenveer erin.
func _poot() -> void:
	d.dy = 0.0
	_arm([Vector2(44, 100), Vector2(54, 97), Vector2(60, 90), Vector2(57, 82)], 5.6, 3.0, 1.0)
	if not leeg: _veer(Vector2(61.5, 80.0), 30.0)
