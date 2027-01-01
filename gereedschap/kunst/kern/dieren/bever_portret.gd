# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Portret van Bever, hoort bij bever.gd: een breed gezicht met bolle wangen, twee grote tanden die je altijd ziet, kleine oren en een potlood achter een ervan.
## Het portret van haar nicht (bever@sluis_portret.gd) erft hiervan, en zet `sluis` aan: dan krijgt ze een zuidwester en een regenjas.
const Bever := preload("res://kern/dieren/bever.gd")

var sluis := false

func maten() -> Dictionary:
	return {"oog": [13.5, 52.5, 4.8, 5.8], "mond": [69.0, 11.0], "hoed": [38.0, 20.0], "hals": [84.0, 24.0], "wang": [23.0, 62.5], "lip": 66.0, "trek": ["blos"] if not sluis else ["blos", "wimper"]}

func lijf() -> void:
	d.bol(44, 120, 40, 42, C["b"], {"e": 2.5})
	d.bol(44, 120, 23, 34, C["l"], {"e": 2.4, "plat": 0.3})
	if not sluis: return
	d.bol(44, 120, 41, 43, Bever.JAS, {"e": 2.5})
	d.lijn(43, 90, 43, 97, Bever.JAS_D, 1)
	d.lijn(44, 90, 44, 97, Bever.JAS_D, 1)
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 1, 86], [44 + s * 24, 78], [44 + s * 29, 85], [44 + s * 14, 97], [44 + s * 3, 95]], Bever.JAS, {"glad": 1, "rand": 0.6, "rond": 3.0, "val": 1})
	d.bol(48.5, 93.5, 2.2, 2.2, Color("#5B4A55"), {"rand": 0.4})

func kop(m: Dictionary) -> void:
	if not sluis:
		for s: float in [-1.0, 1.0]:
			var st := oor if oor != "scheef" else ("perk" if s > 0 else "rust")
			var q: Array = {"perk": [22.0, 31], "hang": [29, 42], "plat": [28, 38]}.get(st, [24.5, 34])
			d.bol(44 + s * q[0], q[1], 7.6, 7.6, C["d"], {"rand": 0.4})
			d.bol(44 + s * q[0], q[1] + 1, 4.4, 4.4, C["e"], {"op": true, "plat": 0.3})
	d.bol(44, 52, 28, 21.5, C["b"], {"e": 2.35, "val": 4})
	d.bol(44, 63, 31.5, 16.5, C["b"], {"e": 2.3, "plat": 1.1, "val": 3})
	_ogen(m)
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 7.5, 66.0, 11.0, 9.0, C["l"], {"e": 2.2, "plat": 0.1})
	d.bol(44, 70.0 + open_ * 0.35, 11.0, 7.0, C["l"], {"e": 2.3, "plat": 0.1})
	_neus(44, 60.4, 6.2, 4.2, Color("#4A3530"))
	_mond(m)
	if sluis: _zuidwester(m)
	else: _potlood()

## Eerst de mond, breder dan haar tanden (anders zie je haar niet praten), en dan de tanden eroverheen, vanaf haar bovenlip.
func _mond_zelf(m: Dictionary, laag: float) -> void:
	var y: float = m["mond"][0] + {"blij": -1.0, "lacht": -2.0, "sip": 0.0, "schrik": -2.0}.get(gevoel, 0.0)
	if gevoel == "schrik":
		for x: float in [43.2, 44.2]: d.lijn(x, m["lip"] - 2.0, x, y, _mondkleur())
		d.stip(44, y + 4.0 + mond, 8.0 + mond, 5.0 + mond * 1.6, MOND_D)
		if mond > 0: d.stip(44, y + 7.5 + mond * 2.0, 5.0 + mond, 1.6 + mond * 0.4, TONG)
	else: super(m, laag)
	var hoog := 7 if mond == 0 else 6
	for s: float in [-1.0, 1.0]:
		for iy in hoog:
			for ix in 4:
				if iy == hoog - 1 and ix == (0 if s < 0.0 else 3): continue
				d.px((40 if s < 0.0 else 45) + ix - (1 if s < 0.0 else 0), int(y + d.dy) + iy, Bever.TAND if iy < hoog - 1 else Color("#DCCBAA"))
	for iy in hoog - 1: for x: int in [43, 44]: d.px(x, int(y + d.dy) + iy, Color("#C4AD8A") if x == 44 else Bever.TAND)

func _potlood() -> void:
	d.hoeken([[69.5, 46.0], [72.0, 39.5], [84, 29.5], [87.5, 35.5]], Bever.POTLOOD, {"rand": 0.5, "rond": 1.5})
	d.hoeken([[69.5, 46.0], [72.0, 39.5], [64.5, 47.0]], Color("#F6E3C4"), {"rond": 1.0, "rand": 0.3})
	d.stip(66.2, 45.8, 1.5, 1.3, Color("#5B4A55"))
	d.hoeken([[81.0, 32.5], [84.5, 38.0], [88.0, 35.0], [85.0, 29.0]], Bever.GUM, {"rand": 0.4, "rond": 1.5})

## De zuidwester: een bol, een brede rand die naar voren omhoog staat, en een bandje onder haar kin.
func _zuidwester(_m: Dictionary) -> void:
	var op: float = {"schrik": -5.0, "sip": 2.0, "lacht": -1.0}.get(gevoel, 0.0)
	var y := 35.5 + op
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 27, y + 2], [44 + s * 29.5, y + 2], [44 + s * 27, 72], [44 + s * 24.5, 73]], Bever.JAS_D, {"op": true, "rond": 1.0})
	d.bol(44, y - 8, 26, 17.5, Bever.JAS, {"e": 2.3})
	d.bol(44, y - 2.0, 27, 4.4, Bever.JAS_D, {"e": 3.6, "op": true})
	d.hoeken([[2, y + 9], [10, y], [26, y - 2.5], [44, y - 3.5], [62, y - 2.5], [78, y], [86, y + 9], [72, y + 7], [58, y + 4.5], [44, y + 3.8], [30, y + 4.5], [16, y + 7]], Bever.JAS, {"glad": 2, "rand": 0.5, "rond": 3.0, "val": 2})

## Nadenken: een dikke poot tegen haar kin.
func _poot() -> void:
	var mouw: Color = C["b"] if not sluis else Bever.JAS
	d.dy = 0.0
	d.hoeken([[55, 92], [70, 86], [80, 98], [58, 98]], mouw, {"rand": 0.5, "rond": 3.0})
	d.bol(60, 86, 8.0, 6.6, C["t"], {"e": 2.4, "rand": 0.6, "val": 1})
	for i in 2: d.lijn(58 + i * 4, 81, 58 + i * 4, 84, (C["t"] as Color).darkened(0.28))

## Haar ogen zijn bijna zwart: het gewone bruin valt weg tegen haar vacht.
func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#36241E"))
