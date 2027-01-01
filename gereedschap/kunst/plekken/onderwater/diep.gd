# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het water van het meer, van binnen gezien: bovenaan de onderkant van het wateroppervlak, dat met zijn rimpels wegloopt in de verte; eronder steeds blauwer water, schimmen van heuveltjes en planten, en de bodem.
## Alles in pixels van het beeld; een lange telefoon ziet ook nog rij -120 tot 0.
const Ruis := preload("res://kern/ruis.gd")
const K := preload("res://plekken/onderwater/kwast.gd")
const B := 270
const H := 360
const EIND := 158                       ## hier begint de bodem
const SPIEGEL := 62.0                   ## op deze rij is het wateroppervlak zo ver weg dat je het niet meer ziet
const ZON := Vector2(214, -46)          ## waar het licht vandaan komt

static var WATER: Array = K.rij(["#F6FFF2", "#D5F5E6", "#A9E5DB", "#7DD0CF", "#5AB7C0", "#449EB0", "#368AA3", "#2C7794", "#256584", "#1F5575"])
static var BODEM: Array = K.rij(["#FFF7D2", "#F7EBBD", "#EADAA8", "#D6CA9C", "#BABC96", "#97A993", "#759590", "#58818C", "#437085", "#36607A"])

## De toon van het water op een plek: boven licht, onder diep, en het lichtst waar de zon erdoor komt.
static func water_toon(x: float, y: float) -> float:
	var t := 2.0 + 3.6 * clampf((y + 30.0) / 150.0, 0.0, 1.3) + 0.5 * clampf((y + 120.0) / 120.0, 0.0, 1.0)
	var d := (Vector2(x, y) - ZON).length()
	t -= 2.3 * clampf(1.0 - d / 210.0, 0.0, 1.0)
	return t + (Ruis.wolk(x, y * 2.2, 60.0, 4) - 0.5) * 0.7

static func water(x: int, y: int) -> Color:
	var t := water_toon(x, y)
	if y < SPIEGEL - 3:
		# de onderkant van het water: een plafond in de verte, met een net van licht erin
		var ver := 62.0 / (SPIEGEL + 4.0 - y)
		var u := (x - 150.0) * ver / 34.0
		var w := ver * 9.0
		var n := K.net(u + (Ruis.vlek(u, w, 0.9, 5) - 0.5) * 0.9, w + (Ruis.vlek(u, w, 0.8, 6) - 0.5) * 0.7, 12, 0.0)
		var sterk := clampf((SPIEGEL - y) / 44.0, 0.0, 1.0)
		if n < 0.055 + 0.05 * sterk: t -= 1.0 + 1.5 * sterk
		elif n < 0.16: t -= 0.7 * sterk
		elif n > 0.55: t += 0.7 * sterk
	return K.toon(WATER, clampf(t, 0.0, 9.0), x, y)

## Hoe licht de bodem is: een plas zonlicht in het midden, donker naar de randen, en in de verte opgelost in het water.
static func bodem(x: int, y: int) -> Color:
	var d := Vector2((x - 146.0) / 150.0, (y - 262.0) / 98.0)
	var t := 1.5 + 5.0 * pow(clampf(d.length(), 0.0, 1.5), 1.7)
	t += (Ruis.wolk(x, y * 2.0, 26.0, 7) - 0.5) * 1.7
	# ribbels in het zand, dichter op elkaar in de verte
	var r := pow(maxf(1.0, y - 128.0), 0.86) * 0.98 + Ruis.vlek(x, y * 1.6, 30.0, 3) * 5.2 + Ruis.vlek(x + 90.0, y, 11.0, 9) * 1.3
	var f := fposmod(r, 5.4)
	var vast := Ruis.vlek(x, y * 2.0, 19.0, 21)
	if vast > 0.34:
		if f < 1.0: t += 0.95
		elif f < 2.1: t -= 0.55
	var h := Ruis.heel(x, y, 6) % 260
	if h == 0: t += 2.0
	elif h == 1: t -= 1.2
	var c := K.toon(BODEM, clampf(t, 0.0, 9.0), x, y)
	var weg := clampf((206.0 - y) / 52.0, 0.0, 1.0)
	if weg > 0.0:
		var s := minf(1.0, (floorf(weg * 7.0) + (0.5 if (x + y) % 2 else 0.0)) / 7.0)
		c = c.lerp(WATER[clampi(roundi(water_toon(x, EIND)), 0, 9)], s * 0.94)
	return c

## Schimmen in de verte: drie lagen heuveltjes met planten erop, elke laag wat dichterbij en wat donkerder dan het water erachter.
static func schimmen(plek) -> void:
	for laag in 3:
		var bij: float = [0.7, 1.35, 2.0][laag]
		var voet: int = [150, 156, 164][laag]
		var zet := func(x: int, y: int) -> void: if x >= 0 and x < B: plek.punt(x, y, K.toon(WATER, clampf(water_toon(x, y) + bij, 0.0, 8.4), x, y))
		for x in B:
			var top: float = voet - 6.0 - [13.0, 17.0, 14.0][laag] * Ruis.wolk(x + laag * 300.0, 0.0, [44.0, 52.0, 38.0][laag], 11 + laag)
			if laag == 2: top += 16.0 * clampf(1.0 - absf(x - 120.0) / 90.0, 0.0, 1.0)
			for y in range(int(top), voet + 8): zet.call(x, y)
		for i in [24, 20, 16][laag]:                       # linten: een bosje hier en daar
			var x0 := Ruis.heel(i, 3, 30 + laag) % 290 - 10.0
			if laag == 2 and x0 > 70.0 and x0 < 196.0: continue
			var lang: float = [18.0, 30.0, 44.0][laag] * (0.5 + 0.8 * Ruis.punt(i, 4, 30 + laag))
			for s in 2 + i % 3:
				var b0: float = x0 + s * [2.4, 3.6, 5.0][laag]
				var l: float = lang * (0.6 + 0.6 * Ruis.punt(i, 9 + s, 5))
				for j in int(l):
					var t := j / l
					var m: float = b0 + sin(t * 3.6 + i + s * 0.5) * (1.0 + 4.0 * t) * [0.6, 1.0, 1.3][laag]
					var dik: float = [0.6, 1.0, 1.7][laag] * (1.0 if t < 0.6 else 1.15 - 0.95 * (t - 0.6) / 0.4)
					for px in range(roundi(m - dik), roundi(m + dik) + 1): zet.call(px, int(voet - 8 - j))

## De kleur van iets onder water: wat koeler, en hoe verder weg hoe meer het in het water oplost. Lampen en goud blijven zoals ze zijn.
static func nat(c: Color, _x: int, y: int, bij := 0.0) -> Color:
	var t := 0.07 + 0.25 * clampf((238.0 - y) / 120.0, 0.0, 1.0) * clampf((y - 10.0) / 120.0, 0.25, 1.0) + bij       # vlak onder het oppervlak is het weer licht
	t = clampf(roundf(t * 16.0) / 16.0, 0.0, 0.8)
	var w: Color = WATER[clampi(roundi(water_toon(135.0, y)) + 1, 2, 6)]
	return Color(c.r * 0.93, c.g * 0.99, minf(1.0, c.b * 1.02), c.a).lerp(Color(w, c.a), t)
