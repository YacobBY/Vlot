# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van meneer Zilver, hoort bij zilver.gd: een smal zilvergrijs gezicht, twee grote ogen op stelen die elk een andere kant op kunnen, een bolhoed ertussen, een strik, en achter hem de koffer.
const Z := preload("res://kern/dieren/zilver.gd")
var dak := false                   ## zilver@dak: dan staat achter hem geen koffer maar zijn dak
var koffer := true

func maten() -> Dictionary:
	return {"oog": [21.0, 17.0, 8.6, 8.6], "mond": [71.0, 7.0], "hoed": [30.0, 18.0], "hals": [86.0, 16.0], "wang": [13.0, 64.0], "trek": []}

func lijf() -> void:
	if dak:
		d.hoeken([[44, 50], [90, 88], [90, 101], [-2, 101], [-2, 88]], Z.DAKR, {"rond": 2.0, "rand": 0.5, "val": 1})
		for i in 5: for s: float in [-1.0, 1.0]: d.lijn(44 + s * (6 + i * 9), 58.5 + i * 7.6, 44 + s * (6 + i * 9), 99, Z.DAKR_D, 1)
		for i in 3: for s: float in [-1.0, 1.0]: d.lijn(44 + s * 4, 64 + i * 11, 44 + s * 44, 96 + i * 11, Z.DAKR_D, 2)
	elif koffer:
		d.hoeken([[6, 58], [82, 58], [84, 101], [4, 101]], Z.LEER, {"rond": 4.0, "rand": 0.5, "val": 1})
		for x: float in [14.0, 68.0]: d.hoeken([[x, 58], [x + 6, 58], [x + 6, 101], [x, 101]], Z.LEER_D, {"op": true})
		for x: float in [7.0, 81.0]: d.bol(x, 60, 4.4, 4.4, Z.KOPER, {"rand": 0.5})
		for x: float in [17.0, 71.0]: d.bol(x, 78, 2.6, 3.0, Z.KOPER, {"rand": 0.5})
	d.hoeken([[33, 66], [55, 66], [58, 84], [64, 101], [24, 101], [30, 84]], C["b"], {"glad": 2, "rond": 5.0, "rand": 0.5, "val": 2})

func _steel(m: Dictionary, s: float) -> Vector2:
	var q: Array = m["oog"]
	var w: Vector2 = {"blij": Vector2(0, -1.5), "lacht": Vector2(-1.0, -1.0), "sip": Vector2(5.0, 14.0), "schrik": Vector2(3.0, 8.0), "boos": Vector2(-1.5, 4.0), "denkt": Vector2(3.0, 4.0 if s > 0.0 else -1.0)}.get(gevoel, Vector2.ZERO)
	return Vector2(44 + s * (float(q[0]) + w.x), float(q[1]) + w.y)

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:                                                                            # de stelen
		var t := _steel(m, s)
		d.hoeken([[44 + s * 4, 52], [44 + s * 14, 50], [t.x + s * 3.6, t.y + 4], [t.x - s * 3.6, t.y + 4]], C["b"], {"glad": 1, "rond": 2.5, "rand": 0.5, "val": 1})
	d.bol(44, 57, 18.5, 15.0, C["b"], {"e": 2.2, "val": 2})
	d.bol(44, 66, 16.5, 11.0, C["b"], {"e": 2.1, "val": 1})
	d.bol(44, 58, 14, 8, C["b"], {"op": true, "plat": 0.7})
	d.bol(44, 72.5, 12.0, 5.4, C["l"], {"op": true, "e": 2.1, "plat": 0.4})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 11.5, 63.5, 3.6, 2.2, Color("#E2A9AE"), {"op": true, "toon": 1})
		d.hoeken([[44 + s * 12, 67], [44 + s * 23, 72 + (2.0 if gevoel == "sip" else 0.0)], [44 + s * 22, 75.5 + (2.0 if gevoel == "sip" else 0.0)], [44 + s * 11, 71]], C["b"], {"glad": 1, "rond": 2.0, "rand": 0.5})
	_hoed()
	_ogen(m)
	_mond(m)
	# zijn strik
	for s: float in [-1.0, 1.0]: d.hoeken([[44, 88], [44 + s * 11, 82.5], [44 + s * 12.5, 88], [44 + s * 11, 93.5]], Z.STRIK, {"glad": 1, "rond": 2.0, "rand": 0.5, "val": 1})
	d.bol(44, 88, 3.4, 3.6, Z.STRIK.lightened(0.25), {"rand": 0.5})

func _hoed() -> void:
	var op: float = {"schrik": -7.0, "blij": -2.0, "lacht": -2.5, "sip": 3.0, "boos": 2.0}.get(gevoel, 0.0)
	var h: float = {"schrik": 10.0, "blij": 5.0, "lacht": 6.0, "denkt": -7.0, "sip": 3.0}.get(gevoel, 0.0)
	d.bol(44 + h * 0.3, 32 + op, 11.5, 12.5, Z.HOED, {"e": 2.3, "hoek": h, "rand": 0.5, "val": 1})
	d.hoeken([[32.5, 37 + op - h * 0.18], [55.5, 37 + op + h * 0.18], [55.5, 41.5 + op + h * 0.18], [32.5, 41.5 + op - h * 0.18]], Z.LINT, {"op": true})
	d.bol(40 + h * 0.4, 25 + op, 3.4, 1.8, Z.HOED_L, {"op": true, "hoek": -24.0 + h, "toon": 1})
	d.bol(44, 43 + op, 17.5, 3.2, Z.HOED, {"e": 2.4, "hoek": h, "rand": 0.6, "val": 1})

func _ogen(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var t := _steel(m, s)
		_kijker(t.x, t.y, m["oog"][2], m["oog"][3], s)

func _kijker(x: float, y: float, rx: float, ry: float, s: float) -> void:
	d.bol(x, y, rx, ry, Color("#FDFCF6"), {"rand": 0.6, "e": 2.0})
	if gevoel == "lacht" or gevoel == "blij" and dicht: return d.boog(x, y + 1.5, 5.0, 4.2, Z.INKT, 2)
	if dicht:
		d.bol(x, y, rx, ry, C["b"], {"op": true, "toon": 1})
		return d.boog(x, y + 2.0, 5.0, -2.8, Z.INKT, 2)
	var pr: float = {"schrik": 2.0, "blij": 4.6}.get(gevoel, 3.8)
	var k: Vector2 = {"denkt": Vector2(s * 3.0, -2.6), "sip": Vector2(0.6, 2.6), "schrik": Vector2.ZERO, "boos": Vector2(-s * 1.6, 1.0)}.get(gevoel, Vector2(-s * 1.0 + 0.8, 1.2))
	d.stip(x + k.x, y + k.y, pr, pr * 1.06, Z.INKT)
	d.stip(x + k.x + pr * 0.36, y + k.y - pr * 0.40, maxf(pr * 0.34, 0.9), maxf(pr * 0.34, 0.9), GLANS)
	var af: float = {"neutraal": -ry * 0.28, "denkt": -ry * 0.50, "sip": -ry * 0.10, "boos": -ry * 0.10}.get(gevoel, -ry * 2.0)
	if af > -ry * 1.1: _ooglid(x, y, rx, ry, s, af, {"sip": 2.6, "boos": -3.0}.get(gevoel, 0.0), C["b"].lightened(0.06))

func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	var o: float = [0.0, 1.8, 3.8][clampi(mond, 0, 2)]
	if gevoel == "schrik": o = 2.4 + mond * 1.1
	if o > 0.0:
		d.bol(44, y + o * 0.5, 4.6 + o * 0.5, 1.2 + o * 0.85, Z.KEEL, {"op": true, "toon": 1})
		if o > 2.0: d.bol(44, y + o * 0.95, 3.0, o * 0.36, TONG, {"op": true})
		return
	var h: float = {"blij": -3.4, "lacht": -4.0, "sip": 2.4, "boos": 1.4, "denkt": 0.0}.get(gevoel, -1.4)
	if absf(h) < 0.1: d.lijn(41, y + 1.5, 48, y + 0.5, Color("#6A6F80"), 2)
	else: d.boog(44, y + (0.0 if h < 0.0 else 2.0), 6.4, h, Color("#6A6F80"), 2)

## Nadenken: hij heeft geen handen. Hij tikt met een oogsteel tegen zijn hoed: dat zit al in _steel().
func _poot() -> void: pass
