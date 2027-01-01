# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de waslijntuin. Pixels zijn kunstpixels van het beeld (270 x 360), de rest is in voxels.
const O := Vector2i(135, 96)               ## de pixel van voxel (0, 0, 0)
const HOEK := Vector2i(41, 13)             ## hier raken het huis en de schutting elkaar: het huis loopt langs x naar rechts, de schutting langs z naar links
const MUUR := 31                           ## zo hoog is de muur tot de goot
const SCHUT := 24                          ## en zo hoog de schutting
const EINDER := 122

const LINKS := Vector2(31, 121)            ## waar de lijn vastzit: aan de paal, en aan een haak in de muur
const RECHTS := Vector2(199, 110)
const PAAL := Vector2(31, 242)             ## de voet van de paal
const HANG := 113.0                        ## hier hangt de vent, of het vest
const KNIJP := 25                          ## zo ver links en rechts daarvan zitten de twee knijpers
const SOK := 54.0
const MUTS := 176.0
const ROK := 14.0                           ## links van de paal loopt de lijn door, het beeld uit
const DOOR := 9.0

static func lijn_y(x: float) -> float:
	var u := (x - LINKS.x) / (RECHTS.x - LINKS.x)
	return lerpf(LINKS.y, RECHTS.y, u) + DOOR * (1.0 - pow(u * 2.0 - 1.0, 2.0))

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [(s + d) / 2.0, (s - d) / 2.0]
static func heel(px: float, py: float) -> Array: return v(px, py).map(func(q): return roundi(q))

static func lijn_l(x: float) -> float: return 128.0 + 3.0 * sin(x / 31.0 * PI) - x * 0.2
