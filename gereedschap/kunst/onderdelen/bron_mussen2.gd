# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De andere vijf mussen van het spelletje Het gerucht (`mus7/rust` ... `mus11/slaapt`), met dezelfde houdingen als bron_mussen. `bak.sh bron_mussen2` -> beeld/bron_mussen2.png + .json. Wie wie is staat boven in onderdelen/bron/mus.gd.
const B := preload("res://onderdelen/bron/basis.gd")
const Mus := preload("res://onderdelen/bron/mus.gd")

static func een(n: int, h: String) -> Object: return Mus.new(n).plaat(h, 0)

static func dingen() -> Dictionary:
	var d := {}
	for n in range(7, 12): for h: String in Mus.NAMEN: d["mus%d/%s" % [n, h]] = een.bind(n, h)
	return d

static func bak(uit: String) -> void: B.bak(uit, "bron_mussen2", dingen())
