# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Rendier, hoort bij rendier.gd: een brede zachte snuit met een donkerbruine neus, lichte kringen om haar ogen, een bontkraag, haar gewei door twee gaten in een ijsmuts (een bol aardbeienijs met hagelslag van wol,
## slagroom, en een wafelrand), en een hoorntje in beeld. Het hoorntje doet mee: van schrik vliegt er een bol af, en is zij sip, dan smelt het.
const R := preload("res://kern/dieren/rendier.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 55.5, 4.8, 6.0], "mond": [80.0, 7.5], "hoed": [42.0, 20.0], "hals": [90.0, 18.0], "wang": [20.5, 66.0], "lip": 76.5, "trek": ["blos", "wimper"]}

func lijf() -> void:
	d.bol(44, 126, 36, 38, C["b"], {"e": 2.5})
	d.hoeken([[29, 92], [59, 92], [61, 99], [27, 99]], R.SCHORT, {"op": true, "plat": 0.4})
	for i in [-1, 0, 1]: d.hoeken([[42 + i * 10, 92], [46 + i * 10, 92], [46 + i * 10, 99], [42 + i * 10, 99]], R.STREEP, {"op": true})
	# haar bontkraag: plukjes die over elkaar vallen
	for i in 9: d.bol(44 + (i - 4) * 6.6, 81.5 + absf(i - 4) * 0.9, 4.2, 8.0, R.KRAAG, {"hoek": (i - 4) * 9.0, "e": 1.9, "plat": 0.3})
	d.bol(44, 90, 30, 9.5, R.KRAAG, {"e": 2.6, "plat": 0.5})
	for i in 10: d.bol(44 + (i - 4.5) * 6.4, 95.5 - absf(i - 4.5) * 0.9, 3.8, 6.4, R.KRAAG, {"hoek": (i - 4.5) * -7.0, "e": 1.8, "plat": 0.3, "val": 1})
	for q: Array in [[21, 84, 24, 89], [28, 86, 30, 91], [35, 88, 36, 93], [52, 88, 51, 93], [60, 86, 58, 91], [67, 84, 64, 89], [43, 90, 43, 94]]: d.lijn(q[0], q[1], q[2], q[3], R.KRAAG.darkened(0.11))

## Een strook langs een paar punten [x, y, halve breedte].
func _strook(weg: Array, kleur: Color, o := {}) -> void:
	var een: Array = []
	var twee: Array = []
	var n := weg.size() - 1
	for i in n * 5 + 1:
		var t := i / 5.0
		var a := mini(int(t), n - 1)
		var f := t - a
		var q := []
		for k in [maxi(a - 1, 0), a, a + 1, mini(a + 2, n)]: q.append(Vector2(weg[k][0], weg[k][1]))
		var m: Vector2 = (q[1] as Vector2).cubic_interpolate(q[2], q[0], q[3], f)
		var langs: Vector2 = ((q[1] as Vector2).cubic_interpolate(q[2], q[0], q[3], minf(f + 0.1, 1.0)) - (q[1] as Vector2).cubic_interpolate(q[2], q[0], q[3], maxf(f - 0.1, 0.0))).normalized()
		var w: Vector2 = langs.orthogonal() * lerpf(weg[a][2], weg[a + 1][2], f)
		een.append([(m + w).x, (m + w).y])
		twee.push_front([(m - w).x, (m - w).y])
	d.hoeken(een + twee, kleur, {"rond": 2.2, "rand": 0.35}.merged(o, true))

const TAKKEN := [
	[[13.0, 36, 3.0], [22.0, 30, 2.8], [29.5, 19, 2.6], [30.0, 7, 2.4], [24.5, 2, 1.3]],
	[[24.0, 28, 2.4], [32.5, 27, 2.1], [39.0, 21, 1.2]],
	[[29.5, 16, 2.4], [36.0, 12, 2.0], [39.5, 5, 1.2]],
	[[16.5, 33, 2.2], [17.0, 22, 2.0], [14.0, 13, 1.2]],
]
func _gewei() -> void:
	for s: float in [-1.0, 1.0]:
		for i in [1, 2, 3, 0]:
			var weg: Array = TAKKEN[i].map(func(q: Array) -> Array: return [44 + s * q[0], q[1], q[2]])
			_strook(weg, R.GEWEI)
			var q: Array = weg[-1]
			var r: Array = weg[-2]
			_strook([[lerpf(q[0], r[0], 0.40), lerpf(q[1], r[1], 0.40), 1.7], [q[0], q[1], 1.2]], R.KRAAG, {"rand": 0.0})

const OREN := {"rust": [20.0, 52.0, 82.0], "perk": [19.5, 49.0, 64.0], "hang": [20.0, 57.0, 122.0], "plat": [20.0, 53.0, 100.0], "scheef": [20.0, 52.0, 82.0]}
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = OREN[oor]
		if oor == "scheef" and s > 0.0: q = OREN["perk"]
		var w := Vector2(s * sin(deg_to_rad(q[2])), -cos(deg_to_rad(q[2])))
		var dw := Vector2(-w.y, w.x)
		var v := Vector2(44 + s * q[0], q[1])
		var p := func(l: float, b: float) -> Array: return [(v + w * l + dw * b).x, (v + w * l + dw * b).y]
		d.hoeken([p.call(-4.0, -4.0), p.call(5.0, -6.6), p.call(13.0, -6.0), p.call(20.5, 0.0), p.call(13.0, 6.0), p.call(5.0, 6.6), p.call(-4.0, 4.0)], C["b"], {"glad": 2, "rond": 3.0, "rand": 0.3, "val": 1})
		d.hoeken([p.call(0.0, -2.0), p.call(6.0, -3.8), p.call(12.0, -3.2), p.call(17.0, 0.0), p.call(12.0, 3.2), p.call(6.0, 3.8), p.call(0.0, 2.0)], C["e"], {"glad": 2, "op": true, "rond": 2.5, "plat": 0.3})

func kop(m: Dictionary) -> void:
	_gewei()
	if oor != "hang": _oren()
	d.bol(44, 57, 23, 20.5, C["b"], {"e": 2.35, "val": 4})
	d.bol(44, 70, 20.5, 14.5, C["b"], {"e": 2.4, "plat": 0.6, "val": 3})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 12.5, 55.5, 8.0, 9.6, R.LICHT, {"op": true, "e": 2.1, "plat": 0.4, "hoek": s * 8.0})
	_ogen(m)
	if open_ > 2.0: d.bol(44, 82.5 + open_ * 0.45, 11.0, 6.5, C["l"], {"e": 2.3, "plat": 0.1})
	d.bol(44, 75.5, 17.5, 11.0, C["l"], {"e": 2.5, "plat": 0.05, "val": 1})
	_neus(44, 70.6, 8.0, 5.0, Color("#4A3836"))
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 3.8, 72.4, 1.5, 1.2, Color("#2E2324"))
	_mond(m)

func voor(_m: Dictionary) -> void:
	_muts()
	if oor == "hang": _oren()
	d.dy = 0.0
	_hoorntje()

## De ijsmuts: een bol aardbeienijs die over een wafelrand zakt.
func _muts() -> void:
	var y := 38.5 + float({"schrik": -3.0, "sip": 0.5, "lacht": -1.5}.get(gevoel, 0.0))
	d.bol(44, y - 8, 23.0, 16.0, R.ROZE, {"e": 2.3, "rand": 0.25})
	d.hoeken([[20, y - 4], [32, y - 1.0], [44, y], [56, y - 1.0], [68, y - 4], [66.5, y + 6.5], [56, y + 9.0], [44, y + 10.0], [32, y + 9.0], [21.5, y + 6.5]], R.WAFEL, {"glad": 1, "rond": 3.0, "rand": 0.4, "val": 3})
	for i in 11:
		var x := 22.0 + i * 4.4
		var b := 5.0 * (1.0 - pow((x - 44) / 24.0, 2))
		d.lijn(x - 1.8, y + 1.2 + b * 0.6, x + 1.8, y + 4.8 + b * 0.8, R.WAFEL_D)
		d.lijn(x + 1.8, y + 1.2 + b * 0.6, x - 1.8, y + 4.8 + b * 0.8, R.WAFEL_D)
	for q: Array in [[23, 2.0, 3.6], [29.5, 5.0, 4.2], [36.5, 3.4, 3.8], [43.5, 6.6, 4.4], [51, 3.6, 3.8], [57.5, 5.6, 4.2], [64.5, 2.0, 3.6]]: d.bol(q[0], y - 3.4 + q[1] * 0.35, q[2], 3.2 + q[1] * 0.45, R.ROZE, {"e": 2.2, "val": 1, "plat": 0.4})
	d.bol(44, y - 8.0, 21.5, 7.5, R.ROZE, {"op": true, "plat": 0.8})
	for q: Array in [[30, -12, 40], [36, -18, -30], [53, -18, 30], [58, -11, -50], [45, -12, 70], [34, -6, -10], [63, -5, 20], [26, -6, 80], [51, -5, -40]]:
		var a := deg_to_rad(q[2])
		d.lijn(q[0] - cos(a) * 1.5, y + q[1] - sin(a) * 1.5, q[0] + cos(a) * 1.5, y + q[1] + sin(a) * 1.5, [R.STREEP, R.SCHORT, R.IJS[3]][int(q[0]) % 3], 2)
	# een toefje slagroom van wol
	d.bol(44, y - 22.5, 9.5, 4.8, R.SCHORT, {"e": 2.2, "rand": 0.25, "val": 2})
	d.bol(44.5, y - 26.5, 6.0, 4.0, R.SCHORT, {"e": 2.2, "rand": 0.25, "val": 1})
	d.bol(45.5, y - 29.8, 2.6, 2.8, R.SCHORT, {"rand": 0.2})

func _bolletje(x: float, y: float, r: float, kl: Color) -> void:
	d.bol(x, y, r, r * 0.95, kl, {"e": 2.1, "rand": 0.35, "val": 1})
	for i in 4: d.bol(x - r * 0.75 + i * r * 0.5, y + r * 0.66, r * 0.34, r * 0.32, kl, {"rand": 0.25})

## Het hoorntje in haar hoef, rechts onder in beeld.
func _hoorntje() -> void:
	var x := 77.0
	var y := 80.5 + float({"sip": 4.0, "lacht": 1.0, "schrik": -1.0}.get(gevoel, 0.0))
	d.hoeken([[x - 7.0, y - 1], [x + 7.0, y - 1], [x + 1.0, y + 18], [x - 1.0, y + 18]], R.WAFEL, {"rond": 2.0, "rand": 0.4})
	for i in 3:
		d.lijn(x - 5 + i * 3, y + 1, x - 1 + i * 2.4, y + 10, R.WAFEL_D)
		d.lijn(x + 5 - i * 3, y + 1, x + 1 - i * 2.4, y + 10, R.WAFEL_D)
	match gevoel:
		"schrik":
			_bolletje(x, y - 4.5, 7.6, R.IJS[0])
			_bolletje(x + 1.5, y - 27.0, 7.0, R.IJS[1])
		"sip":
			_bolletje(x - 1.0, y - 3.5, 7.8, R.IJS[0])
			for q: Array in [[-6.0, 6.0], [1.5, 9.0], [5.5, 4.0]]: d.hoeken([[x + q[0] - 1.6, y], [x + q[0] + 1.6, y], [x + q[0] + 1.3, y + q[1]], [x + q[0] - 1.3, y + q[1]]], R.IJS[0], {"rond": 1.5, "rand": 0.2})
			_bolletje(x + 2.5, y - 12.5, 6.4, R.IJS[1])
		"lacht":
			_bolletje(x, y - 4.5, 7.6, R.IJS[0]); _bolletje(x + 0.8, y - 15.0, 7.0, R.IJS[1]); _bolletje(x - 0.8, y - 24.6, 6.4, R.IJS[2])
		_:
			_bolletje(x, y - 4.5, 7.6, R.IJS[0]); _bolletje(x + 0.6, y - 15.0, 7.0, R.IJS[1])
	d.bol(x - 1, y + 15.5, 8.5, 6.0, R.HOEF, {"e": 2.4, "rand": 0.5})
	d.lijn(x - 2, y + 11, x - 2, y + 15, R.HOEF.lightened(0.2))

## Nadenken: de ijsschep tegen haar kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[18, 97], [22, 88], [26, 90], [23, 99]], R.ROZE_D, {"rond": 1.5, "rand": 0.4})
	d.bol(28, 82.5, 7.6, 6.8, R.METAAL, {"e": 2.1, "rand": 0.5, "val": 1})
	d.bol(28.5, 81.0, 5.2, 3.8, R.METAAL_D, {"plat": 0.4})
	d.bol(17, 97, 8.0, 6.0, R.HOEF, {"rand": 0.5})
