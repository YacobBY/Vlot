# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de stapbeek, in kunstpixels (270 x 360). De plek, het water en de modellen rekenen er alle drie mee.
const O := Vector2i(135, 96)

## De rij stapstenen: van onze kant (linksvoor) naar de overkant (rechtsachter), steeds even ver uit elkaar.
const STEEN := [Vector2(86, 238), Vector2(116, 220), Vector2(146, 202), Vector2(176, 184), Vector2(206, 166)]
const KANT := Vector2(56, 260)                ## hier begint Krul
const OVER := Vector2(236, 148)               ## en hier wil hij heen
const BLAD := Vector2(82, 186)
const EEND := Vector2(196, 226)
const HUIS := Vector2(203, 103)               ## ver weg: het huis van Das

## De waterlijn aan de overkant en aan onze kant.
static func achter_y(x: float) -> float: return 140.0 + 12.0 * smoothstep(90.0, 250.0, x) + 2.0 * sin(x * 0.055 + 1.0)
static func voor_y(x: float) -> float: return 256.0 + 9.0 * smoothstep(50.0, 150.0, x) - 11.0 * smoothstep(170.0, 275.0, x) + 1.6 * sin(x * 0.07)

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
