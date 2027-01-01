# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Eekhoorn, hoort bij eekhoorn.gd: bolle wangen (daar zit vast ook iets in), pluimpjes aan zijn oren, de bretels van zijn tuinbroek, en achter hem de grootste staart van iedereen.
## Zijn staart doet mee: bij schrik staat hij wijd uit, is hij sip dan zakt hij in.
const E := preload("res://kern/dieren/eekhoorn.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 54.5, 5.1, 6.1], "mond": [71.0, 7.0], "hoed": [39.0, 21.0], "hals": [85.0, 16.0], "wang": [20.5, 64.5], "lip": 67.0, "trek": ["blos", "tand"]}

func lijf() -> void:
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	_staart()
	d.dy = 0.0
	d.bol(44, 117, 29, 42, C["b"], {"e": 2.4, "rand": 0.3})
	d.bol(44, 110, 15, 34, C["l"], {"e": 2.4, "plat": 0.3, "op": true})
	# zijn tuinbroek: twee bretels, en uit de zak op zijn borst steekt een eikel
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 19, 78], [44 + s * 25, 82], [44 + s * 19, 99], [44 + s * 12, 99]], E.BROEK_D, {"op": true, "rond": 1.5, "rand": 0.3})
	d.bol(51, 86.5, 5.4, 6.5, E.EIKEL, {"e": 2.2, "rand": 0.4})
	d.bol(51, 82.2, 6.4, 2.7, E.DOP, {"e": 2.3, "rand": 0.4, "val": 1})
	d.hoeken([[27, 89.5], [61, 89.5], [64, 99], [24, 99]], E.BROEK, {"rand": 0.5, "rond": 2.5, "val": 1})
	d.hoeken([[36, 92.0], [56, 92.0], [56, 99], [36, 99]], E.ZAK, {"rond": 1.5, "rand": 0.3})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 13.0, 92.5, 2.0, 2.0, E.STIK)
	for i in 5: d.px(38 + i * 4, 94, E.STIK)

## Een pluim langs een bocht: [x, y, halve breedte] per punt, met plukjes aan de randen die naar de punt wijzen.
func _pluim(weg: Array, kleur: Color, smal: float, plukjes: bool, o := {}) -> void:
	var een: Array = []
	var twee: Array = []
	var n := weg.size() - 1
	var stappen := 22
	for i in stappen + 1:
		var t := float(i) / stappen * n
		var a := mini(int(t), n - 1)
		var f := t - a
		var q := []
		for k in [maxi(a - 1, 0), a, a + 1, mini(a + 2, n)]: q.append(Vector2(weg[k][0], weg[k][1]))
		var m: Vector2 = (q[1] as Vector2).cubic_interpolate(q[2], q[0], q[3], f)
		var langs: Vector2 = ((q[1] as Vector2).cubic_interpolate(q[2], q[0], q[3], minf(f + 0.08, 1.0)) - (q[1] as Vector2).cubic_interpolate(q[2], q[0], q[3], maxf(f - 0.08, 0.0))).normalized()
		var w: float = lerpf(weg[a][2], weg[a + 1][2], f) * smal
		var dw := langs.orthogonal()
		var uit := 1.0 if not plukjes else (1.16 if i % 3 == 1 else 0.94)
		var mee := langs * (4.0 if plukjes and i % 3 == 1 else 0.0)
		var l := m + dw * w * uit + mee
		var r := m - dw * w * uit + mee
		een.append([l.x, l.y])
		twee.push_front([r.x, r.y])
	d.hoeken(een + twee, kleur, {"rond": 6.0}.merged(o, true))

func _staart() -> void:
	var weg: Array = {
		"sip": [[30, 104, 8], [18, 94, 10], [13, 80, 11], [14, 66, 10], [11, 54, 7.5], [4, 51, 3]],
		"schrik": [[30, 104, 9], [17, 84, 14], [15, 60, 15], [17, 36, 15.5], [20, 17, 12], [20, 2, 3]],
	}.get(gevoel, [[30, 104, 8], [18, 86, 11.5], [15, 64, 12.5], [18, 42, 12.5], [25, 24, 11], [22, 11.5, 8.5], [12, 8, 5.5], [5, 13, 2.5]])
	if gevoel in ["blij", "lacht"]: weg = [[30, 104, 8], [18, 86, 11.5], [15, 64, 12.5], [18, 42, 12.5], [26, 23, 11], [25, 10.5, 8.5], [15, 5.5, 5.5], [7, 9, 2.5]]
	_pluim(weg, E.LICHT, 1.0, true, {"rand": 0.3})
	_pluim(weg, C["b"], 0.50, false, {"op": true})

func kop(m: Dictionary) -> void:
	_oren()
	for s: float in [-1.0, 1.0]:                                                            # bolle wangen, met een plukje
		d.hoeken([[44 + s * 16, 54], [44 + s * 26, 58], [44 + s * 30, 66], [44 + s * 27, 70], [44 + s * 27.5, 75], [44 + s * 19, 80], [44 + s * 8, 81]], C["l"], {"glad": 1, "val": 3, "rond": 3.5})
	d.bol(44, 55, 24.5, 21.5, C["b"], {"e": 2.35, "val": 3})
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 1, 64.5], [44 + s * 10, 65], [44 + s * 20, 63], [44 + s * 30, 57], [44 + s * 30, 72], [44 + s * 17, 82], [44, 82]], C["l"], {"op": true, "glad": 1})
	for q: Array in [[-3.5, 34.5, -26.0], [0.5, 32.5, -4.0], [4.0, 34.5, 20.0]]: d.bol(44 + q[0], q[1] - (1.5 if oor == "perk" else 0.0), 2.5, 5.0, C["d"], {"hoek": q[2], "rand": 0.3})
	_ogen(m)
	_snuit(44, 70, 11.5, 8.5, C["l"])
	_neus(44, 65.0, 4.2, 3.0, Color("#6E3A36"))
	_mond(m)
	for s: float in [-1.0, 1.0]: for i in 2: d.px(int(43.5 + s * (8.0 + i * 2.5)), int(70.0 + i + d.dy), C["d"])

## Spits, met een roze hart, en een donkere pluim die nog een stuk verder gaat.
const OREN := {"rust": [18.0, 38.0, 13.0], "perk": [17.0, 37.0, 5.0], "hang": [22.0, 44.0, 72.0], "plat": [21.0, 41.0, 46.0], "scheef": [18.0, 38.0, 13.0]}
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = OREN[oor]
		if oor == "scheef" and s > 0.0: q = [20.0, 40.0, 38.0]
		var w := Vector2(s * sin(deg_to_rad(q[2])), -cos(deg_to_rad(q[2])))
		var dw := Vector2(-w.y, w.x)
		var v := Vector2(44 + s * q[0], q[1])
		var p := func(l: float, b: float) -> Array: return [(v + w * l + dw * b).x, (v + w * l + dw * b).y]
		for i in 3: d.hoeken([p.call(13.0, -3.4 + i * 1.5), p.call(13.0, 0.4 + i * 1.5), p.call(28.0 - absf(i - 1) * 5.0, (i - 1) * 4.6)], E.PLUIM, {"rond": 1.5, "rand": 0.3})
		d.hoeken([p.call(-6.0, -8.5), p.call(7.0, -7.6), p.call(18.0, -1.4), p.call(18.0, 1.4), p.call(7.0, 7.6), p.call(-6.0, 8.5)], C["b"], {"glad": 1, "rond": 3.0, "rand": 0.3})
		d.hoeken([p.call(-4.0, -4.6), p.call(6.0, -4.2), p.call(13.5, 0.0), p.call(6.0, 4.2), p.call(-4.0, 4.6)], C["e"], {"glad": 1, "op": true, "rond": 2.5, "plat": 0.3})

## Zijn ogen zijn bijna zwart: het gewone bruin valt weg tegen zijn vacht.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#33211F"))
