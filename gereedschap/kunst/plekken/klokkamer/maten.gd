# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de klokkamer, in pixels van het beeld. Recht van voren; de vloer en de zijmuren lopen naar OOG.
const NUL := Vector2i(135, 240)
const OOG := Vector2(135, 146)
const LINKS := 22
const RECHTS := 248
const VLOER := 238                          ## hier raakt de achtermuur de vloer
const BORST := 208                          ## zo hoog is het muurtje in de bogen
const BOGEN := [Rect2i(31, 60, 56, 148), Rect2i(105, 60, 60, 148), Rect2i(183, 60, 56, 148)]
const SPIL := Vector2(135, 34)              ## hier draait de klok om
const KLOK_TOP := 54.0
const KLOK_RAND := 168.0
const EINDER := 142
const ZON := Vector2i(218, 112)
const MAAN := Vector2i(216, 92)
const GAT := Rect2i(192, 300, 58, 34)       ## het trapgat in de vloer
