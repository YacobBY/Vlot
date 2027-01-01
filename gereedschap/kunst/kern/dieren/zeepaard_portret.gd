# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_portret.gd"
## Het portret van Zeepaard, hoort bij zeepaard.gd: een rond lichtblauw gezicht met een snuit die naar je toe wijst, een rood toom met gouden knoopjes, een roze kroontje met vijf punten, en naast hem de gouden stang van de draaimolen.
## Zijn vinnen zitten waar een ander oren heeft, en doen mee: omhoog als hij blij is, slap als hij sip is. Zijn kroontje ook.
const Zeepaard := preload("res://kern/dieren/zeepaard.gd")

func maten() -> Dictionary:
	return {"oog": [14.5, 49.0, 5.4, 6.6], "mond": [72.0, 6.0], "hoed": [34.0, 22.0], "hals": [88.0, 16.0], "wang": [21.5, 60.0], "trek": ["blos"]}

func lijf() -> void:
	# de stang, met een wit lint eromheen
	d.hoeken([[70.5, -2], [78.5, -2], [78.5, 99], [70.5, 99]], Zeepaard.GOUD, {"rond": 3.0, "rand": 0.4})
	for i in 9: d.hoeken([[70.5, 7 + i * 12], [78.5, 1 + i * 12], [78.5, 5 + i * 12], [70.5, 11 + i * 12]], Zeepaard.WIT, {"op": true, "rond": 1.0})
	d.bol(44, 117, 24, 40, C["b"], {"e": 2.4, "rand": 0.3})
	d.bol(44, 117, 14, 34, C["l"], {"op": true, "e": 2.4, "plat": 0.3})
	for i in 2: d.boog(44, 89 + i * 5, 12.0 + i * 0.5, -2.0, (C["l"] as Color).darkened(0.16))

## Een vin als een oor: een waaiertje met drie stralen.
func _vin(s: float) -> void:
	var st := oor if oor != "scheef" else ("perk" if s > 0.0 else "rust")
	var q: Array = {"perk": [29.0, 42.0, 38.0], "hang": [28.0, 64.0, 128.0], "plat": [30.0, 52.0, 78.0]}.get(st, [30.0, 52.0, 64.0])
	var h := deg_to_rad(float(q[2]))
	var as_ := Vector2(s * sin(h), -cos(h))
	var dw := Vector2(-as_.y, as_.x)
	var m := Vector2(44 + s * float(q[0]), q[1])
	var p: Array = []
	for w: Array in [[-10.0, 2.0], [-2.0, 7.5], [5.0, 9.0], [7.0, 4.5], [10.0, 0.0], [7.0, -4.5], [5.0, -9.0], [-2.0, -7.5], [-10.0, -2.0]]:
		var v: Vector2 = m + as_ * w[0] + dw * w[1]
		p.append([v.x, v.y])
	d.hoeken(p, C["e"], {"glad": 1, "rond": 3.0, "rand": 0.45})
	for k: float in [-0.5, 0.0, 0.5]:
		var a := m - as_ * 5.0
		var b := m + as_ * 6.0 + dw * k * 11.0
		d.lijn(a.x, a.y, b.x, b.y, C["t"])

## Zijn kroontje: een vin met vijf spitse punten, met een inham ertussen, die in zijn geheel overhelt.
func _kroon() -> void:
	var scheef: float = {"hang": 24.0, "plat": -10.0, "scheef": 12.0}.get(oor, 0.0)
	var hoog: float = {"hang": 0.74, "plat": 0.8, "perk": 1.10}.get(oor, 1.0)
	if gevoel == "schrik": hoog = 1.25
	var p: Array = [[31.0, 36.0]]
	for i in 9:
		var u := (i - 4) / 4.0
		var h := deg_to_rad(u * 44.0 + scheef * (1.0 - absf(u) * 0.4))
		var l := (20.0 - absf(u) * 6.0) * hoog * (1.0 if i % 2 == 0 else 0.60)
		p.append([44 + u * 9.0 + sin(h) * l, 34.0 + absf(u) * 2.0 - cos(h) * l])
	p.append([57.0, 36.0])
	d.hoeken(p, C["e"], {"rond": 3.0, "rand": 0.5})
	for i: int in [0, 2, 4, 6, 8]: d.lijn(44 + (i - 4) * 2.2, 35.0, lerpf(44 + (i - 4) * 2.2, p[i + 1][0], 0.72), lerpf(35.0, p[i + 1][1], 0.72), C["t"])

func kop(m: Dictionary) -> void:
	for s: float in [-1.0, 1.0]: _vin(s)
	_kroon()
	d.bol(44, 50, 25.5, 21.0, C["b"], {"e": 2.3, "val": 4})
	d.bol(44, 60, 24.5, 14.5, C["b"], {"e": 2.25, "plat": 0.45, "val": 2})
	for q: Array in [[28.0, 38.0, 1.9, 1.5], [60.0, 38.0, 1.9, 1.5], [33.5, 34.5, 1.4, 1.1], [54.5, 34.5, 1.4, 1.1]]: d.stip(q[0], q[1], q[2], q[3], C["d"])
	_ogen(m)
	# zijn snuit, die naar je toe wijst, met het toom eromheen
	d.bol(44, 66.5, 14.5, 11.0, C["b"], {"e": 2.2, "rand": 0.45, "val": 2})
	d.bol(44, 67.5, 13.6, 10.4, Zeepaard.ROOD, {"e": 2.2, "rand": 0.35})
	d.bol(44, 69.5, 12.0, 9.0 + open_ * 0.25, C["b"], {"e": 2.2, "rand": 0.3})
	d.bol(44, 71.5 + open_ * 0.15, 9.8, 7.0 + open_ * 0.35, C["l"], {"e": 2.2, "rand": 0.3})
	for s: float in [-1.0, 1.0]:
		d.bol(44 + s * 13.4, 64.5, 2.6, 2.6, Zeepaard.GOUD, {"rand": 0.5})
		d.stip(44 + s * 3.4, 67.0, 1.0, 1.3, (C["l"] as Color).darkened(0.45))
	_mond(m)

func _mondkleur() -> Color: return Color("#8C5A5E")

## Een klein mondje aan het eind van zijn snuit: dicht een lachje, open een rondje.
func _mond_zelf(m: Dictionary, _laag: float) -> void:
	var y: float = m["mond"][0]
	var k := _mondkleur()
	if mond == 0 and gevoel != "lacht":
		match gevoel:
			"sip": d.boog(44, y + 2.5, 4.4, 2.2, k, 1)
			"boos": d.boog(44, y + 2.0, 4.4, 1.2, k, 2)
			"denkt": d.lijn(41, y + 2.0, 47, y + 1.0, k, 1)
			"schrik": d.stip(44, y + 1.8, 2.2, 2.4, MOND_D)
			"blij": d.boog(44, y, 5.2, -2.8, k, 1)
			_: d.boog(44, y + 0.5, 4.4, -1.8, k, 1)
		return
	var hoog := 1.6 + open_ * 0.42
	d.stip(44, y + 1.4 + open_ * 0.15, 3.4 + open_ * 0.22 + (1.0 if gevoel == "lacht" else 0.0), hoog, MOND_D)
	if open_ > 3.0: d.stip(44, y + 1.8 + open_ * 0.38, 2.4, hoog * 0.34, TONG)

func _oog(x: float, y: float, rx: float, ry: float, s: float) -> void:
	super(x, y, rx, ry, s)
	var bruin := Art.rgb(OOG)
	for iy in range(maxi(0, floori(y + d.dy - ry - 4)), ceili(y + d.dy + ry + 5)):
		for ix in range(maxi(0, floori(x - rx - 5)), mini(Doek.B, ceili(x + rx + 5))):
			if d.kl[iy * Doek.B + ix] == bruin: d.kl[iy * Doek.B + ix] = Art.rgb(Color("#2F3550"))

## Nadenken: met een vin tegen zijn snuit.
func _poot() -> void:
	d.dy = 0.0
	d.hoeken([[52, 99], [56, 86], [63, 79], [71, 82], [70, 92], [62, 99]], C["e"], {"glad": 1, "rand": 0.55, "rond": 3.0, "val": 1})
	for q: Array in [[58, 94, 62, 83], [61, 95, 67, 85]]: d.lijn(q[0], q[1], q[2], q[3], C["t"])
