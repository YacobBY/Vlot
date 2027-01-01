# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Gans, de poortwachtster, hoort bij poortgans.gd: een wit gezicht onder een zwarte kap, een korte donkere snavel, rode oorwarmers, en onderin haar bos kaartjes. Ze kijkt je aan zonder iets te vinden; haar
## oogleden doen het werk.
const P := preload("res://kern/dieren/poortgans.gd")

func maten() -> Dictionary:
	return {"oog": [10.6, 46.5, 4.2, 5.4], "mond": [62.5, 10.0], "hoed": [34.0, 18.0], "hals": [84.0, 14.0], "wang": [16.5, 58.5], "trek": []}

func lijf() -> void:
	d.bol(44, 120, 35, 30, C["g"], {"e": 2.5})
	for s: float in [-1.0, 1.0]:
		for i in 3:
			d.lijn(44 + s * (24 + i * 4), 96, 44 + s * (27 + i * 4), 91 + i, C["gd"], 2)
			d.lijn(44 + s * (25.5 + i * 4), 96, 44 + s * (28.5 + i * 4), 91 + i, C["gl"])
	d.bol(44, 112, 23, 24, C["b"], {"e": 2.3})
	d.hoeken([[35, 56], [53, 56], [54, 72], [60, 86], [57, 97], [31, 97], [28, 86], [34, 72]], C["b"], {"glad": 2, "rond": 5.0})
	# het touwtje, en de bos kaartjes
	for s: float in [-1.0, 1.0]:
		d.lijn(44 + s * 13, 71, 44 + s * 3, 79, P.TOUW, 2)
		d.lijn(44 + s * 3, 79, 44 + s * 12, 82, P.TOUW)
	for q: Array in [[30.5, 92, 17.0], [57.5, 92, -17.0], [44, 89.5, 0.0]]: _kaartje(q[0], q[1], q[2])

func _kaartje(x: float, y: float, hoek: float) -> void:
	var l: Array = []
	for q: Array in [[-6.0, 12], [-6.0, -6], [-3.0, -10], [3.0, -10], [6.0, -6], [6.0, 12]]:
		var w := Vector2(x, y) + Vector2(q[0], q[1]).rotated(deg_to_rad(hoek))
		l.append([w.x, w.y])
	d.hoeken(l, P.KAART, {"rand": 0.9, "rond": 1.5, "val": 1})
	var g := Vector2(x, y) + Vector2(0, -6.4).rotated(deg_to_rad(hoek))
	d.stip(g.x, g.y, 1.4, 1.4, Color("#9C7B4E"))

func kop(m: Dictionary) -> void:
	var s_: float = {"denkt": -6.0, "blij": 3.0}.get(gevoel, 0.0)
	# de zwarte kap, en het witte gezicht
	d.bol(44, 49, 21.5, 20.5, C["b"], {"e": 2.25, "val": 3, "hoek": s_})
	d.bol(44, 54, 20.0, 16.5, P.WIT_, {"op": true, "e": 2.2, "plat": 0.2, "hoek": s_})
	d.hoeken([[30, 34], [44, 30], [58, 34], [56, 41], [47, 42.5], [44, 47], [41, 42.5], [32, 41]], C["b"], {"op": true, "glad": 1, "rond": 2.0})
	d.bol(44, 59.5, 10.0, 5.6, C["b"], {"op": true, "e": 2.2})                          # zwart om haar snavel
	_ogen(m)
	_snavel(m["mond"][0], m["mond"][1])
	# de oorwarmers, met hun beugel
	var op: float = {"schrik": -5.0, "blij": -1.0, "lacht": -1.5}.get(gevoel, 0.0)
	for i in 41:
		var a := lerpf(-1.32, 1.32, i / 40.0)
		for k in 3: d.px(floori(44 + sin(a) * (23.4 + k * 0.7)), floori(50 + op - cos(a) * (21.4 + k * 0.7) + d.dy), P.ROOD_D if k < 2 else P.ROOD_D.lightened(0.15), false)
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 23.5, 50 + op * 0.4, 7.2, 8.8, P.ROOD, {"rand": 0.6, "e": 2.1})
		for q: Array in [[-2, -4], [2, -1], [-1, 2], [2, 5], [-3, 5]]: d.px(int(44 + s * 23.5 + q[0]), int(50 + op * 0.4 + q[1] + d.dy), P.ROOD_D)      # pluisjes

## Haar oogleden hangen halfweg, behalve als ze schrikt.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if dicht or gevoel in ["schrik", "lacht", "blij", "sip", "boos"]: return
	_ooglid(x, y, rx + 0.5, ry + 0.5, s, -ry * 0.34, 0.4, Color("#D8CDBB"))

func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"sip": [-4.6, 3.0], "schrik": [-6.0, 1.0], "boos": [-2.6, -3.2], "denkt": [-4.6, 0.6]}.get(gevoel, [])
	if st.is_empty(): return
	for s: float in [-1.0, 1.0]:
		if gevoel == "denkt" and s < 0: continue
		var x: float = 44 + s * float(q[0])
		var y: float = float(q[1]) - float(q[3]) + st[0]
		d.lijn(x - s * 4.4, y - st[1] * 0.5, x + s * 4.4, y + st[1] * 0.5, Color("#8A90A6"), 2)

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 80], [58, 76], [64, 78], [77, 97], [57, 97]], C["g"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(57 + i * 4, 83 + i * 2, 61 + i * 4, 92 + i * 1.5, C["gd"])
