# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Geit, hoort bij geit.gd: een lang smal gezicht, oren recht opzij, een rechte en een scheve hoorn, een grijze vlek om een oog, een sikje.
## Haar kaak staat scheef en er steekt een paardenbloem uit haar mond, want ze kauwt altijd. Haar oogleden zijn nooit helemaal open: ze is nergens van onder de indruk.
const Geit := preload("res://kern/dieren/geit.gd")
const NEUS_R := Color("#D99E9A")

func maten() -> Dictionary:
	return {"oog": [13.5, 52.0, 5.0, 5.8], "mond": [77.0, 7.0], "hoed": [34.0, 17.0], "hals": [90.0, 15.0], "wang": [15.0, 64.0], "lip": 72.0, "trek": []}

func lijf() -> void:
	d.bol(44, 128, 30, 38, C["b"], {"e": 2.4})
	d.bol(44, 104, 13.5, 26, C["b"], {"e": 2.6})

func kop(m: Dictionary) -> void:
	_oren()
	_hoorns()
	d.bol(44, 48, 20.5, 18, C["b"], {"e": 2.4, "val": 2})
	d.hoeken([[24.5, 50], [63.5, 50], [60, 64], [57.5, 78], [52, 83], [36, 83], [30.5, 78], [28, 64]], C["b"], {"glad": 2, "rond": 6.0, "val": 3})
	d.bol(30.5, 50, 9.5, 11.5, Geit.VLEK, {"op": true, "hoek": 14.0})
	for q in [[-3, 0, -20.0], [2, -1, 14.0]]: d.bol(44 + q[0], 32 + q[1], 3.0, 5.5, C["b"], {"hoek": q[2], "rand": 0.25})      # een plukje tussen de hoorns
	_ogen(m)
	var zak := open_ if gevoel != "schrik" else 2.0 + mond * 2.4
	var scheef := _scheef()
	_sik(zak, scheef)
	d.bol(44 + scheef, 78.5 + zak * 0.9, 9.5, 6.5, C["l"], {"e": 2.3, "plat": 0.1, "rand": 0.3})
	d.bol(44, 72.5, 13.5, 8.2, C["l"], {"e": 2.4, "plat": 0.05})
	# haar neus: twee neusgaten en een Y
	d.hoeken([[37.5, 66.5], [50.5, 66.5], [47, 71], [44, 73], [41, 71]], NEUS_R, {"glad": 1, "op": true, "rond": 2.0, "plat": 0.3})
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 4.4, 68.3, 1.4, 1.1, NEUS_R.darkened(0.34))
	_mond(m)
	if gevoel in ["neutraal", "denkt", "boos", "sip"]: _bloem(m, scheef)

## Zoveel staat haar kaak scheef: alleen als ze niets zegt.
func _scheef() -> float: return 2.6 if mond == 0 and gevoel in ["neutraal", "denkt", "boos", "sip"] else 0.0

func _sik(zak: float, scheef: float) -> void:
	var k: Color = Geit.VLEK.lerp(C["d"], 0.4)
	var y := 82.0 + zak
	d.hoeken([[38.5 + scheef, y - 2], [49.5 + scheef, y - 2], [49 + scheef, y + 5], [45.5 + scheef, y + 13], [41.5 + scheef, y + 10], [38.5 + scheef, y + 4]], k, {"glad": 1, "rand": 0.45, "rond": 3.0})
	d.lijn(44 + scheef, y + 4, 45 + scheef, y + 10, k.darkened(0.16))

func _bloem(m: Dictionary, scheef: float) -> void:
	var y: float = m["mond"][0] + 1.0 + open_ * 0.3
	var op := 0.0 if mond == 0 else -3.0
	d.lijn(50 + scheef * 0.4, y, 60, y + 3 + op, Geit.STEEL.darkened(0.12), 2, false)
	d.lijn(60, y + 3 + op, 67, y + 1 + op, Geit.STEEL.darkened(0.12), 2, false)
	d.bol(69.5, y + 1 + op, 5.2, 5.0, Geit.BLOEM, {"e": 1.8, "rand": 0.35})
	for q in [[-1.5, -1.0], [1.5, 0.5], [-0.5, 2.0]]: d.px(int(69.5 + q[0]), int(y + 1 + op + q[1] + d.dy), Geit.BLOEM.darkened(0.18))

## Recht opzij; blij wijzen ze omhoog, sip hangen ze.
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [28.6, 37.0, -26.0], "hang": [27.0, 55.0, 42.0], "plat": [28.6, 47.0, 16.0]}.get(st, [29.0, 43.5, -4.0])      # [opzij, rij, hoek]
		var k: Color = Geit.VLEK if s < 0 else C["b"]
		d.bol(44 + s * q[0], q[1], 13.6, 6.6, k, {"e": 2.0, "hoek": s * q[2], "rand": 0.4})
		d.bol(44 + s * (q[0] + 1.0), q[1] + 0.6, 9.4, 3.6, C["e"], {"e": 2.0, "hoek": s * q[2], "op": true, "plat": 0.4})

func _hoorns() -> void:
	_hoorn([[54, 36, 4.6], [56, 24, 3.9], [58.5, 13, 2.6], [60, 6, 1.2]])
	_hoorn([[34, 36, 4.6], [31, 26, 4.0], [22, 22.5, 3.2], [17, 16, 2.2], [16, 11, 1.1]])

func _hoorn(l: Array) -> void:
	var li: Array = []
	var re: Array = []
	var n := l.size() - 1
	var as_: Array[Vector3] = []
	for i in n * 5 + 1:
		var a := mini(i / 5, n - 1)
		var w: Array = []
		for k in [maxi(a - 1, 0), a, a + 1, mini(a + 2, n)]: w.append(Vector3(l[k][0], l[k][1], l[k][2]))
		as_.append((w[1] as Vector3).cubic_interpolate(w[2], w[0], w[3], i / 5.0 - a))
	for i in as_.size():
		var r := as_[mini(i + 1, as_.size() - 1)] - as_[maxi(i - 1, 0)]
		var q := Vector2(-r.y, r.x).normalized() * as_[i].z
		li.append([as_[i].x + q.x, as_[i].y + q.y])
		re.push_front([as_[i].x - q.x, as_[i].y - q.y])
	d.hoeken(li + re, Geit.HOORN, {"rond": 2.6, "rand": 0.4})
	for i in range(2, as_.size() - 2, 3): d.lijn(li[i][0], li[i][1], re[as_.size() - 1 - i][0], re[as_.size() - 1 - i][1], Geit.HOORN_D)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel == "neutraal" and not dicht: _ooglid(x, y, rx, ry, s, -ry * 0.34, 0.5, (Geit.VLEK if s < 0 else C["b"] as Color).darkened(0.16))

func _mond_zelf(m: Dictionary, laag: float) -> void:
	if _scheef() == 0.0 or gevoel in ["sip"]: return super(m, laag)
	var k := _mondkleur()
	for x in [43.2, 44.2]: d.lijn(x, m["lip"], x, m["mond"][0] - 1, k)
	d.lijn(37, m["mond"][0] - 1, 44, m["mond"][0], k)
	d.lijn(44, m["mond"][0], 51, m["mond"][0] + 1.6, k)
	d.lijn(51, m["mond"][0] + 1.6, 53, m["mond"][0], k)

## Nadenken: een hoef tegen haar kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[31, 90], [21, 88], [15, 97], [28, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(28, 85, 7.0, 6.4, Geit.HOEF, {"e": 2.6, "rand": 0.5, "val": 1})
	d.lijn(28, 79, 28, 86, Geit.HOEF.darkened(0.3))
