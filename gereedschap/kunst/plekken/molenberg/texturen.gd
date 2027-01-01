# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het dal dat je vanaf de molenberg ziet: een lappendeken van weitjes en bloembollen, met de beek die erdoorheen slingert, de verte in.
## verte("eigen/dal", voet, hoog). De lijnen lopen naar een punt aan de einder.
const Palet := preload("res://kern/palet.gd")
const Ruis := preload("res://kern/ruis.gd")
const SOORTEN := ["dal"]
const STEMPELS := {}

## Het midden van de beek, `af` pixels onder de einder.
static func beek(af: float) -> float:
	return 238.0 + 18.0 * sin(0.15 * af - 1.89) * (af / 45.0)

static func kleur(p: Vector2i, px: Vector2i, zaad: int, _soort: String) -> Color:
	var af := px.y - p.y + 2.0
	var w := absf(p.x + 0.5 - beek(af))
	var half := 0.7 + af * 0.085
	if w < half:
		if w > half - 1.0: return Palet.WATER[1]
		return Palet.WATER[2] if Ruis.punt(p.x >> 2, p.y, 9) < 0.22 else Palet.WATER[3]
	if w < half + 1.2: return Palet.GRAS[1] if af > 20.0 else Palet.GRAS[2]
	if w < half + 2.4 and af > 16.0 and Ruis.punt(p.x >> 1, p.y >> 1, 4) < 0.32: return Palet.LOOF[4]
	var diep := 430.0 / (af + 3.0)
	var bocht := Ruis.vlek(p.x, 0.0, 70.0, zaad) * 0.9
	var rij := floori(diep / 3.4 + bocht)
	var kol := (p.x - 120.0) / (af + 3.0) * 1.25 + rij * 0.41 + 40.0
	var u := kol - floorf(kol)
	var v := diep / 3.4 + bocht - rij
	var heg := 0.9 / maxf(3.0, af * 0.8)
	if af >= 10.0 and (u < heg * 1.3 or v < 0.06 + 0.5 / af): return Palet.LOOF[3] if Ruis.punt(p.x >> 1, p.y, zaad) < 0.5 else Palet.GRAS[4]
	var wat := Ruis.heel(floori(kol), rij, zaad) % 11
	var streep := posmod(floori(kol * 9.0 + 0.5), 2) == 0
	var stip := Ruis.punt(p.x, p.y, zaad)
	match wat:
		0: return Palet.ROZE[2] if streep else Palet.ROZE[1]
		1: return Palet.GEEL[2].lerp(Palet.ZAND[2], 0.25) if streep else Palet.GEEL[1]
		2: return Palet.LILA[2] if streep else Palet.LILA[1]
		3, 4: return Palet.WEI[1] if stip < 0.8 else Palet.WEI[2]
		5: return Palet.ROOD[1].lerp(Palet.ROZE[2], 0.3) if streep else Palet.ROZE[1]
		6, 7: return Palet.GRAS[1] if stip < 0.85 else Palet.GRAS[2]
	return Palet.GRAS[2] if stip < 0.85 else Palet.GRAS[3]
