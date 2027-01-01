# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Hert, hoort bij hert.gd: een smal gezicht met lange wimpers en blosjes, oren opzij als grote bladeren, een lange hals, en zijn gewei vol dingen: een vogelhuisje, een sjaal en een sleutel.
## Alles in zijn gewei beweegt mee: bij schrik vliegt het op, is hij sip dan hangt het stil.
const H := preload("res://kern/dieren/hert.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 60.5, 4.9, 6.3], "mond": [79.0, 5.5], "hoed": [46.0, 18.0], "hals": [90.0, 12.0], "wang": [16.5, 70.0], "lip": 75.0, "trek": ["blos", "wimper"]}

func lijf() -> void:
	d.bol(44, 128, 31, 37, C["b"], {"e": 2.4})
	d.hoeken([[32, 74], [56, 74], [57, 86], [62, 99], [26, 99], [31, 86]], C["b"], {"glad": 1, "rond": 5.0})
	d.hoeken([[38, 76], [50, 76], [51, 88], [54, 99], [34, 99], [37, 88]], C["l"], {"glad": 1, "rond": 3.0, "plat": 0.2, "op": true})

## Een strook langs een paar punten [x, y, halve breedte].
func _strook(weg: Array, kleur: Color, o := {}) -> void:
	var een: Array = []
	var twee: Array = []
	var n := weg.size() - 1
	var stappen := n * 5
	for i in stappen + 1:
		var t := float(i) / stappen * n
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

func kop(m: Dictionary) -> void:
	if oor != "hang": _oren()
	_gewei()
	d.bol(44, 60, 20.5, 19.5, C["b"], {"e": 2.3, "val": 3})
	d.bol(44, 73, 13.5, 12.0, C["b"], {"e": 2.3, "plat": 0.5, "val": 4})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 1, 74], [44 + s * 8, 71.5], [44 + s * 14, 73], [44 + s * 13, 81], [44 + s * 7, 87], [44, 87]], C["l"], {"op": true, "glad": 1})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 11.5, 50.5 - (2.0 if gevoel in ["schrik", "blij", "lacht"] else 0.0), 4.4, 2.6, C["l"], {"op": true, "hoek": s * (14.0 if gevoel != "sip" else 30.0), "plat": 0.4})      # lichte vlekjes waar zijn wenkbrauwen zitten
	for q: Array in [[-2.5, 42.5, -22.0], [1.5, 41.0, 8.0]]: d.bol(44 + q[0], q[1], 2.4, 4.8, C["d"], {"hoek": q[2], "rand": 0.3})
	_ogen(m)
	_snuit(44, 78.5, 10.0, 7.5, C["l"])
	_neus(44, 73.0, 5.6, 3.7, Color("#4A3532"))
	_mond(m)

func voor(_m: Dictionary) -> void:
	if oor == "hang": _oren()
	_spullen()

func _wenkbrauwen(q: Array) -> void:
	if gevoel in ["sip", "schrik"]: return                     # dat doen zijn lichte vlekjes
	super(q)

## Oren als grote bladeren.
const OREN := {"rust": [18.0, 53.0, 84.0], "perk": [17.0, 49.0, 66.0], "hang": [18.0, 59.0, 122.0], "plat": [18.0, 54.0, 100.0], "scheef": [18.0, 53.0, 84.0]}
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = OREN[oor]
		if oor == "scheef" and s > 0.0: q = [17.0, 49.0, 64.0]
		var w := Vector2(s * sin(deg_to_rad(q[2])), -cos(deg_to_rad(q[2])))
		var dw := Vector2(-w.y, w.x)
		var v := Vector2(44 + s * q[0], q[1])
		var p := func(l: float, b: float) -> Array: return [(v + w * l + dw * b).x, (v + w * l + dw * b).y]
		d.hoeken([p.call(-4.0, -4.0), p.call(6.0, -8.2), p.call(15.0, -7.4), p.call(25.5, 0.0), p.call(15.0, 7.4), p.call(6.0, 8.2), p.call(-4.0, 4.0)], C["b"], {"glad": 2, "rond": 3.0, "rand": 0.3, "val": 1})
		d.hoeken([p.call(0.0, -2.4), p.call(7.0, -4.8), p.call(14.0, -4.2), p.call(21.0, 0.0), p.call(14.0, 4.2), p.call(7.0, 4.8), p.call(0.0, 2.4)], C["e"], {"glad": 2, "op": true, "rond": 2.5, "plat": 0.3})

## Zijn gewei als takken, met lichte punten en een paar blaadjes.
const TAKKEN := [
	[[7.0, 46, 2.9], [13.5, 36, 2.6], [20.0, 25, 2.3], [22.5, 9, 1.3]],
	[[10.0, 41, 2.2], [5.5, 33, 1.9], [5.0, 24, 1.1]],
	[[16.5, 31, 2.1], [11.5, 20, 1.8], [12.0, 9, 1.1]],
	[[19.0, 27, 2.1], [27.5, 21, 1.9], [34.5, 12, 1.2]],
]
func _gewei() -> void:
	for s: float in [-1.0, 1.0]:
		for i in [1, 2, 3, 0]:
			var weg: Array = TAKKEN[i].map(func(q: Array) -> Array: return [44 + s * q[0], q[1], q[2]])
			_strook(weg, H.TAK)
			var q: Array = weg[-1]
			var r: Array = weg[-2]
			_strook([[lerpf(q[0], r[0], 0.34), lerpf(q[1], r[1], 0.34), 1.7], [q[0], q[1], 1.2]], H.TAK_L, {"rand": 0.0})
	for q: Array in [[20.5, 7.5, -38.0], [62.5, 27.0, 62.0], [67.5, 7.0, 32.0], [32.5, 7.5, 28.0]]:
		d.bol(q[0], q[1], 2.6, 5.0, H.BLAD if q[2] > 0.0 else H.BLAD_D, {"hoek": q[2], "e": 1.7, "rand": 0.3})

var hangt := ["huisje", "sjaal", "sleutel"]      ## hert@kaal_portret.gd maakt deze lijst leeg

## Wat erin hangt: links het vogelhuisje, rechts de sjaal en de sleutel.
func _spullen() -> void:
	var op: float = {"schrik": -5.0, "blij": -1.0, "lacht": -2.0}.get(gevoel, 0.0)
	var zw: float = {"schrik": 3.0, "blij": -1.5, "lacht": 2.0, "denkt": 1.5}.get(gevoel, 0.0)
	if "huisje" in hangt: _huisje(op, zw)
	if "sjaal" in hangt: _sjaal(op, zw)
	if "sleutel" in hangt: _sleutel(op, zw)

func _huisje(op: float, zw: float) -> void:
	var x := 12.5 - zw
	var y := 31.0 + op
	d.lijn(13.5, 18.0, x + 0.5, y - 10, H.TOUW, 1, false)
	d.hoeken([[x - 7, y - 4], [x, y - 10], [x + 7, y - 4], [x + 7, y + 9], [x - 7, y + 9]], H.HOUT, {"rond": 2.0, "rand": 0.3})
	d.hoeken([[x - 11, y - 1.5], [x, y - 12.5], [x + 11, y - 1.5], [x + 8.5, y + 1.0], [x, y - 7.5], [x - 8.5, y + 1.0]], H.DAK, {"rond": 2.0, "rand": 0.4, "val": 2})
	d.stip(x, y + 2.0, 2.8, 2.8, H.GAT)
	d.lijn(x - 0.5, y + 6.5, x + 0.5, y + 6.5, H.HOUT_D.darkened(0.2), 2)
	d.hoeken([[x - 8.5, y + 8.5], [x + 8.5, y + 8.5], [x + 8.5, y + 11], [x - 8.5, y + 11]], H.HOUT_D, {"rond": 1.0, "rand": 0.4})

## Twee slippen over een tak.
func _sjaal(op: float, zw: float) -> void:
	for i in 2:
		var xx: float = [71.0, 66.0][i]
		var l: float = [18.0, 24.0][i] + op
		var weg := [[xx - 0.5, 23.0, 3.4], [xx, 26.0, 3.7], [xx + zw * 0.5 + (1.0 if i == 0 else -1.0), 24 + l * 0.6, 4.0], [xx + zw + (1.5 if i == 0 else -1.5), 24 + l, 4.4]]
		_strook(weg, H.SJAAL, {"val": 1})
		for k: float in [0.52, 0.84]:
			var c := Vector2(lerpf(xx, weg[3][0], k), 24 + l * k)
			d.hoeken([[c.x - 5.5, c.y - 2.0], [c.x + 5.5, c.y - 2.0], [c.x + 5.5, c.y + 1.6], [c.x - 5.5, c.y + 1.6]], H.SJAAL_L, {"op": true, "rond": 1.0})
		for f in 4: d.lijn(weg[3][0] - 3.5 + f * 2.4, 24 + l, weg[3][0] - 3.5 + f * 2.4, 27 + l, H.SJAAL.darkened(0.12), 1, false)

func _sleutel(op: float, zw: float) -> void:
	var kx := 79.0 + zw
	var ky := 22.0 + op
	d.lijn(77.5, 13.5, kx, ky - 4, H.TOUW, 1, false)
	d.bol(kx, ky, 4.6, 4.6, H.GOUD, {"e": 2.0, "rand": 0.5})
	d.stip(kx, ky, 2.0, 2.0, H.TAK.darkened(0.35))
	d.hoeken([[kx - 1.5, ky + 4], [kx + 1.5, ky + 4], [kx + 1.5, ky + 18], [kx - 1.5, ky + 18]], H.GOUD, {"rond": 1.0, "rand": 0.4})
	for q: Array in [[12.0, 5.0], [16.0, 6.0]]: d.hoeken([[kx + 1, ky + q[0]], [kx + q[1], ky + q[0]], [kx + q[1], ky + q[0] + 2.4], [kx + 1, ky + q[0] + 2.4]], H.GOUD_D, {"rond": 1.0, "rand": 0.3})

## Nadenken: een hoefje tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[57, 88], [64, 85], [76, 99], [62, 99]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.hoeken([[51, 82], [59, 79], [65, 86], [57, 90]], H.HOEF, {"rand": 0.5, "rond": 2.5, "glad": 1, "val": 1})
