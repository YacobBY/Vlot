# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De oude brug, gezien uit het raam van de redactie (Bron). `bak.sh bron_brug` -> beeld/bron_brug.png + .json. Wat er allemaal kan veranderen staat boven in onderdelen/bron/brug.gd; waar de broers staan in `plek`.
const B := preload("res://onderdelen/bron/basis.gd")
const Brug := preload("res://onderdelen/bron/brug.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_brug", Brug.dingen(), {"plek": Brug.PLEK})
