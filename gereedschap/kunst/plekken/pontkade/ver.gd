# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat ver weg ligt bij de pontkade: de zee tot de einder, de bui links, het zonnepad, de vuurtoren op zijn rots, en de overkant met zijn huisjes.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")

const EINDER := 120
const ZON := Vector2i(206, 78)
const TOREN := Vector2i(128, 121)          ## de voet van de vuurtoren
const ZEE := [Color("#F4F3DF"), Color("#D3E4DB"), Color("#A9CCCD"), Color("#83B4BD"), Color("#669CAB"), Color("#518499"), Color("#436F87"), Color("#385D75")]

## De huisjes aan de overkant: [x, breed, hoog tot het dak, kleur, dak, hoe ver boven de einder]. De bakker heeft een hoge schoorsteen.
const HUIZEN := [[176, 9, 7, 0, 0, 1], [187, 8, 9, 1, 1, 2], [197, 11, 7, 2, 0, 2], [210, 9, 10, 0, 2, 3], [221, 13, 8, 1, 0, 3], [236, 8, 11, 2, 1, 3], [246, 11, 8, 0, 0, 2], [259, 9, 9, 1, 2, 2]]
const MUREN := [["#F7EAD0", "#E3D0B6"], ["#EBC9AE", "#D3AC97"], ["#E4E3DA", "#CBCAC8"]]
const DAKEN := [["#CC8676", "#AF6B64"], ["#8C9BB2", "#717F9A"], ["#B9846A", "#9A6B5B"]]

## De zee: lange platte strepen, dichtbij breder en donkerder. `x`, `y` in pixels.
static func zee(x: int, y: int) -> Color:
	var diep := y - EINDER
	if diep <= 0: return ZEE[2]
	var t := 1.7 + 3.5 * pow(clampf(diep / 190.0, 0.0, 1.0), 0.62)
	var schaal := 1.0 + diep * 0.030
	t += (Ruis.vlek(x / schaal, diep * 5.0 / schaal, 17.0, 3) - 0.5) * 1.7
	t += (Ruis.vlek(x / schaal + 50.0, diep * 9.0 / schaal, 9.0, 5) - 0.5) * 1.0
	var breed := 4 + diep / 9
	var s := floori((x + Ruis.heel(y, 1, 3) % 97) / float(breed))
	var golf := Ruis.punt(s, y, 8)
	if golf > 0.955: t -= 2.0
	elif golf > 0.88: t -= 0.9
	elif golf < 0.07: t += 1.0
	return ZEE[clampi(int(t), 0, 7)]

## Hoe hard de zon hier op het water glinstert, 0 tot 1.
static func pad(x: int, y: int, stand := 0) -> float:
	var diep := y - EINDER
	if diep < 1: return 0.0
	var half := 5.0 + diep * 0.20
	var d := absf(x - ZON.x - diep * 0.05) / half
	if d > 1.0: return 0.0
	var breed := 3 + diep / 14
	var s := floori((x + Ruis.heel(y, 2, 3) % 97) / float(breed))
	return 1.0 if Ruis.punt(s, y, 40 + stand) > 0.45 + d * 0.5 + diep * 0.0034 else 0.0

## De overkant en de vuurtoren, op een vel van 270 x 70 met de einder op rij 64. `uit`: de ramen waar een lichtje hoort komen hierin.
static func overkant(uit: Array) -> Image:
	var img := Image.create_empty(270, 70, false, Image.FORMAT_RGBA8)
	var zet := func(x: int, y: int, k: Color) -> void: if x >= 0 and x < 270 and y >= 0 and y < 70: img.set_pixel(x, y, k)
	# het land: duinen, met helm erop
	for x in 270:
		var rand := clampf((x - 150) / 34.0, 0.0, 1.0)
		var land := rand * rand * (3.0 - 2.0 * rand) * 6.0 + (Ruis.wolk(x, 0.0, 15.0, 6) - 0.45) * 5.0 * rand
		if x > 226: land += (x - 226) * 0.10
		for y in range(0, int(ceilf(land))):
			var k: Color = Palet.ZAND[3] if y < 1 else (Palet.MOS[3] if y > land - 2.0 else Palet.MOS[4].lerp(Palet.ZAND[4], 0.35))
			zet.call(x, 64 - y, k.lerp(Color("#CFD6D3"), 0.28))
	# huisjes, van achter naar voren
	for i in HUIZEN.size():
		var q: Array = HUIZEN[i]
		var voet: int = 64 - q[5]
		var m: Array = MUREN[q[3]]
		var d: Array = DAKEN[q[4]]
		for y in q[2]: for x in q[1]: zet.call(q[0] + x, voet - y, Color(m[0] if x > q[1] / 3 else m[1]))
		for y in q[1] / 2 + 1: for x in range(y - 1, q[1] - y + 1): zet.call(q[0] + x, voet - q[2] - y, Color(d[0] if x > q[1] / 2 else d[1]))
		if i == 4:                                                       # de bakker
			for y in 13: for x in 2: zet.call(q[0] + 9 + x, voet - q[2] - y, Color("#A9776A") if x else Color("#8F6159"))
		elif i % 2 == 0: for y in 5: zet.call(q[0] + q[1] - 3, voet - q[2] - y - 1, Color("#A9776A"))
		zet.call(q[0] + q[1] / 2, voet, Color("#6C6E86"))
		zet.call(q[0] + q[1] / 2, voet - 1, Color("#6C6E86"))
		for r: Vector2i in ([Vector2i(2, 4), Vector2i(q[1] - 3, 4)] if q[2] < 9 else [Vector2i(2, 4), Vector2i(q[1] - 3, 4), Vector2i(q[1] / 2, 8)]):
			for a in 2:
				zet.call(q[0] + r.x, voet - r.y - a + 1, Color("#7C86A0"))
				uit.append(Vector2i(q[0] + r.x, voet - r.y - a + 1 - 64))
	# de rots en de vuurtoren
	for x in range(-17, 18):
		var hoog := 5.0 * (1.0 - pow(absf(x) / 17.0, 1.6)) + (Ruis.punt(x / 2, 1, 4) - 0.5) * 2.0
		for y in int(maxf(0.0, hoog)): zet.call(TOREN.x + x, 64 - y, Color("#A9A4AC") if x + y > 2 else Color("#8A8796"))
	for y in 30:
		var half := lerpf(4.2, 2.7, y / 30.0)
		for x in range(-5, 6):
			if absf(x) > half: continue
			var rood := int(y / 6.0) % 2 == 1
			var u := x / half
			var k: Color = (Color("#D98877") if u > -0.2 else Color("#B8665F")) if rood else (Color("#FFF8EA") if u > -0.1 else Color("#D9D2D2"))
			zet.call(TOREN.x + x, 60 - y, k.lerp(Color("#D9DDD8"), 0.16))
	for x in range(-4, 5): zet.call(TOREN.x + x, 30, Color("#6F7086"))
	for y in 5: for x in range(-2, 3): zet.call(TOREN.x + x, 29 - y, Color("#6F7086") if absi(x) == 2 else Color("#F3E6B8"))
	for y in 4: for x in range(-3 + y, 4 - y): zet.call(TOREN.x + x, 24 - y, Color("#C8766A") if x > -1 else Color("#A95E5A"))
	return img

## De bui die links boven zee hangt: schuine strepen onder een donkere wolk.
static func bui(plek, x0: int, x1: int, y0: int, kleur: Color) -> void:
	for y in range(y0, EINDER):
		var t := float(y - y0) / (EINDER - y0)
		for x in range(x0 - 20, x1 + 10):
			var s := x + y * 0.42
			var rand := minf(s - x0 - y0 * 0.42, x1 + y0 * 0.42 - s) / 22.0
			if rand <= 0.0: continue
			var v := Ruis.vlek(s, 4.0, 7.0, 12) * 0.6 + Ruis.vlek(s, 4.0, 2.6, 13) * 0.4
			if v > 0.44: plek.punt(x, y, kleur, snappedf(clampf(rand, 0.0, 1.0) * (0.50 if v > 0.58 else 0.28) * (1.0 - t * 0.35), 0.07))
