# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de kapsalon, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder].

const BOVEN := 120
const VLOER := 232                                     ## hier raakt de achterwand de vloer
const RUIT := [6, 34, 74, 172]                         ## het raam aan het water
const PLANK := 48                                      ## de plank met pruiken
const PRUIKEN := [106, 148, 190, 234]                  ## het midden van elke pruik
const SPIEGEL1 := Vector2i(113, 152)                   ## midden onder
const SPIEGEL2 := Vector2i(189, 152)
const GLAS1 := [89, 62, 137, 148]                      ## het lege vlak van spiegel 1: hier mag het spel in tekenen; bovenaan zit een boog
const GLAS2 := [165, 62, 213, 148]
const BLAD := 162                                      ## de voorrand van het marmeren blad
const DEURSPIEGEL := Vector2i(246, 240)                ## de hoge spiegel waar een deur in te zien is
const STOEL1 := Vector2i(113, 266)
const STOEL2 := Vector2i(189, 266)
const PAAL := Vector2i(60, 146)
const DROOGKAP := Vector2i(33, 270)
const SCHAAR := Vector2i(151, 160)
const HAREN := Vector2i(214, 306)
