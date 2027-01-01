# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in het Letterpad, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder]; van het bord is het alleen het lege vlak waar een zin op kan.

const BOVEN := 120
const VP := Vector2(139, 186)               ## het vluchtpunt: laag, want je bent klein
const F := 300.0
const DIEP := 31800.0                        ## op rij 292 is een pixel precies een pixel

const BORD := [57, 52, 213, 104]
const STANG := 25                            ## de ijzeren stang tussen de twee huizen, waar het bord aan hangt

const DEUR := [13, 199, 49, 263]            ## de deur van Uil: links, boven, rechts, onder
const TAFEL := Vector2i(82, 287)
const THEE := Vector2i(82, 266)
const LANTAARN := Vector2i(190, 260)         ## de voet
const LICHT := Vector2i(185, 178)            ## de lamp zelf
const HOOP := Vector2i(226, 334)
const DEURRAAF := [226, 200, 256, 268]
const EMMER := Vector2i(214, 232)
const WAS := [[104, 131], [177, 126]]       ## de waslijn in de steeg

static func z(y: float) -> float: return DIEP / maxf(0.5, y - VP.y)
## Het midden van de steeg op rij y: hij kronkelt.
static func midden(y: float) -> float:
	var t := clampf((y - 196.0) / 164.0, 0.0, 1.0)
	return 141.0 + 15.0 * sin(t * 8.6 + 0.5) * (0.30 + 0.9 * t) - 6.0 * t
const VEL := Vector2i(241, 220)              ## het vel papier op de deur van Raaf
const KRANT := Vector2i(241, 250)            ## zijn brievenbus
const BAK := Vector2i(112, 248)              ## de bak voor wat valt
const VLAG := Vector2i(102, 288)             ## de stok van jouw nieuwe vlag, tegen het tafeltje
