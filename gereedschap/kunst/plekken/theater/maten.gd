# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in het theater, in pixels van het beeld (270 x 360), gezien vanuit de zaal.
const BOVEN := 120
const NUL := Vector2i(135, 236)
const OPEN := [36, 46, 234, 222]            ## de opening van het toneel: links, boven, rechts, en waar het doek de vloer raakt
const ACHTER := 198                         ## hier raakt het decor de toneelvloer
const RAND := 238                           ## de voorrand van het toneel
const ZAAL := 259                           ## hier begint de vloer van de zaal
const VP := Vector2(135, 120)
const HOKJE := Vector2i(112, 240)           ## de souffleur
const TRAPJE := [196, 234]                  ## van en tot deze kolom kun je het toneel op
const SPOT := Vector2i(249, 34)
const CIRKEL := Vector2(150, 196)           ## hier valt het licht van de schijnwerper
const STAART := Vector2i(196, 231)
const LOGE := Vector2i(17, 152)
const AFFICHE := [243, 197, 265, 232]
const STOELEN := [[-7, 27], [29, 63], [65, 99], [171, 205], [207, 241], [243, 277]]
