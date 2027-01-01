# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de oude uil van het letterpad, hoort bij oudeuil.gd: een rond hoofd vol dons, twee lichte schijven om ogen die nooit helemaal open zijn, lange witte wenkbrauwen, een gestreepte kamerjas met een donkere
## kraag, in de hoek haar kopje, en een naald met een rode draad achter haar oor: ze maakt vlaggen. Ze heeft geen oortjes: haar dons en haar wenkbrauwen doen het werk. Schrikt ze, dan staat alles overeind.
const U := preload("res://kern/dieren/oudeuil.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 51.0, 7.6, 7.8], "mond": [64.0, 4.0], "hoed": [34.0, 22.0], "hals": [84.0, 22.0], "wang": [21.0, 66.0], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 84, 25, 14, C["b"], {"e": 2.3})
	d.bol(44, 116, 39, 37, U.JAS, {"e": 2.5})
	for i in 7:
		var x: float = [6.5, 15.5, 24.5, 44.0, 63.5, 72.5, 81.5][i]
		if i == 3: continue
		d.hoeken([[x - 1.8 + (44 - x) * 0.10, 82], [x + 1.8 + (44 - x) * 0.10, 82], [x + 2.2, 99], [x - 2.0, 99]], U.JAS_L, {"op": true, "rond": 1.0})
	d.bol(44, 98, 15, 24, C["l"], {"op": true, "e": 2.2})
	for q: Array in [[38, 92], [48, 90], [43, 95], [52, 94]]: d.boog(q[0], q[1], 2.4, -1.8, (C["d"] as Color).lerp(C["l"], 0.4))

func kop(m: Dictionary) -> void:
	var pl: float = {"schrik": 5.0, "blij": 1.0, "lacht": 1.5, "sip": -1.0}.get(gevoel, 0.0)
	# dons rondom: plukjes van verschillende lengte
	for i in 23:
		var a := lerpf(-2.45, 2.45, i / 22.0)
		var l: float = [5.0, 8.0, 3.5, 6.5, 4.5][i % 5] + pl
		var n := Vector2(sin(a), -cos(a))
		var w := Vector2(44, 53) + Vector2(n.x * 27.0, n.y * 23.5)
		d.bol(w.x, w.y, 3.6, l, C["b"] if i % 3 else (C["d"] as Color).lerp(C["b"], 0.45), {"hoek": rad_to_deg(a) + [14.0, -12.0, 4.0][i % 3], "rand": 0.25, "e": 1.7})
	d.bol(44, 53, 28.5, 24.5, C["b"], {"e": 2.25, "val": 4})
	for q: Array in [[44, 31.5], [37, 33], [51, 33], [31, 36.5], [57, 36.5], [41, 36], [47, 36.5]]: d.bol(q[0], q[1], 1.5, 2.1, C["d"], {"op": true, "plat": 0.6})
	# zijn gezicht
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 12.0, 54, 15.0, 16.4, C["d"], {"op": true, "e": 2.1, "plat": 0.3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 12.0, 54, 13.2, 14.6, C["l"], {"op": true, "e": 2.1, "plat": 0.3})
	d.hoeken([[39, 36], [49, 36], [46, 50], [42, 50]], C["b"], {"op": true, "glad": 1})
	for s: float in [-1.0, 1.0]:
		for i in 3: d.lijn(44 + s * (18.5 + i * 2.0), 62.5 - i * 4.5, 44 + s * (21.5 + i * 1.6), 64.0 - i * 5.0, (C["d"] as Color).lerp(C["l"], 0.55))
	_ogen(m)
	_mond(m)

func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]: d.stip(44 + s * float(m["wang"][0]), m["wang"][1], 4.0, 2.2, BLOS.lerp(C["l"], 0.15))
	for s: float in [-1.0, 1.0]: _uiloog(44 + s * float(q[0]), q[1], s)

func _uiloog(x: float, y: float, s: float) -> void:
	var lid := (C["b"] as Color).lerp(C["l"], 0.30)
	if gevoel == "lacht": return d.boog(x, y + 2, 7.4, 6.0, OOG, 2)
	if dicht:
		d.stip(x, y, 8.0, 8.0, lid)
		d.boog(x, y + 3.5, 7.4, -3.2, OOG, 2)
		return
	var r := 8.2 if gevoel != "schrik" else 9.4
	var iris: Color = C["i"]
	d.stip(x, y, r, r, iris.darkened(0.32))
	d.stip(x, y, r - 1, r - 1, iris)
	var pr: float = {"schrik": 2.8, "blij": 6.6, "sip": 5.4, "denkt": 4.8}.get(gevoel, 5.8)
	var k: Vector2 = {"denkt": Vector2(1.6, -1.2), "sip": Vector2(0.0, 1.2), "schrik": Vector2.ZERO}.get(gevoel, Vector2(0.0, 1.0))
	d.stip(x + k.x, y + k.y, pr, pr, OOG)
	if gevoel == "schrik": return d.px(int(x + 1), int(y - 1 + d.dy), GLANS)
	d.stip(x + k.x + 2.0, y + k.y - 1.6, 1.8, 1.8, GLANS)
	d.stip(x + k.x - 2.2, y + k.y + 2.2, 1.0, 1.0, GLANS)
	# zijn oogleden hangen, en links iets meer dan rechts
	var af: float = {"blij": -r * 0.62, "sip": -r * 0.30, "boos": -r * 0.26, "denkt": -r * (0.20 if s < 0 else 0.70)}.get(gevoel, -r * (0.40 if s < 0 else 0.50))
	_ooglid(x, y, r, r, s, af, {"sip": 3.4, "boos": -3.6, "denkt": 0.8}.get(gevoel, 2.6), lid)

func _wenkbrauwen(_q: Array) -> void: pass

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var e: Color = U.HOORN
	var zak := open_ * 0.95 if gevoel != "schrik" else 2.0 + mond * 2.5
	if zak > 1.0:
		d.hoeken([[39.0, y + 1], [49.0, y + 1], [46.8, y + 4.5 + zak], [44, y + 6 + zak], [41.2, y + 4.5 + zak]], e.darkened(0.16), {"rond": 2.0})
		d.stip(44, y + 1.5 + zak * 0.5, 3.4, 1.0 + zak * 0.5, MOND_D)
		if zak > 3.0: d.stip(44, y + 2.0 + zak * 0.85, 2.0, 1.2, TONG)
	d.hoeken([[44, y - 8], [49.5, y - 2.5], [47.4, y + 3.0], [44, y + 6.5 if zak <= 1.0 else y + 4.2], [40.6, y + 3.0], [38.5, y - 2.5]], e, {"glad": 1, "rond": 3.2, "val": 1})
	d.lijn(44.6, y - 5.5, 45.2, y - 1.0, e.lightened(0.4))

## De kraag van zijn jas, het kopje, en zijn wenkbrauwen over alles heen.
func voor(m: Dictionary) -> void:
	var st: Array = {"sip": [-0.5, 16.0], "schrik": [-7.0, 4.0], "boos": [2.0, -18.0], "denkt": [-1.0, 2.0], "lacht": [-3.0, 8.0], "blij": [-3.0, 8.0]}.get(gevoel, [-1.0, 4.0])
	for s: float in [-1.0, 1.0]:
		var y: float = float(m["oog"][1]) - 11.5 + float(st[0])
		if gevoel == "denkt": y += -4.0 if s > 0 else 2.0
		var h := deg_to_rad(s * float(st[1]))
		var as_ := Vector2(44 + s * 13.0, y)
		var p: Array = []
		for q: Array in [[-8.5, 1.6], [-4.0, -2.4], [3.0, -4.0], [10.0, -2.4], [16.0, 3.4], [19.5, 9.0], [13.5, 5.6], [8.0, 2.8], [2.0, 2.0], [-4.0, 2.8]]:
			var w := as_ + Vector2(s * float(q[0]), q[1]).rotated(h)
			p.append([w.x, w.y])
		d.hoeken(p, U.DONS, {"glad": 1, "rond": 2.2, "rand": 0.45})
		for i in 3:
			var a := as_ + Vector2(s * (-3.0 + i * 5.0), -1.0).rotated(h)
			var b := as_ + Vector2(s * (0.0 + i * 5.4), -0.4 + i * 0.6).rotated(h)
			d.lijn(a.x, a.y, b.x, b.y, Color("#DCD5D2"))
	_naald()
	var dy := d.dy
	d.dy = 0.0
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 15, 76], [44 + s * 24, 78], [44 + s * 27, 84], [44 + s * 18, 98], [44 + s * 7, 104], [44 + s * 14, 88]], U.JAS_D, {"rand": 0.5, "rond": 3.0, "val": 1, "glad": 1})
	_kopje()
	d.dy = dy

## De naald, in het dons achter haar oor, met een slingertje rode draad door het oog.
func _naald() -> void:
	for q: Array in [[27, 36, 11, 23, U.NAALD], [27, 37, 12, 25, U.NAALD.darkened(0.22)]]: d.lijn(q[0], q[1], q[2], q[3], q[4], 1, false)
	d.px(12, int(24 + d.dy), Color("#7E8796"), false)
	var l := [[12, 24], [8, 26], [6, 30], [8, 34], [12, 36], [13, 40], [11, 44]]
	for i in l.size() - 1: d.lijn(l[i][0], l[i][1], l[i + 1][0], l[i + 1][1], U.DRAAD, 1, false)

## Haar kopje, links onder in beeld, met een sliertje damp.
func _kopje() -> void:
	d.bol(14, 89, 4.0, 4.6, U.KOP, {"rand": 0.5})
	d.bol(14, 89, 2.0, 2.6, U.JAS, {"toon": Doek.GEWOON})
	d.hoeken([[15, 82], [36, 82], [34, 94], [30, 99], [21, 99], [17, 94]], U.KOP, {"glad": 1, "rond": 4.0, "rand": 0.5, "val": 1})
	d.hoeken([[15, 86], [36, 86], [35.5, 89], [15.5, 89]], U.KOP_B, {"op": true, "rond": 1.0})
	d.stip(25.5, 83.0, 9.0, 2.4, U.THEE)
	d.hoeken([[24, 83], [20, 78], [21, 73], [25.5, 77], [26, 83]], U.BLAD, {"glad": 1, "rand": 0.5, "rond": 2.0})
	d.lijn(25, 82, 21.5, 75, U.BLAD.darkened(0.25))

## Nadenken: een vleugel uit een wijde mouw, tegen zijn snavel.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[55, 88], [68, 82], [80, 98], [60, 98]], U.JAS, {"rand": 0.6, "rond": 4.0, "glad": 1})
	d.hoeken([[53, 87], [66, 80], [69, 85], [56, 92]], U.JAS_D, {"rand": 0.4, "rond": 1.5})
	for i in 3: d.bol(52.0 + i * 4.2, 78.5 + i * 0.6, 2.8, 7.0, C["b"] if i == 1 else C["d"], {"hoek": -18.0 + i * 16.0, "rand": 0.5, "e": 1.9})
