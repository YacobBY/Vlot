# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat op de dorpskermis, in pixels van het beeld. De baan loopt van links naar rechts; de bal komt van links.
const NUL := Vector2i(135, 300)            ## de pixel van voxel (0, 0, 0)
const EINDER := 148
const BAAN := [238, 280]                   ## de achterkant en de voorkant van de kegelbaan
const STA := 264                           ## hier staan de kegels
const KEGEL := 92                          ## de eerste kegel, en zo ver staan ze uit elkaar
const TUSSEN := 18
const BAL := Vector2(33, 259)              ## het midden van de bal
const MOLEN := Vector2(42, 180)            ## de voet van de draaimolen
const BORD := Rect2i(83, 146, 82, 44)      ## het lege vlak van bord1
const KRAAM := Vector2(218, 234)           ## de voet van de kraam, in het midden
const TAFEL := Vector2(53, 336)            ## de voet van de tafel (of de wafel)
const PAAL_L := Vector2(9, 88)             ## hier hangt de slinger aan de palen
const PAAL_R := Vector2(261, 78)

## De slinger: een boog door het midden, zoveel lager dan de palen.
static func slinger_y(x: float) -> float:
	var u := (x - PAAL_L.x) / (PAAL_R.x - PAAL_L.x)
	return lerpf(PAAL_L.y, PAAL_R.y, u) + 31.0 * (1.0 - pow(u * 2.0 - 1.0, 2.0))
