# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## "eigen/straat": de hele grond van de praatstraat in een keer. Van de gevels af: stoeptegels, een stoeprand, een goot, natte keien in bogen, en aan de
## overkant hetzelfde terug. Alles volgt de bocht uit maten.gd. De keien zijn per pixel gerekend (niet per voxel): zo blijven hun voegen dun en rond.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const M := preload("res://plekken/praatstraat/maten.gd")
const SOORTEN := ["straat"]

const KEI := [Color("#BEB2BC"), Color("#B5A9B7"), Color("#C6BABE"), Color("#AFA3B4"), Color("#BBAFBB")]
const VOEG := Color("#968A9F")
const TEGEL := [Color("#E3D8D0"), Color("#D9CDC9"), Color("#E9DFD3"), Color("#D3C7C8")]
const WAAIER := 18.0                     ## zo breed is een boog van keien

static func kleur(p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	var u := p.x - M.boog(p.y)
	if u < M.STOEP or u >= M.OVERSTOEP: return _stoep(p, u, zaad)
	if u < M.STOEP + 1.6 or u >= M.OVERSTOEP - 1.6:                       # de stoeprand, in lange stenen
		return Color("#C9BEC2") if posmod(p.y + int(u > 30.0) * 5, 11) == 0 else Color("#F1E9E2")
	var f := _op_de_grond(px)
	u = f.x - M.boog(f.y)
	if u < M.GOOT or u >= M.OVER:                                        # de goot: donker, met een dun straaltje water
		var midden := absf(u - (M.GOOT - 0.7 if u < 30.0 else M.OVER + 0.7))
		if midden < 0.45 and Ruis.vlek(f.y, 3.0, 9.0, zaad + 4) > 0.34: return Color("#B4CBDD")
		return Color("#8D839E") if midden < 1.0 else Color("#9A90AB")
	return _kei(f, px, zaad)

## De plek in voxels onder het midden van een pixel.
static func _op_de_grond(px: Vector2i) -> Vector2:
	var x := px.x + 0.5
	var y := px.y - 0.5
	return Vector2((y + x / 2.0) / 2.0, (y - x / 2.0) / 2.0)

## Welke kei ligt hier: [nummer langs, nummer opzij, hoe ver van een voeg].
static func _steen(f: Vector2, zaad: int) -> Array:
	var u := f.x - M.boog(f.y) - M.GOOT
	var baan := floori(u / WAAIER)
	var d := u - (baan + 0.5) * WAAIER
	var langs := f.y + d * d * 0.070 + baan * 2.0                        # elke rij buigt door, als een waaier
	var rij := floori(langs / 4.4)
	var opzij := d + WAAIER / 2.0 + (rij & 1) * 2.4 + Ruis.punt(rij, baan, zaad) * 1.2
	var nr := floori(opzij / 4.9)
	return [nr + baan * 40, rij, minf(langs - rij * 4.4, opzij - nr * 4.9)]

static func _kei(f: Vector2, _px: Vector2i, zaad: int) -> Color:
	var s := _steen(f, zaad)
	if s[2] < 0.55: return VOEG
	var c: Color = KEI[Ruis.heel(s[0], s[1], zaad + 2) % KEI.size()]
	if Ruis.wolk(f.x, f.y, 24.0, zaad + 5) > 0.56: c = c.lerp(Color("#A69AB0"), 0.30)            # hier is het natter
	var boven := _steen(f - Vector2(0.5, 0.5), zaad)                      # een pixel hoger: is dat de voeg, dan vangt deze rand licht
	if boven[2] < 0.55 or boven[0] != s[0] or boven[1] != s[1]:
		return c.lerp(Color("#FFF4E4"), 0.50 if Ruis.punt(s[0], s[1], zaad + 9) < 0.28 else 0.22)
	var onder := _steen(f + Vector2(0.5, 0.5), zaad)
	if onder[2] < 0.55 or onder[0] != s[0] or onder[1] != s[1]: return c.lerp(VOEG, 0.28)
	return c

static func _stoep(p: Vector2i, u: float, zaad: int) -> Color:
	var a := floori(u / 5.0) if u < 30.0 else floori((u - M.OVERSTOEP) / 8.0) + 20
	var maat := 9 if u < 30.0 else 12
	var schuif := (a & 1) * maat / 2
	var i := floori((p.y + schuif) / float(maat))
	var c: Color = TEGEL[Ruis.heel(a, i, zaad + 1) % 4]
	var rest := u - (a * 5.0 if u < 30.0 else (a - 20) * 8.0 + M.OVERSTOEP)
	if rest < 1.0 or posmod(p.y + schuif, maat) == 0: return c.lerp(Color("#A79AA8"), 0.42)
	if Ruis.wolk(p.x, p.y, 17.0, zaad + 8) > 0.60: c = c.lerp(Color("#C3B8C2"), 0.35)
	return c
