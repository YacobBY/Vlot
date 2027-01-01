# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de remise, in pixels van het beeld. Recht van voren; de vloer, de rails en de zijmuren lopen naar OOG.
const NUL := Vector2i(135, 240)
const OOG := Vector2(135, 150)
const LINKS := 24
const RECHTS := 246
const VLOER := 262                          ## hier raakt de achtermuur de vloer
const DEUR := Rect2i(43, 50, 184, 212)      ## de grote deuren in de achtermuur
const SPOOR := 23.5                         ## halve spoorbreedte bij de achtermuur
const TRAM_VOET := 298                      ## de rij waar de wielen staan
const LAMP := Vector2(223, 92)              ## de lantaarn
const RAAM := [Rect2i(83, 133, 21, 53), Rect2i(110, 130, 50, 56), Rect2i(166, 133, 21, 53)]
const OGEN := [Vector2(105, 232), Vector2(165, 232)]
