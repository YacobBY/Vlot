# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de Rechtstraat, in pixels van het beeld (270 x 360). De straat loopt kaarsrecht naar het vluchtpunt VP. Een vak is [links, boven, rechts, onder]; van een bord is het
## alleen het lege vlak waar een zin op kan.
##
## De grond is een plat vlak in perspectief: op rij y is een punt Z = DIEP / (y - VP.y) ver weg, en X = (x - VP.x) * Z / F opzij. Op rij 290 is een stap van X precies een pixel.

const BOVEN := 120
const VP := Vector2(126, 150)
const F := 320.0
const DIEP := 44800.0

const VOOR := 392.0                          ## dichterbij dan dit (rij 264) is het pleintje waar jij staat
const WEG := [-38.0, 30.0]                 ## de rijweg, van en tot
const VELD := [-46.0, 400.0, 1120.0]       ## het grasveld: links van X, van Z tot Z
const HUIZEN := 190                          ## hier staan de huizen achter het veld
const HOEKHUIS := [158, 268]               ## het hoekhuis met de snackbar: links, en zijn voet
const SPOOR := [-4.0, 520.0, 170.0, 12.0]  ## de rails: X van het midden, waar de bocht begint, zijn straal, en de halve breedte

# --- de borden
const BORD1 := [38, 239, 82, 257]          ## voor het hekje van het gras
const BORD2 := [140, 190, 162, 212]        ## rond, naast de slagboom
const BORD3 := [172, 167, 258, 185]        ## lang, boven de snackbar
const BORD4 := [200, 86, 256, 113]         ## aan de muur
const BORD5 := [206, 122, 250, 136]        ## een bord aan een bord
const BORD6 := [6, 174, 36, 197]           ## bij de halte
const BORD7 := [72, 170, 108, 182]         ## een pijl
const BORD8 := [78, 124, 108, 150]         ## achthoekig, boven aan de paal

const PAAL := Vector2i(93, 265)
const SLAGBOOM := Vector2i(103, 252)
const RONDPAAL := Vector2i(151, 254)
const HALTE := Vector2i(21, 304)
const BANK := Vector2i(50, 307)
const TRAM := Vector2i(124, 187)
const LUIK := [178, 205, 252, 239]         ## de opening van de snackbar
const FRIET := Vector2i(236, 240)
const HEK := 263                            ## de rij waar het hekje staat
const BOOM := Vector2i(52, 208)
const BLOEM := Vector2i(254, 300)
const DUIF := Vector2i(93, 117)
const LANTAARN := Vector2i(148, 132)        ## het licht van de lantaarn aan de hoek

static func z(y: float) -> float: return DIEP / maxf(0.5, y - VP.y)
static func x(px: float, y: float) -> float: return (px - VP.x) * z(y) / F
## De pixel van een punt op de grond.
static func p(wx: float, wz: float) -> Vector2: return Vector2(VP.x + wx * F / wz, VP.y + DIEP / wz)
