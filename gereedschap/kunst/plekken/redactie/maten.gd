# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de redactie, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder].
const VLOER := 204                          ## hier raakt de achterwand de vloer
const BOVEN := 120
const BORD := [14, 14, 203, 168]            ## het prikbord met zijn lijst
const KURK := [20, 20, 197, 162]            ## het kurk zelf
const RAAM := [209, 36, 265, 166]           ## het raam met zijn kozijn
const GLAS := [215, 42, 259, 158]           ## wat je erdoor ziet, met een boog bovenaan
const KAST := [210, 176, 270, 262]          ## de letterkast onder het raam
const BUREAU := [92, 196, 214, 266]         ## het bureau: het blad begint op rij 196
const BLAD := 213                           ## de voorrand van het blad
const PERS := Vector2i(44, 292)             ## midden onder
const LAMP := Vector2i(196, 206)
const STAPEL := Vector2i(112, 208)
const SCHAAR := Vector2i(168, 210)
const CAMERA := Vector2i(246, 181)
const MAND := Vector2i(238, 290)
