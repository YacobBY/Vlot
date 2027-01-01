# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van de vent, naar het ding `vent` van de waslijntuin: een kaal hoofd van stof met een stiksel, drie plukken haar, een rode neus, een grote snor, en het rode vest waar hij eigenlijk uit bestaat.
## Hij kijkt boos als hij gewoon kijkt. Bij sip (het is koud aan de lijn) hangt zijn snor naar beneden, en staan zijn wenkbrauwen andersom.
const SNOR := Color("#A97049")
const WOL := Color("#D2564B")
const WOL_D := Color("#A93C40")

func maten() -> Dictionary:
	return {"oog": [10.5, 50.0, 4.6, 5.6], "mond": [76.5, 6.5], "hoed": [30.0, 20.0], "hals": [88.0, 16.0], "wang": [18.5, 62.0], "trek": []}

func lijf() -> void:
	d.bol(44, 86, 14, 12, C["d"], {"e": 2.4})
	d.bol(44, 124, 36, 40, WOL, {"e": 2.6})
	for x in range(8, 81): if posmod(x, 6) < 2: for y in range(84, 98): if (x + y * 2) % 3: d.px(x, y, WOL.darkened(0.10))
	d.hoeken([[32, 82], [56, 82], [44, 98]], C["d"], {"op": true, "rond": 2.0})
	for s: float in [-1.0, 1.0]: d.hoeken([[44 + s * 11, 80], [44 + s * 18, 80], [44 + s * 5, 99], [44 - s * 1, 99]], WOL_D, {"op": true, "rand": 0.3, "rond": 2.0})

func kop(m: Dictionary) -> void:
	var haar := SNOR
	for q: Array in [[38, 27, 33, 15, 26, 13], [44, 25, 44, 12, 49, 7], [50, 27, 55, 16, 62, 15]]:
		for j in 2:
			d.lijn(q[j * 2], q[j * 2 + 1], q[j * 2 + 2], q[j * 2 + 3], haar, 3, false)
			d.lijn(q[j * 2] + 1, q[j * 2 + 1], q[j * 2 + 2] + 1, q[j * 2 + 3], haar, 3, false)
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 27.5, 54, 7.5, 9.0, C["b"] if s > 0 else C["d"], {"rand": 0.4})
		d.bol(44 + s * 28.0, 54.5, 3.6, 5.0, C["d"], {"op": true})
	d.bol(44, 54, 26.5, 31.0, C["b"], {"e": 2.25, "val": 3})
	for i in 46:                                             # het stiksel: hij is van stof
		if i % 2: continue
		var a := TAU * i / 46.0
		d.px(int(44 + cos(a) * 23.2), int(54 + sin(a) * 27.6 + d.dy), C["d"])
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 18.5, 61, 5.4, 3.6, C["e"], {"op": true, "plat": 0.6})
	_ogen(m)
	_mond(m)
	_ventsnor()
	d.bol(44, 60.5, 6.2, 5.6, C["e"], {"e": 2.1, "rand": 0.4, "val": 1})
	d.stip(46.0, 58.6, 1.7, 1.1, Color("#F9C9BE"))

func _wenkbrauwen(_q: Array) -> void:
	var q: Array = {"blij": [39.0, 38.0], "lacht": [38.5, 37.5], "sip": [37.0, 42.5], "schrik": [35.0, 36.5], "denkt": [38.0, 41.5]}.get(gevoel, [43.5, 37.0])      # [binnenkant, buitenkant]
	if gevoel == "boos": q = [45.5, 36.0]
	for s: float in [-1.0, 1.0]:
		var bij := -3.0 if gevoel == "denkt" and s > 0.0 else 0.0
		d.hoeken([[44 + s * 4.5, q[0] - 2.2 + bij], [44 + s * 13, (q[0] + q[1]) * 0.5 - 3.4 + bij], [44 + s * 20, q[1] - 1.6 + bij], [44 + s * 20, q[1] + 1.8 + bij], [44 + s * 13, (q[0] + q[1]) * 0.5 + 1.4 + bij], [44 + s * 4.5, q[0] + 2.6 + bij]], SNOR.darkened(0.14), {"glad": 1, "rond": 1.6, "rand": 0.3})

## Twee grote punten. Is hij trots, dan krullen ze op; rilt hij, dan hangen ze.
func _ventsnor() -> void:
	var laag: float = {"sip": 11.0, "schrik": 3.0, "blij": -3.0, "lacht": -3.5, "boos": 1.5}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:
		d.hoeken([[44 + s * -0.5, 64.5], [44 + s * 9, 62.5], [44 + s * 18, 65 + laag * 0.5], [44 + s * 26.5 - absf(laag) * 0.5 * s, 66.5 + laag], [44 + s * 23 - absf(laag) * 0.4 * s, 71.5 + laag], [44 + s * 13, 73 + laag * 0.35], [44 + s * 4, 71.5], [44 + s * -0.5, 70.5]], SNOR, {"glad": 1, "rond": 2.4, "rand": 0.45, "val": 2})
		for i in 4: d.lijn(44 + s * (6 + i * 4), 65.5 + laag * i * 0.10, 44 + s * (8 + i * 4), 70 + laag * i * 0.14, SNOR.darkened(0.16))

func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[58, 92], [70, 89], [78, 99], [60, 99]], WOL, {"rand": 0.5, "rond": 3.0})
	d.bol(61, 88, 6.6, 6.0, C["b"], {"rand": 0.5, "val": 1})
