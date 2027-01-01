# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De put van beekweg als alles onder water staat, en de kikker los op zijn dakje (Hup, verhaal 1, hoofdstukje 3). Een eigen vel, want op hup_weg pasten de kleuren er niet meer bij. `bak.sh hup_put` -> beeld/hup_put.png + .json.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Weg := preload("res://onderdelen/hup/weggetje.gd")
const PLEK := {"put_vol": ["beekweg", 229, 291, false], "dak_kikker": ["beekweg", 227, 229, false]}

static func dingen() -> Dictionary:
	var d := {}
	for n in 2: d["put_vol#%d" % n] = Weg.put_vol.bind(n)
	for n in 3: d["dak_kikker#%d" % n] = Weg.kikker.bind(n)
	return d

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_put", dingen(), {"plek": PLEK})
