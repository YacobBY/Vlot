# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Zevenslaper, hoort bij zevenslaper.gd: een rond grijs gezicht met donkere kringen, dicht geslapen ogen, een eikenblad op zijn hoofd als een slaapmuts en zijn pluimstaart als een sjaal om hem heen.
## Zijn ogen zijn dicht, ook als hij praat. Alleen als hij schrikt gaan ze open (dat is ook het gezicht voor als hij even wakker is).
const Z := preload("res://kern/dieren/zevenslaper.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 52.0, 5.4, 5.6], "mond": [69.5, 5.5], "hoed": [30.0, 18.0], "hals": [84.0, 20.0], "wang": [20.0, 62.0], "trek": []}

func lijf() -> void:
	d.bol(44, 107, 46, 34, C["b"], {"e": 2.3})

func kop(m: Dictionary) -> void:
	var op: float = {"schrik": -3.0, "blij": -1.0, "sip": 3.0, "lacht": -1.5}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 22.0, 36 + op, 9.0, 9.5, C["b"], {"rand": 0.4})
		d.bol(44 + s * 22.4, 36.8 + op, 5.6, 6.0, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 55, 25.0, 23.0, C["b"], {"e": 2.25, "val": 3})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 13.0, 52.5, 9.4, 7.4, Z.KRING, {"op": true, "e": 2.1, "hoek": s * 14.0, "plat": 0.5})
		d.bol(44 + s * 9.0, 67.0, 9.5, 7.0, C["l"], {"op": true, "e": 2.1, "plat": 0.5})
	d.hoeken([[41, 36], [47, 36], [49, 58], [39, 58]], C["b"], {"op": true, "glad": 1, "rond": 2.0})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 19.5, 63.5, 4.2, 2.6, Color("#E7A3A0"), {"op": true, "toon": 1})
	_ogen(m)
	_mond(m)
	d.bol(44, 62.5, 4.4, 3.4, Z.ROZE_D, {"e": 2.0, "rand": 0.5})
	d.lijn(43, 61, 45, 61, Color("#FAD5CF"))
	for s: float in [-1.0, 1.0]:
		for q: Array in [[65.0, -3.5], [68.0, 0.5], [71.0, 4.0]]: d.lijn(44 + s * 15.0, q[0], 44 + s * 31.0, float(q[0]) + float(q[1]), Color("#73707D"), 1, false)
	_blad_op()

## Het eikenblad op zijn hoofd, met de punt naar voren.
func _blad_op() -> void:
	var h: float = {"schrik": -9.0, "sip": 9.0, "denkt": 7.0, "blij": -3.0}.get(gevoel, 3.0)
	var hoog: float = {"schrik": -5.0, "blij": -1.0, "sip": 2.0}.get(gevoel, 0.0)
	var as_ := Vector2(45, 32 + hoog)
	var zet := func(l: Array) -> Array: return l.map(func(q: Array) -> Array:
		var w := as_ + Vector2(q[0], q[1]).rotated(deg_to_rad(h))
		return [w.x, w.y])
	d.hoeken(zet.call([[-27, -3], [-22, -8], [-17, -7], [-14, -13], [-7, -14], [-3, -10], [2, -16], [10, -16], [12, -10], [18, -13], [24, -9], [23, -4], [29, 0], [24, 5], [18, 3], [15, 8], [8, 9], [5, 4], [0, 9], [-8, 9], [-10, 4], [-16, 7], [-21, 4], [-20, 0]]), Z.EIK, {"glad": 2, "rond": 3.5, "rand": 0.5, "val": 2})
	var lijn := func(a: Array, b: Array, dik: int) -> void:
		var l: Array = zet.call([a, b])
		d.lijn(l[0][0], l[0][1], l[1][0], l[1][1], Z.EIK_L, dik)
	lijn.call([-26, -2], [25, -1], 2)
	for q: Array in [[-13, -11, -18], [-4, 6, -11], [5, -13, -1], [10, 6, 3], [19, -10, 12], [-15, 4, -21]]: lijn.call([q[2], -2], [q[0], q[1]], 1)
	var st: Array = zet.call([[-27, -2.5], [-35, -6]])
	d.lijn(st[0][0], st[0][1], st[1][0], st[1][1], Z.EIK_D, 3)

func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]:
		var x: float = 44 + s * float(q[0])
		var y: float = q[1]
		if gevoel == "schrik" and not dicht:
			d.stip(x, y, 6.4, 6.4, Z.INKT)
			d.stip(x, y, 5.4, 5.4, Color("#FFFDF4"))
			d.stip(x, y, 2.6, 2.8, Z.INKT)
			d.stip(x + 1, y - 1, 1.0, 1.0, GLANS)
		elif gevoel in ["blij", "lacht"]: d.boog(x, y + 2, 5.6, 4.4, Z.INKT, 2)
		elif gevoel == "sip": d.lijn(x - s * 5, y, x + s * 5, y + 3.5, Z.INKT, 2)
		elif gevoel == "boos": d.lijn(x - s * 5, y + 3.5, x + s * 5, y, Z.INKT, 2)
		elif dicht: d.lijn(x - 5, y + 2, x + 5, y + 2, Z.INKT, 2)
		else:
			d.boog(x, y + (0.5 if gevoel != "denkt" else -s * 1.0), 5.8, -3.6, Z.INKT, 2)
			for i: int in [-1, 1]: d.lijn(x + i * 4.0, y + 3.0, x + i * 5.4, y + 5.0, Z.INKT)

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var o: float = [0.0, 2.2, 4.4][clampi(mond, 0, 2)]
	if gevoel == "schrik": o = 2.6 + mond * 1.2
	if o > 0.0:
		d.bol(44, y + o * 0.5, 4.6 + o * 0.5, 1.6 + o * 0.9, Color("#8E4650"), {"op": true, "toon": 1})
		if o > 2.0: d.bol(44, y + 1.0 + o, 3.2, o * 0.40, TONG, {"op": true})
		return
	var h: float = {"blij": -3.6, "lacht": -4.2, "sip": 2.6, "boos": 1.6}.get(gevoel, -1.8)
	d.boog(44, y + (0.0 if h < 0.0 else 2.0), 5.0, h, Color("#6B5A62"), 1)

## Zijn pluimstaart, als een sjaal om hem heen: het puntje ligt rechts onder zijn kin.
func voor(_m: Dictionary) -> void:
	var dy := d.dy
	d.dy = 0.0
	d.hoeken([[-3, 88], [6, 83], [18, 83], [30, 85], [42, 86], [54, 84], [64, 79], [72, 71], [79, 66], [85, 68], [86, 75], [82, 84], [76, 92], [70, 101], [-3, 101]], Z.PLUIM, {"glad": 2, "rond": 6.0, "rand": 0.5, "val": 2})
	# lichte plukjes langs de bovenrand, en haren die meebuigen
	for q: Array in [[5, 84.5, -38], [14, 83.5, -46], [24, 84.5, -52], [34, 86.0, -58], [45, 86.0, -66], [55, 84.0, -74], [64, 79.5, -84], [72, 72.5, -92], [80, 67.5, -80]]:
		d.bol(q[0], q[1], 2.3, 4.8, Z.PLUIM_L, {"hoek": float(q[2]) * -1.0, "rand": 0.35, "e": 1.6})
	for q: Array in [[6, 92], [20, 93.5], [35, 94.5], [50, 92.5], [63, 87]]: d.boog(q[0], q[1], 4.5, 1.8, C["d"])
	for q: Array in [[74, 82], [79, 75]]: d.lijn(q[0], q[1], float(q[0]) + 3.0, float(q[1]) - 3.0, C["d"])
	d.dy = dy

## Nadenken: een pootje tegen zijn kin, half onder zijn staart.
func _poot() -> void:
	d.dy = 0.0
	d.bol(58, 78, 5.0, 4.6, Z.ROZE, {"e": 2.0, "rand": 0.5, "val": 1})
	for i in 3: d.bol(54.5 + i * 3.2, 74.6 - (0.8 if i == 1 else 0.0), 1.5, 2.2, Z.ROZE, {"rand": 0.4})
