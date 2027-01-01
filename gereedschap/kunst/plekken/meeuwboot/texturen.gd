# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de boot van Meeuw: de huid van binnen (oude verf, naden, spanten), de vloer van losse delen, en een plasje.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["huid", "vloer", "plas", "nat", "kleed"]
const STEMPELS := {"snipper": ["wW"], "knijper": ["eE", "e."], "spijker": ["S"]}

const VERF := [Color("#A9C2BA"), Color("#93B0AA"), Color("#7F9F9B"), Color("#6C8C8B"), Color("#587577"), Color("#465F64")]
const HOUT := [Color("#D8BE9B"), Color("#C4A682"), Color("#AC8C6C"), Color("#8F7059"), Color("#72584B"), Color("#584541")]
const SPANT := [5, 30, 55, 70]                    ## langs de wand: hier staat een spant

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"huid": return _huid(p, px, zaad)
		"nat": return _vloer(p, px, zaad).lerp(Color("#4B5468"), 0.34)
		"plas":
			var v := Ruis.vlek(px.x + px.y * 0.5, px.y * 2.6, 15.0, zaad)
			return Color("#BFD3D3") if v > 0.70 else (Color("#93B2BA") if v > 0.42 else Color("#7498A5"))
		"kleed":
			var s := posmod(p.x, 9)
			var c: Color = [Color("#E9DCC4"), Color("#E9DCC4"), Color("#A85F5C"), Color("#E9DCC4"), Color("#5F8B92"), Color("#5F8B92"), Color("#E9DCC4"), Color("#D9A865"), Color("#E9DCC4")][s]
			return c.lerp(Palet.GROT[4], 0.16 if posmod(p.y, 3) == 0 else 0.05)
	return _vloer(p, px, zaad)

## Planken langs de romp, in oude blauwgroene verf die loslaat. Onder de waterlijn is het hout donker van het vocht. p.x = plek langs de wand, p.y = hoogte.
static func _huid(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var langs := posmod(p.x, 420)
	for s: int in SPANT:
		var d := langs - s
		if d >= 0 and d < 3: return [HOUT[3], HOUT[2], HOUT[1]][d] if Ruis.punt(p.x, p.y >> 2, zaad) > 0.10 else HOUT[3]
		if d == -1: return VERF[5]
	var rij := floori(p.y / 6.0)
	var y := posmod(px.y, 12)
	var c: Color = VERF[1 + Ruis.heel(rij, 1, zaad) % 2]
	if y == 0: return VERF[5]
	if y == 11: c = VERF[1]
	elif y == 1: c = VERF[3]
	if posmod(p.x + rij * 17, 41) == 0: return VERF[4]
	var los := Ruis.wolk(px.x * 0.5, px.y * 0.9, 13.0, zaad + 3)
	if los > 0.70: return HOUT[2] if y % 5 else HOUT[3]
	if los > 0.67: return VERF[0]
	var vocht := 19.0 + Ruis.vlek(p.x, 1.0, 9.0, zaad + 7) * 9.0
	if p.y < vocht: c = c.lerp(VERF[5], 0.42 if p.y < vocht - 3.0 else 0.22)
	var sliert := Ruis.vlek(px.x, 3.0, 5.0, zaad + 9)                          # roest en water dat naar beneden liep
	if sliert > 0.78 and p.y > 12 and Ruis.punt(px.x, px.y >> 2, 4) > 0.25: c = c.lerp(HOUT[3], 0.28)
	return c

## Brede vloerdelen langs x, met kieren waar het bilgewater door glimt.
static func _vloer(p: Vector2i, px: Vector2i, zaad: int) -> Color:
	var nr := floori(p.y / 7.0)
	var rest := posmod(p.y, 7)
	if rest == 0: return Color("#6C7476") if Ruis.punt(p.x >> 2, nr, zaad) < 0.10 else HOUT[3].lerp(HOUT[4], 0.85)
	var c: Color = HOUT[2].lerp(HOUT[3], Ruis.punt(nr, 1, zaad) * 0.55)
	if rest == 1: c = c.lerp(HOUT[0], 0.28)
	if posmod(p.x + nr * 23, 37) == 0: return HOUT[3].lerp(HOUT[4], 0.7)
	if posmod(p.x + nr * 23, 37) in [2, 35] and rest == 3: return HOUT[4]
	var nerf := Ruis.punt(rest + nr * 11, (p.x + rest * 9) >> 3, zaad + 5)
	if nerf < 0.10: c = c.lerp(HOUT[4], 0.20)
	elif nerf > 0.94: c = c.lerp(HOUT[1], 0.35)
	var nat := Ruis.wolk(p.x, p.y, 24.0, zaad + 6)
	if nat > 0.63: c = c.lerp(Color("#4B5468"), 0.24)
	elif nat > 0.57: c = c.lerp(Color("#4B5468"), 0.12)
	return c
