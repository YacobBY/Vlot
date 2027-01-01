# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Waar alles staat bij de start van de race, in pixels van het beeld (270 x 360). De rivier loopt van je af, naar VP. Een vak is [links, boven, rechts, onder].

const BOVEN := 120
const VP := Vector2(150, 126)               ## hier verdwijnt de rivier; ook de einder
const ZON := Vector2(178, 112)
const DEK := 290                             ## de rand van de steiger; daaronder sta jij
const OEVER_L := [[0, 222], [40, 196], [76, 172], [112, 148], [138, 132], [151, 126]]      ## de waterlijn links en rechts: [kolom, rij]
const OEVER_R := [[270, 240], [236, 208], [208, 180], [184, 153], [162, 134], [149, 126]]

# --- de startpoort
const PAAL_L := Vector2i(64, 212)            ## voet in het water
const PAAL_R := Vector2i(208, 212)
const PAALTOP := 44
const DOEK := [76, 58, 196, 92]              ## het lege vlak van het spandoek
const LINT := 199

# --- de boten: midden van de waterlijn
const BAD := Vector2i(136, 272)
const RAAF := Vector2i(44, 250)
const OTTER := Vector2i(224, 254)
const MAST := Vector2i(166, 190)             ## waar de vlag aan het bad hangt

const TRIBUNE := Vector2i(28, 212)
const STOEL := Vector2i(244, 226)            ## de hoge stoel van de scheidsrechter
const TOETER := Vector2i(238, 332)           ## de megafoon, op zijn kist
const TOUW := Vector2i(24, 338)
const MOLEN := Vector2i(222, 128)
const FLES := Vector2i(126, 178)            ## de fles, midden op de rivier
const BORD2 := [7, 260, 53, 284]             ## twee lege bordjes op de rand van de steiger, bij de boten: voor regel 88 en regel 212
const BORD3 := [213, 260, 259, 284]
const SPRIET := Vector2i(78, 234)            ## hier staat het vlaggetje van Raaf in zijn band
const LAMP := Vector2i(184, 269)              ## de stormlamp, op de paal tussen het bad en de plank
const PLONS := Vector2i(122, 236)            ## hier springt Raaf erin; zet de plons ergens anders neer voor wie er nog meer springt
const SOLDAAT := Vector2i(104, 237)          ## op de rand van het bad
const TOMAAT := Vector2i(150, 241)           ## in het bad, net boven de rand
const RAKET := Vector2i(200, 330)
