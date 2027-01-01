# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De werkplaats van Bever: wanden van geverfde planken waar de verf hier en daar van af is, en een vloer van honingkleurig hout met krullen.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["muur", "vloer", "kant"]
const VERF := [Color("#D3E0CB"), Color("#C3D5BF"), Color("#B3C8B3"), Color("#9DB6A4"), Color("#86A093")]
const HONING := [Color("#F3D9AE"), Color("#EBCB9B"), Color("#DFBA87"), Color("#CFA676"), Color("#B78C64"), Color("#9C7557")]
const STEMPELS := {"krul": [".lll.", "l...e", "l.l.e", "l.eee", ".ee.."], "krul2": ["lll.", "...e", ".ll.", "e..."], "spaan": ["lll", "..e"], "spaan2": ["e..", "lll"], "moer": [".ss.", "s..S", ".SS."]}

static func kleur(p: Vector2i, _px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"muur": return _muur(p, zaad)
		"kant": return HONING[5] if posmod(p.y, 5) == 0 else HONING[4]
	return _vloer(p, zaad)

static func _muur(p: Vector2i, zaad: int) -> Color:
	var nr := floori(p.x / 8.0)
	var rest := posmod(p.x, 8)
	var t := Ruis.punt(nr, 0, zaad)
	var c: Color = VERF[1].lerp(VERF[2], t * 0.9)
	if rest == 0: return VERF[4]
	if rest == 1: c = c.lerp(VERF[0], 0.5)
	var af := Ruis.wolk(p.x * 1.7, p.y * 0.55, 9.0, zaad + 4)                # kale plekken, in de lengte van het hout
	if af > 0.735: return HONING[3] if rest != 1 else HONING[2]
	if af > 0.705: return c.lerp(VERF[0], 0.6)
	if Ruis.punt(rest + nr * 13, p.y >> 4, zaad + 5) < 0.07: return c.lerp(VERF[3], 0.45)
	return c

static func _vloer(p: Vector2i, zaad: int) -> Color:
	var nr := floori(p.y / 9.0)
	var rest := posmod(p.y, 9)
	var langs := p.x + Ruis.heel(nr, 0, zaad) % 60
	var stuk := floori(langs / 46.0)
	var t := Ruis.punt(nr, stuk, zaad)
	if rest == 0: return HONING[4] if Ruis.punt(nr, p.x >> 3, zaad + 2) < 0.7 else HONING[3]
	if posmod(langs, 46) == 0: return HONING[4]
	if posmod(langs, 46) in [3, 43] and rest in [2, 7]: return HONING[4]
	var c: Color = HONING[1].lerp(HONING[2], 0.15 + t * 0.75)
	if rest == 8: c = c.lerp(HONING[0], 0.55)
	var nerf := Ruis.punt(rest + nr * 11, langs >> 3, zaad + 5)
	if nerf < 0.08: c = c.lerp(HONING[3], 0.5)
	elif nerf > 0.95: c = c.lerp(HONING[0], 0.5)
	return c
