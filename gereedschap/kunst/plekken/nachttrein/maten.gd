# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de slaapcoupe, in pixels van het beeld (270 x 360).
const BOVEN := 120
const VP := Vector2(132, 108)           ## het vluchtpunt
const VLOER := 214                       ## hier raakt de wand met het raam de vloer
const PLAFOND := 10
const HOEK := 226                        ## rechts daarvan: de zijwand met de deur
const KAST := 110                        ## de bedden zijn een kast in de wand; die komt iets naar voren
const KASTVOET := 232
const GLAS := Rect2i(130, 54, 80, 76)
const BED2 := [8, 42, 102, 112]          ## het bovenste bed: links, boven, rechts, en de rand van de matras
const BED1 := [8, 140, 102, 204]         ## het onderste
const TAFEL := 170                       ## de voorrand van het klaptafeltje
const LAMP := Vector2i(194, 168)
const THEE := Vector2i(156, 168)
const HOL := Rect2i(44, 215, 24, 17)     ## het donkere gat onder het bed
const KOFFER := Vector2i(46, 292)
