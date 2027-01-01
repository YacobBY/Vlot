# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in het wegrestaurant, in pixels van het beeld (270 x 360).
const BOVEN := 120
const VP := Vector2(128, 104)
const VLOER := 214                        ## hier raakt de achterwand de vloer
const HOEK := 36                          ## links daarvan: de zijwand met de glazen deur
const PLAFOND := -30
const RAAM := Rect2i(50, 50, 146, 84)
const STIJLEN := [98, 146]                ## de twee stijlen die het raam in drieen delen
const BORD := [60, 11, 172, 39]           ## het lege vlak: hier komt een zin
const TOOG := [40, 200]                   ## van kolom tot kolom
const BLAD := 170                         ## de voorrand van het blad
const TOOGVOET := 232
const KRUKKEN := [62, 100, 138, 176]
const KRUK := 246                         ## de rij waar de krukken staan
const STOLP := Vector2i(84, 168)
const KOFFIE := Vector2i(128, 168)
const JUKEBOX := Vector2i(234, 230)
const WAAIER := Vector2i(224, 24)
const EINDER := 96
