# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat op de Sluiskade, in pixels van het beeld (270 x 360). Alles ligt in perspectief naar VP. De sluisdeur staat op rij WATERLIJN in het lage water; daarachter staat het water tot vlak
## onder zijn bovenkant. Links loopt de kade langs het water tot aan de deur, vooraan is hij breed. Een vak is [links, boven, rechts, onder]; van een bord alleen het lege vlak.

const BOVEN := 120
const VP := Vector2(178, 62)                ## ook de einder van het hoge water
const DEUR := [96, 74, 262, 236]            ## de sluisdeur: twee vleugels; de onderkant is de waterlijn
const NAAD := 179                           ## waar de twee vleugels tegen elkaar staan
const MUURTOP := 68
const KADEVOET := 224                      ## hier komt de smalle kade bij de muur uit
const VOOR := 284                          ## de rand van de brede kade vooraan
const WATERLIJN := 236

const BORD1 := [150, 118, 208, 148]       ## op de deur: de oudste regel, verweerd
const BORD2 := [5, 146, 43, 169]           ## aan de paal
const BORD3 := [9, 181, 35, 203]           ## rond, aan de paal
const BORD4 := [38, 86, 86, 111]           ## aan de muur
const BORD5 := [56, 162, 84, 180]         ## aan de lantaarnpaal
const BORD6 := [178, 184, 216, 204]       ## aan de haak van het kraantje

const PAAL := Vector2i(22, 268)
const LANTAARN := Vector2i(70, 231)       ## de voet
const LAMP := Vector2i(70, 141)            ## het licht
const KRAAN := Vector2i(247, 296)
const HAAK := Vector2i(197, 156)           ## het eind van de arm
const BADKUIP := Vector2i(196, 272)
const EENDEN := Vector2i(122, 268)
const FLES := Vector2i(146, 262)
const EMMERS := Vector2i(30, 322)
const BOLDERS := [104, 222]
const SCHEUR := [[130, 100], [122, 118], [129, 131], [119, 146], [125, 158], [115, 174], [121, 190]]
const GAT := Vector2i(124, 156)            ## hier spuit het water eruit
const HUIS := [6, 30, 50, 70]
const SCHIP := Vector2i(224, 72)
const MAAN := Vector2i(146, 27)
const MAAN_R := 11.0
const STREEP := 264.0                      ## een rode streep op de smalle kade: tien stappen van de deur

## De rand van de smalle kade op rij y.
static func rand(y: float) -> float: return VP.x - (VP.x - DEUR[0]) * (y - VP.y) / (KADEVOET - VP.y)
