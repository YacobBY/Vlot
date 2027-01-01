# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Nachtegaal, hoort bij nachtegaal.gd: een klein bruin gezicht met lichte ringen om zijn ogen, tussen een paarse sjaal die drie keer om zijn keel zit en een strohoed met een gat erin. Zijn hoed doet
## wat bij een ander de oren doen: hij wipt op als hij blij is, springt van zijn kop als hij schrikt, en zakt over zijn ogen als hij sip is.
const N := preload("res://kern/dieren/nachtegaal.gd")

func maten() -> Dictionary:
	return {"oog": [11.8, 54.5, 5.0, 6.0], "mond": [65.0, 6.0], "hoed": [42.0, 20.0], "hals": [84.0, 20.0], "wang": [18.5, 63.5], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 118, 30, 34, C["b"], {"e": 2.4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 29, 112, 8, 20, C["d"], {"rand": 0.5, "hoek": s * -10.0})

func kop(m: Dictionary) -> void:
	d.bol(44, 57, 24.5, 20.5, C["b"], {"e": 2.3, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11, 68, 13, 8, C["l"], {"op": true, "e": 2.1, "plat": 0.4})
	d.hoeken([[39, 60], [49, 60], [47, 76], [41, 76]], C["l"], {"op": true, "glad": 1, "plat": 0.4})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * m["oog"][0], m["oog"][1], 7.4, 8.4, N.RING)
	_ogen(m)
	_mond(m)

## Een klein spits snaveltje. Zingt hij of lacht hij, dan gaat het wijd open.
func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var zak := open_ * 1.05 if gevoel != "schrik" else 2.5 + mond * 2.8
	var e: Color = N.SNAVEL
	if zak > 1.0:
		d.hoeken([[38.5, y], [49.5, y], [47.5, y + 3.5 + zak], [44, y + 6.0 + zak], [40.5, y + 3.5 + zak]], N.SNAVEL_L, {"glad": 1, "rond": 2.0, "val": 1})
		d.stip(44, y + 0.5 + zak * 0.5, 4.0, 1.0 + zak * 0.5, N.KEEL.darkened(0.25))
		if zak > 3.0: d.stip(44, y + 1.0 + zak * 0.85, 2.4, 1.0 + zak * 0.12, TONG)
	else: d.hoeken([[39.5, y + 1], [48.5, y + 1], [44, y + 6.5]], N.SNAVEL_L, {"glad": 1, "rond": 2.0, "val": 1})
	d.hoeken([[44, y - 7.5], [47.6, y - 3.6], [50.6, y + 0.5], [47.0, y + 2.4], [44, y + (5.6 if zak <= 1.0 else 3.6)], [41.0, y + 2.4], [37.4, y + 0.5], [40.4, y - 3.6]], e, {"glad": 1, "rond": 3.0, "val": 1})
	d.lijn(44.4, y - 5.0, 45.0, y + 0.6, e.lightened(0.34))
	for s: float in [-1.0, 1.0]: d.px(int(43.5 + s * 2.5), int(y - 2.5 + d.dy), e.darkened(0.45))
	if zak <= 1.0:
		var h: float = {"blij": -2.6, "sip": 2.2, "boos": 1.4, "denkt": 0.0}.get(gevoel, -1.4)
		for s: float in [-1.0, 1.0]: d.lijn(43.5 + s * 7.0, y + 1.0, 43.5 + s * 9.6, y + 1.0 + h, e)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)

func voor(_m: Dictionary) -> void:
	_sjaal()
	_hoed()

## De sjaal komt tot aan zijn snavel: twee dikke rollen met gele strepen, en een slip.
func _sjaal() -> void:
	var dy := d.dy
	d.dy = roundf(dy * 0.35)
	_rol(91.0, 38.0, 10.5, 0)
	_rol(79.5, 31.0, 8.0, 1)
	d.hoeken([[52, 84], [66, 84], [69, 98], [51, 98]], N.SJAAL_, {"rand": 0.7, "rond": 3.0, "val": 1})
	d.hoeken([[51.6, 90], [68.0, 90], [68.6, 94], [51.2, 94]], N.STREEP, {"op": true, "rond": 1.0})
	d.bol(59, 83, 8.0, 6.0, N.SJAAL_, {"rand": 0.6, "val": 1})
	_steek([[56, 81], [60, 82], [58, 85], [62, 84], [55, 96], [60, 96], [64, 96]])
	d.dy = dy

func _rol(y: float, rx: float, ry: float, nr: int) -> void:
	d.bol(44, y, rx, ry, N.SJAAL_, {"e": 2.6, "rand": 0.45, "val": 2})
	for i in 5:
		var x := 44 + (i - 2) * rx * 0.44 + (5.0 if nr == 1 else -3.0)
		var b := (x - 44) * 0.10
		if absf(x - 44) < rx - 3.0: _streep(x - b, x + b, y - ry - 1, y + ry + 1, 2.2)
	var p: Array = []
	for i in 9: p.append([44 + (i - 4) * rx * 0.22 + 2, y - 3.0 + (i % 2) * 5.0])
	_steek(p)

## Een gele streep over een rol, alleen waar hij paars is: zo loopt hij niet door op zijn wang.
func _streep(x0: float, x1: float, y0: float, y1: float, half_: float) -> void:
	for y in range(floori(y0 + d.dy), ceili(y1 + d.dy)):
		var x := lerpf(x0, x1, (y - d.dy - y0) / (y1 - y0))
		for ix in range(roundi(x - half_), roundi(x + half_)):
			if ix < 0 or ix >= Doek.B or y < 0 or y >= Doek.H: continue
			var i := y * Doek.B + ix
			if d.kl[i] == Art.rgb(N.SJAAL_): d.kl[i] = Art.rgb(N.STREEP)

## Gebreid: kleine v'tjes, een tint donkerder.
func _steek(punten: Array) -> void:
	for q: Array in punten:
		for o: Array in [[-1, 0], [0, 1], [1, 0]]:
			var x := int(q[0]) + int(o[0])
			var y := int(q[1] + d.dy) + int(o[1])
			if x < 0 or x >= Doek.B or y < 0 or y >= Doek.H: continue
			if d.kl[y * Doek.B + x] == Art.rgb(N.SJAAL_): d.px(x, y, N.SJAAL_D)

func _hoed() -> void:
	var op: float = {"schrik": -7.0, "blij": -2.0, "lacht": -2.0, "sip": 3.0, "boos": 2.0, "denkt": -1.0}.get(gevoel, 0.0)
	var h: float = {"schrik": -12.0, "denkt": 9.0, "sip": -2.0, "blij": -7.0, "lacht": -8.0}.get(gevoel, -5.0)
	var as_ := Vector2(44, 39 + op)
	var om := func(x: float, y: float) -> Vector2: return as_ + Vector2(x, y).rotated(deg_to_rad(h))
	var zet := func(l: Array) -> Array:
		var uit: Array = []
		for q: Array in l:
			var w: Vector2 = om.call(q[0], q[1])
			uit.append([w.x, w.y])
		return uit
	# de schrijfveer, achter de bol
	d.hoeken(zet.call([[17, -3], [21, -10], [25, -18], [31, -26], [38, -29], [38.5, -23], [35, -15], [29, -7], [20, -1]]), N.VEER, {"glad": 2, "rond": 3.0, "rand": 0.3})
	var a: Vector2 = om.call(17, -2)
	var b: Vector2 = om.call(27, -14)
	var c: Vector2 = om.call(36.5, -26)
	d.lijn(a.x, a.y, b.x, b.y, N.VEER_D)
	d.lijn(b.x, b.y, c.x, c.y, N.VEER_D)
	for q: Array in [[23.5, -10, 28.5, -8.5], [27.5, -15, 33, -14.5], [31.5, -20.5, 36.5, -20]]:
		var u: Vector2 = om.call(q[0], q[1])
		var v: Vector2 = om.call(q[2], q[3])
		d.lijn(u.x, u.y, v.x, v.y, N.VEER_D)
	# de bol, met een deuk, de band en het gat
	d.hoeken(zet.call([[-20, 1], [-19.5, -12], [-16, -20], [-7, -23], [2, -20.5], [10, -22.5], [17, -18], [19.5, -10], [20, 1]]), N.STRO, {"glad": 2, "rond": 6.0, "val": 0})
	d.hoeken(zet.call([[-20.5, -7], [0, -4.6], [20.5, -7], [20.5, 1], [-20.5, 1]]), N.BAND, {"op": true, "rond": 2.0})
	for q: Array in [[-13, -15, 6], [3, -12, 7], [9, -17, 5], [-4, -18.5, 5], [-17, -10, 4]]:
		var u: Vector2 = om.call(q[0], q[1])
		var v: Vector2 = om.call(q[0] + q[2], q[1] + 0.4)
		d.lijn(u.x, u.y, v.x, v.y, N.STRO_D.lerp(N.STRO, 0.35))
	d.hoeken(zet.call([[-12, -15], [-7, -17], [-3, -14], [-5, -10], [-11, -10.5]]), N.GAT, {"op": true, "rond": 1.0})
	for q: Array in [[-12, -14, -15, -19], [-9, -16, -9, -21], [-5, -15, -1, -19], [-4, -11, 0, -9]]:
		var u: Vector2 = om.call(q[0], q[1])
		var v: Vector2 = om.call(q[2], q[3])
		d.lijn(u.x, u.y, v.x, v.y, N.STRO_L, 1, false)
	# de rand: hij golft, hij rafelt, en er is een hap uit
	var rand: Array = []
	for i in 41:
		var t := TAU * i / 40.0
		var r: float = 1.0 + [0.0, 0.035, -0.02, 0.02][i % 4]
		if i in [13, 14]: r = 0.84
		rand.append([cos(t) * 35.0 * r, 1.0 + sin(t) * 7.2 * r + sin(t * 3.0) * 0.8])
	d.hoeken(zet.call(rand), N.STRO, {"rond": 4.0, "rand": 0.35, "val": 3})
	for q: Array in [[-27, 1, 7], [-16, 4.0, 8], [-2, 3.0, 7], [10, 5.0, 8], [22, 1.5, 7], [-22, -2.4, 5], [25, -2.0, 5], [0, 6.2, 6]]:
		var u: Vector2 = om.call(q[0], q[1])
		var v: Vector2 = om.call(q[0] + q[2], q[1] + 0.3)
		d.lijn(u.x, u.y, v.x, v.y, N.STRO_D.lerp(N.STRO, 0.35))
	for q: Array in [[-34, 2, -40, 5], [-33, -1, -39, -3], [33, 3, 39, 6], [34, 0, 40, -2], [-14, 7, -16, 11], [20, 6.5, 23, 10]]:
		var u: Vector2 = om.call(q[0], q[1])
		var v: Vector2 = om.call(q[2], q[3])
		d.lijn(u.x, u.y, v.x, v.y, N.STRO_L if q[0] > 0 else N.STRO_D, 1, false)

func _wenkbrauwen(_q: Array) -> void: pass

## Nadenken: een vleugel tegen zijn snavel.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[24, 88], [32, 74], [39, 73], [41, 78], [37, 97], [18, 97]], C["b"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(30 + i * 3, 80 + i * 1.5, 25 + i * 3.4, 92 + i * 1.0, C["d"])
