# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen bij verhaal 2 van Los (winter). `bak.sh los_spul` -> beeld/los_spul.png + .json. Waar elk ding hoort staat in de .json onder `plek`, en uitgelegd in productie/gaten-los.md.
## Het tekenen staat in onderdelen/los/. Verhaal 3 heeft een eigen vel (los_spul3), verhaal 4 ook (los_spul4). Vlug kijken: LOS=kar,pan BAK_UIT=<map> ./bak.sh los_spul bakt alleen die twee.
const Basis_ := preload("res://onderdelen/los/basis.gd")
const Kok := preload("res://onderdelen/los/kok.gd")
const Plein := preload("res://onderdelen/los/plein.gd")
const Vest := preload("res://onderdelen/los/vest.gd")

## ding: [plek, px, py, hoe]. px, py = de kunstpixel waar (0, 0) van de plaat komt; hoe = waar het voor of achter hoort, of aan welk punt van een dier het hangt.
const PLEK := {
	"kar": ["dorpsplein", 128, 252, "op diepte; Koe staat aan de kant van de duwstang, 36 px links en 14 px hoger"], "kar_soep": ["dorpsplein", 222, 216, "op diepte"], "kar_wortel": ["dorpsplein", 222, 216, "op diepte"],
	"soep_laag": ["dorpsplein", 146, 162, "in plaats van het ding soep"], "geul": ["dorpsplein", 146, 162, "in plaats van het ding soep"], "enkels": ["dorpsplein", 172, 190, "over Vos heen, op zijn voetpunt (houding rust)"],
	"wortel": ["dorpsplein", 200, 200, "in de soep; ook op 168,182 en 226,214"], "wortel_ligt": ["dorpsplein", 204, 204, "in de geul"], "wortel_hoed": ["", 5, -36, "vanaf het voetpunt van vos@hoed (rust, kijkt rechtsonder): boven uit zijn hoed"],
	"kaart": ["dorpsplein", 100, 120, "valt van hier naar de rug van Punt"], "kaart_rug": ["", 0, -2, "op het anker rug van egel@punt"], "spat": ["", -11, 0, "op het anker bord van koe@kok, op de eerste letter"],
	"lepel_bek": ["", 0, 0, "op het anker bek van de poes"], "pen_riet": ["", 2, 14, "onder het anker bek van Vos, met de punt in de soep"], "pan_schep": ["", 10, 4, "voor het anker bek van Vos"],
	"kuilen": ["dorpsplein", 80, 196, "in plaats van het ding poten (zelfde nulpunt), tot Kat door de bril kijkt"], "kuil": ["dorpsplein", 138, 290, "op de grond, onder de dieren"], "afdruk": ["dorpsplein", 138, 290, "op de grond, onder de dieren: in plaats van kuil"], "afdruk_punt": ["dorpsplein", 60, 300, "op de grond"],
	"kapsneeuw": ["dorpsplein", 246, 142, "voor de lantaarn"], "plukje_pet": ["", 0, 0, "midden boven op de pet van Das"], "plukje_glas": ["", 0, 0, "op het anker bril van das@bril"],
	"wekker": ["dorpsplein", 97, 256, "in de sneeuw, naast het linkerbord"], "wekker_blauw": ["dorpsplein", 170, 322, "in de sneeuw"], "wekker_groen": ["dorpsplein", 130, 246, "in de sneeuw"], "wekkertje": ["", 0, 0, "op het anker bril van das@bril, of rug van Punt"],
	"torensneeuw": ["dorpsplein", 146, 102, "voor de staart; 3 blijft liggen"], "luikogen": ["dorpsplein", 100, 110, "op de toren, in het linkerraam"], "raamogen": ["dorpsplein", 141, 110, "op de toren, in het rechterraam, als de staart binnen is"],
	"bril_los": ["", 0, 0, "in de poot van Das (anker bek, 6 px lager): hij houdt hem voor je op"], "bril_kat": ["", 0, 0, "over Kat heen, op haar voetpunt (houding rust)"],
	"staartlus_achter": ["dorpsplein", 150, 176, "achter Kat (houding zit), zelfde punt; van de grond omhoog schuiven"], "staartlus_voor": ["dorpsplein", 150, 176, "over Kat heen"],
	"hoop_punt": ["dorpsplein", 168, 330, "in plaats van Punt"], 
	"vest_das_bril": ["waslijntuin", 151, 318, "in plaats van het ding vest_das (zelfde nulpunt)"], "vest_wijst": ["waslijntuin", 100, 320, "de mouw wijst naar de toren in de verte"],
	"muts_punt": ["waslijntuin", 215, 325, "in plaats van Punt"], "vestnest_achter": ["dorpsplein", 135, 252, "onder het beest"], "vestnest_voor": ["dorpsplein", 135, 252, "over het beest"], "vestnest_mouw": ["dorpsplein", 135, 252, "over het beest, als laatste"],
	"feesttafel": ["dorpsplein", 135, 330, "vooraan"], "blad": ["", 0, 0, "in de poot van Das (anker bek, 8 px lager); 2 past op bord2"], "drup": ["dorpsplein", 229, 236, "aan de sneeuw van bord2; ook 41,226 bij bord1"], "veegstreep": ["dorpsplein", 135, 296, "op de grond"],
}

static func bak(uit: String) -> void: Basis_.bak(uit, "los_spul", Kok.dingen().merged(Plein.dingen()).merged(Vest.dingen()), {"plek": PLEK})
