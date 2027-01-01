# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Acht ramen van dichtbij, donker en aan (Bron). `bak.sh bron_ruiten` -> beeld/bron_ruiten.png + .json. In `glas` staat waar de tekst past: [x, y, breed, hoog] vanaf het midden.
const B := preload("res://onderdelen/bron/basis.gd")
const Ruiten := preload("res://onderdelen/bron/ruiten.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_ruiten", Ruiten.dingen(), {"glas": [-40, -26, 80, 40]})
