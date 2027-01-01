# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in het water van de plas te zien is bij het zomerrijm van Los (hoofdstukje 20): een tegel, een zegel, negen kegels, Punt met zijn tong uit, en Punt en Kat samen. Elk 2 beeldjes: het water beweegt.
## `bak.sh los_spiegel` -> beeld/los_spiegel.png + .json. Uitgerekend uit de platen van zomerstoep, dorpskermis, Punt en Kat: verandert daar iets, bak dit dan opnieuw.
const Basis_ := preload("res://onderdelen/los/basis.gd")
const Zomer := preload("res://onderdelen/los/zomer.gd")

const PLEK := {
	"spiegel_tegel": ["plas", 160, 122, "in het open water achter de boot"], "spiegel_zegel": ["plas", 160, 122, "in het open water achter de boot"], "spiegel_kegels": ["plas", 160, 122, "in het open water achter de boot"], "spiegel_punt": ["plas", 160, 122, "in het open water achter de boot"], "spiegel_samen": ["plas", 160, 122, "in het open water achter de boot"],
}

static func bak(uit: String) -> void: Basis_.bak(uit, "los_spiegel", Zomer.spiegels(), {"plek": PLEK})
