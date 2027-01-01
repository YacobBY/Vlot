# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de hal met de loketten, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder]. De achterwand loopt van kolom 0 tot HOEK; rechts daarvan
## is de zijwand met de deur naar de straat, in perspectief naar het vluchtpunt VP.

const BOVEN := 120                          ## zoveel rijen loopt de hal naar boven door
const VLOER := 226                          ## hier raakt de achterwand de vloer
const HOEK := 236
const VP := Vector2(122, 92)

# --- de loketten: vijf vakken van 46 breed
const VAK0 := 3
const VAK := 46
const RAAM := [131, 174]                    ## boven- en onderkant van een loket
const BLAD := [174, 180, 184]               ## het marmeren blad: achterkant, voorrand, onderkant
const LIJST := [116, 131]                   ## de houten lijst boven de loketten

# --- het bord, met de klok als kroon
const BORD := [25, 50, 211, 108]            ## het lege vlak: hier komt een zin
const KLOK := Vector2i(118, 31)
const KLOK_R := 13.0

# --- op het blad
const BEL := Vector2i(83, 179)
const REGISTER := Vector2i(27, 179)          ## het grote boek waar iedereen in staat
const STEMPEL := Vector2i(111, 179)

# --- op de vloer
const PAALTJES := [66, 108, 152, 192]       ## de vier koperen paaltjes
const PAALRIJ := 262
const PLANT := Vector2i(21, 276)
const NUMMER := Vector2i(221, 281)
const NUMMERBORD := [207, 219, 235, 239]    ## het lege vlak voor een getal
const MUISGAT := Vector2i(164, 226)          ## het loketje van de muizen, in de plint van de balie
const PRULLEN := Vector2i(250, 300)

static func raam(nr: int) -> Array: return [VAK0 + VAK * nr + 5, RAAM[0], VAK0 + VAK * nr + 41, RAAM[1]]
