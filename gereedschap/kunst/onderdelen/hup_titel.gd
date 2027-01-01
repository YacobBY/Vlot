# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De huisjes van het beginscherm van Hup: een per hoofdstukje, in drie standen: `#slaapt` (nog niet aan de beurt), `#open` en `#licht` (uit). `bak.sh hup_titel` -> beeld/hup_titel.png + .json.
## huis1_1 tot huis1_5 zijn van verhaal 1, huis2_* van verhaal 2, huis3_* van verhaal 3. Het tekenen staat in onderdelen/hup/huisjes.gd.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Huis := preload("res://onderdelen/hup/huisjes.gd")
const RIJ := [["soep", "pan", "boot", "maan", "das"], ["mat", "muts", "lamp", "koffer", "paddo"], ["haan", "brokken", "scheef", "koe", "zon"]]

static func dingen() -> Dictionary:
	var d := {}
	for i in 3: for j in 5: for s in 3: d["huis%d_%d#%s" % [i + 1, j + 1, ["slaapt", "open", "licht"][s]]] = Huis.huisje.bind(RIJ[i][j], s)
	return d

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_titel", dingen())
