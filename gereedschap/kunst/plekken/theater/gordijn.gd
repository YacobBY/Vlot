# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het rode gordijn. stand "dicht", "half" of "open": twee helften, met evenveel plooien als ze smaller worden. Bovenaan hangt altijd de lambrekijn, met gouden franje.
const Vel := preload("res://plekken/bibliotheek/vel.gd")
const R := preload("res://plekken/bibliotheek/rijen.gd")
const M := preload("maten.gd")
const Art := preload("res://kern/art.gd")
const Ruis := preload("res://kern/ruis.gd")
const PLOOI := 8                                 ## plooien per helft

## Het doek is het lichtst onderaan, bij het voetlicht, en donker onder de lambrekijn.
static func licht(x: int, y: int) -> float:
	var af := clampf(Vector2((x - 135.0) / 150.0, (y - 226.0) / 168.0).length(), 0.0, 1.0)
	return -0.3 + 2.5 * af * af

static func doek(p := {}) -> Art.Plaat:
	var v := Vel.new()
	var stand: String = p.get("stand", "dicht")
	var q: Array = M.OPEN
	var half: float = (q[2] - q[0]) / 2.0
	for kant: int in [-1, 1]:
		var muur: float = q[0] if kant < 0 else q[2]
		for y in range(q[1] - 4, q[3]):
			var f: float = float(y - q[1]) / (q[3] - q[1])
			var w: float = half + 1.0
			if stand == "half": w = 58.0 + 7.0 * sin(f * 2.6) - 5.0 * f
			elif stand == "open":                            # opgebonden: smal op tweederde, en dan waaiert hij uit
				var knik := clampf((f - 0.62) / 0.38, 0.0, 1.0)
				w = lerpf(34.0, 17.0, pow(clampf(f / 0.62, 0.0, 1.0), 1.5)) + 9.0 * pow(knik, 0.7)
			elif stand == "beweegt": w = half + 1.0 - 3.0 * sin(PI * clampf((f - 0.5) * 2.0, 0.0, 1.0)) * float(kant > 0)
			for i in int(ceil(w)):
				var x := int(muur) - kant * i - int(kant > 0)
				var u := (i + 0.5) / w                       # 0 bij de muur, 1 in het midden
				var fase := u * PLOOI + 0.10 * sin(f * 3.0 + u * 9.0) * (1.0 if stand == "dicht" else 2.0)
				var g := fase - floorf(fase)
				if kant < 0: g = 1.0 - g                     # het licht komt van rechts
				var t := 2 if g < 0.16 else 3 if g < 0.40 else 4 if g < 0.62 else 5 if g < 0.80 else 7 if g < 0.90 else 6
				if stand != "dicht" and stand != "beweegt": t += int(g > 0.5)
				var rij: Array = R.ROOD
				var onder: int = q[3] - y
				if onder <= 9 and onder > 4: rij = R.GOUD; t = clampi(t, 2, 6) - int(onder == 9)
				elif onder <= 4: rij = R.GOUD; t = (3 if posmod(x, 2) == 0 else 5) + int(onder == 1)
				elif onder in [13, 14]: rij = R.GOUD; t = t + 1
				if onder == 10 or onder == 15 or onder == 12: t += 1
				if i == int(ceil(w)) - 1: t = 7
				v.zet(x, y, rij, t)
		if stand == "open":                                  # het gouden koord met een kwast
			var ky: int = q[1] + int((q[3] - q[1]) * 0.62)
			v.slinger([[muur, ky - 4], [muur - kant * 9, ky + 2], [muur - kant * 18, ky - 1]], 3.2, R.GOUD, 2)
			v.ov(muur - kant * 14, ky + 4, 2.6, 2.6, R.GOUD, 2)
			v.vh([[muur - kant * 14 - 2, ky + 6], [muur - kant * 14 + 2, ky + 6], [muur - kant * 14 + 3.4, ky + 16], [muur - kant * 14 - 3.4, ky + 16]], R.GOUD, func(x: int, _y: int) -> int: return 3 + posmod(x, 2) * 2)
	return v.plaat(Vector2i(135, 224), licht)

## De lambrekijn: zes bogen rood fluweel met gouden franje, en kwasten ertussen. Hij hangt voor het doek en voor de decors.
static func lambrekijn(_p := {}) -> Art.Plaat:
	var v := Vel.new()
	var q: Array = M.OPEN
	var b: float = (q[2] - q[0]) / 6.0
	for x in range(q[0], q[2]):
		var u: float = fposmod(x + 0.5 - q[0], b) / b
		var diep: float = 17.0 + 13.0 * sin(PI * u)
		for y in range(q[1] - 4, int(q[1] + diep) + 5):
			var d := Vector2(maxf(0.0, maxf(q[0] + 20.0 - x - 0.5, x + 0.5 - q[2] + 20.0)), maxf(0.0, q[1] + 20.0 - y - 0.5))
			if d.x > 0.0 and d.y > 0.0 and d.length() > 20.0 or y < q[1]: continue       # de ronde hoeken van de lijst
			var rest: float = q[1] + diep - y
			if rest > 0.0:
				var boog := fposmod((y - q[1]) / (diep / 17.0) * 0.30 + 0.6 * absf(u - 0.5), 1.0)
				v.zet(x, y, R.ROOD, (2 if boog < 0.22 else 3 if boog < 0.55 else 5 if boog < 0.85 else 6) + int(u < 0.12 or u > 0.88) * 2)
			elif rest > -2.0: v.zet(x, y, R.GOUD, 2)
			else: v.zet(x, y, R.GOUD, 3 if posmod(x, 2) == 0 else 5)
	for i in range(1, 6):
		var x: float = q[0] + b * i
		v.ov(x, q[1] + 17, 3.2, 3.2, R.GOUD, 2, {"bol": true})
		v.vh([[x - 2, q[1] + 20], [x + 2, q[1] + 20], [x + 3.4, q[1] + 30], [x - 3.4, q[1] + 30]], R.GOUD, func(px: int, _y: int) -> int: return 3 + posmod(px, 2) * 2)
	return v.plaat(Vector2i(135, 224), func(_x: int, y: int) -> float: return 1.0 + 0.6 * clampf((58.0 - y) / 14.0, 0.0, 1.0))
