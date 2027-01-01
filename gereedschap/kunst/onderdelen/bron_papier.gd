# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Briefhoofden, stempels, handtekeningen en sporen voor op de stukken van Bron. `bak.sh bron_papier` -> beeld/bron_papier.png + .json. Wat wat is staat boven in onderdelen/bron/papier.gd.
const B := preload("res://onderdelen/bron/basis.gd")
const Papier := preload("res://onderdelen/bron/papier.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_papier", Papier.dingen(), {"knipsel_oud": Papier.KNIPSEL})
