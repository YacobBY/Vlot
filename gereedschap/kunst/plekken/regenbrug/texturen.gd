# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de regenbrug, in gewone kleuren: de nacht komt er in plek.gd overheen. Natte kinderkopjes, platen langs de leuning, de zijkant met de bogen, en zwart water.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["keien", "platen", "brugmuur", "kademuur", "water", "plas"]
const KEI := [Color("#E4DAD2"), Color("#CCC0BB"), Color("#B5A9A8"), Color("#9C9096"), Color("#7C7180"), Color("#625A6C")]
const MUUR := [Color("#D8CCC0"), Color("#C0B3AB"), Color("#A89B98"), Color("#8E8287"), Color("#726876"), Color("#585064")]
const ZWART := [Color("#8594B4"), Color("#5B6A8C"), Color("#3E4A69"), Color("#2C3650"), Color("#222A41"), Color("#1A2135")]
const X1 := 96                     ## de buitenkant van de brug; gelijk met plek.gd
const DIEP := 50                   ## zo ver ligt het water onder de brug, in pixels
const BOOG := 74                   ## hier is het midden van de boog die je ziet, langs z; ze staan om de 44
const STRAAL := 17.0

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"platen":
			var t := Ruis.punt(floori(p.y / 11.0), 1, zaad)
			if posmod(p.y, 11) == 0: return KEI[5]
			var c: Color = KEI[1].lerp(KEI[2], t)
			if posmod(p.y, 11) == 1: c = KEI[0].lerp(c, 0.5)
			return c if Ruis.punt(p.x, p.y, zaad + 2) > 0.10 else KEI[3]
		"brugmuur": return _brug(X1 - 1 - p.x, -px.y, px, zaad)
		"kademuur": return _steen(px.x, -px.y, zaad)
		"water": return _water(px, zaad)
		"plas": return Color("#8C97B4") if Ruis.vlek(px.x + px.y * 0.5, px.y * 2.6, 15.0, zaad) > 0.5 else Color("#76829F")
	return _keien(p, zaad)

## Kinderkopjes: bolle steentjes in rijen dwars op de brug, elk met een lichte kant waar het nat is.
static func _keien(p: Vector2i, zaad: int) -> Color:
	var rij := floori(p.y / 4.0)
	var x := p.x + (rij % 2) * 3 + Ruis.heel(rij, 4, zaad) % 2
	var nr := floori(x / 5.0)
	var ry := posmod(p.y, 4)
	var rx := posmod(x, 5)
	if ry == 0 or rx == 0: return KEI[5] if (ry == 0) != (rx == 0) else Palet.GROT[5]
	var t := Ruis.punt(nr, rij, zaad)
	var c: Color = KEI[2] if t > 0.35 else KEI[3]
	if t > 0.84: c = KEI[1]
	if ry == 1 and rx in [3, 4]: c = c.lerp(KEI[0], 0.62)                # de glans
	elif ry == 3: c = c.lerp(KEI[4], 0.35)
	if Ruis.wolk(p.x, p.y, 24.0, zaad + 5) > 0.60: c = c.lerp(KEI[4], 0.35)
	return c

static func _steen(x: int, diep: int, zaad: int) -> Color:
	var rij := diep / 7
	var k := x + (10 if rij & 1 else 0)
	var t := Ruis.punt(floori(k / 20.0), rij, zaad + 9)
	var c: Color = MUUR[2].lerp(MUUR[3], t)
	if t > 0.85: c = MUUR[1]
	if diep % 7 == 6 or posmod(k, 20) == 0: c = MUUR[5]
	elif diep % 7 == 0: c = c.lerp(MUUR[0], 0.3)
	if diep > DIEP - 14 and Ruis.vlek(x, diep * 2.0, 8.0, zaad + 11) > 0.42 - (diep - DIEP + 14) * 0.03: c = c.lerp(Palet.MOS[5], 0.6)
	return c

## De zijkant van de brug. z = hoe ver langs de brug, diep = pixels onder de straat.
static func _brug(z: int, diep: int, px: Vector2i, zaad: int) -> Color:
	var u := posmod(z - BOOG + 22, 44) - 22 + 0.5 * posmod(px.x, 2)
	var v := (DIEP - diep) / 2.0
	var d := Vector2(u, v * 1.02).length()
	if d < STRAAL:                                                       # onder de boog: donker, met links nog een stukje van de binnenkant
		var binnen := Vector2(u - 4.5, v * 1.05 + 1.5).length()
		if binnen > STRAAL - 0.5: return MUUR[4] if diep % 7 != 6 else MUUR[5]
		if binnen > STRAAL - 4.0: return MUUR[5]
		if v < 5.0 and Ruis.punt(px.x / 5, diep, 3) < 0.30: return ZWART[3]
		return ZWART[5]
	if d < STRAAL + 4.0:                                                 # de stenen van de boog
		var a := atan2(v, u) * 7.4
		if fposmod(a, 1.0) < 0.14: return MUUR[5]
		return MUUR[0] if int(a + 20.0) % 2 else MUUR[1]
	if d < STRAAL + 4.8: return MUUR[5]
	if diep < 7: return MUUR[1] if diep > 1 and diep < 6 else MUUR[4]                # een band onder de leuning
	return _steen(px.x, diep, zaad)

## Zwart water met een paar liggende strepen.
static func _water(px: Vector2i, zaad: int) -> Color:
	var v := Ruis.vlek(px.x, px.y * 4.0, 40.0, zaad) * 0.6 + Ruis.vlek(px.x, px.y * 5.0, 15.0, zaad + 5) * 0.4
	var i := 5 if v < 0.52 else 4
	var s := floori((px.x + Ruis.heel(0, px.y, zaad) % 40) / 9.0)
	var t := Ruis.punt(s, px.y, zaad + 8)
	if t > 0.93: i -= 2
	elif t > 0.84: i -= 1
	return ZWART[clampi(i, 1, 5)]
