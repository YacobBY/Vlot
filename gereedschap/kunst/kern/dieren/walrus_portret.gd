# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Walrus, hoort bij walrus.gd: een brede bruine kop met wallen, borstelige witte wenkbrauwen, een snor waar zijn mond onder verdwijnt, twee slagtanden, een witte pet, en een pijp met zeepbellen.
## Zijn wenkbrauwen en zijn bellen doen mee: van schrik vliegen er vier tegelijk uit, en is hij sip, dan komt er geen een.
const W := preload("res://kern/dieren/walrus.gd")

func maten() -> Dictionary:
	return {"oog": [12.5, 52.5, 4.9, 5.8], "mond": [75.5, 7.0], "hoed": [36.0, 20.0], "hals": [84.0, 26.0], "wang": [23.0, 61.0], "trek": ["blos"]}

func lijf() -> void:
	d.bol(44, 124, 43, 45, W.JAS, {"e": 2.6})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 34, 88, 10.5, 5.0, W.GOUD, {"e": 2.4, "hoek": s * 16.0, "rand": 0.4})
		for i in 3: d.lijn(44 + s * (29 + i * 4.5), 92 + i, 44 + s * (29 + i * 4.5), 95 + i, W.GOUD.darkened(0.14), 1)
	d.hoeken([[33, 82], [55, 82], [47, 99], [41, 99]], W.WIT, {"op": true, "plat": 0.4})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 6, 78], [44 + s * 21, 80], [44 + s * 15, 95], [44 + s * 2, 99]], W.JAS_D, {"rond": 3.0, "rand": 0.3})

func kop(m: Dictionary) -> void:
	d.bol(44, 53, 28, 24, C["b"], {"e": 2.3, "val": 4})
	d.bol(44, 64, 31, 16, C["b"], {"e": 2.3, "plat": 0.8, "val": 3})
	_ogen(m)
	for s: float in [-1.0, 1.0]:
		d.boog(44 + s * 12.5, 59.0, 4.6, -1.8, C["d"])                                                     # wallen
		d.lijn(44 + s * 25, 54.5, 44 + s * 28.5, 52.5, C["d"])
		d.lijn(44 + s * 25, 57.0, 44 + s * 28.5, 57.0, C["d"])
	_mond(m)
	_slagtanden()
	_snor_en_neus()
	_pijp()
	_pet()

## De mond zit onder zijn snor: daar zie je alleen iets van als hij open is.
func _mond(m: Dictionary) -> void:
	var y: float = m["mond"][0]
	d.bol(44, y + 1.0 + open_ * 0.55, 12.0, 6.5 + open_ * 0.35, C["l"], {"e": 2.3, "val": 2})
	if mond == 0 and gevoel != "lacht": return
	if gevoel == "schrik": d.stip(44, y + 3.2, 3.6 + mond * 0.8, 2.4 + mond * 1.6, MOND_D); return
	_lach(44, y - 1.5, 7.0 if gevoel in ["lacht", "blij"] else 5.6, open_ + 3.0)

func _slagtanden() -> void:
	for s: float in [-1.0, 1.0]:
		var x := 44 + s * 11.0
		d.hoeken([[x - 3.6, 71], [x + 3.6, 71], [x + 3.2 - s * 0.4, 82], [x + 0.8 - s * 1.2, 92], [x - 0.8 - s * 1.2, 92], [x - 3.2 - s * 0.4, 82]], W.TAND, {"glad": 1, "rond": 2.5, "rand": 0.5, "val": 1})

func _snor_en_neus() -> void:
	var op: float = {"blij": -1.0, "lacht": -2.0, "schrik": -1.5, "sip": 1.5}.get(gevoel, 0.0)
	var k := W.SNOR
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * 1, 63], [44 + s * 10, 61 + op * 0.5], [44 + s * 20, 64 + op], [44 + s * 27.5, 72 + op * 1.5], [44 + s * 31, 82 + op * 2.0], [44 + s * 26, 80.5 + op * 1.6], [44 + s * 25, 84.5 + op * 1.6], [44 + s * 20, 79.5 + op], [44 + s * 17.5, 82 + op], [44 + s * 12.5, 76.5], [44 + s * 8.5, 78], [44 + s * 3, 73.5]], k, {"glad": 1, "rond": 3.5, "rand": 0.3, "val": 2})
		for q: Array in [[8, 68, 9, 73], [13, 67.5, 15.5, 74], [18, 69, 21.5, 76], [23, 72, 26.5, 79]]: d.lijn(44 + s * q[0], q[1] + op, 44 + s * q[2], q[3] + op * 1.4, W.SNOR_D)
		for q: Array in [[6, 66.5], [10, 64.8], [7.5, 70.0]]: d.px(int(43.5 + s * q[0]), int(q[1] + d.dy), W.SNOR_D.darkened(0.25))
	_neus(44, 62.5, 7.0, 4.2, Color("#6B4340"))

## Borstelige witte wenkbrauwen, in elk gevoel.
func _wenkbrauwen(q: Array) -> void:
	var st: Array = {"neutraal": [-5.5, 8.0], "blij": [-7.5, 10.0], "lacht": [-7.5, 10.0], "sip": [-5.5, 24.0], "schrik": [-10.0, 10.0], "boos": [-3.5, -18.0]}.get(gevoel, [-5.5, 8.0])
	for s: float in [-1.0, 1.0]:
		var h: float = st[0] - (3.0 if gevoel == "denkt" and s > 0.0 else 0.0)
		d.bol(44 + s * (q[0] + 0.5), q[1] - q[3] + h + 1.5, 7.0, 2.9, W.SNOR, {"hoek": s * float(st[1]), "e": 2.1, "rand": 0.4})
		for i in 2: d.lijn(44 + s * (q[0] - 2.0 + i * 4.0), q[1] - q[3] + h + 0.5, 44 + s * (q[0] - 1.0 + i * 4.4), q[1] - q[3] + h + 2.0, W.SNOR_D)

const BELLEN := {"neutraal": [[78.5, 58, 3.5], [82.5, 47, 4.5], [76.5, 37, 2.5]], "blij": [[78.5, 57, 4.0], [83, 46, 3.0], [77, 36, 4.5], [83, 27, 2.5]], "lacht": [[79, 57, 4.5], [83, 46, 3.0], [76, 38, 3.5], [82, 27, 4.5], [76, 18, 2.5]],
	"schrik": [[78, 56, 4.5], [84, 48, 3.0], [76, 43, 3.5], [82, 34, 4.5], [76, 24, 3.0], [83, 17, 3.5]], "sip": [], "denkt": [[79, 51, 7.5]], "boos": [[78.5, 58, 2.5]]}

## De pijp in zijn mondhoek, met sop erin.
func _pijp() -> void:
	var s := 1.5 if gevoel == "sip" else -1.5 if gevoel == "lacht" else 0.0
	d.hoeken([[53, 74.5 + s], [60, 74.8 + s], [67, 77.2], [74, 77.0], [75, 80.0], [66, 80.6], [59, 78.0 + s], [53, 77.0 + s]], W.PIJP_D, {"rond": 1.5, "rand": 0.4, "val": 1})      # de steel gaat over zijn snor heen naar zijn mondhoek
	d.hoeken([[71.5, 64], [85.5, 64], [85, 75], [81, 80], [75, 80], [72, 75]], W.PIJP, {"glad": 1, "rond": 3.0, "rand": 0.4, "val": 1})
	d.bol(78.5, 64.5, 7.2, 2.8, W.PIJP.lightened(0.14), {"rand": 0.3})
	d.bol(78.5, 64.2, 5.2, 1.9, W.SOP, {"toon": Doek.VLAK})
	for q: Array in BELLEN[gevoel]: _bel(q[0], q[1], q[2])

func _bel(cx: float, cy: float, r: float) -> void:
	var kl: Dictionary = W.BEL
	var rijen: Array = W.bel(r)
	var n := rijen.size()
	for y in n: for x in n:
		var c: String = rijen[y][x]
		if c != ".": d.px(roundi(cx - n * 0.5) + x, roundi(cy - n * 0.5 + d.dy) + y, kl[c], false)

func _pet() -> void:
	var y := 30.0 + float({"schrik": -4.5, "sip": 2.5, "lacht": -1.5, "blij": -0.5}.get(gevoel, 0.0))
	d.hoeken([[16, y - 13], [25, y - 21], [44, y - 24], [63, y - 21], [72, y - 13], [68, y - 4], [20, y - 4]], W.WIT, {"glad": 1, "rond": 7.0, "rand": 0.3})
	d.hoeken([[20, y - 8], [68, y - 8], [67, y + 2], [21, y + 2]], W.JAS, {"rond": 3.0, "rand": 0.3, "val": 2})
	d.hoeken([[20.5, y - 1.0], [67.5, y - 1.0], [67, y + 1.6], [21, y + 1.6]], W.GOUD, {"rond": 1.0, "op": true})
	d.hoeken([[22, y + 1.5], [33, y - 1], [55, y - 1], [66, y + 1.5], [60, y + 7.0], [44, y + 9.0], [28, y + 7.0]], W.JAS_D, {"glad": 1, "rond": 3.0, "rand": 0.4, "val": 3})
	d.lijn(33, y + 2.0, 50, y + 1.2, W.JAS.lightened(0.12))
	# een gouden anker
	d.lijn(43.5, y - 8.5, 43.5, y - 2.5, W.GOUD, 1); d.lijn(44.5, y - 8.5, 44.5, y - 2.5, W.GOUD.darkened(0.14), 1)
	d.lijn(41, y - 7, 47, y - 7, W.GOUD); d.boog(44, y - 4.6, 4.5, -2.6, W.GOUD, 2); d.stip(44, y - 9.4, 1.6, 1.4, W.GOUD)

## Nadenken: een vin met een gouden streep tegen zijn slagtand.
func _poot() -> void:
	d.dy = 0.0
	d.bol(23, 92, 7.4, 13, C["b"], {"hoek": 30.0, "rand": 0.8, "val": 1})
	d.hoeken([[4, 92], [13, 86], [22, 97], [6, 99]], W.JAS, {"rand": 0.4, "rond": 3.0})
	d.lijn(13, 87, 20, 96, W.GOUD, 2)
