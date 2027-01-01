# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zomerstoep zie je recht van voren: de gevels staan op rij VOET, en de stoep komt naar je toe. Alles loopt naar OOG.
const NUL := Vector2i(135, 300)            ## de pixel van voxel (0, 0, 0)
const OOG := Vector2(135, 58)
const VOET := 204.0                        ## hier raken de gevels de stoep
const H := 146.0                           ## zo hoog zit het oog boven de stoep, bij de gevels
const D := 420.0                           ## en zo ver ervandaan
const T := 42.0                            ## een tegel
const BAND := 350.0                        ## hier houdt de stoep op, met een stoeprand
const PUNT := Vector2i(3, 0)               ## de tegel die Punt is: rij 3, en recht voor je

const LOS := Vector2i(1, 1)                ## deze tegel ligt los: er woont een mier onder

static func maat(y: float) -> float: return (y - OOG.y) / H
static func diep(y: float) -> float: return D * (1.0 - 1.0 / maat(y))
static func rij_y(k: float) -> float: return OOG.y + H / (1.0 - k * T / D)
static func opzij(k: int) -> float: return 0.0 if k % 2 == 1 else T / 2.0

## Een plek op een tegel: rij k, kolom j, en daarin u (links naar rechts) en w (achter naar voren), allebei 0 tot 1. Geeft de pixel.
static func op(k: int, j: int, u: float, w: float) -> Vector2:
	var y := rij_y(k + w)
	return Vector2(OOG.x + (j * T - T / 2.0 - opzij(k) + u * T) * maat(y), y)

## Een plek op de stoep in maten: X opzij van het midden, Z van de gevel naar je toe.
static func plat(x: float, z: float) -> Vector2:
	var s := 1.0 / (1.0 - z / D)
	return Vector2(OOG.x + x * s, OOG.y + H * s)
