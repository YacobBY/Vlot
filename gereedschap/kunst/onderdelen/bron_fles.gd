# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De fles met het briefje, van dichtbij (Bron, verhaal 3, hoofdstukje 5). `bak.sh bron_fles` -> beeld/bron_fles.png + .json. Hoe de lagen op elkaar gaan staat boven in onderdelen/bron/fles.gd. `hals` = waar de kurk zit.
const B := preload("res://onderdelen/bron/basis.gd")
const Fles := preload("res://onderdelen/bron/fles.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_fles", Fles.dingen(), {"hals": [73, -9], "papier": [-16, 2]})
