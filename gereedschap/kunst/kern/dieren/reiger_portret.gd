# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van de reiger, hoort bij reiger.gd: een smalle witte kop op een hals met een bocht erin, twee zwarte banden die in een lange pluim uitlopen, een lange gele snavel, en een grijsblauwe jas met een witte bef.
## Zijn oogleden hangen altijd: nergens van onder de indruk. Schrikt hij, dan zie je voor het eerst zijn hele oog.
const R := preload("res://kern/dieren/reiger.gd")
const IRIS := Color("#F7D774")

func maten() -> Dictionary:
	return {"oog": [11.2, 46.0, 5.2, 5.2], "mond": [55.0, 7.0], "hoed": [31.0, 18.0], "hals": [84.0, 13.0], "wang": [15.5, 56.0], "trek": []}

# ------------------------------------------------------------------------------ de jas, de hals en de bef

func lijf() -> void:
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 32, 112, 11, 22, R.LEI, {"rand": 0.4, "hoek": s * -14.0})
	d.bol(44, 124, 34, 36, C["b"], {"e": 2.4})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 27, 112, 12, 21, C["d"], {"rand": 0.5, "hoek": s * -12.0, "e": 2.3})
		d.bol(44 + s * 24.5, 96, 6.5, 4.5, R.LEI_L, {"op": true, "hoek": s * 24.0})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35) if STAND.has(gevoel) else 0.0
	for i in 7:                                  # de bef: lange spitse veren
		var u := (i - 3) / 3.0
		d.bol(45.5 + u * 13.0, 93.5 - absf(u) * 3.0, 3.1, 9.0 - absf(u) * 1.6, C["l"], {"hoek": u * -18.0, "rand": 0.35, "e": 1.7})
	d.hoeken([[34.5, 56], [53.5, 56], [54, 70], [58.5, 80], [59, 90], [45, 92], [33, 90], [34, 80], [35.5, 70]], C["l"], {"glad": 1, "rond": 5.0})
	for q: Array in [[41, 71], [46, 73], [43, 77], [48, 79], [45, 83], [50, 85]]: d.lijn(q[0], q[1], q[0] + 0.6, q[1] + 2, R.ZWART)

# ------------------------------------------------------------------------------ de kop

## Een lange dunne veer: een boog van a naar b.
func _veer(a: Vector2, k1: Vector2, k2: Vector2, b: Vector2, breed: float, kleur: Color) -> void:
	var een: Array = []
	var twee: Array = []
	for i in 13:
		var t := i / 12.0
		var q := a.bezier_interpolate(k1, k2, b, t)
		var n := (a.bezier_interpolate(k1, k2, b, minf(t + 0.03, 1.0)) - a.bezier_interpolate(k1, k2, b, maxf(t - 0.03, 0.0))).normalized().orthogonal()
		var w: float = breed * lerpf(1.0, 0.22, t * t)
		een.append([q.x + n.x * w, q.y + n.y * w])
		twee.push_front([q.x - n.x * w, q.y - n.y * w])
	d.hoeken(een + twee, kleur, {"rond": 2.0, "rand": 0.3})

func _pluim() -> void:
	var v: Array = {"perk": [Vector2(63, 6), Vector2(75, 12), Vector2(79, 2), Vector2(83, 22)], "hang": [Vector2(66, 32), Vector2(75, 46), Vector2(76, 62), Vector2(68, 64)],
		"plat": [Vector2(68, 30), Vector2(82, 36), Vector2(86, 46), Vector2(80, 54)], "scheef": [Vector2(62, 10), Vector2(74, 20), Vector2(82, 20), Vector2(84, 34)]}.get(oor, [Vector2(64, 18), Vector2(78, 28), Vector2(84, 34), Vector2(82, 46)])
	_veer(Vector2(50, 34), v[0], v[1], v[2], 3.3, R.ZWART)
	_veer(Vector2(50, 36), v[0] + Vector2(-1, 6), v[1] + Vector2(-3, 8), v[3], 3.0, R.ZWART)

func kop(m: Dictionary) -> void:
	_pluim()
	d.bol(44, 45, 20.0, 18.5, C["l"], {"e": 2.25, "val": 3})
	d.bol(44, 53, 18.0, 12.0, C["l"], {"e": 2.2, "plat": 0.5})
	for s: float in [-1.0, 1.0]:                 # twee zwarte banden, van boven zijn ogen naar achteren; ertussen blijft zijn kruin wit
		d.hoeken([[44 + s * 5, 27], [44 + s * 6.5, 33], [44 + s * 8, 38.5], [44 + s * 14, 39.5], [44 + s * 20.5, 45], [44 + s * 22, 36], [44 + s * 15, 27], [44 + s * 9, 24]], R.ZWART, {"op": true, "glad": 1})
	_snavelhoeken(m)
	_ogen(m)
	_mond(m)

## Zijn eigen ogen: geel, met een grote donkere pupil, en een zwaar bovenste ooglid.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht and gevoel != "lacht":
		d.stip(x, y, rx + 0.4, ry + 0.2, R.LID)
		return d.boog(x, y + 2, rx * 1.10, -2.4, OOG, 2)
	if gevoel in ["lacht", "schrik"]: return super(x, y, rx - 0.4, ry - 0.2, s)
	var px_: float = {"denkt": 1.6}.get(gevoel, 0.0)
	var py_: float = {"denkt": -1.8, "sip": 0.8}.get(gevoel, 0.3)
	d.stip(x, y, rx + 0.6, ry + 0.5, OOG)
	d.stip(x, y, rx - 0.5, ry - 0.5, IRIS)
	d.stip(x + px_, y + py_, 3.6 if gevoel != "blij" else 4.2, 4.0 if gevoel != "blij" else 4.4, OOG)
	d.stip(x + px_ + 1.5, y + py_ - 1.2, 1.5, 1.5, GLANS)
	match gevoel:
		"sip": _ooglid(x, y, rx + 0.8, ry + 1.1, s, -ry * 0.20, 2.6, R.LID)
		"boos": _ooglid(x, y, rx + 0.8, ry + 1.1, s, -ry * 0.22, -2.4, R.LID)
		"denkt": _ooglid(x, y, rx + 0.8, ry + 1.1, s, -ry * (0.95 if s > 0.0 else 0.40), 0.0, R.LID)
		"blij":
			_ooglid(x, y, rx + 0.8, ry + 1.1, s, -ry * 0.62, 0.4, R.LID)
			d.boog(x, y + ry + 0.8, rx * 1.1, 1.6, C["l"], 1)
		_: _ooglid(x, y, rx + 0.8, ry + 1.1, s, -ry * 0.24, -0.3, R.LID)

## Wenkbrauwen heeft hij niet: dat doen zijn oogleden.
func _wenkbrauwen(_q: Array) -> void: pass

## Zijn mondhoeken, naast zijn snavel: meestal een beetje omlaag.
func _snavelhoeken(m: Dictionary) -> void:
	if open_ > 1.0 or gevoel == "schrik": return
	var y: float = m["mond"][0]
	var h: float = {"blij": -2.6, "sip": 2.8, "boos": 2.0, "denkt": 0.2}.get(gevoel, 1.0)
	for s: float in [-1.0, 1.0]: d.lijn(44 + s * 7.6, y + 2.0, 44 + s * 11.6, y + 2.0 + h, R.GEEL_D.darkened(0.45))

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var e: Color = C["e"]
	var zak := open_ * 1.3
	if gevoel == "schrik": zak = 4.0 + mond * 3.0
	if zak > 1.0:                                # de onderkant gaat omlaag, en je ziet zijn keel
		d.hoeken([[36.0, y], [52.0, y], [50.2, y + 12 + zak], [45.0, y + 25 + zak], [43.0, y + 25 + zak], [37.8, y + 12 + zak]], R.GEEL_D, {"glad": 1, "rond": 2.0, "val": 1})
		d.hoeken([[38.0, y], [50.0, y], [48.4, y + 10 + zak], [44, y + 20 + zak], [39.6, y + 10 + zak]], MOND_D, {"glad": 1, "rond": 2.0})
		if zak > 6.0: d.hoeken([[41.6, y + 10], [46.4, y + 10], [45.2, y + 13 + zak], [42.8, y + 13 + zak]], TONG, {"glad": 1, "rond": 1.5})
	var kort := minf(zak * 1.35, 12.0)
	d.hoeken([[44, y - 9], [49.4, y - 5], [51.6, y + 0.5], [48.4, y + 14 - kort], [44.8, y + 30 - kort], [43.2, y + 30 - kort], [39.6, y + 14 - kort], [36.4, y + 0.5], [38.6, y - 5]], e, {"glad": 1, "rond": 3.0, "val": 1})
	d.lijn(45, y - 5, 46, y + 10 - kort, e.lightened(0.38))
	for s: float in [-1.0, 1.0]: d.lijn(43.5 + s * 3.2, y - 1, 43.5 + s * 3.0, y + 2, e.darkened(0.42))

## Nadenken: de punt van zijn vleugel tegen zijn hals.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[55, 88], [60, 78], [67, 76], [80, 97], [58, 97]], C["d"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(59 + i * 4, 84 + i * 1.5, 63 + i * 4, 92 + i * 1.5, R.LEI, 1)
