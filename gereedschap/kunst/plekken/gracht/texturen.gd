# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de gracht (en van de andere plekken in Monding): klinkers, hardsteen langs het water, de kademuur en het water zelf.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["klinker", "rand", "muur", "water", "stoep", "plas", "put", "nat"]
const STEMPELS := {"grasje": [".h.h", "Gg.g", ".GG."], "blaadje": ["oO"], "blaadje2": ["y.", ".Y"], "snipper": ["ww", "W."], "kruimel": ["Z"]}

const GRACHT := [Color("#EAF1DC"), Color("#C9DFD3"), Color("#9DC3C1"), Color("#7BAAB0"), Color("#62939F"), Color("#507D8D"), Color("#43697B"), Color("#39586B")]
const KLINKER := [Color("#E3C7AF"), Color("#D8B7A0"), Color("#CBA692"), Color("#BB9485"), Color("#A5817A")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"klinker": return _klinker(p, zaad)
		"nat": return _klinker(p, zaad).lerp(Palet.GROT[3], 0.30)
		"rand":
			var s := posmod(p.x - p.y + 400, 11)
			if s == 0: return Palet.ROTS[3]
			var t := Ruis.punt(floori((p.x - p.y + 400) / 11.0), 3, zaad)
			var c: Color = Palet.STEEN[1].lerp(Palet.ROTS[1], 0.5)
			if t > 0.7: c = c.lerp(Palet.STEEN[0], 0.35)
			elif t < 0.25: c = c.lerp(Palet.STEEN[2], 0.5)
			return c if Ruis.punt(p.x, p.y, zaad + 3) > 0.12 else c.lerp(Palet.ROTS[2], 0.35)
		"stoep":
			var t := Ruis.punt(floori(p.x / 7.0), floori(p.y / 7.0), zaad)
			if posmod(p.x, 7) == 6 or posmod(p.y, 7) == 6: return Palet.ROTS[2].lerp(Palet.STEEN[2], 0.4)
			return Palet.STEEN[1].lerp(Palet.PLEISTER[2], 0.5 if t > 0.5 else 0.3)
		"muur": return _muur(px, zaad)
		"plas":                                                              # een plas: de lucht, op zijn kop
			var v := Ruis.vlek(px.x + px.y * 0.5, px.y * 2.6, 17.0, zaad)
			return Color("#DCE6DC") if v > 0.70 else (Color("#B7CFD9") if v > 0.42 else Color("#9DBBCD"))
		"put":                                                               # een putdeksel van ijzer
			return Color("#6F7488") if (p.x + p.y) % 3 == 0 or (p.x - p.y + 300) % 4 == 0 else Color("#8C90A0")
	return _water(px, zaad)

## Klinkers in halfsteensverband; hier en daar een andere steen, en grote zachte vlekken waar het nog nat is.
static func _klinker(p: Vector2i, zaad: int) -> Color:
	var rij := floori(p.y / 4.0)
	var x := p.x + (4 if rij & 1 else 0)
	var naad := posmod(p.y, 4) == 0 or posmod(x, 8) == 0
	var t := Ruis.punt(floori(x / 8.0) + 1000, rij, zaad)
	var c: Color = KLINKER[1]
	if t > 0.80: c = KLINKER[0]
	elif t < 0.20: c = KLINKER[2]
	elif t < 0.25: c = KLINKER[1].lerp(Palet.STEEN[3], 0.35)
	if naad: c = c.lerp(KLINKER[4], 0.45)
	var nat := Ruis.wolk(p.x, p.y, 30.0, zaad + 5)
	if nat > 0.60: c = c.lerp(Palet.GROT[3], 0.16)
	elif nat > 0.55: c = c.lerp(Palet.GROT[3], 0.08)
	return c

## De kademuur: rijen steen, onderaan nat en groen. px.y = pixels onder de rand (onder nul).
static func _muur(px: Vector2i, zaad: int) -> Color:
	var y := -px.y
	if y < 3: return Palet.STEEN[1].lerp(Palet.ROTS[1], 0.5) if y < 2 else Palet.ROTS[3]
	var rij := y / 4
	var x := px.x + (6 if rij & 1 else 0)
	var t := Ruis.punt(floori(x / 12.0), rij, zaad + 9)
	var c: Color = Palet.BAKSTEEN[2].lerp(Palet.ROTS[3], 0.45 if t > 0.4 else 0.65)
	if y % 4 == 3 or posmod(x, 12) == 0: c = c.lerp(Palet.ROTS[5], 0.4)
	var mos := Ruis.vlek(px.x, 2.0, 9.0, zaad + 11) * 5.0
	if y > 13 - mos: c = c.lerp(Palet.MOS[4], 0.55)
	if y > 17: c = Palet.MOS[5].lerp(Palet.GROT[4], 0.5)
	return c

## Stil, diep water: liggende vlekken die langs het beeld lopen. In het midden, onder de open lucht, is het lichter dan voor de huizen.
static func _water(px: Vector2i, zaad: int) -> Color:
	var sx := px.x + Ruis.vlek(px.x, px.y * 3.0, 23.0, zaad + 6) * 24.0
	var v := Ruis.vlek(sx, px.y * 3.4, 44.0, zaad) * 0.62 + Ruis.vlek(sx, px.y * 4.4, 17.0, zaad + 5) * 0.38
	var open := clampf(1.0 - absf(px.x + 2 - px.y * 0.05) / 74.0, 0.0, 1.0)
	var i := 4.6 - v * 2.4 - open * 1.5
	var lang := 9
	var k := px.x + Ruis.heel(0, px.y, zaad) % 40
	var stap := Ruis.heel(floori(k / float(lang)), px.y, zaad + 8) % 100
	var in_streep := posmod(k, lang)
	if stap < 13 and px.y % 3 == 0 and in_streep < 3 + stap % 5: i -= 1.0
	elif stap > 92 and px.y % 2 == 0 and in_streep < 5: i += 1.0
	return GRACHT[clampi(int(i), 1, 6)]
