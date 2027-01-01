# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ekster_portret.gd"
## Het portret van Aanhaal, hoort bij papegaai.gd: een groene kop met een geel voorhoofd, roomwitte kringen om zijn grote ogen, een koraalrode haaksnavel, en boven op zijn kop zijn twee aanhalingstekens. Hij kijkt je aan,
## kop schuin, en wacht.
const G := preload("res://kern/dieren/papegaai.gd")

func maten() -> Dictionary:
	return {"oog": [14.5, 53.0, 6.4, 7.4], "mond": [66.0, 9.0], "hoed": [34.0, 22.0], "hals": [84.0, 19.0], "wang": [20.5, 66.5], "trek": []}

func lijf() -> void:
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 30, 112, 12, 22, G.GROEN_D, {"rand": 0.5, "hoek": s * -14.0})
		d.bol(44 + s * 27, 97, 7.0, 6.0, G.ROOD, {"op": true, "hoek": s * 22.0})
	d.bol(44, 120, 28, 37, C["b"], {"e": 2.4})
	_nek(17.0, 20.0, 28.0, C["b"])
	d.bol(44, 116, 18, 24, G.GEEL, {"op": true, "e": 2.2})

## Een aanhalingsteken: een bolletje met een staartje dat naar linksonder krult.
func _teken_(x: float, y: float) -> void:
	var w := _r(x, y)
	d.hoeken([[w.x + 5.0, w.y - 0.5], [w.x + 4.8, w.y + 6.5], [w.x + 1.0, w.y + 12.5], [w.x - 3.8, w.y + 15.5], [w.x - 4.6, w.y + 13.2], [w.x - 1.2, w.y + 9.0], [w.x + 0.2, w.y + 3.5]], G.INKTVLEK, {"rond": 2.0, "rand": 0.4})
	d.bol(w.x, w.y, 5.2, 5.2, G.INKTVLEK, {"rand": 0.4, "e": 2.0})
	d.stip(w.x + 1.6, w.y - 1.8, 1.5, 1.4, Color("#9AA3C8"))

func kop(m: Dictionary) -> void:
	scheef = {"neutraal": -8.0, "blij": -5.0, "lacht": 6.0, "sip": -4.0, "denkt": 9.0, "boos": 0.0, "schrik": -2.0}.get(gevoel, -8.0)
	var h := {"hoek": scheef}
	var op: float = {"perk": -0.8, "hang": 3.5, "plat": 3.0}.get(oor, 0.0)
	_teken_(36.5 - (1.5 if oor == "hang" else 0.0), 14.5 + op)
	_teken_(51.5 + (1.5 if oor == "hang" else 0.0), 14.5 + op)
	var q := _r(44, 52)
	d.bol(q.x, q.y, 27.0, 24.0, C["b"], h.merged({"e": 2.25, "val": 4}))
	q = _r(44, 62)
	d.bol(q.x, q.y, 26.0, 14.0, C["b"], h.merged({"e": 2.2, "plat": 0.4}))
	q = _r(44, 40)
	d.bol(q.x, q.y, 10.5, 12.0, G.GEEL, h.merged({"op": true, "e": 2.1}))
	for s: float in [-1.0, 1.0]:
		q = _r(44 + s * 14.5, 55)
		d.bol(q.x, q.y, 12.0, 12.6, G.CREME, h.merged({"op": true, "e": 2.1}))
	_ogen(m)
	_mond(m)

func oogkleuren() -> Array: return [OOG, OOG, OOG, G.GROEN_D]

func _ogen(m: Dictionary) -> void:
	_blossen(m, G.BLOS)
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]:
		var w := _r(44 + s * float(q[0]), q[1])
		_oog(w.x, w.y, q[2], q[3], s)
	_wenkbrauwen(q)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht and gevoel != "lacht": return d.boog(x, y + 1.5, rx, -2.6, OOG, 2)
	if gevoel == "lacht": return d.boog(x, y + 2, rx * 1.05, 5.0, OOG, 2)
	if gevoel == "schrik":
		d.stip(x, y, rx + 2.0, ry + 1.6, OOG)
		d.stip(x, y, rx + 1.0, ry + 0.6, WIT)
		d.stip(x, y + 0.5, 2.6, 2.8, OOG)
		return d.px(int(x), int(y - 1 + d.dy), GLANS)
	d.stip(x, y, rx, ry, OOG)
	if gevoel == "denkt":
		d.stip(x - 1.6, y + 1.8, rx - 1.6, ry - 2.0, WIT)
		d.stip(x + 0.9, y - 1.2, rx - 1.4, ry - 1.8, OOG)
	d.stip(x + 1.9, y - ry * 0.36, 2.2, 2.3, GLANS)
	d.stip(x - 1.9, y + ry * 0.42, 1.3, 1.3, GLANS if gevoel in ["neutraal", "blij"] else OOG.lightened(0.4))
	if gevoel in ["sip", "boos"]: _ooglid(x, y, rx, ry, s, -ry * 0.42, {"sip": 3.0, "boos": -3.2}[gevoel], G.GROEN_D)

func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"neutraal": [[-4.0, 1.6], [-5.0, 1.6]], "denkt": [[-5.5, 0.0], [-3.0, 0.0]], "sip": [[-4.0, 3.4], [-4.0, 3.4]], "boos": [[-2.4, -3.0], [-2.4, -3.0]], "schrik": [[-6.0, 1.4], [-6.0, 1.4]]}.get(gevoel, [[], []])
	for i in 2:
		if (st[i] as Array).is_empty(): continue
		var s: float = [-1.0, 1.0][i]
		var w := _r(44 + s * float(q[0]), float(q[1]) - float(q[3]))
		d.lijn(w.x - s * 4.0, w.y + st[i][0] - st[i][1] * 0.5, w.x + s * 4.0, w.y + st[i][0] + st[i][1] * 0.5, G.GROEN_DD, 2)

func mondlijn() -> Color: return G.ROOD_D.darkened(0.25)

## Een papegaaiensnavel van voren: breed en rond, met een haak naar beneden. Zijn onderkant is klein, en zijn tong dik.
func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var zak := open_ * 1.35 if gevoel != "schrik" else 3.2 + mond * 3.0
	if zak > 1.0:
		d.hoeken(_rs([[35.5, y], [52.5, y], [51.5, y + 6 + zak], [47, y + 9.5 + zak], [41, y + 9.5 + zak], [36.5, y + 6 + zak]]), G.ROOD_D, {"glad": 1, "rond": 2.5, "val": 1})
		d.hoeken(_rs([[37.5, y], [50.5, y], [49.5, y + 4.5 + zak], [46, y + 7.0 + zak], [42, y + 7.0 + zak], [38.5, y + 4.5 + zak]]), MOND_D, {"glad": 1, "rond": 2.0})
		if zak > 2.0: d.hoeken(_rs([[40.5, y + 4], [47.5, y + 4], [47, y + 4.5 + zak], [44, y + 6.0 + zak], [41, y + 4.5 + zak]]), TONG, {"glad": 1, "rond": 2.0})
	var kort := minf(zak * 0.55, 5.0)
	d.hoeken(_rs([[44, y - 12], [51, y - 9.5], [54.5, y - 3], [53, y + 3], [48, y + 7.5 - kort * 0.6], [45.6, y + 14 - kort], [42.4, y + 14 - kort], [40, y + 7.5 - kort * 0.6], [35, y + 3], [33.5, y - 3], [37, y - 9.5]]), G.ROOD, {"glad": 1, "rond": 4.5, "val": 1})
	var g := _r(46, y - 9)
	var h := _r(48, y - 2)
	d.lijn(g.x, g.y, h.x, h.y, G.ROOD.lightened(0.40))
	for s: float in [-1.0, 1.0]:
		var n := _r(43.5 + s * 3.6, y - 7.5)
		d.stip(n.x + 0.5, n.y, 1.0, 1.0, G.ROOD_D.darkened(0.3))
	if zak <= 1.0:
		var hoek: float = {"blij": -2.8, "sip": 2.6, "boos": 1.6, "denkt": 0.2}.get(gevoel, -0.8)
		for s: float in [-1.0, 1.0]:
			var n := _r(44 + s * 10.2, y + 1.0)
			d.lijn(n.x, n.y, n.x + s * 3.4, n.y + hoek, mondlijn())

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[52, 84], [58, 78], [66, 78], [78, 97], [55, 97]], G.GROEN_D, {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(57 + i * 4, 84 + i * 1.5, 61 + i * 4, 92 + i * 1.5, G.GROEN_DD if i % 2 else G.GEEL_D)
