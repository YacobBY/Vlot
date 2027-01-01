# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De toren is echt rond, en wordt uitgerekend. Een punt in de toren heeft een hoek (in graden: 0 is recht achter, -90 links, 90 rechts), een afstand tot het midden en een hoogte boven de
## vloer; proj() geeft de pixel. De kijker staat op D voor het midden, met zijn oog op hoogte H; die hoogte ligt op de rij van OOG.
const OOG := Vector2(135, 168)
const D := 360.0
const H := 150.0
const R := 132.0                          ## de straal van de toren
## De trap draait langs de muur omhoog: TREDEN treden per ronde, RONDE hoog, en hij begint linksvoor op hoek BEGIN. IN is hoe ver hij van de muur af komt.
const BEGIN := -98.0
const TREDEN := 24
const RONDE := 274.0
const BREED := 37.0
const DIK := 5.0
const DEUR := {"a": 41.0, "b": 52.0, "y": 0.0, "h": 78.0, "dik": 20.0}
const RAAM := {"a": 42.0, "b": 31.0, "y": 172.0, "h": 64.0, "dik": 11.0}
const NUL := Vector2i(135, 300)           ## de pixel van voxel (0, 0, 0)
const LAMP := Vector2(62, 306)            ## waar de lantaarn staat
const STAART := 160.0                     ## de staart hangt op deze kolom, het touw op die
const TOUW := 76.0

static func proj(a: float, r: float, y: float) -> Vector2:
	var x := r * sin(deg_to_rad(a))
	var z := r * cos(deg_to_rad(a))
	var s := D / (D + z)
	return Vector2(OOG.x + x * s, OOG.y - (y - H) * s)

## De hoogte van de trap op hoek a, in ronde `k` (0 = de onderste).
static func trap(a: float, k: int) -> float: return (a - BEGIN) / 360.0 * RONDE + k * RONDE
