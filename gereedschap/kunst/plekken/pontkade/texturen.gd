# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de pontkade: grote kadestenen, de muur met wier, het dek van de steiger, de palen eronder, en een plas.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["steen", "rand", "muur", "dek", "palen", "plas", "nat"]
const STEMPELS := {"grasje": [".h.h", "Gg.g", ".GG."], "schelpje": [".ww.", "wsws", ".ss."], "wiertje": ["m..m.", ".mMm.", "..Mm."], "steentje": ["ss", "SS"], "veertje": ["ww", ".W"]}
const STEEN := [Color("#E7DFD3"), Color("#D9CFC4"), Color("#CABFB8"), Color("#B8ADAB"), Color("#988E93"), Color("#7C7480")]
const DEK := [Color("#E4D2B8"), Color("#D0BA9F"), Color("#B9A18A"), Color("#9B8475"), Color("#78665F")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"nat": return _steen(p, zaad).lerp(Palet.GROT[3], 0.30)
		"rand":
			var s := p.x - p.y + 400
			if posmod(s, 19) == 0: return STEEN[5]
			if posmod(s, 19) in [3, 16] and Ruis.punt(floori(s / 19.0), 1, zaad) > 0.3 and (p.x + p.y) % 7 == 0: return STEEN[5]
			var t := Ruis.punt(floori(s / 19.0), 3, zaad)
			return STEEN[0].lerp(STEEN[1], t) if Ruis.punt(p.x, p.y, zaad + 3) > 0.10 else STEEN[2]
		"muur": return _muur(px, zaad)
		"dek": return _dek(p, zaad)
		"palen": return _palen(px, zaad)
		"plas":
			var v := Ruis.vlek(px.x + px.y * 0.5, px.y * 2.6, 17.0, zaad)
			return Color("#E4E8DA") if v > 0.70 else (Color("#BCD1D8") if v > 0.42 else Color("#A0BCCB"))
	return _steen(p, zaad)

## Grote, oude stenen van ongelijke lengte, met gras en zand in de voegen.
static func _steen(p: Vector2i, zaad: int) -> Color:
	var rij := floori(p.y / 9.0)
	var x := p.x + Ruis.heel(rij, 2, zaad) % 37
	var breed := 13 + Ruis.heel(rij, 7, zaad) % 4
	var nr := floori(x / float(breed))
	var ry := posmod(p.y, 9)
	var rx := posmod(x, breed)
	if ry == 0 or rx == 0: return STEEN[4] if Ruis.vlek(p.x, p.y, 6.0, zaad + 9) < 0.66 else Palet.MOS[4].lerp(STEEN[4], 0.35)
	var t := Ruis.punt(nr, rij, zaad)
	var c: Color = STEEN[1] if t > 0.45 else (STEEN[2] if t > 0.14 else STEEN[2].lerp(STEEN[3], 0.5))
	if t > 0.88: c = STEEN[0].lerp(STEEN[1], 0.5)
	if ry == 1 or rx == breed - 1: c = c.lerp(STEEN[0], 0.35)
	if Ruis.punt(p.x, p.y, zaad + 4) < 0.05: c = c.lerp(STEEN[4], 0.4)
	var v := Ruis.wolk(p.x, p.y, 28.0, zaad + 5)
	if v > 0.61: c = c.lerp(Palet.GROT[3], 0.15)
	elif v > 0.56: c = c.lerp(Palet.GROT[3], 0.07)
	return c

static func _muur(px: Vector2i, zaad: int) -> Color:
	var y := -px.y
	if y < 3: return STEEN[1] if y < 2 else STEEN[5]
	var rij := y / 6
	var x := px.x + (9 if rij & 1 else 0)
	var t := Ruis.punt(floori(x / 18.0), rij, zaad + 9)
	var c: Color = STEEN[3].lerp(STEEN[4], 0.2 + t * 0.6)
	if y % 6 == 5 or posmod(x, 18) == 0: c = STEEN[5]
	var wier := Ruis.vlek(px.x, 2.0, 7.0, zaad + 11) * 7.0
	if y > 16 - wier: c = c.lerp(Palet.MOS[5], 0.6) if (px.x + y) % 3 else Palet.MOS[4]
	if y > 20: c = Color("#3E5F6B")
	return c

## Verweerde planken, dwars op de steiger.
static func _dek(p: Vector2i, zaad: int) -> Color:
	var nr := floori(p.y / 6.0)
	var rest := posmod(p.y, 6)
	if rest == 0: return DEK[4]
	var c: Color = DEK[1].lerp(DEK[2], Ruis.punt(nr, 1, zaad))
	if rest == 1: c = c.lerp(DEK[0], 0.5)
	if posmod(p.x, 13) in [2, 11] and rest == 3: return DEK[4]
	var nerf := Ruis.punt(rest + nr * 11, (p.x + rest * 7) >> 3, zaad + 5)
	if nerf < 0.10: c = c.lerp(DEK[3], 0.45)
	elif nerf > 0.94: c = c.lerp(DEK[0], 0.6)
	return c

## Onder de steiger: een balk, en palen met wier en mosselen, met donker water ertussen.
static func _palen(px: Vector2i, zaad: int) -> Color:
	var diep := -px.y
	if diep < 4: return DEK[3] if diep > 1 else DEK[2]
	if diep == 4: return DEK[4].lerp(Palet.GROT[5], 0.5)
	var x := posmod(px.x, 18)
	if x < 5:
		if diep > 13 + (x * 5) % 4: return Palet.MOS[5] if (x + diep) % 3 else Palet.GROT[4]
		return DEK[3] if x > 3 else (DEK[3].lerp(DEK[4], 0.5) if x > 0 else DEK[4])
	if diep > 11 and Ruis.punt((px.x + diep * 5) >> 3, diep, zaad) < 0.24: return Color("#4C7488")
	return Color("#33505F") if diep < 11 else Color("#3A5C6E")
