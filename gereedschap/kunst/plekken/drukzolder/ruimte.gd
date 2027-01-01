# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zolder zelf, recht van voren met een verdwijnpunt: je kijkt onder het dak door naar de topgevel met het ronde raam. De gevel is een vijfhoek; vloer, lage wanden en dakvlakken
## lopen van zijn randen naar ons toe. `waar(x, y)` zegt van elke pixel op welk vlak hij ligt, hoe dichtbij (f: 1 = tegen de gevel, groter = dichterbij) en waar langs de rand (t).
const Vel := preload("vel.gd")
const R := preload("rijen.gd")
const Ruis := preload("res://kern/ruis.gd")

const OOG := Vector2(135, 104)                          ## het verdwijnpunt: ooghoogte, dus ook de einder van de zee
const GEVEL := [[34, 200], [34, 150], [135, 4], [236, 150], [236, 200]]      ## linksonder, met de klok mee
const RAAM := Vector2(135, 92)
const STRAAL := 37.0                                     ## van het glas
const VLOER := 200
const BOVEN := 120

enum {GEVELVLAK, LWAND, LDAK, RDAK, RWAND, GROND}

## [vlak, f, t]
static func waar(x: float, y: float) -> Array:
	var d := Vector2(x, y) - OOG
	if d.length() < 0.01: return [GEVELVLAK, 0.0, 0.0]
	for i in 5:
		var a := Vector2(GEVEL[i][0], GEVEL[i][1]) - OOG
		var b := Vector2(GEVEL[(i + 1) % 5][0], GEVEL[(i + 1) % 5][1]) - OOG
		var e := b - a
		var n := d.cross(e)
		if absf(n) < 1e-6: continue
		var s := a.cross(e) / n                          # OOG + d * s ligt op de rand
		var t := a.cross(d) / n
		if s <= 0.0 or t < 0.0 or t > 1.0: continue
		var f := 1.0 / s
		if f <= 1.0: return [GEVELVLAK, f, 0.0]
		return [i + 1, f, t * e.length()]
	return [GEVELVLAK, 0.0, 0.0]

static func _val(af: float) -> float:
	var t := clampf(1.0 - af, 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)

## Hoe vol het daglicht door het ronde raam hier op de vloer valt, 0 tot 1.
static func zonlicht(x: float, y: float) -> float:
	if y < VLOER + 4: return 0.0
	var f := (y - OOG.y) / (VLOER - OOG.y)
	var u := (x - OOG.x) / f
	var w := 1.0 - 1.0 / f
	var q := Vector2(u / 38.0, (w - 0.405) / 0.118)
	if q.length() > 1.06: return 0.0
	if q.length() > 1.0: return 0.45
	if absf(u) < 2.0 or absf(w - 0.405) < 0.007: return 0.35
	return 1.0

static func licht(x: int, y: int) -> float:
	var q := waar(x + 0.5, y + 0.5)
	var l := 2.1 + 1.9 * clampf((q[1] - 1.0) / 1.25, 0.0, 1.0)
	l -= 1.5 * _val((Vector2(x, y) - RAAM).length() / 104.0) * (1.0 if q[0] != GEVELVLAK else 0.75)
	if q[0] == GROND:
		l -= 1.0 * _val(Vector2((x - 135.0) / 130.0, (y - 262.0) / 78.0).length())
		l -= 2.2 * zonlicht(x + 0.5, y + 0.5)
	if y < 0: l += 0.8 * clampf(-y / 110.0, 0.0, 1.0)
	return maxf(-1.0, l)

static func teken() -> Vel:
	var v := Vel.new(270, 360 + BOVEN)
	for y in range(-BOVEN, 360):
		for x in 270:
			var q := waar(x + 0.5, y + 0.5)
			var k: Array = _vlak(q, x, y)
			v.zet(x, y + BOVEN, k[0], k[1])
	return v

static func _vlak(q: Array, x: int, y: int) -> Array:
	var f: float = q[1]
	var t: float = q[2]
	var w := 1.0 - 1.0 / maxf(f, 0.001)                  # 0 tegen de gevel, en zo ver naar ons toe
	match q[0]:
		GEVELVLAK:                                       # staande planken, met een balk dwars onder het raam
			if f > 0.955: return [R.BALK, 4]
			if y > 148 and y < 158: return [R.BALK, 1 if y == 149 else (5 if y > 155 else 3)]
			if y > 196: return [R.BALK, 4 if y > 197 else 2]
			var u := x - 135 + 500
			var nr := u / 13
			var in_ := u % 13
			var toon := 2 + int(Ruis.punt(nr, 0, 3) > 0.5)
			if in_ == 0: return [R.PLANK, 5]
			if in_ == 1: toon -= 1
			var k := floori(y / 27.0)
			if Ruis.punt(nr, k, 8) < 0.30:
				var kw := Vector2(in_ - 7, (y - k * 27 - 13) * 0.6).length()
				if kw < 1.0: return [R.PLANK, 6]
				if kw < 2.2: return [R.PLANK, toon + 2]
			if Ruis.punt(in_ + nr * 13, floori(y / 9.0), 5) < 0.10: toon += 1
			if y in [162, 190] and in_ in [3, 10]: return [R.PLANK, 6]
			if (Vector2(x + 0.5, y + 0.5) - RAAM).length() < STRAAL + 12.0 and (Vector2(x + 0.5, y + 0.5) - RAAM).length() > STRAAL + 7.0: toon += 2
			return [R.PLANK, toon]
		GROND:
			var nr := floori(t / 14.5)
			var in_ := t - nr * 14.5
			var stuk := floori((w + Ruis.punt(nr, 1, 4) * 0.3) / 0.19)
			var rest := (w + Ruis.punt(nr, 1, 4) * 0.3) - stuk * 0.19
			var toon := 2 + int(Ruis.punt(nr, stuk, 6) < 0.40) - int(Ruis.punt(nr, stuk, 6) > 0.86)
			if in_ < 0.95: return [R.PLANK, toon + 3]
			if in_ < 1.9: return [R.PLANK, toon - 1]
			if rest < 0.0045: return [R.PLANK, toon + 2]
			if rest > 0.012 and rest < 0.018 and (absf(in_ - 3.5) < 0.6 or absf(in_ - 11.5) < 0.6): return [R.PLANK, toon + 3]
			if Ruis.punt(nr * 9 + int(in_ * 0.8), int(w * 60.0), 11) < 0.09: toon += 1
			if w < 0.03: toon += 2 if w < 0.015 else 1
			return [R.PLANK, toon]
		LWAND, RWAND:                                    # de lage wanden onder het dak
			var nr := floori(w / 0.052)
			var toon := 4 + int(Ruis.punt(nr, q[0], 7) < 0.4)
			if w - nr * 0.052 < 0.006: return [R.BALK, 6]
			return [R.BALK, toon + (1 if q[0] == RWAND else 0)]
	# het dak: brede planken die van ons weg lopen, met om de zoveel een spant eroverheen
	var spant := fposmod(w - 0.045, 0.105)
	if w > 0.045 and spant < 0.030:
		if spant < 0.005: return [R.BALK, 0]                 # de kant naar het raam toe vangt licht
		if spant > 0.0265: return [R.BALK, 5]
		return [R.BALK, 2 if Ruis.punt(int(t) >> 3, int(w * 40.0), 2) > 0.14 else 3]
	var nr := floori(t / 15.5)
	var in_ := t - nr * 15.5
	var toon := 4 + int(Ruis.punt(nr, 1, 9 + q[0]) < 0.45)
	if w > 0.045 and spant < 0.045: toon += 1
	if in_ < 0.9: return [R.PLANK, toon + 1]
	if Ruis.punt(nr * 7 + int(in_ * 0.7), int(w * 46.0), 13) < 0.07: toon += 1
	return [R.PLANK, toon]
