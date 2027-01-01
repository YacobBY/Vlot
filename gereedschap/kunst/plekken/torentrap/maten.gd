# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de toren, in pixels van het beeld. Het oog van de kijker zit op OOG: daar lopen de zijmuren en de vloer naartoe.
const NUL := Vector2i(135, 300)            ## de pixel van voxel (0, 0, 0)
const OOG := Vector2(135, 150)
const LINKS := 28                          ## de achtermuur loopt van hier ...
const RECHTS := 242                        ## ... tot hier
const VLOER := 300                         ## en staat hier op de vloer
const DIEP := 15                           ## zo diep zie je een trede van boven
const BORDES := [212, 136, 62]             ## de achterrand van de drie overlopen: rechts, links, rechts
const TRAP := [                            ## van x, naar x, van hoogte, naar hoogte, treden
	[58, 194, 304, 212, 12],
	[194, 76, 212, 136, 10],
	[76, 194, 136, 62, 10]]
const KRAAK := [[0, 4], [1, 2]]            ## welke treden kraken: [trap, trede]
const RAAM := Rect2i(203, 96, 21, 38)
const DEUR := Rect2i(198, 240, 35, 62)
const BOVENDEUR := Rect2i(203, 7, 32, 56)
const PLAS := Vector2(90, 331)             ## waar het licht de vloer raakt
const TOUW_X := 136
const LUIAARD := Vector2i(146, 188)        ## hier hangt Luiaard over de middelste trap (en hier zit straks het witte gat)

## Trede `i` van trap `f`: [x links, x rechts, de achterrand van het bovenvlak].
static func trede(f: int, i: int) -> Array:
	var t: Array = TRAP[f]
	var n: int = t[4]
	var w: float = (float(t[1]) - float(t[0])) / n
	var a := roundi(float(t[0]) + w * i)
	var c := roundi(float(t[0]) + w * (i + 1))
	return [mini(a, c), maxi(a, c), roundi(float(t[2]) - (float(t[2]) - float(t[3])) * (i + 1) / (n + 1.0))]
