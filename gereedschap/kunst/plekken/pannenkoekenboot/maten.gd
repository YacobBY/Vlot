# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat op de pannenkoekenboot, in pixels van het beeld.
const WAL := 198                   ## hier begint het water, aan de overkant
const DEK := 262                   ## de achterkant van het dek
const DEKVOOR := 295               ## de voorkant van het dek
const WATER := 334                 ## de waterlijn langs de romp
const ZEIL := [134, 152, 163]      ## het dekzeil: achterkant, voorkant, en hoe laag de schulprand hangt
const STAPEL := Vector2i(168, 250)
const FORNUIS := Vector2i(54, 264)
const TAFEL := Vector2i(114, 264)
const ROER := Vector2i(218, 244)
const RAD := Vector2i(42, 318)
const MAST := Vector2i(92, 136)
const LAMPIONNEN := [[30, 171], [76, 174], [136, 174], [198, 171]]
