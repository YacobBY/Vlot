# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ekster_portret.gd"
## Het portret van Meeuw, hoort bij meeuw.gd: een brede witte kop met een plukje in de war, een gele haaksnavel met een rode stip, grijze vleugels, en twee schuine wenkbrauwen. Zijn grijns zit maar aan een kant.
const M := preload("res://kern/dieren/meeuw.gd")

func maten() -> Dictionary:
	return {"oog": [13.0, 50.0, 5.4, 6.0], "mond": [60.5, 8.0], "hoed": [34.0, 21.0], "hals": [84.0, 18.0], "wang": [20.0, 60.5], "trek": []}

func lijf() -> void:
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 33, 116, 10, 20, C["t"], {"rand": 0.4, "hoek": s * -16.0})
		d.bol(44 + s * 29, 108, 12, 21, C["d"], {"rand": 0.5, "hoek": s * -16.0})
	d.bol(44, 120, 28, 38, C["b"], {"e": 2.4})
	_nek(16.0, 19.5, 28.0, C["b"])

func kop(m: Dictionary) -> void:
	scheef = {"neutraal": -3.0, "blij": 3.0, "denkt": -9.0, "sip": 2.0}.get(gevoel, 0.0)
	var h := {"hoek": scheef}
	var op: Array = {"perk": [-20.0, 4.0, 26.0], "hang": [-74.0, -58.0, -40.0], "plat": [-62.0, -44.0, -26.0], "scheef": [-10.0, 14.0, 36.0]}.get(oor, [-38.0, -14.0, 12.0])
	for i in 3:                                                   # een plukje dat de wind niet loslaat
		var a := deg_to_rad(float(op[i]))
		var w := _r(44 + (i - 1) * 3.6, 30)
		d.bol(w.x + sin(a) * 5.0, w.y - cos(a) * 5.0, 2.6, 7.6 - absf(i - 1) * 1.4, C["k"], {"hoek": op[i], "rand": 0.4, "e": 1.8})
	var q := _r(44, 50)
	d.bol(q.x, q.y, 25.5, 21.5, C["k"], h.merged({"e": 2.3, "val": 4}))
	q = _r(44, 59)
	d.bol(q.x, q.y, 26.0, 13.0, C["k"], h.merged({"e": 2.25, "plat": 0.4}))
	_ogen(m)
	_mond(m)

func oogkleuren() -> Array: return [Color("#E8A04A"), OOG, OOG, (C["k"] as Color).darkened(0.10)]

func _blossen(m: Dictionary, _kleur: Color) -> void: super(m, BLOS)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	if dicht and gevoel != "lacht": return d.boog(x, y + 1.5, rx, -2.4, OOG, 2)
	if gevoel == "lacht": return d.boog(x, y + 2, rx * 1.1, 5.0, OOG, 2)
	if gevoel == "schrik":
		d.stip(x, y, rx + 2.6, ry + 2.4, OOG)
		d.stip(x, y, rx + 1.6, ry + 1.4, WIT)
		d.stip(x, y + 0.5, 2.4, 2.6, OOG)
		return d.px(int(x), int(y - 1 + d.dy), GLANS)
	d.stip(x, y, rx + 1.0, ry + 1.0, Color("#EFB45C"))            # een dun geel randje om zijn oog
	d.stip(x, y, rx, ry, OOG)
	if gevoel == "denkt":
		d.stip(x - 1.2, y + 1.4, rx - 1.4, ry - 1.6, WIT)
		d.stip(x + 0.8, y - 1.0, rx - 1.4, ry - 1.6, OOG)
	d.stip(x + 1.6, y - ry * 0.34, 1.8, 1.8, GLANS)
	d.stip(x - 1.4, y + ry * 0.44, 1.0, 1.0, OOG.lightened(0.45) if gevoel != "blij" else GLANS)
	var af: float = {"neutraal": -ry * 0.50, "boos": -ry * 0.34, "sip": -ry * 0.40}.get(gevoel, -ry * 1.4)
	if af > -ry * 1.2: _ooglid(x, y, rx + 1.0, ry + 1.0, s, af, {"neutraal": -2.2, "boos": -3.6, "sip": 3.4}.get(gevoel, 0.0), (C["k"] as Color).darkened(0.12))

func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"neutraal": [[-1.6, 3.4], [-3.4, 2.6]], "blij": [[-4.4, 1.0], [-6.0, 2.4]], "denkt": [[-1.0, 1.0], [-6.5, 1.0]], "sip": [[-3.6, -3.6], [-3.6, -3.6]], "boos": [[-0.4, 4.6], [-0.4, 4.6]], "schrik": [[-7.0, -1.0], [-7.0, -1.0]], "lacht": [[-3.0, 1.6], [-3.0, 1.6]]}.get(gevoel, [[-2.0, 2.0], [-2.0, 2.0]])
	for i in 2:
		var s: float = [-1.0, 1.0][i]
		var w := _r(44 + s * float(q[0]), float(q[1]) - float(q[3]))
		d.lijn(w.x - s * 6.0, w.y + st[i][0] + st[i][1] * 0.5, w.x + s * 6.0, w.y + st[i][0] - st[i][1] * 0.5, (C["w"] as Color).darkened(0.12), 3)

func mondlijn() -> Color: return (C["o"] as Color).darkened(0.45)

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	_dolk(y, 9.0, 17.0, C["e"], C["o"], 1.35)
	var zak := open_ * 1.35 if gevoel != "schrik" else 3.4 + mond * 2.8
	if zak > 1.0:
		var w := _r(44, y + 17.0 * 0.52 + zak)
		d.stip(w.x, w.y, 2.6, 1.5, C["s"])
	else:
		var w := _r(44, y + 9.5)
		d.stip(w.x + 1.5, w.y, 1.9, 2.2, C["s"])

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[52, 84], [58, 77], [66, 78], [78, 97], [55, 97]], C["d"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(57 + i * 4, 84 + i * 1.5, 61 + i * 4, 92 + i * 1.5, C["t"])
