# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in het grachtenhuis, in pixels van het beeld.
const X0 := 46                     ## de kamers, van binnen
const X1 := 178
const WAND := 5                    ## zo dik is de witte rand van het poppenhuis
const VLOER := [291, 244, 197, 150, 103]      ## de onderkant van de vloer van kamer 1 tot en met 5
const PLAFOND := [249, 202, 155, 108, 44]
const NOK := Vector2(112, 42)
const GOOT := 106                  ## hier begint het dak
const BALK := 64                   ## de hijsbalk, tot BALK + 5
const KATROL := Vector2i(218, 72)
const TRAP := 149                  ## het trappenhuis: van hier tot X1
const LAMPEN := [Vector2i(112, 259), Vector2i(104, 212), Vector2i(128, 165), Vector2i(115, 122), Vector2i(84, 87)]      ## het peertje van elke kamer
const RAD := Vector2(112, 80)
const STRAAT := 300
const LANTAARN := Vector2i(252, 322)

## De opening van het dak op rij y: [links, rechts], van binnen.
static func dak(y: float) -> Array:
	var t := clampf((y - NOK.y - 6.0) / (GOOT - NOK.y), 0.0, 1.0)
	return [NOK.x - t * (NOK.x - X0 + 4.0), NOK.x + t * (X1 - NOK.x + 4.0)]
