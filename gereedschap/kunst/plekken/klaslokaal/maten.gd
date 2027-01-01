# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in het klaslokaal, in pixels van het beeld (270 x 360), recht van voren gezien. De achterwand loopt van kolom 0 tot HOEK; rechts daarvan is de zijwand met het raam, in perspectief naar VP.
const BOVEN := 120
const NUL := Vector2i(135, 198)
const VLOER := 198                          ## hier raakt de achterwand de vloer
const HOEK := 224
const VP := Vector2(126, 100)
const BORD := [62, 45, 184, 109]            ## het lege vlak van het schoolbord
const LAMBRI := 128                         ## tot hier komt het groene hout
const KACHEL := Vector2i(27, 213)
const KASTJE := [189, 156, 221, 199]
const BOL := Vector2i(205, 155)
const SJAAL := Vector2i(53, 12)
const TASSEN := [Vector2i(82, 133), Vector2i(113, 133), Vector2i(144, 133)]
const MUIZEN := [163, 176, 185, 197]        ## het deurtje van de muizenklas
const VISTAFEL := [184, 252, 244, 30]       ## links, voet, rechts, hoog
const TAFEL := [-16, 322, 54, 33]
const TAFEL2 := [224, 334, 292, 34]
const RAAM := [1.06, 1.40, 44.0, 128.0]     ## van en tot (zoveel keer zo groot als de achterwand), en de rijen op de achterwand

## Hoeveel groter iets is dat op rij `y` op de vloer staat dan tegen de achterwand.
static func maat(y: float) -> float: return (y - VP.y) / (VLOER - VP.y)
## De rij waar de vloer begint.
static func vloerrij(x: float) -> float: return VLOER if x < HOEK else VP.y + (VLOER - VP.y) * (x - VP.x) / (HOEK - VP.x)
## Een punt op de zijwand: hoe ver naar voren (1 = de hoek) en de rij op de achterwand.
static func zij(s: float, rij: float) -> Array: return [VP.x + (HOEK - VP.x) * s, VP.y + (rij - VP.y) * s]
