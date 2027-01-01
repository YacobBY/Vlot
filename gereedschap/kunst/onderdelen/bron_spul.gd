# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen bij de verhalen van Bron die op geen plek stonden. `bak.sh bron_spul` -> beeld/bron_spul.png + .json. Waar elk ding hoort staat in productie/gaten-bron.md.
const B := preload("res://onderdelen/bron/basis.gd")
const Hoed := preload("res://onderdelen/bron/hoed.gd")
const Haven := preload("res://onderdelen/bron/haven.gd")
const Schip := preload("res://onderdelen/bron/schip.gd")
const Hal := preload("res://onderdelen/bron/hal.gd")

static func dingen() -> Dictionary:
	var d := {}
	d.merge(Hoed.dingen())
	d.merge(Haven.dingen())
	d.merge(Schip.dingen())
	d.merge(Hal.dingen())
	return d

static func bak(uit: String) -> void: B.bak(uit, "bron_spul", dingen())
