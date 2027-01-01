# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat op de wei van Geit, in kunstpixels (270 x 360). Het beeld, de was en gegevens() gebruiken dezelfde getallen.
const O := Vector2i(135, 96)                  ## de pixel van voxel (0, 0, 0)
const EINDER := 158

const LINKS := Vector2(22, 104)               ## waar de lijn vastzit
const RECHTS := Vector2(250, 98)
const PALEN := [Vector2(32, 242), Vector2(238, 238)]      ## hun voeten
const HANG := [44, 79, 114, 149, 184, 219]    ## x van de zes hangplekken
const DOOR := 9.0                             ## zoveel hangt de lijn door
const OP := [0, 2, 0, -2]                     ## en zoveel gaat hij in elk beeldje op en neer

static func lijn_y(x: float, beeld := 0) -> float:
	var u := (x - LINKS.x) / (RECHTS.x - LINKS.x)
	return lerpf(LINKS.y, RECHTS.y, u) + (DOOR + OP[beeld]) * (1.0 - pow(u * 2.0 - 1.0, 2.0))

const HAP := Vector2(168, 189)
static func hek_y(x: float) -> float: return 212.0 + 2.6 * sin(x * 0.019 + 0.8)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [(s + d) / 2.0, (s - d) / 2.0]
