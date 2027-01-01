# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ekster_portret.gd"
## Het portret van Raaf, hoort bij raaf.gd: een blauwzwarte kop met een klein rond gouden brilletje, een zware snavel, ruige veren onder zijn kin, en de riem van zijn tas over zijn schouder. Zijn oogleden hangen: hij
## heeft de regel al gelezen, en er zit een gat in.
const A := preload("res://kern/dieren/raaf.gd")

func maten() -> Dictionary:
	return {"oog": [12.4, 48.0, 8.4, 8.4], "mond": [60.0, 9.0], "hoed": [32.0, 21.0], "hals": [84.0, 17.0], "wang": [19.5, 62.0], "trek": []}

func lijf() -> void:
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 30, 112, 12, 22, A.GLOED_D, {"rand": 0.5, "hoek": s * -14.0})
	d.bol(44, 120, 28, 37, C["b"], {"e": 2.4})
	d.hoeken([[15, 99], [21, 99], [60, 82], [56, 78]], A.LEER_D, {"rand": 0.5, "rond": 1.5, "op": true})

func kop(m: Dictionary) -> void:
	scheef = {"neutraal": 0.0, "denkt": -7.0, "blij": 3.0, "sip": 2.0, "lacht": 4.0}.get(gevoel, 0.0)
	var h := {"hoek": scheef}
	var op: float = {"schrik": 7.0, "sip": -2.0}.get(gevoel, 0.0)
	d.bol(44, 78, 17, 13, C["b"], {"e": 2.3})
	for i in 7:                                                     # zijn ruige bef
		var u := (i - 3) / 3.0
		d.bol(44 + u * 15.0, 84.5 - absf(u) * 4.0, 3.2, 8.4 - absf(u) * 1.6, A.GLOED_D if i % 2 else C["b"].lightened(0.05), {"hoek": u * -24.0, "rand": 0.55, "e": 1.7})
	for i in 4:                                                     # en een paar veren achter op zijn kop
		var s: float = -1.0 if i < 2 else 1.0
		var w := _r(44 + s * (19.0 + (i % 2) * 3.0), 38 + (i % 2) * 8.0 - op * 0.4)
		d.bol(w.x, w.y, 3.0, 7.0 + op * 0.4, C["b"], {"hoek": s * (48.0 + (i % 2) * 22.0 - op * 3.0), "rand": 0.4, "e": 1.7})
	var q := _r(44, 49)
	d.bol(q.x, q.y, 24.5, 21.5, C["b"], h.merged({"e": 2.3, "val": 4}))
	q = _r(44, 58)
	d.bol(q.x, q.y, 23.0, 14.0, C["b"], h.merged({"e": 2.2, "plat": 0.4}))
	q = _r(44, 32.5)
	d.bol(q.x, q.y, 14.0, 3.4, A.GLOED, h.merged({"op": true, "e": 2.0}))
	_ogen(m)
	_mond(m)
	_bril(m)

func oogkleuren() -> Array: return [A.DONKER, A.GLAS_, Color("#46527E"), Color("#5B6A9A")]

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	d.stip(x, y, rx, ry, A.GLAS_)
	d.lijn(x + 2.5, y - 5.5, x + 5.5, y - 2.5, Color.WHITE)
	if dicht and gevoel != "lacht": 
		_ooglid(x, y, rx, ry, s, 1.0, 0.0, oogkleuren()[3])
		return d.boog(x, y + 2.5, rx * 0.72, -1.8, OOG, 2)
	if gevoel == "lacht": return d.boog(x, y + 2.5, rx * 0.72, 4.4, OOG, 2)
	var pr: float = {"schrik": 2.0, "blij": 4.8, "sip": 4.2}.get(gevoel, 4.2)
	var kijkt: Vector2 = {"denkt": Vector2(1.8, -2.4), "sip": Vector2(0.3, 2.2), "schrik": Vector2.ZERO, "blij": Vector2(0.0, 0.8)}.get(gevoel, Vector2(0.6, 1.6))
	d.stip(x + kijkt.x, y + kijkt.y, pr, pr * 1.10, OOG)
	d.stip(x + kijkt.x + pr * 0.38, y + kijkt.y - pr * 0.36, maxf(pr * 0.36, 1.0), maxf(pr * 0.36, 1.0), GLANS)
	var af: float = {"neutraal": -ry * 0.16 if s < 0.0 else -ry * 0.30, "sip": -ry * 0.14, "boos": -ry * 0.10, "denkt": -ry * 0.62 if s < 0.0 else -ry * 0.20, "blij": -ry * 0.50}.get(gevoel, -ry * 1.4)
	if af > -ry * 1.1: _ooglid(x, y, rx, ry, s, af, {"sip": 3.6, "boos": -4.2}.get(gevoel, 0.0), oogkleuren()[3])

## De gouden randen, met een brug over zijn snavel.
func _bril(m: Dictionary) -> void:
	var q: Array = m["oog"]
	for s: float in [-1.0, 1.0]:
		var w := _r(44 + s * float(q[0]), q[1])
		for i in 64:
			var a := TAU * i / 64.0
			d.px(floori(w.x + cos(a) * 9.2), floori(w.y + sin(a) * 9.2 + d.dy), A.GOUD if sin(a) < 0.5 else A.GOUD.darkened(0.22))
			d.px(floori(w.x + cos(a) * 9.9), floori(w.y + sin(a) * 9.9 + d.dy), A.GOUD.darkened(0.10) if sin(a) < 0.5 else A.GOUD.darkened(0.30))
		var v := _r(44 + s * (float(q[0]) + 9.5), float(q[1]) - 2.0)
		var u := _r(44 + s * 24.0, float(q[1]) - 4.5)
		d.lijn(v.x, v.y, u.x, u.y, A.GOUD.darkened(0.15))
	var a1 := _r(41.4, 46.4)
	var a2 := _r(46.6, 46.4)
	d.lijn(a1.x, a1.y, a2.x, a2.y, A.GOUD, 2)

func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"denkt": [[-5.0, -2.0], []], "sip": [[-3.6, 3.4], [-3.6, 3.4]], "boos": [[-3.0, -3.4], [-3.0, -3.4]], "schrik": [[-5.5, 1.0], [-5.5, 1.0]], "neutraal": [[], [-4.0, -1.6]]}.get(gevoel, [[], []])
	for i in 2:
		if (st[i] as Array).is_empty(): continue
		var s: float = [-1.0, 1.0][i]
		var w := _r(44 + s * float(q[0]), float(q[1]) - float(q[3]))
		d.lijn(w.x - s * 5.5, w.y + st[i][0] - st[i][1] * 0.5, w.x + s * 5.5, w.y + st[i][0] + st[i][1] * 0.5, Color("#8492C0"), 2)

func mondlijn() -> Color: return Color("#8492C0")
func _mond(m: Dictionary) -> void:
	var q := _r(44, 52.5)
	d.bol(q.x, q.y, 6.6, 4.4, C["b"].lightened(0.04), {"e": 2.0, "val": 1})      # borstelveertjes boven op zijn snavel
	_dolk(float(m["mond"][0]), 9.2, 22.0, A.SNAVEL_R, A.SNAVEL_RD, 1.25)

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[52, 84], [58, 77], [66, 78], [78, 97], [55, 97]], A.GLOED_D, {"glad": 1, "rand": 0.6, "val": 1})
	for i in 3: d.lijn(57 + i * 4, 84 + i * 1.5, 61 + i * 4, 92 + i * 1.5, A.DONKER)
