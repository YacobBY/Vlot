# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Oor, de goudvis, hoort bij goudvis.gd: een rond gezicht met grote ogen opzij en bleke vlekken, half boven water, met een rafelvin op zijn rug en een staart vol rafels achter hem. Nadenken is bij hem luisteren: zijn vin achter zijn oor.
const V := preload("res://kern/dieren/goudvis.gd")
const WATER_ := Color("#9AD2E0")

func maten() -> Dictionary:
	return {"oog": [17.5, 48.0, 7.2, 7.8], "mond": [64.0, 6.0], "hoed": [28.0, 16.0], "hals": [86.0, 24.0], "wang": [22.0, 62.0], "trek": []}

## Een vlies met een rafelrand: brede stralen, elk een andere lengte. [hoek in graden, lengte]
func _vlies(x: float, y: float, stralen: Array, breed: float, om_en_om := 0) -> void:
	for i in stralen.size():
		var h: float = stralen[i][0]
		var l: float = stralen[i][1]
		var w := Vector2(sin(deg_to_rad(h)), -cos(deg_to_rad(h)))
		d.bol(x + w.x * l * 0.5, y + w.y * l * 0.5, breed, l * 0.52, V.VIN if (i + om_en_om) % 2 == 0 else V.VIN_L, {"hoek": h, "rand": 0.35, "e": 1.8})
		d.bol(x + w.x * l * 0.94, y + w.y * l * 0.94, breed * 0.62, 2.4, V.RAFEL, {"op": true, "hoek": h})

func lijf() -> void:
	# zijn staart, achter hem
	var z: float = {"blij": 6.0, "lacht": 8.0, "sip": 14.0, "schrik": -6.0, "boos": 0.0, "denkt": 4.0}.get(gevoel, 0.0)
	_vlies(54, 70, [[22 + z, 37], [34 + z, 46], [46 + z, 36], [57 + z, 41]], 5.2)
	# het water
	d.bol(44, 97, 46, 13, WATER_, {"e": 2.1, "rand": 0.3, "toon": 1})

func kop(m: Dictionary) -> void:
	var op: float = {"schrik": 1.22, "blij": 1.08, "sip": 0.72, "slaap": 0.8}.get(gevoel, 1.0)
	_vlies(44, 36, [[-50, 13 * op], [-27, 19 * op], [-5, 16 * op], [17, 20 * op], [40, 14 * op]], 5.2, 1)
	d.bol(44, 60, 29.5, 29.0, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 86, 25.0, 12.0, V.BLEEK, {"op": true, "e": 2.1, "plat": 0.9})
	d.bol(33, 37, 9.0, 5.0, V.BLEEK, {"op": true, "hoek": -24.0, "plat": 0.4})
	d.bol(61, 69, 5.0, 3.6, V.BLEEK, {"op": true, "hoek": 20.0, "plat": 0.4})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 21.0, 62.5, 4.6, 2.6, Color("#F0744C"), {"op": true, "toon": 1})
	for s: float in [-1.0, 1.0]:                                                                     # zijn vinnen
		if s > 0.0 and gevoel == "denkt": continue
		var h: float = {"blij": 62.0, "lacht": 50.0, "schrik": 44.0, "sip": 122.0}.get(gevoel, 94.0)
		_vlies(44 + s * 25, 75, [[s * (h - 24), 11], [s * h, 15], [s * (h + 24), 12]], 4.0)
	_ogen(m)
	_mond(m)

func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]: _kijker(44 + s * float(q[0]), q[1], q[2], q[3], s)
	var st: Array = {"denkt": [[-4.0, -1.8], [-1.0, 0.0]], "sip": [[-2.6, 3.4], [-2.6, 3.4]], "boos": [[-1.0, -3.6], [-1.0, -3.6]], "schrik": [[-5.0, 0.8], [-5.0, 0.8]]}.get(gevoel, [[], []])
	for i in 2:
		if (st[i] as Array).is_empty(): continue
		var s: float = [-1.0, 1.0][i]
		var x: float = 44 + s * float(q[0])
		var y: float = float(q[1]) - float(q[3]) - 1.0 + st[i][0]
		d.lijn(x - s * 5.0, y - st[i][1] * 0.5, x + s * 5.0, y + st[i][1] * 0.5, V.GOUD_D, 2)

func _kijker(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if gevoel == "lacht": return d.boog(x, y + 2, rx, 5.6, V.INKT, 2)
	if dicht: return d.boog(x, y + 1.5, rx, -3.4, V.INKT, 2)
	var g := 1.2 if gevoel == "schrik" else 0.0
	d.stip(x, y, rx + 2.2 + g, ry + 2.2 + g, V.GOUD_D)
	d.stip(x, y, rx + 1.4 + g, ry + 1.4 + g, Color("#FFD36E"))
	if gevoel == "schrik": d.stip(x, y, rx + g, ry + g, Color("#FFFDF4"))
	var pr := 3.4 if gevoel == "schrik" else rx
	var k: Vector2 = {"denkt": Vector2(0.6, -0.4)}.get(gevoel, Vector2.ZERO)
	d.stip(x + k.x, y + k.y, pr, pr * ry / rx, V.INKT)
	d.stip(x + k.x + pr * 0.34, y + k.y - pr * 0.40, maxf(pr * 0.34, 1.0), maxf(pr * 0.34, 1.0), GLANS)
	if gevoel != "schrik": d.stip(x - pr * 0.36, y + pr * 0.44, 1.3, 1.3, Color("#8A6A58"))
	var af: float = {"boos": -ry * 0.34, "denkt": -ry * 0.62, "sip": -ry * 0.30}.get(gevoel, -ry * 1.8)
	if af > -ry * 1.1: _ooglid(x, y, rx + 1.6, ry + 1.6, s, af, {"sip": 3.0, "boos": -3.4}.get(gevoel, 0.0), C["b"].lightened(0.06))
	if gevoel in ["neutraal", "denkt", "sip"]: d.boog(x, y + ry + 3.4, rx * 0.6, -1.6, V.GOUD_D)                # een rimpeltje onder zijn oog

## Een mond die altijd "o" zegt.
func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var o: float = [0.0, 2.4, 4.2][clampi(mond, 0, 2)] if gevoel != "schrik" else 3.0 + mond * 1.6
	var rx := 3.6 + o * 0.55
	var ry := 2.2 + o * 0.85
	var lip := Color("#FFC98A")
	if gevoel == "blij" or gevoel == "lacht":
		d.boog(44, y - 1.0, 9.0, -4.0, Color("#A04A34"), 2)
		if o > 0.0: d.bol(44, y + 2.0, 5.6, 2.4 + o * 0.7, V.KEEL, {"op": true, "toon": 1})
		return
	d.bol(44, y, rx + 2.4, ry + 2.2, lip, {"rand": 0.5, "e": 2.0})
	d.stip(44, y, rx, ry, V.KEEL)
	if o > 2.0: d.stip(44, y + ry * 0.45, rx * 0.6, ry * 0.4, TONG)
	if gevoel in ["sip", "boos"]: for s: float in [-1.0, 1.0]: d.lijn(44 + s * (rx + 3.0), y + 1.5, 44 + s * (rx + 6.0), y + 4.0, V.GOUD_D)

## Het water voor hem langs, met een rimpel.
func voor(_m: Dictionary) -> void:
	var dy := d.dy
	d.dy = 0.0
	var l: Array = []
	for i in 17:
		var x := lerpf(0.0, 88.0, i / 16.0)
		l.append([x, 86.5 + sin(i * 1.15) * 1.3])
	d.hoeken(l + [[88, 101], [0, 101]], WATER_, {"rond": 1.0, "val": 0, "rand": 0.0})
	for i in 16: d.lijn(l[i][0], l[i][1], l[i + 1][0], l[i + 1][1], V.SCHUIM, 2)
	for q: Array in [[14, 92.5, 9], [58, 94, 12], [36, 91, 5]]: d.lijn(q[0], q[1], q[0] + q[2], q[1], V.SCHUIM)
	d.dy = dy

func _poot() -> void:
	_vlies(75, 68, [[-8, 18], [14, 23], [38, 19], [62, 13]], 4.6)
