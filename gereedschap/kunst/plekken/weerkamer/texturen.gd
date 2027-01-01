# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van het weerkamertje: schrootjes in lichte verf, en een vloer van grote tegels in room en grijsblauw.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["wand", "vloer", "rand", "trede"]

const VERF := [Color("#F2EADB"), Color("#E6DCCB"), Color("#D8CDBE"), Color("#C2B7AE"), Color("#A59C9C")]
const ROOM := [Color("#F1E6D0"), Color("#E7DAC3"), Color("#DACBB4")]
const BLAUW := [Color("#BECCD2"), Color("#AFC0C9"), Color("#A0B3BF")]
const VOEG := Color("#8D9099")

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"wand":                                                             # staande schrootjes
			var x := posmod(px.x, 8)
			if x == 0: return VERF[3]
			var c: Color = VERF[0] if x == 1 else VERF[1]
			if Ruis.vlek(px.x * 0.6, px.y * 0.4, 15.0, zaad) > 0.72: c = c.lerp(VERF[2], 0.5)
			return c
		"rand":
			return Color("#5F7C8E") if posmod(p.x + p.y, 2) else Color("#56717F")
		"trede":                                                            # de trap naar beneden: bovenkant en zijkant van donker hout
			if px.y < -2 and posmod(px.y, 7) == 0: return Color("#4B343A")
			return Color("#8C6456") if Ruis.punt(p.x, p.y >> 2, zaad) > 0.2 else Color("#7C564C")
	# tegels, langs de assen gelegd: op het scherm ruiten. De voegen zijn een pixel dik
	const T := 11.0
	var v := Vector2((px.y + px.x / 2.0) / 2.0 + 0.25, (px.y - px.x / 2.0) / 2.0 + 0.25)
	var tx := floori(v.x / T)
	var tz := floori(v.y / T)
	var rx := fposmod(v.x, T)
	var rz := fposmod(v.y, T)
	if rx < 0.5 or rz < 0.5: return VOEG.lerp(ROOM[2], 0.48)
	var t := Ruis.punt(tx, tz, zaad)
	var rij: Array = ROOM if posmod(tx + tz, 2) == 0 else BLAUW
	var c: Color = rij[1 if t > 0.3 else 2]
	if t > 0.82: c = rij[0]
	if rx < 1.1 or rz < 1.1: c = c.lerp(rij[0], 0.55)
	elif rx > T - 0.6 or rz > T - 0.6: c = c.lerp(VOEG, 0.16)
	var slijt := Ruis.wolk(p.x, p.y, 15.0, zaad + 4)
	if slijt > 0.66: c = c.lerp(Color("#8C8592"), 0.14)
	if Ruis.punt(p.x, p.y, zaad + 8) < 0.012: c = c.lerp(VOEG, 0.4)
	return c
