# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat bij de voordeur van Das, in kunstpixels (270 x 360).
const O := Vector2i(135, 96)
const BOOM := Vector2(88, 220)                ## het midden van de stam
const DEUR := Vector2(88, 247)                ## midden onder de deur
const LAMP := Vector2(124, 196)
const BEL := Vector2(52, 190)
const PIJP := Vector2(137, 74)                ## de bovenkant van de schoorsteen
const MAAN := Vector2(214, 48)

## Het pad: van de deur met een bocht over de heuvel, en dan in de verte verder naar het huisje van Krul. [x, y, breed in voxels] en in de verte [x, y].
const PAD := [[88, 256, 12], [104, 270, 13], [134, 284, 13], [170, 290, 12.5], [204, 282, 11.5], [228, 264, 10], [240, 240, 8.5], [238, 218, 7], [230, 200, 6]]
const PAD_VER := [[222, 186], [204, 178], [192, 170], [206, 162], [226, 155], [220, 149], [204, 144], [206, 139], [215, 134]]
const KRUL_THUIS := Vector2(219, 133)

## De rand van de heuvel waar de boom op staat; daarachter zie je het dal.
static func kam(x: float) -> float: return 196.0 - 5.0 * sin((x - 110.0) * 0.022) + 7.0 * smoothstep(236.0, 275.0, x) + 1.2 * sin(x * 0.21)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
