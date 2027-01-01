# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat in de winkel van de klokkenmaker, in pixels van het beeld (270 x 360). Een vak is [links, boven, rechts, onder].

const BOVEN := 120
const VLOER := 236                                     ## hier raakt de achterwand de vloer
const LAMBRI := 198                                    ## hier begint het houten beschot
const KLOK := Vector2i(84, 258)                        ## de staande klok: midden onder
const DEUR := [60, 127, 108, 224]                      ## de deur in de klok; een dier past er net doorheen
const RUIT := [65, 132, 103, 219]                      ## de ruit in die deur, met een boog
const NIS := [0, 98, 40, 240]                          ## wat er achter het gordijn zit
const GORDIJN := Vector2i(20, 246)
const ZONDER := Vector2(25.5, 172.5)                   ## de klok zonder wijzers: het midden van de plaat
const KOEKOEK := Vector2i(200, 96)
const INKTVIS := Vector2i(249, 62)
const UIL := Vector2i(147, 98)
const LAMP := Vector2i(229, 158)                       ## het midden van de onderrand van de kap
const BANK := [136, 192, 276, 262]                     ## de werkbank: eerst het blad
const BLAD := 203                                      ## de voorrand van het blad
const ZANDLOPER := Vector2i(156, 200)
const TANDWIEL := Vector2i(192, 200)
const LOEP := Vector2i(238, 200)
const WIJZER1 := Vector2i(127, 262)                    ## de kleine wijzer leunt tussen de klok en de bank
const WIJZER2 := Vector2i(150, 250)                    ## de grote ligt onder de werkbank
