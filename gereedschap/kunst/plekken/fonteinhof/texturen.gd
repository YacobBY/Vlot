# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het fonteinhofje. "eigen/hof": dezelfde keien als op het praatplein, met mos in de voegen langs de randen; "eigen/kring": platte stenen om de fontein;
## "eigen/gevel": warm pleisterwerk met hier en daar baksteen erdoor; "eigen/muur": een oude tuinmuur.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Plein := preload("res://plekken/praatplein/texturen.gd")
const H := preload("res://plekken/telefooncel/hulp.gd")
const SOORTEN := ["hof", "kring", "gevel", "muur"]
const FONTEIN := Vector2(56, 42)
const MOS := [Color("#C9D98C"), Color("#AEC478"), Color("#8FAB69"), Color("#718F5E"), Color("#587558")]
const STEMPELS := {"plukje": [".h.", "gGg"], "grasje": ["g.", "gG"], "mosje": [".gg.", "gGGg", ".GG."], "blaadje": [".g", "gG"], "blaadje2": ["Yy", ".Y"]}

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"kring": return _kring(px, zaad)
		"gevel": return _gevel(px, zaad)
		"muur": return _muur(px, zaad)
	var c: Color = Plein.kleur(p, px, zaad, "plein").lerp(Color("#E4D6CF"), 0.22)
	var rand := minf(minf(p.x, p.y) / 9.0, absf(Vector2(p).distance_to(FONTEIN) - 33.0) / 9.0)
	var w := Ruis.wolk(p.x, p.y, 11.0, zaad + 7)
	if w > 0.52 + 0.20 * clampf(rand, 0.0, 1.4): c = c.lerp(MOS[1 if Ruis.punt(p.x, p.y, 4) > 0.4 else 2], 0.55 if Ruis.punt(p.x, p.y, 5) > 0.35 else 0.25)
	return c

## Per beeldpunt gerekend, niet per voxel: anders worden de voegen links en rechts van de fontein streepjeslijnen.
static func _kring(px: Vector2i, zaad: int) -> Color:
	var q := Vector2((px.y - 0.5 + (px.x + 0.5) / 2.0) / 2.0, (px.y - 0.5 - (px.x + 0.5) / 2.0) / 2.0) - FONTEIN
	var d := q.length()
	var n := q.angle() / TAU * 26.0 + 30.0
	var nr := floori(n)
	if (n - nr) * TAU * d / 26.0 < 0.62 or absf(d - 31.2) < 0.45: return Palet.ROTS[2].lerp(MOS[2], 0.30)
	var c: Color = Palet.ZAND[0].lerp(Palet.STEEN[1], 0.30 + 0.3 * Ruis.punt(nr, 1, zaad))
	return c.lerp(MOS[1], 0.4) if Ruis.wolk(px.x, px.y * 2.0, 16.0, 3) > 0.66 else c

static func _gevel(px: Vector2i, zaad: int) -> Color:
	var a := px.x
	var y := px.y
	var c := Color("#F6DDA8")
	var w := Ruis.wolk(a, y * 1.2, 30.0, zaad + 2)
	if w > 0.60: c = Color("#F1D297")
	elif w < 0.32: c = Color("#FAE8BF")
	var b := Ruis.wolk(a + 90, y, 22.0, zaad + 12)
	if b > 0.66 or y < 5 + int(Ruis.punt(a / 5, 1, 3) * 7.0):                # baksteen waar het pleister weg is
		var rij := y / 5
		var s := a + (5 if rij & 1 else 0)
		c = Color("#E0A183") if Ruis.punt(s / 10, rij, 3) > 0.45 else Color("#D08D72")
		if y % 5 == 0 or s % 10 == 0: c = Color("#EAC9A0")
	elif b > 0.645: c = Color("#DDBB86")
	if y < 12 and Ruis.punt(a / 2, y / 2, 9) < 0.5 - y * 0.04: c = c.lerp(MOS[2], 0.6)
	return c

static func _muur(px: Vector2i, zaad: int) -> Color:
	var a := px.x
	var y := px.y
	var rij := y / 8
	var schuif := Ruis.heel(rij, 1, zaad) % 20
	var x := a + schuif
	var nr := x / 17
	var in_x := x % 17
	var breuk := 5 + Ruis.heel(nr, rij, zaad + 2) % 7                       # soms twee stenen in een vak
	var half := Ruis.punt(nr, rij, zaad + 5) > 0.55
	var S := [Color("#EBDCCB"), Color("#DCCABB"), Color("#CDB9AF"), Color("#BDA8A4")]
	var st := nr * 2 + int(half and in_x >= breuk)
	var c: Color = S[Ruis.heel(st, rij, zaad + 3) % 3]
	var voeg := y % 8 == 0 or in_x == 0 or (half and in_x == breuk)
	if voeg: c = S[3].lerp(MOS[3], 0.55 if Ruis.wolk(a, y, 15.0, 6) > 0.5 else 0.0)
	elif y % 8 == 7 or in_x == 16: c = c.lerp(Color("#FFF8EA"), 0.45)
	elif y % 8 == 1: c = c.lerp(S[3], 0.35)
	if Ruis.wolk(a * 0.8, y * 1.6, 13.0, zaad + 8) > 0.63 + 0.0022 * absf(y - 44): c = MOS[2] if Ruis.punt(a, y, 2) > 0.5 else MOS[1]
	return c
