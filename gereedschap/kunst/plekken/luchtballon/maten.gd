# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles is in de mand van de luchtballon, in pixels van het beeld (270 x 360).
const BOVEN := 120
const VP := Vector2(135, 118)            ## het vluchtpunt: recht op de einder
const EINDER := 116
const NUL := Vector2i(135, 262)          ## het midden van de vloer, tegen de voet van de mand
const RING := 68                          ## de stang achter, waar de brander op staat
const PALEN := [69, 201]                  ## de twee palen achter
const BRANDER := Vector2i(135, 64)
const NEST := Vector2i(90, 64)
const KIJKER := Vector2i(176, 206)
const LADDER := Vector2i(107, 207)
const ZAKKEN := [Vector2i(30, 231), Vector2i(58, 222), Vector2i(212, 222), Vector2i(241, 231)]       ## waar het touw van elke zandzak over de rand komt

## De bovenkant van de rand van de mand, en de voet van de wand.
static func rand(x: float) -> float: return 206.0 + 26.0 * pow((x - 135.0) / 135.0, 2.0)
static func voet(x: float) -> float: return 262.0 + 34.0 * pow((x - 135.0) / 135.0, 2.0)
## De zoom van de ballon: wat hoger ligt is doek.
static func zoom(x: float) -> float: return 33.0 - 40.0 * pow((x - 135.0) / 92.0, 2.0)
