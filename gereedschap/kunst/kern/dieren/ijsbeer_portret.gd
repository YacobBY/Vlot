# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van IJsbeer, hoort bij ijsbeer.gd: een witte kop met kleine oren en een lange lichte snuit, rode wangen van de warmte, een strohoed met een parasolletje, en zijn waaier onder in beeld.
## De waaier en de druppels doen mee: sip en boos is hij dicht, van schrik vliegen de druppels eraf.
const IJ := preload("res://kern/dieren/ijsbeer.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 53.5, 4.7, 5.8], "mond": [77.0, 7.0], "hoed": [37.0, 20.0], "hals": [86.0, 22.0], "wang": [21.0, 62.5], "lip": 69.5, "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 122, 38, 43, C["b"], {"e": 2.5})
	d.bol(44, 120, 19, 31, C["l"], {"e": 2.4, "plat": 0.3})
	d.bol(44, 86, 22, 12, C["b"], {"e": 2.3, "plat": 0.4})                    # zijn dikke hals

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]:
		var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
		var q: Array = {"perk": [25.0, 38.5], "hang": [26.5, 48], "plat": [27, 45]}.get(st, [25.5, 42])
		d.bol(44 + s * q[0], q[1], 7.0, 7.0, C["b"], {"rand": 0.35})
		d.bol(44 + s * q[0], q[1] + 0.8, 3.9, 3.9, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 52, 25, 22, C["b"], {"e": 2.3, "val": 4})
	d.bol(44, 62.5, 27.5, 14.5, C["b"], {"e": 2.25, "plat": 0.9, "val": 3})
	_ogen(m)
	if open_ > 2.0: d.bol(44, 78 + open_ * 0.5, 10.0, 7.0, C["l"], {"e": 2.3, "plat": 0.1, "rand": 0.25})
	d.bol(44, 70.5, 15.0, 12.0, C["l"], {"e": 2.3, "plat": 0.05, "rand": 0.25, "val": 1})
	d.bol(44, 62.0, 9.6, 7.0, C["l"], {"e": 2.2, "plat": 0.3, "op": true})
	_neus(44, 64.4, 7.2, 4.8, Color("#3A3744"))
	_mond(m)
	_hoed()
	_druppels()

func voor(_m: Dictionary) -> void:
	d.dy = 0.0
	match gevoel:
		"sip", "boos": _dicht(Vector2(74, 99), 26.0 if gevoel == "sip" else -14.0)
		"denkt": pass
		_: _waaier(Vector2(76, 101), {"blij": 8.0, "lacht": -8.0, "schrik": 16.0}.get(gevoel, 0.0), 30.0 if gevoel != "schrik" else 33.0)

func _hoed() -> void:
	var wip: float = {"schrik": -7.0, "sip": 2.0, "lacht": -1.5}.get(gevoel, 0.0)
	var y := 33.5 + wip
	d.bol(44, y, 40.5, 7.0, IJ.STRO, {"e": 2.7, "rand": 0.4, "val": 4})
	d.bol(44, y + 0.6, 33, 4.6, IJ.STRO_D, {"op": true, "plat": 0.6})
	d.bol(44, y - 0.8, 32, 4.4, IJ.STRO, {"op": true, "plat": 0.4})
	d.hoeken([[21, y - 1], [23.5, y - 16], [32, y - 22], [44, y - 23.5], [56, y - 22], [64.5, y - 16], [67, y - 1], [56, y + 2], [32, y + 2]], IJ.STRO, {"glad": 1, "rond": 7.0, "rand": 0.3})
	for i in 3: d.boog(44, y - 20.0 + i * 4.0, 17.5 + i * 1.8, 1.8, IJ.STRO_D)                          # het vlechtwerk
	d.hoeken([[21.5, y - 7.5], [44, y - 5.0], [66.5, y - 7.5], [67, y - 1], [56, y + 1.8], [32, y + 1.8], [21, y - 1]], IJ.KORAAL, {"rond": 2.5, "rand": 0.3, "op": true})
	# het parasolletje uit zijn drankje
	var c := Vector2(14.5, y - 15.5)
	d.lijn(25, y - 3, c.x + 0.5, c.y, IJ.HOUT, 1, false); d.lijn(26, y - 3, c.x + 1.5, c.y, IJ.HOUT, 1, false)
	for q: Array in [[11.5, Color("#F59DB0")], [7.6, Color("#FFF2C4")], [3.4, Color("#F59DB0")]]: d.bol(c.x, c.y, q[0], 9.5, q[1], {"ytot": c.y, "e": 2.0, "rand": 0.35, "op": q[0] < 10.0})
	for x: float in [-9.6, -5.4, 0.0, 5.4, 9.6]: d.lijn(c.x + x - 1.0, c.y + 0.6, c.x + x + 0.6, c.y + 0.6, Color("#D5708A") if absf(x) != 5.4 else Color("#E5C88C"))
	d.stip(c.x, c.y - 9.8, 1.2, 1.4, IJ.HOUT)

## Rood van de warmte: de blos is bij hem wat groter.
func _ogen(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: d.stip(44 + s * 21.0, 62.5, 5.2, 3.0, Color("#F9C3B9"))
	super(m)

const DRUPPELS := {"neutraal": [[20.5, 55, 1]], "blij": [[20.5, 55, 1]], "sip": [[20.5, 53, 1], [67, 58, 0]], "schrik": [[13, 50, 1], [8, 41, 0], [75, 49, 1], [80, 40, 0], [10, 61, 0]], "denkt": [[20.5, 53, 1]], "boos": [[20.5, 55, 1], [67.5, 55, 1]], "lacht": [[17, 52, 1], [71, 52, 0]]}
func _druppels() -> void:
	for q: Array in DRUPPELS[gevoel]:
		var g := 1.0 if q[2] == 1 else 0.7
		d.hoeken([[q[0], q[1] - 6.0 * g], [q[0] + 3.2 * g, q[1] + 1.0], [q[0] + 2.4 * g, q[1] + 3.6 * g], [q[0], q[1] + 4.6 * g], [q[0] - 2.4 * g, q[1] + 3.6 * g], [q[0] - 3.2 * g, q[1] + 1.0]], IJ.DRUP["b"], {"glad": 1, "rond": 2.0, "rand": 0.4})
		d.stip(q[0] + 0.6, q[1] + 1.4, 1.0, 1.2, IJ.DRUP["w"])

## De waaier: om en om koraalrood en roomwit, op houten stokjes.
func _waaier(m: Vector2, draai: float, r: float) -> void:
	var n := 7
	for i in n:
		var a := deg_to_rad(-92.0 + draai + i * 17.0)
		var b := deg_to_rad(-92.0 + draai + (i + 1) * 17.0)
		var c := (a + b) * 0.5
		var w := func(h: float, l: float) -> Array: return [m.x + sin(h) * l, m.y - cos(h) * l]
		d.hoeken([w.call(a, r * 0.36), w.call(a, r * 0.94), w.call(c, r * 1.06), w.call(b, r * 0.94), w.call(b, r * 0.36)], IJ.KORAAL if i % 2 == 0 else IJ.ROOM, {"rond": 2.0, "rand": 0.45})
		var q: Array = w.call(c, r * 0.94)
		d.bol(q[0], q[1], 2.2, 2.2, IJ.KORAAL_D if i % 2 == 0 else IJ.STRO, {"op": true})
		var h0: Array = w.call(c, r * 0.40)
		d.lijn(m.x, m.y, h0[0], h0[1], IJ.HOUT, 2)
	d.bol(m.x + 2, m.y + 1, 11, 9, C["b"], {"e": 2.3, "rand": 0.5})

func _dicht(m: Vector2, hoek: float) -> void:
	var a := deg_to_rad(hoek)
	var w := Vector2(sin(a), -cos(a))
	var dw := Vector2(-w.y, w.x)
	var p := func(l: float, b: float) -> Array: return [(m + w * l + dw * b).x, (m + w * l + dw * b).y]
	d.hoeken([p.call(0, -2.2), p.call(27, -3.6), p.call(29, 0), p.call(27, 3.6), p.call(0, 2.2)], IJ.KORAAL, {"rond": 2.0, "rand": 0.45, "val": 1})
	var l0: Array = p.call(4, 0)
	var l1: Array = p.call(25, 0)
	d.lijn(l0[0], l0[1], l1[0], l1[1], IJ.ROOM)
	d.bol(m.x, m.y - 2, 9.5, 8.5, C["b"], {"e": 2.3, "rand": 0.5})

## Nadenken: de dichte waaier tegen zijn kin.
func _poot() -> void:
	d.dy = 0.0
	_dicht(Vector2(69, 99), -34.0)
