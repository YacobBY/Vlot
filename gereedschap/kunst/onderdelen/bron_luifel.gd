# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De achtergrond van het gerucht (Bron, verhaal 1 hoofdstukje 2, en het spelletje). `bak.sh bron_luifel` -> beeld/bron_luifel.png + .json. In `plek.mussen` staan de zes voetpunten.
const B := preload("res://onderdelen/bron/basis.gd")
const Luifel := preload("res://onderdelen/bron/luifel.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_luifel", Luifel.dingen(), {"plek": {"mussen": Luifel.VOET, "boven": 120}})
