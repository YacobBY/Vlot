# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van de krantenjongen van Monding, hoort bij krantenmuis.gd: een spits grijs snoetje met twee voortanden, een geruite pet die te groot is, een hap uit een oor, een gestreepte trui, en links de tas waar de kranten
## uitsteken. Zijn pet en zijn oren doen het werk.
const K := preload("res://kern/dieren/krantenmuis.gd")

func maten() -> Dictionary:
	return {"oog": [11.5, 55.0, 5.0, 6.2], "mond": [73.5, 5.5], "hoed": [42.0, 20.0], "hals": [84.0, 15.0], "wang": [18.5, 64.5], "lip": 69.5, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 114, 27, 31, K.TRUI, {"e": 2.4})
	for i in 4: d.hoeken([[12, 87 + i * 5.0], [76, 87 + i * 5.0], [76, 89.2 + i * 5.0], [12, 89.2 + i * 5.0]], K.STREEP, {"op": true, "rond": 1.0})
	d.bol(44, 84, 11, 7, C["b"], {"e": 2.2, "val": 2})
	# de riem van zijn tas
	d.hoeken([[62, 83], [66, 86], [32, 104], [27, 100]], K.RIEM, {"op": true, "rand": 0.6, "rond": 1.5})

func kop(m: Dictionary) -> void:
	# oren: rond, een beetje opzij; uit het rechter is een hap
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [25.5, 42.0], "hang": [27.5, 56.0], "plat": [28.0, 50.0]}.get(st, [26.5, 47.0])
		var x: float = 44 + s * float(q[0])
		d.bol(x, q[1], 10.5, 10.5, C["b"], {"rand": 0.4})
		d.bol(x + s * 0.5, float(q[1]) + 0.8, 6.8, 6.8, C["e"], {"op": true, "plat": 0.3})
		if s > 0: _hap(x + 9.5, float(q[1]) - 4.0, 3.4)
	# zijn kop: van boven rond, naar onderen spits
	d.bol(44, 56, 21.5, 18.5, C["b"], {"e": 2.3, "val": 3})
	d.hoeken([[24, 58], [64, 58], [60, 68], [52, 77], [36, 77], [28, 68]], C["b"], {"glad": 2, "rond": 6.0})
	d.bol(44, 62, 21, 10, C["b"], {"op": true, "plat": 0.8})
	_ogen(m)
	# de snuit, met snorharen
	if open_ > 2.0: d.bol(44, 75.5 + open_ * 0.5, 7.0, 5.0, C["l"], {"e": 2.0, "plat": 0.1})
	d.bol(44, 69.5, 11.5, 8.0, C["l"], {"e": 2.1, "plat": 0.1})
	d.bol(44, 63.5, 6.5, 5.5, C["b"], {"op": true, "e": 2.0, "plat": 0.6})
	d.bol(44, 66.5, 4.8, 3.8, K.ROZE_D, {"e": 2.1, "rand": 0.5})
	d.lijn(44.5, 64.5, 46.5, 64.5, K.ROZE.lightened(0.3))
	_mond(m)
	_tanden(m)
	var k := (C["d"] as Color).darkened(0.12)
	for s: float in [-1.0, 1.0]:
		for q: Array in [[69.0, -3.0], [71.5, 0.5], [74.0, 3.5]]: d.lijn(43.5 + s * 11.0, q[0], 43.5 + s * 22.0, float(q[0]) + float(q[1]), k, 1, false)

## Een hap uit zijn oor.
func _hap(x: float, y: float, r: float) -> void:
	for iy in range(floori(y - r), ceili(y + r)):
		for ix in range(floori(x - r), ceili(x + r)):
			if Vector2(ix + 0.5 - x, iy + 0.5 - y).length() > r: continue
			var i := (iy + int(d.dy)) * Doek.B + ix
			if ix >= 0 and ix < Doek.B and i >= 0 and i < d.kl.size(): d.kl[i] = -1

## Twee voortanden, ook met zijn mond dicht.
func _tanden(m: Dictionary) -> void:
	if gevoel == "sip" and mond == 0: return
	var y := int(float(m["mond"][0]) + d.dy + (1.0 if mond == 0 and gevoel != "lacht" else (-1.0 if gevoel in ["blij", "lacht"] else 0.0)))
	for iy in 4:
		for ix in 6: d.px(41 + ix, y + iy, Color("#C9BFB4") if ix == 3 or iy == 3 else WIT)

func voor(_m: Dictionary) -> void:
	_pet()
	var dy := d.dy
	d.dy = 0.0
	_tas()
	d.dy = dy

func _pet() -> void:
	var op: float = {"schrik": -8.0, "blij": -2.0, "lacht": -3.0, "sip": 2.5, "boos": 2.0, "denkt": -1.0}.get(gevoel, 0.0)
	var h: float = {"schrik": 8.0, "denkt": -9.0, "sip": 2.0, "blij": 6.0, "lacht": 7.0}.get(gevoel, 4.0)
	var as_ := Vector2(44, 42 + op)
	var zet := func(l: Array) -> Array: return l.map(func(q: Array) -> Array:
		var w := as_ + Vector2(q[0], q[1]).rotated(deg_to_rad(h))
		return [w.x, w.y])
	d.hoeken(zet.call([[-22, 1], [-31, -6], [-32, -14], [-25, -22], [-12, -27], [4, -28], [20, -25], [30, -17], [31, -8], [22, 1]]), K.PET_, {"glad": 2, "rond": 6.0, "val": 2})
	for i in 7:                                                     # ruitjes, met een oranje draad erdoor
		var x := -27.0 + i * 9.0
		var a: Array = zet.call([[x * 0.72, -27.0], [x, 0.0]])
		_ruit(a[0], a[1], i in [2, 5])
	for i in 3:
		var a: Array = zet.call([[-31.0, -7.0 - i * 7.0], [31.0, -7.0 - i * 7.0]])
		_ruit(a[0], a[1], i == 1)
	var kn: Array = zet.call([[2, -28]])
	d.bol(kn[0][0], kn[0][1], 4.0, 2.4, K.PET_D, {"rand": 0.5})
	d.hoeken(zet.call([[-22, 0], [-13, -3.5], [13, -3.5], [22, 0], [17, 5.5], [0, 7.6], [-17, 5.5]]), K.PET_D, {"glad": 1, "rond": 3.0, "val": 3})
	var g: Array = zet.call([[2, 1.2], [14, 1.6]])
	d.lijn(g[0][0], g[0][1], g[1][0], g[1][1], K.PET_D.lightened(0.25))

func _ruit(a: Array, b: Array, draad: bool) -> void:
	var n := ceili(Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).length())
	for i in n + 1:
		var x := floori(lerpf(a[0], b[0], float(i) / n))
		var y := floori(lerpf(a[1], b[1], float(i) / n) + d.dy)
		if d.leeg(x, y): continue
		if d.kl[y * Doek.B + x] == Art.rgb(K.PET_): d.kl[y * Doek.B + x] = Art.rgb(K.PET_D.lerp(K.PET_, 0.25) if not draad else Color("#B98E58"))

## De kranten in zijn tas, links in beeld: gevouwen, met een kop en streepjes, en een rol.
func _tas() -> void:
	_blad([[16, 80], [30, 77.5], [34, 99], [19, 99]], K.KRANT_D)
	_blad([[0, 74], [17, 78.5], [12, 99], [-5, 99]], K.KRANT)
	d.hoeken([[25, 90], [33, 74.5], [38, 77], [31, 95]], K.KRANT, {"rand": 0.5, "rond": 2.0, "val": 1})
	d.bol(35.5, 75.8, 2.9, 1.9, K.KRANT_D.darkened(0.12), {"rand": 0.6, "hoek": 26.0})
	d.px(35, 75, Color("#8D8A8E"))
	d.hoeken([[-2, 90], [33, 88], [34, 99], [-2, 99]], K.TAS, {"rand": 0.5, "rond": 2.5, "val": 1})
	d.hoeken([[-2, 90], [33, 88], [33, 90.6], [-2, 92.6]], K.TAS_D, {"op": true, "rond": 1.0})
	d.hoeken([[-2, 95], [34, 93.4], [34, 95.4], [-2, 97]], K.TAS_R, {"op": true, "rond": 1.0})

func _blad(l: Array, kleur: Color) -> void:
	d.hoeken(l, kleur, {"rand": 0.45, "rond": 1.5, "val": 1})
	var a := Vector2(l[0][0], l[0][1])
	var b := Vector2(l[1][0], l[1][1])
	var neer := (Vector2(l[3][0], l[3][1]) - a).normalized()
	for i in 4:                                                     # een kop, en regels
		var w := a.lerp(b, 0.16) + neer * (3.0 + i * 2.6)
		var v := a.lerp(b, 0.84 if i != 2 else 0.60) + neer * (3.0 + i * 2.6)
		d.lijn(w.x, w.y, v.x, v.y, Color("#6A6874") if i == 0 else Color("#B9B5B6"), 2 if i == 0 else 1)

## Nadenken: een roze poot tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[55, 88], [64, 85], [73, 98], [58, 98]], C["b"], {"rand": 0.5, "rond": 3.0, "glad": 1})
	d.bol(56.5, 84.0, 5.6, 4.8, K.ROZE, {"e": 2.0, "rand": 0.6, "val": 1})
	for i in 3: d.bol(52.5 + i * 3.2, 80.6 - (0.8 if i == 1 else 0.0), 1.5, 2.2, K.ROZE, {"rand": 0.4})
