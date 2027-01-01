# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Neushoorn, hoort bij neushoorn.gd: een brede lila snuit, een grote hoorn recht omhoog met een strikje aan de voet, lange wimpers en blosjes. Zijn kin is altijd een beetje omhoog.
const N := preload("res://kern/dieren/neushoorn.gd")

func maten() -> Dictionary:
	return {"oog": [17.0, 47.0, 4.8, 5.8], "mond": [78.0, 8.5], "hoed": [30.0, 20.0], "hals": [90.0, 20.0], "wang": [22.0, 57.5], "trek": ["blos", "wimper"]}

func lijf() -> void:
	d.bol(44, 124, 41, 42, C["b"], {"e": 2.5})
	d.bol(44, 122, 24, 32, C["l"], {"e": 2.4, "plat": 0.3, "op": true})
	d.bol(44, 86, 25, 14, C["b"], {"e": 2.6})
	for q: Array in [[93.0, 23.0], [88.0, 22.0]]: d.boog(44, q[0], q[1], -3.0, (C["d"] as Color).lerp(C["b"], 0.35))

func kop(m: Dictionary) -> void:
	_oren()
	d.bol(44, 46, 25.0, 20.5, C["b"], {"e": 2.4, "val": 3})
	var zak := open_ * 0.9 if gevoel != "schrik" else 3.0 + mond * 2.2
	d.bol(44, 79.5 + zak, 17.5, 7.5, C["l"], {"e": 2.5, "rand": 0.35, "val": 2})
	_ogen(m)
	d.bol(44, 68.0, 25.5, 13.0, C["b"], {"e": 2.6, "val": 2, "rand": 0.15})
	d.bol(44, 77.0, 19.0, 5.6, C["l"], {"e": 2.5, "op": true, "plat": 0.4})
	for s: float in [-1.0, 1.0]:                  # neusgaten, en een plooi naast zijn snuit
		d.stip(44 + s * 12.0, 67.0, 2.6, 2.1, Color("#6F6686"))
		d.boog(44 + s * 12.0, 64.0, 3.8, 1.8, (C["d"] as Color).lerp(C["b"], 0.3))
		d.lijn(44 + s * 23.0, 60.0, 44 + s * 20.0, 57.0, (C["d"] as Color).lerp(C["b"], 0.3))
	_mond(m)
	_hoorn()

## Zijn hoorn, met drie groeven en het strikje.
func _hoorn() -> void:
	d.hoeken([[34.5, 60], [36.5, 46], [39.5, 28], [43.0, 10], [45.5, 10], [48.5, 28], [51.5, 46], [53.5, 60], [48, 63.5], [40, 63.5]], N.HOORN, {"rond": 6.0, "rand": 0.4, "val": 2})
	for q: Array in [[41.0, 7.0], [32.0, 5.2], [24.0, 3.6]]: d.boog(44, q[0], q[1], -1.6, N.HOORN_D)
	var w: float = {"schrik": -2.0, "sip": 2.0, "blij": -1.0, "lacht": -1.5}.get(gevoel, 0.0)          # de lussen doen een beetje mee
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44, 56.5], [44 + s * 8.0, 49.0 + w], [44 + s * 14.5, 50.0 + w], [44 + s * 15.5, 57.0 + w * 0.6], [44 + s * 13.0, 62.5 + w * 0.3], [44 + s * 7.0, 62.0]], N.STRIK, {"rond": 3.0, "rand": 0.45, "glad": 1, "val": 2})
		d.lijn(44 + s * 5.0, 56.0, 44 + s * 10.0, 54.5 + w, N.STRIK.darkened(0.2))
	d.bol(44, 56.5, 3.8, 4.2, N.TUTU, {"rand": 0.4, "val": 1})

## Kleine oren als trechtertjes: [hoek van rechtop naar opzij, hoe hoog].
const OREN := {"rust": [30.0, 0.0], "perk": [16.0, -1.5], "hang": [96.0, 8.0], "plat": [62.0, 3.0], "scheef": [30.0, 0.0]}
func _oren() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = OREN[oor]
		if oor == "scheef" and s > 0.0: q = OREN["perk"]
		var h := deg_to_rad(q[0])
		var w := Vector2(s * sin(h), -cos(h))
		var v := Vector2(44 + s * 20.0, 32.0 + float(q[1]))
		var m := v + w * 8.0
		d.bol(m.x, m.y, 7.4, 11.0, C["b"], {"hoek": s * q[0], "rand": 0.4, "val": 1})
		d.bol(m.x + w.x * 0.5, m.y + w.y * 0.5, 3.8, 7.2, C["e"], {"hoek": s * q[0], "op": true, "plat": 0.4})
		d.bol(m.x - w.x * 3.0, m.y - w.y * 3.0, 2.2, 3.4, (C["e"] as Color).darkened(0.18), {"hoek": s * q[0], "op": true, "plat": 0.4})

## Hij kijkt een beetje langs zijn neus naar beneden.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	if gevoel in ["neutraal"] and not dicht: _ooglid(x, y, rx, ry, s, -ry * 0.46, 0.6, (C["b"] as Color).darkened(0.14))

## Nadenken: een hand tegen zijn kin, met drie nagels.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[62, 97], [60, 88], [70, 85], [78, 97]], C["b"], {"rand": 0.5, "rond": 3.0})
	d.bol(62.5, 86.0, 7.4, 6.4, C["b"], {"e": 2.4, "rand": 0.55, "val": 1})
	for i in 3: d.bol(57.5 + i * 4.6, 82.0 + absf(i - 1.0) * 0.8, 1.9, 1.7, N.NAGEL, {"rand": 0.3, "toon": Doek.VLAK})
