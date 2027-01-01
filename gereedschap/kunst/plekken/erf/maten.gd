# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat op het erf, in kunstpixels (270 x 360).
const O := Vector2i(135, 96)                  ## de pixel van voxel (0, 0, 0)
const EINDER := 152                           ## de rij waar de wei begint
const ZON := Vector2(207, 99)                ## het midden van de zon als hij helemaal op is

const STAL := Vector2(22, 250)
const PAAL := Vector2(141, 252)
const PAALHOOG := 30                          ## in voxels; hierop staat de haan
const MEST := Vector2(224, 268)
const BAK := Vector2(50, 326)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]
