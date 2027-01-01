# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat bij de stadspoort, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder]; van het bord is het alleen het lege vlak waar een zin op kan.

const BOVEN := 120
const VP := Vector2(196, 168)                ## hier lopen de stenen van het plein naartoe: in de poort
const VLOER := 238                           ## hier raken de muur en de toren het plein

const MUUR := 138                            ## de bovenkant van de stadsmuur, zonder de kantelen
const TOREN := [174, 266]
const TOP := 58                              ## de bovenkant van de toren, zonder de kantelen
const POORT := [189, 251, 181.0]            ## links, rechts, en de rij waar de boog begint

const BORD := [10, 146, 164, 212]
const ZON := Vector2i(104, 44)
const VLAG := Vector2i(184, 46)                ## de voet van de vlaggenstok, tussen de kantelen
const BEL := [208, 90, 232, 122]             ## het raam met de bel
const TOUWRIJ := 254
const PAALTJES := [14, 52, 90, 128, 166]
const PARASOL := Vector2i(241, 331)
const DUIF := Vector2i(30, 127)
const SLAK := Vector2i(18, 300)
const PLASSEN := [[62, 300, 30, 7], [150, 288, 20, 4.6], [196, 334, 34, 8], [20, 340, 22, 6], [112, 346, 18, 4]]

static func in_poort(x: float, y: float, groei := 0.0) -> bool:
	var m: float = (POORT[0] + POORT[1]) * 0.5
	var r: float = (POORT[1] - POORT[0]) * 0.5 + groei
	return absf(x - m) <= r and y < VLOER and (y >= POORT[2] or Vector2(x - m, y - POORT[2]).length() <= r)
const LAMP := Vector2i(220, 166)             ## de lantaarn in de poort
