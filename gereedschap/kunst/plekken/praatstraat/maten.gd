# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de praatstraat. De huizen staan op een rij langs z (van rechtsachter naar linksvoor) en kijken naar +x;
## de rij en de straat lopen in een flauwe bocht. Alles in voxels.
const O := Vector2i(238, 132)          ## de pixel van voxel (0, 0, 0)

## Zoveel voxels staat de gevelrij naar voren op diepte z: een flauwe boog.
static func boog(z: float) -> float:
	var t := (z - 86.0) / 86.0
	return 12.0 * t * t

const STOEP := 10.0                    ## breedte van de stoep voor de huizen, vanaf de gevel
const GOOT := 13.0                     ## hier begint de rijweg
const OVER := 49.0                     ## hier eindigt hij
const OVERSTOEP := 52.0                ## en hier begint de stoep aan de overkant
const BAAN := 31.0                     ## het midden van wat hier reed
const BAAN_BREED := 21.0

## De huizen, van links (dichtbij) naar rechts (ver): waar ze beginnen (z), hoe breed, en hoe ver naar voren (x).
const HUIS := {"pakhuis": [98, 30, 1], "kleermaker": [70, 28, 1], "laag": [48, 22, 2], "bakker": [22, 26, 5], "schipper": [0, 22, 11]}
## De deuren: z van de rechterkant, breed, hoog, en x van de gevel.
const DEUR := {"deur1": [104, 14, 25, 1], "deur2": [72, 11, 21, 1], "deur3": [53, 11, 15, 2], "deur4": [24, 11, 21, 5], "deur5": [8, 11, 21, 11]}

## De plassen: hoe ver van de gevels, z, en hoe groot. Ze liggen in de lengte van de straat.
const PLASSEN := [[19.0, 104.0, 3.6, 13.0], [40.0, 92.0, 5.0, 9.0], [22.0, 44.0, 4.4, 10.0], [43.0, 128.0, 3.4, 8.0], [34.0, 22.0, 4.0, 9.0], [28.0, 138.0, 3.2, 7.0]]
