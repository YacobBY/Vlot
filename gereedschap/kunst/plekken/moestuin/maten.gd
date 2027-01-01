# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de moestuin, in kunstpixels (270 x 360).
const O := Vector2i(135, 60)
const MUUR := 78                              ## de voet van de tuinmuur
const DEUR := Vector2(198, 80)

## De bedden: [x, y, halve breedte, halve hoogte, wat er groeit, zaad]. Ertussen is overal ruimte voor Krul.
const BED := [
	[Vector2(60, 140), 40.0, 17.0, "wortel", 2],
	[Vector2(206, 150), 39.0, 17.0, "pompoen", 3],
	[Vector2(134, 210), 41.0, 17.5, "aardbei", 4],
	[Vector2(22, 268), 35.0, 17.0, "bloem", 5],
	[Vector2(246, 272), 35.0, 17.0, "kiem", 6]]

## De dingen die aan het spoor blijven plakken: id, voetpunt.
const DINGEN := {
	"raam": Vector2(58, 90), "gieter": Vector2(112, 102), "zak": Vector2(246, 106), "vlag": Vector2(20, 346),
	"kool": Vector2(138, 144), "zeef": Vector2(114, 178), "mand": Vector2(20, 200), "sok": Vector2(70, 194),
	"maan": Vector2(248, 210), "muis": Vector2(206, 212), "mat": Vector2(40, 232), "zon": Vector2(84, 256), "roos": Vector2(182, 256),
	"ring": Vector2(64, 314), "soep": Vector2(136, 262), "sla": Vector2(186, 294), "muts": Vector2(20, 112), "vis": Vector2(226, 320), "veer": Vector2(222, 246)}

static func v(px: float, py: float) -> Array:
	var s := py - O.y
	var d := (px - O.x) / 2.0
	return [roundi((s + d) / 2.0), roundi((s - d) / 2.0)]

static func vv(l: Array) -> Array: return l.map(func(q): return v(q[0], q[1]))
