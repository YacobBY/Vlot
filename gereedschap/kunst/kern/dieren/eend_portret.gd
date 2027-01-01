# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Eend, hoort bij eend.gd: een ronde gele kop met bolle wangen, een brede oranje snavel, een blauw zakdoekje met stippen, en zijn veertje. Dat veertje doet mee: het staat recht van schrik, en hangt als hij sip is.
const Eend := preload("res://kern/dieren/eend.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 53.5, 4.9, 5.9], "mond": [67.5, 15.0], "hoed": [38.0, 21.0], "hals": [84.0, 18.0], "wang": [20.0, 63.0], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 119, 33, 40, C["b"], {"e": 2.5})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 29, 108, 8.5, 17, C["b"], {"rand": 0.5, "hoek": s * -8.0})
	d.dy = roundf(float(STAND[gevoel]["dy"]) * 0.35)
	_doek()

## Zijn zakdoek: een band om zijn hals, en een punt met stippen.
func _doek() -> void:
	d.bol(44, 81.5, 22.5, 7.4, Eend.DOEK, {"e": 2.6, "val": 2})
	d.hoeken([[24, 84], [64, 84], [57, 91], [46, 99], [43, 99], [31, 91]], Eend.DOEK, {"glad": 1, "rond": 3.0, "val": 2})
	for q: Array in [[27, 83.0], [35, 88.0], [44, 89.0], [53, 88.0], [61, 83.0], [40, 94.0], [48, 94.0]]: d.stip(q[0], q[1], 1.5, 1.5, Eend.STIP)

func kop(m: Dictionary) -> void:
	_veertje()
	d.bol(44, 53, 23.5, 21.5, C["b"], {"e": 2.25, "val": 4})
	d.bol(44, 61, 25.5, 13.5, C["b"], {"e": 2.2, "plat": 0.45, "val": 2})                   # bolle wangen
	_ogen(m)
	_mond(m)

## Het veertje: [hoe ver de top opzij staat, hoe hoog hij komt, hoe ver de krul doorloopt].
const VEER := {"rust": [-1.0, 11.0, 7.0], "perk": [0.0, 9.0, 6.0], "hang": [13.0, 27.0, 6.0], "scheef": [-5.0, 11.0, 9.0], "plat": [10.0, 21.0, 7.0]}
func _veertje() -> void:
	var q: Array = VEER[oor]
	var a := Vector2(43, 36)
	var top := Vector2(43 + q[0], q[1])
	var eind := top + Vector2(q[2], 3.0 if oor != "hang" else 6.0)
	if gevoel == "schrik": top = Vector2(44, 11); eind = Vector2(44.5, 7)
	var k := Vector2(a.x - 2.0, lerpf(a.y, top.y, 0.6))
	var een: Array = []
	var twee: Array = []
	for i in 13:
		var t := i / 12.0
		var p := a.bezier_interpolate(k, top + Vector2(-1.5, -1.0), eind, t)
		var r := a.bezier_interpolate(k, top + Vector2(-1.5, -1.0), eind, minf(t + 0.02, 1.02)) - p
		var n := r.normalized().orthogonal() * (2.5 + 1.5 * sin(minf(t * 1.5, 1.0) * PI) - 1.3 * t * t)      # smal, breder, en weer smal
		een.append([p.x + n.x, p.y + n.y])
		twee.push_front([p.x - n.x, p.y - n.y])
	d.hoeken(een + twee, C["b"], {"rond": 2.4, "rand": 0.35})
	d.bol(eind.x - 0.5, eind.y, 2.0, 2.0, C["d"], {"rand": 0.2})

func _mond(m: Dictionary) -> void: _snavel(m["mond"][0], m["mond"][1])

## Nadenken: een vleugel tegen zijn snavel.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[53, 82], [60, 78], [74, 97], [56, 97]], C["b"], {"glad": 1, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(58 + i * 4, 85 + i * 3, 62 + i * 4, 90 + i * 3, C["d"])
