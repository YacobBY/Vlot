# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Eigen texturen van de overkant: het gras van de dijk, de basaltstenen aan de waterkant, het klinkerpad. Steiger en plas komen van de pontkade.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Gracht := preload("res://plekken/gracht/texturen.gd")
const Kade := preload("res://plekken/pontkade/texturen.gd")
const SOORTEN := ["dijk", "talud", "basalt", "klinker", "berm", "dek", "palen", "plas", "nat", "stoep"]
const STEMPELS := {"wit": [".w.", "wyw", ".w."], "witje": ["w."], "rood": [".r.", "rRr", ".H."], "spriet1": ["h..h", ".hG.", ".G.."], "spriet2": ["..h", "h.G", ".G."], "pluim": [".Z", "z.", "h."], "steentje": ["ss", "SS"]}

const DIJK := [Color("#CFDB9C"), Color("#B9CD8B"), Color("#A3BE7E"), Color("#8DAE74"), Color("#769A6B"), Color("#5F8463")]
const STEEN := [Color("#B4B9C6"), Color("#9BA2B4"), Color("#858DA3"), Color("#6E768F"), Color("#565E78")]

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	match soort:
		"dijk", "talud": return _gras(p, px, zaad, 1 if soort == "talud" else 0)
		"basalt": return _basalt(px, zaad)
		"berm": return Palet.ZAND[3].lerp(DIJK[3], 0.45) if Ruis.punt(p.x, p.y, zaad) < 0.5 else DIJK[2].lerp(Palet.ZAND[3], 0.25)
		"dek", "palen": return Kade.kleur(p, px, zaad, soort)
	return Gracht.kleur(p, px, zaad, soort)

## Kort, winderig gras: grote banen van licht en donker, met plukjes.
static func _gras(p: Vector2i, px: Vector2i, zaad: int, donker: int) -> Color:
	var v := Ruis.wolk(p.x + p.y * 0.35, p.y * 1.4, 21.0, zaad) * 0.9 + (Ruis.punt(p.x >> 1, p.y >> 1, zaad) - 0.5) * 0.26
	var i := (1 if v > 0.60 else (2 if v > 0.32 else 3)) + donker
	var h := Ruis.heel(px.x, px.y >> 1, zaad + 9)
	if h % 23 == 0: i += -1 if px.y & 1 == 0 else 1
	return DIJK[clampi(i, 0, 5)]

## Zeskantige zuilen van basalt, met wier onderaan.
static func _basalt(px: Vector2i, zaad: int) -> Color:
	var rij := floori(px.y / 5.0)
	var x := px.x + (5 if rij & 1 else 0) + Ruis.heel(rij, 3, zaad) % 3
	var nr := floori(x / 9.0)
	var ry := posmod(px.y, 5)
	var rx := posmod(x, 9)
	if ry == 4 or rx == 8 or (ry == 0 and rx in [0, 7]): return STEEN[4]
	var t := Ruis.punt(nr, rij, zaad)
	var i := 1 if t > 0.62 else (2 if t > 0.2 else 3)
	if ry == 0: i -= 1
	if Ruis.punt(nr, rij, zaad + 5) < 0.16: return STEEN[i].lerp(Palet.MOS[4], 0.45)
	return STEEN[i]
