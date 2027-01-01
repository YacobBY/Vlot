# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in het magazijn van gevonden voorwerpen, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder].
## Drie kolommen planken. In het midden, op ooghoogte, is de open plek waar jij zit: nummer 14, tussen de paraplu's.

const BOVEN := 120
const VLOER := 302                                     ## hier raakt de wand van planken de vloer
const STIJLEN := [[-2, 4], [66, 72], [194, 200], [265, 271]]
const DIK := 5                                          ## zo dik is een plank
## Per kolom: [links, rechts, [de bovenkant van elke plank]].
const KOLOMMEN := [[4, 66, [-84, -30, 26, 74, 124, 186, 248]], [72, 194, [-76, -20, 36, 94, 150, 246]], [200, 265, [-100, -58, 62, 112, 208, 254]]]
const PLEK := [72, 155, 194, 246]                     ## de open plek
const ZIT := Vector2i(142, 246)                       ## hier zit jij
const REGEL := [87, 161, 179, 185]                    ## de oudste regel van de stad: een licht, verweerd stuk op de achterkant van de plank

const SLEUTEL := Vector2i(97, 244)
const PARAPLU := Vector2i(173, 244)
const KAARTJE := Vector2i(135, 250)                  ## hier zit de spijker; het kaartje hangt eronder
const KAARTVAK := [122, 261, 148, 277]
const HANDSCHOEN := Vector2i(218, 254)
const GEBIT := Vector2i(249, 254)
const BUSTE := Vector2i(45, 248)
const TUBA := Vector2i(100, 94)
const WEKKER := Vector2i(211, 62)
const KOFFER := Vector2i(43, 124)
const LAMP := Vector2i(134, 131)                     ## het midden van de onderrand van de kap
const LADDER := Vector2i(14, 316)                    ## plek 1; plek 2 is LADDER2, naast jou
const LADDER2 := Vector2i(192, 316)
const LADDERTOP := 14
const LUIKJE := [209, 133, 255, 181]                 ## de opening naar de hal
const RAAM := Vector2i(233, 22)                      ## het ronde raampje
const RAAM_R := 17.0
const PLEKBLAD := 238                                ## van de plank waar jij zit zie je ook de bovenkant: van deze rij tot PLEK[3]
