# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De tekening van de brug in twee nachten, en de weekstrook (Bron, verhaal 2, hoofdstukje 3 en 4). `bak.sh bron_tekening` -> beeld/bron_tekening.png + .json. Hoe de lagen op elkaar gaan staat boven in onderdelen/bron/tekening.gd.
const B := preload("res://onderdelen/bron/basis.gd")
const Tekening := preload("res://onderdelen/bron/tekening.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_tekening", Tekening.dingen(), {"week": Tekening.WEEK})
