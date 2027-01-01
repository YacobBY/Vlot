# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen bij verhaal 2 van Bron, Twaalf uur op de brug. `bak.sh bron_broers` -> beeld/bron_broers.png + .json. Waar elk ding hoort staat in productie/gaten-bron.md.
const B := preload("res://onderdelen/bron/basis.gd")
const Broers := preload("res://onderdelen/bron/broers.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_broers", Broers.dingen())
