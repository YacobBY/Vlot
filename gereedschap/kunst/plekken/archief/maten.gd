# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in het archief, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder].

const BOVEN := 120
const VP := Vector2(135, 196)               ## het vluchtpunt: in de gang achter de boog
const VLOER := 236                           ## hier raakt de kastenwand de vloer

# --- de wand: links en rechts een kast, twee stijlen, en in het midden de boog
const KAST := [[0, 84], [186, 270]]
const STIJL := [[84, 97], [173, 186]]
const BOOG := [97.0, 173.0, 132.0]          ## links, rechts, en de rij waar de ronding begint
const RAND := [168, 175]                     ## het blad tussen de kleine en de grote laden
const GROOT := 18                            ## hoogte van een grote lade; ze zijn 28 breed
const BORD := [90, 42, 180, 66]              ## het lege vlak van het bord boven de boog
const SCHILD := Vector2i(135, 17)            ## de koperen schildpad

const LADEN := [[28, 1], [214, 1], [242, 0]]  ## lade1, 2 en 3: linkerkant en rij (0 tot 2)
const LADDER := Vector2i(69, 240)            ## de voet van de ladder als hij links staat
const LADDER_RECHTS := 129                   ## zoveel pixels verder staat hij rechts
const RAIL := 77

const BUREAU := Vector2i(212, 300)           ## midden van de voet
const BLAD := 264                            ## de rij van het schrijfblad
const LAMP := Vector2i(243, 262)
const STOEL := Vector2i(36, 288)
const DOZEN := Vector2i(14, 336)
const KAARTJE := Vector2i(112, 206)

static func lade(nr: int) -> Array:
	var q: Array = LADEN[nr]
	return [q[0], RAND[1] + GROOT * q[1], q[0] + 28, RAND[1] + GROOT * (q[1] + 1)]
