# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van het marktplein: keien in kringen om de kiosk met een windroos erin, de stoep, de rand van de kade, de kademuur en het havenwater.
## Muur, water en plas komen uit plekken/gracht/texturen.gd: het is dezelfde stad.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Gracht := preload("res://plekken/gracht/texturen.gd")
const SOORTEN := ["plein", "nat", "stoep", "goot", "rand", "muur", "water", "plas"]
const STEMPELS := {"grasje": [".h.h", "Gg.g", ".GG."], "blaadje": ["oO"], "blaadje2": ["y.", ".Y"], "kruimel": ["Z"], "snipper": ["wW", ".w"]}

const MID := Vector2(49, 35)              ## het midden van de windroos: daar staat de kiosk
const KEI := [Color("#E2D0BF"), Color("#D5C0B0"), Color("#C8B1A5"), Color("#B9A19A"), Color("#9A8588")]
const ZAND := [Color("#F6EAD2"), Color("#EDDDC2"), Color("#E1CDB1")]
const LEI := [Color("#A3B0C4"), Color("#8FA0B8"), Color("#7F90AB")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"plein": return _plein(px, zaad)
		"nat": return _plein(px, zaad).lerp(Palet.GROT[3], 0.30)
		"stoep":
			var t := Ruis.punt(floori(p.x / 8.0), floori(p.y / 9.0), zaad)
			if posmod(p.y, 9) == 8 or p.x == 7: return Palet.ROTS[2].lerp(Palet.STEEN[2], 0.4)
			return Palet.STEEN[1].lerp(Palet.PLEISTER[2], 0.55 if t > 0.5 else 0.35)
		"goot": return Palet.ROTS[3].lerp(Palet.STEEN[3], 0.5) if posmod(p.y, 5) else Palet.ROTS[4].lerp(Palet.STEEN[3], 0.4)
	return Gracht.kleur(p, px, zaad, soort)

## In welke punt van de windroos je bent: 0 = geen, 1 = de lichte helft, 2 = de donkere helft. Vier lange punten (op het scherm recht omlaag, omhoog en opzij) en vier korte.
static func _roos(f: Vector2) -> int:
	var r := f.length()
	if r > 62.0: return 0
	var s := fposmod(f.angle() - PI / 4.0, TAU) / (PI / 4.0)
	var d := (s - roundf(s)) * PI / 4.0
	var lang := 62.0 if roundi(s) % 2 == 0 else 43.0
	var punt := Vector2(lang, 0)
	var keel := Vector2.from_angle(PI / 8.0) * 25.0
	if (keel - punt).cross(Vector2.from_angle(absf(d)) * r - punt) <= 0.0: return 0
	return 1 if d > 0.0 else 2

## Keien in kringen. Elke kring ligt een halve steen verschoven; de windroos heeft stenen van zand en van lei.
static func _plein(px: Vector2i, zaad: int) -> Color:
	var v := Vector2((px.y + px.x / 2.0) / 2.0, (px.y - px.x / 2.0) / 2.0)
	var f := v - MID
	var r := f.length()
	const B := 3.7
	var ring := floori(r / B)
	var n := maxi(6, roundi(TAU * (ring + 0.5) * B / 5.4))
	var t := fposmod(f.angle(), TAU) / TAU * n + (ring % 2) * 0.5
	var nr := floori(t)
	var toon := Ruis.punt(nr % n, ring, zaad)
	var voeg := r - ring * B < 0.72 or (t - nr) * 5.4 < 0.55
	var c: Color = KEI[1] if toon > 0.34 else KEI[2]
	if toon > 0.84: c = KEI[0]
	elif toon < 0.10: c = KEI[3]
	var w := _roos(f)
	if w == 1: c = ZAND[1] if toon > 0.3 else ZAND[2]
	elif w == 2: c = LEI[1] if toon > 0.3 else LEI[2]
	elif ring == 17: c = ZAND[1] if toon > 0.4 else ZAND[2]
	elif ring == 18: c = LEI[0] if toon > 0.5 else LEI[1]
	if w > 0 and toon > 0.86: c = ZAND[0] if w == 1 else LEI[0]
	if voeg: c = c.lerp(KEI[4], 0.50 if w == 0 else 0.34)
	var nat := Ruis.wolk(v.x, v.y, 30.0, zaad + 5)
	if nat > 0.62: c = c.lerp(Palet.GROT[3], 0.15)
	elif nat > 0.57: c = c.lerp(Palet.GROT[3], 0.07)
	return c
