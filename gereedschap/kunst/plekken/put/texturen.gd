# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het bosje om de put: bomen van dichtbij met een lichte opening in het midden. Naar de poort van de open plek in Leesspel (plekken/openplek/texturen.gd, GPL-3.0-or-later, zelfde eigenaar).
## p.y = hoogte boven de voet, px.y = de hele hoogte.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const Bos := preload("res://texturen/bos.gd")
const SOORTEN := ["poort", "poort_ver"]
const LEEG := Color(0, 0, 0, 0)
const MIDDEN := 158.0

static func kleur(p: Vector2i, px: Vector2i, zaad: int, soort: String) -> Color:
	var ver := soort == "poort_ver"
	var half := 48.0 if ver else 76.0
	var top := px.y * (0.66 if ver else 0.78)
	var u := (p.x - MIDDEN) / half
	var hoogte := top * sqrt(maxf(0.0, 1.0 - u * u * 0.96))
	var rand := 3.5 * absf(sin(p.x * 0.33 + zaad)) + 3.0 * absf(sin(p.y * 0.29)) + (Ruis.wolk(p.x, p.y, 13.0, zaad) - 0.5) * 16.0
	var kam := px.y * 0.05 + 2.5 * absf(sin(p.x * 0.42)) + Ruis.vlek(p.x, 3.0, 19.0, zaad) * 5.0
	if absf(u) < 1.0 and p.y < hoogte - rand and p.y > kam: return LEEG
	var c := Bos.kleur(p, px, zaad, "dichtbij")
	if c.a < 0.5: c = Bos.kleur(Vector2i(p.x, int(px.y * 0.74) + posmod(p.y, 9)), px, zaad, "dichtbij")
	return c.lerp(Palet.NAALD[4], 0.24) if not ver else c
