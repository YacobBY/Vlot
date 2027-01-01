# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen voor de straat de ochtend na een kop, en voor verhaal 3 van Bron. `bak.sh bron_straat` -> beeld/bron_straat.png + .json. Waar elk ding hoort staat in productie/gaten-bron.md.
const B := preload("res://onderdelen/bron/basis.gd")
const Straat := preload("res://onderdelen/bron/straat.gd")
const Zolder := preload("res://onderdelen/bron/zolder.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_straat", Straat.dingen().merged(Zolder.dingen()))
