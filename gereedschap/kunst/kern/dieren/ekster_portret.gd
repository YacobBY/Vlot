# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Haak, hoort bij ekster.gd: een zwarte kop die altijd scheef staat, grote witte ogen (het ene half dicht, boven het andere een opgetrokken wenkbrauw), een spitse grijze snavel, witte schouders, en
## achter hem zijn lange glansstaart. Ook de grondvorm van raaf_portret.gd, meeuw_portret.gd en papegaai_portret.gd: `_r` zet een punt scheef, `_kijker` is een oog op een donkere of lichte kop, `_dolk` een snavel van voren.
const E := preload("res://kern/dieren/ekster.gd")
const LIJN := Color("#A9B6D2")

var scheef := 0.0                            ## hoeveel graden zijn kop scheef staat, rechtsom
var as_ := Vector2(44, 68)

func maten() -> Dictionary:
	return {"oog": [12.0, 50.0, 6.8, 7.0], "mond": [62.0, 7.0], "hoed": [33.0, 20.0], "hals": [84.0, 16.0], "wang": [18.0, 60.0], "trek": []}

func _r(x: float, y: float) -> Vector2: return as_ + (Vector2(x, y) - as_).rotated(deg_to_rad(scheef))
func _rs(punten: Array) -> Array: return punten.map(func(q: Array) -> Array: return [_r(q[0], q[1]).x, _r(q[0], q[1]).y])

## Een lange veer: een boog van a naar b, smal aan de punt.
func _veer(a: Vector2, k1: Vector2, k2: Vector2, b: Vector2, breed: float, kleur: Color, punt := 0.25, o := {}) -> void:
	var een: Array = []
	var twee: Array = []
	for i in 13:
		var t := i / 12.0
		var q := a.bezier_interpolate(k1, k2, b, t)
		var n := (a.bezier_interpolate(k1, k2, b, minf(t + 0.03, 1.0)) - a.bezier_interpolate(k1, k2, b, maxf(t - 0.03, 0.0))).normalized().orthogonal()
		var w: float = breed * lerpf(1.0, punt, t * t * t)
		een.append([q.x + n.x * w, q.y + n.y * w])
		twee.push_front([q.x - n.x * w, q.y - n.y * w])
	d.hoeken(een + twee, kleur, {"rond": 2.6, "rand": 0.4}.merged(o, true))

# ------------------------------------------------------------------------------ lijf

## Zijn nek loopt door in zijn schouders: halve breedte onder zijn kop, in het midden en onderaan. Hij gaat een klein stukje met de kop mee.
func _nek(a: float, b: float, c: float, kleur: Color) -> void:
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35) if STAND.has(gevoel) else 0.0
	d.hoeken([[44 - a, 64], [44 + a, 64], [44 + a + 0.5, 76], [44 + b, 86], [44 + c, 99], [44 + c, 108], [44 - c, 108], [44 - c, 99], [44 - b, 86], [44 - a - 0.5, 76]], kleur, {"glad": 2, "rond": 5.0, "plat": 0.15})
	d.dy = 0.0

func lijf() -> void:
	var op: float = {"sip": 14.0, "schrik": -6.0, "blij": -4.0, "lacht": -4.0}.get(gevoel, 0.0)
	# zijn staart, achter hem omhoog
	_veer(Vector2(30, 98), Vector2(20, 80), Vector2(9, 52 + op), Vector2(3, 26 + op), 5.0, E.GLANS_P)
	_veer(Vector2(32, 99), Vector2(23, 82), Vector2(14, 58 + op), Vector2(9, 36 + op), 4.8, E.GLANS_B)
	_veer(Vector2(34, 100), Vector2(27, 86), Vector2(20, 68 + op), Vector2(16, 52 + op), 4.4, E.GLANS_G)
	d.bol(44, 120, 30, 36, E.ZWART, {"e": 2.4})
	_nek(12.5, 16.0, 29.0, E.ZWART)
	d.bol(44, 116, 16, 23, C["l"], {"op": true, "e": 2.2})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 29, 110, 11.0, 21, E.GLANS_B, {"rand": 0.5, "hoek": s * -14.0})
		d.bol(44 + s * 23.5, 98, 6.0, 11.0, C["l"], {"rand": 0.3, "hoek": s * -24.0, "e": 2.2})

# ------------------------------------------------------------------------------ de kop

func kop(m: Dictionary) -> void:
	scheef = {"neutraal": 8.0, "blij": 7.0, "lacht": 10.0, "sip": 5.0, "denkt": -11.0, "boos": 6.0, "schrik": 2.0}.get(gevoel, 8.0)
	var h := {"hoek": scheef}
	var q := _r(44, 50)
	if oor == "perk" and gevoel == "schrik":                      # zijn veren overeind
		for i in 5:
			var u := (i - 2) * 9.0
			var w := _r(44 + u, 30 + absf(i - 2) * 1.6)
			d.bol(w.x, w.y, 3.0, 7.0, E.ZWART, {"hoek": scheef + u * 1.1, "rand": 0.4, "e": 1.8})
	d.bol(q.x, q.y, 24.0, 21.5, E.ZWART, h.merged({"e": 2.25, "val": 4}))
	q = _r(44, 58)
	d.bol(q.x, q.y, 22.0, 13.5, E.ZWART, h.merged({"e": 2.2, "plat": 0.4}))
	q = _r(42, 33)
	d.bol(q.x, q.y, 14.0, 3.6, E.GLANS_Z, h.merged({"op": true, "e": 2.0}))
	q = _r(50, 37)
	d.bol(q.x, q.y, 8.0, 1.6, E.GLANS_Z, h.merged({"op": true, "e": 2.0}))
	_ogen(m)
	_mond(m)

func _ogen(m: Dictionary) -> void:
	var q: Array = m["oog"]
	if gevoel in ["blij", "lacht"]: _blossen(m, Color("#8C5A72"))
	for s: float in [-1.0, 1.0]:
		var w := _r(44 + s * float(q[0]), q[1])
		_oog(w.x, w.y, q[2], q[3], s)
	_wenkbrauwen(q)

func _blossen(m: Dictionary, kleur: Color) -> void:
	for s: float in [-1.0, 1.0]:
		var w := _r(44 + s * float(m["wang"][0]), m["wang"][1])
		d.stip(w.x, w.y, 3.6, 2.0, kleur)

## Kleuren van een oog op deze kop: de rand, het wit, en de lijn als het dicht is.
func oogkleuren() -> Array: return [E.ZWART_D, WIT, LIJN, E.ZWART.lightened(0.18)]

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	var af: float = {"neutraal": -ry * 0.16 if s < 0.0 else -ry * 1.3, "sip": -ry * 0.16, "boos": -ry * 0.10, "denkt": -ry * 0.10 if s > 0.0 else -ry * 1.3, "blij": -ry * 0.72 if s < 0.0 else -ry * 1.3}.get(gevoel, -ry * 1.3)
	var sch: float = {"sip": 3.2, "boos": -3.4}.get(gevoel, 0.0)
	_kijker(x, y, rx, ry, s, af, sch)

## Een rond oog: een rand, wit (of een kleur), een grote pupil met een lichtje, en een ooglid vanaf `af`.
func _kijker(x: float, y: float, rx: float, ry: float, s: float, af: float, sch: float) -> void:
	var k := oogkleuren()
	if dicht and gevoel != "lacht": return d.boog(x, y + 1.5, rx * 0.95, -2.6, k[2], 2)
	if gevoel == "lacht": return d.boog(x, y + 2, rx * 1.0, 5.0, k[2], 2)
	var groot_: bool = gevoel == "schrik"
	d.stip(x, y, rx + (2.2 if groot_ else 1.0), ry + (2.2 if groot_ else 1.0), k[0])
	d.stip(x, y, rx + (1.2 if groot_ else 0.0), ry + (1.2 if groot_ else 0.0), k[1])
	var pr: float = {"schrik": 2.2, "blij": rx * 0.74, "sip": rx * 0.60}.get(gevoel, rx * 0.62)
	var kijkt: Vector2 = {"denkt": Vector2(1.6, -2.0), "sip": Vector2(0.4, 1.4), "schrik": Vector2.ZERO, "blij": Vector2(0.0, 0.2)}.get(gevoel, Vector2(0.9, 0.6))
	d.stip(x + kijkt.x, y + kijkt.y, pr, pr * 1.06, OOG)
	d.stip(x + kijkt.x + pr * 0.38, y + kijkt.y - pr * 0.40, maxf(pr * 0.38, 1.0), maxf(pr * 0.38, 1.0), GLANS)
	if gevoel in ["neutraal", "blij"] and pr > 3.5: d.px(int(x + kijkt.x - pr * 0.4), int(y + kijkt.y + pr * 0.5 + d.dy), OOG.lightened(0.4))
	if af > -ry * 1.1: _ooglid(x, y, rx + 1.0, ry + 1.0, s, af, sch, k[3])

## Een wenkbrauw boven het oog dat hij openhoudt: hij gelooft er niets van.
func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"neutraal": [[], [-4.6, -2.4]], "denkt": [[-4.6, -2.4], []], "sip": [[-3.5, 3.0], [-3.5, 3.0]], "boos": [[-2.0, -3.0], [-2.0, -3.0]], "schrik": [[-5.5, 1.0], [-5.5, 1.0]]}.get(gevoel, [[], []])
	for i in 2:
		if (st[i] as Array).is_empty(): continue
		var s: float = [-1.0, 1.0][i]
		var w := _r(44 + s * float(q[0]), float(q[1]) - float(q[3]))
		d.lijn(w.x - s * 5.0, w.y + st[i][0] - st[i][1] * 0.5, w.x + s * 5.0, w.y + st[i][0] + st[i][1] * 0.5, LIJN, 2)

func _mond(m: Dictionary) -> void:
	_dolk(float(m["mond"][0]), 7.4, 15.0, E.SNAVEL_, E.SNAVEL_D, 1.15)

## Een spitse snavel van voren: y = waar hij opengaat, b = halve breedte, l = hoe ver de punt naar beneden komt, zakt = hoe ver hij opengaat.
func _dolk(y: float, b: float, l: float, boven: Color, onder: Color, zakt: float) -> void:
	var zak := open_ * zakt
	if gevoel == "schrik": zak = 3.4 + mond * 2.8
	if zak > 1.0:
		d.hoeken(_rs([[44 - b * 0.96, y], [44 + b * 0.96, y], [44 + b * 0.72, y + l * 0.42 + zak], [44.8, y + l * 0.72 + zak], [43.2, y + l * 0.72 + zak], [44 - b * 0.72, y + l * 0.42 + zak]]), onder, {"glad": 1, "rond": 2.0, "val": 1})
		d.hoeken(_rs([[44 - b * 0.74, y], [44 + b * 0.74, y], [44 + b * 0.54, y + l * 0.34 + zak], [44, y + l * 0.50 + zak], [44 - b * 0.54, y + l * 0.34 + zak]]), E.KEEL, {"glad": 1, "rond": 2.0})
		if zak > 3.2: d.hoeken(_rs([[44 - b * 0.36, y + l * 0.2 + zak * 0.4], [44 + b * 0.36, y + l * 0.2 + zak * 0.4], [44 + b * 0.22, y + l * 0.26 + zak], [44 - b * 0.22, y + l * 0.26 + zak]]), TONG, {"glad": 1, "rond": 1.5})
	var kort := minf(zak * 1.1, l * 0.55)
	d.hoeken(_rs([[44, y - b * 1.25], [44 + b * 0.72, y - b * 0.66], [44 + b * 1.04, y + 0.5], [44 + b * 0.60, y + l * 0.48 - kort * 0.6], [44.8, y + l - kort], [43.2, y + l - kort], [44 - b * 0.60, y + l * 0.48 - kort * 0.6], [44 - b * 1.04, y + 0.5], [44 - b * 0.72, y - b * 0.66]]), boven, {"glad": 1, "rond": 3.2, "val": 1})
	var g := _r(45, y - b * 0.7)
	var h := _r(46, y + l * 0.35 - kort * 0.5)
	d.lijn(g.x, g.y, h.x, h.y, boven.lightened(0.38))
	for s: float in [-1.0, 1.0]:
		var n := _r(43.5 + s * b * 0.42, y - b * 0.34)
		d.lijn(n.x, n.y, n.x, n.y + 1, boven.darkened(0.45))
	if zak <= 1.0:                               # zijn mondhoeken
		var hoek: float = {"blij": -3.0, "sip": 2.6, "boos": 1.6, "denkt": 0.0}.get(gevoel, -1.0)
		for s: float in [-1.0, 1.0]:
			if gevoel == "neutraal" and s < 0.0: continue                      # hij grijnst maar aan een kant
			var n := _r(44 + s * (b * 1.02), y + 1.6)
			d.lijn(n.x, n.y, n.x + s * 3.6, n.y + hoek, mondlijn())

func mondlijn() -> Color: return LIJN.darkened(0.15)

## Nadenken: de punt van zijn vleugel tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[52, 84], [58, 77], [66, 78], [78, 97], [55, 97]], E.GLANS_B, {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(57 + i * 4, 84 + i * 1.5, 61 + i * 4, 92 + i * 1.5, E.ZWART)
