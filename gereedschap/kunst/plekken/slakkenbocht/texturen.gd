# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een bocht verder in het huisje van Krul. Dezelfde som als het gangetje (plekken/slakkenhuis/texturen.gd), maar van dichterbij, in spiegelbeeld, rozer en donkerder: de gang wordt smaller, en het lampje blijft achter.
## Overdag is het de middelste bocht; in `avond` de laatste, waar het bijna donker is.
const Gang := preload("res://plekken/slakkenhuis/texturen.gd")
const SOORTEN := []
const STEMPELS := {}
const MIDDEN := [Vector2(112, 138), Vector2(158, 132)]        ## het donkere midden in beeld, overdag en in `avond`
const DICHTBIJ := [0.62, 0.44]                                 ## hoeveel dichterbij dan het gangetje (kleiner = dichterbij)
const SPIEGEL := [-1.0, 1.0]

## Van een punt in beeld naar dat in het gangetje, en terug.
static func naar(x: float, y: float, laatste: bool) -> Vector2:
	var i := int(laatste)
	return Gang.MIDDEN + Vector2((x - MIDDEN[i].x) * float(SPIEGEL[i]), y - MIDDEN[i].y) * float(DICHTBIJ[i])
static func terug(q: Vector2, laatste: bool) -> Vector2:
	var i := int(laatste)
	var d := (q - Gang.MIDDEN) / float(DICHTBIJ[i])
	return MIDDEN[i] + Vector2(d.x * float(SPIEGEL[i]), d.y)

static func bocht(x: int, y: int, laatste: bool) -> Color:
	var q := naar(x + 0.5, y + 0.5, laatste)
	var c := Gang.parel(floori(q.x), floori(q.y))
	# rozer, en het licht komt van achter je: onderin is het nog warm
	var onder := clampf((y - 120.0) / 240.0, 0.0, 1.0)
	c = c.lerp(Color(c.r * 1.0, c.g * 0.84, c.b * 0.93), 0.75)
	var donker := (0.16 if not laatste else 0.50) * (1.0 - 0.75 * onder)
	c = c.lerp(Gang.DIEP, clampi(Gang.trap(donker * 10.0, x, y), 0, 10) / 10.0)
	if not laatste: c = c.lerp(Color("#FFDCA0"), clampi(Gang.trap(onder * onder * 3.0, x, y), 0, 3) / 14.0)
	return c
