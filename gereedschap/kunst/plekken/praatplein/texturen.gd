# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Texturen van het praatplein. "eigen/plein": keien in bogen, warm van het late licht; "eigen/stoep": lichte tegels langs het cafe;
## "eigen/kring": een lichte rand om de fontein; "eigen/kade": grote platte stenen langs de rivier.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["plein", "stoep", "kring", "kade"]
const BAAN := 28                     ## zo breed is een rij bogen
const FONTEIN := Vector2(45, -5)     ## het midden van de fontein, dezelfde plek als in plek.gd

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"stoep":
			if posmod(p.x, 9) == 8 or posmod(p.y, 9) == 8: return Palet.ROTS[1].lerp(Palet.ZAND[3], 0.3)
			return Palet.ZAND[0].lerp(Palet.STEEN[1], 0.35 if Ruis.punt(floori(p.x / 9.0), floori(p.y / 9.0), zaad) > 0.5 else 0.15)
		"kade":
			var rij := floori(p.y / 7.0)
			var x := p.x + (9 if rij & 1 else 0)
			if posmod(p.y, 7) == 6 or posmod(x, 18) == 17: return Palet.ROTS[2]
			return Palet.STEEN[1].lerp(Palet.ZAND[1], 0.55 if Ruis.punt(floori(x / 18.0), rij, zaad) > 0.45 else 0.3)
		"kring":                                          # ringen van lichte steen om de fontein, ook als die er niet is
			var q := Vector2(p) - FONTEIN
			var r := q.length()
			var ring := floori(r / 4.0)
			var n := maxi(1, roundi((ring * 4.0 + 2.0) * TAU / 8.0))
			var a := fposmod(q.angle() / TAU + 0.5 * (ring & 1) / n, 1.0) * n
			var naad := ring > 0 and (fposmod(r, 4.0) < 1.0 or (a - floorf(a)) * r * TAU / n < 1.0)
			var c: Color = Palet.ZAND[0].lerp(Palet.STEEN[1], 0.25 + 0.25 * (Ruis.heel(int(a), ring, zaad) % 3) / 2.0)
			return c.lerp(Palet.ROTS[2], 0.45) if naad else c
	return _plein(p, zaad)

static func _plein(p: Vector2i, zaad: int) -> Color:
	var voeg: Color = Palet.ROTS[2].lerp(Palet.ZAND[3], 0.35)
	var kol := floori(p.x / float(BAAN))
	var a := p.x - kol * BAAN
	var u := (a + 0.5) / BAAN * 2.0 - 1.0
	var boog := p.y + 8.0 * (1.0 - u * u)
	var rij := floori(boog / 4.0)
	var lang := a + (3 if rij & 1 else 0)
	var steen := floori(lang / 6.0) + kol * 9
	var naad := boog - rij * 4.0 < 1.0 or posmod(lang, 6) == 0
	var c: Color = Palet.ZAND[1].lerp(Palet.BAKSTEEN[0], 0.26)
	var t := Ruis.punt(steen, rij, zaad)
	if t > 0.84: c = c.lerp(Palet.ZAND[0], 0.5)
	elif t < 0.13: c = c.lerp(Palet.BAKSTEEN[1], 0.18)
	elif t < 0.22: c = c.lerp(Palet.STEEN[2], 0.20)
	if a == 0: return c.lerp(voeg, 0.45)
	if naad: return c.lerp(voeg, 0.38)
	return c.lerp(Palet.ROTS[1], 0.22) if Ruis.wolk(p.x, p.y, 30.0, zaad + 5) > 0.57 else c
