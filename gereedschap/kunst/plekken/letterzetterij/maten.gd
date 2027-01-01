# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de letterzetterij, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder].

const BOVEN := 120
const VLOER := 242                                     ## hier raakt de achterwand de vloer
const RAMEN := [-52, 94]                               ## de bovenste en de onderste rij van de ramen
const LIJN := 9                                        ## zo hoog hangen de waslijnen
const VEL := [77, 15, 193, 89]                         ## het grote lege vel: hier mag het spel letters op zetten
const KAST := [4, 104, 132, 242]                       ## de letterkast
const CEL := 10                                        ## een vakje is 10 bij 10
const HOEK := Vector2i(8, 108)                         ## linksboven in de kast
const NEST := [7, 4, 3, 2]                             ## het vakje waar de muis slaapt: [kolom, rij, breed, hoog]
const LADEN := 220                                     ## de bovenrand van de rij laatjes onder de vakjes
const LADE := Vector2i(97, 238)                        ## midden onder het laatje dat open kan
const PERS := Vector2i(226, 272)
const INKT := Vector2i(30, 300)
