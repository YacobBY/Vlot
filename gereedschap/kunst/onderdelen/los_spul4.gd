# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen bij verhaal 4 van Los (zomer). `bak.sh los_spul4` -> beeld/los_spul4.png + .json. Waar elk ding hoort staat in de .json onder `plek`, en uitgelegd in productie/gaten-los.md.
const Basis_ := preload("res://onderdelen/los/basis.gd")
const Zomer := preload("res://onderdelen/los/zomer.gd")

const PLEK := {
	"kamer": ["dashuis", 0, 0, "van dichtbij, als het bordje groot in beeld komt"], "hamer": ["dashuis", 0, 0, "van dichtbij"], "spijker": ["dashuis", 213, 168, "in de muur tussen het aanrecht en de deur; laat het ding ton weg"], "pet_tafel": ["dashuis", 78, 256, "op het tafelkleed, naast het bord"], "pet_haak0": ["dashuis", 213, 168, "aan de spijker"],
	"adder_slaapt": ["nachtdak", 206, 264, "in plaats van het ding adder"], "adder_oog": ["nachtdak", 206, 264, "in plaats van het ding adder"], "adder_sjaal": ["", 0, 0, "over Kat heen, op haar voetpunt (houding zit)"],
	"bedje": ["dashuis", 168, 190, "vliegt uit de kamer, tolt, en valt"], "punt_raar": ["", 0, 0, "heel even in plaats van Punt, tussen tegel, zegel en kegel door"], "prikbord": ["zomerstoep", 232, 352, "vooraan rechts, op de stoep"], "zegeltje": ["zomerstoep", 150, 220, "dwarrelt van de stoep naar de neus van Vos of het voorhoofd van Kat"], "lijm": ["", 0, 0, "tussen het bordje en de z"],
	"rookslak": ["beekweg", 205, 84, "in plaats van het ding damp: uit de schoorsteen van Das"], "minibrief": ["beekweg", 92, 274, "in het brievenbusje, en dan op de rug van de mier"], "neus_door": ["", 0, 0, "over het stuk egel op een groot bordje"],
	"briefje": ["plas", 150, 190, "uit de snavel van de reiger naar Kat"], "briefje_dicht": ["plas", 176, 232, "op de steiger"], "briefje_open": ["plas", 176, 232, "op de steiger"],
	"vlag": ["nachtdak", 44, 168, "in de schoorsteen"], "tong": ["beekweg", 214, 262, "uit de bek van de kikker in de put"],
	"fles": ["plas", 178, 182, "drijft op de plas"], "fles_ver": ["plas", 190, 118, "heel ver weg"], "pan_inkt": ["plas", 96, 300, "op de steiger"], "inktbel": ["plas", 96, 290, "boven de pan"],
}

static func bak(uit: String) -> void: Basis_.bak(uit, "los_spul4", Zomer.dingen(), {"plek": PLEK})
