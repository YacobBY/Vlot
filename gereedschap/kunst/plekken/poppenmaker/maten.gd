# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in het atelier van de speelgoedmaker, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder].

const BOVEN := 120
const VLOER := 214                                     ## hier raakt de achterwand de vloer
const LAT := 20                                        ## de lat waar de poppen aan hangen
const RAAM := [172, 30, 260, 132]                      ## het glas
const PLANK := 160                                     ## de bovenkant van de plank met speelgoed, links
const BANK := 148                                      ## het blad van de werkbank onder het raam
const TAFEL := Vector2(146, 208)                       ## het midden van de tafel met de rivier
const TAFELR := Vector2(97, 35)
const SPOOR := Vector2(88, 30)                         ## het spoor loopt langs de rand
const PLAT := 0.40                                     ## zo plat zie je de tafel: 1 naar achteren is op het beeld 0,4 omhoog
const TREIN := Vector2i(146, 262)                      ## voetpunt van de tafel, voor de diepte
const POP1 := Vector2i(33, 124)                        ## midden onder
const POP2 := Vector2i(83, 134)
const POP3 := Vector2i(133, 110)
const VERF := Vector2i(206, 150)
const LIJM := Vector2i(240, 150)
const HOBBEL := Vector2i(33, 292)
const KIST := Vector2i(232, 312)
