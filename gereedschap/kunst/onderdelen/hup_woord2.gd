# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het tweede vel met plaatjes voor in een ballon van Hup; zie onderdelen/hup/woord2.gd. `bak.sh hup_woord2` -> beeld/hup_woord2.png + .json. Zet "hup_woord2" na "hup_woord" in VELLEN van ui/plaatje.gd.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const W := preload("res://onderdelen/hup/woord2.gd")
const S2 := preload("res://onderdelen/hup/spul2.gd")

static func dingen() -> Dictionary:
	return {"huis": W.huis, "weg": W.weg, "regen": W.regen, "drup": W.drup, "water": W.water, "muziek": W.muziek, "hup": W.hup, "slaap": W.slaap, "stapjes": W.stapjes, "lip": W.lip, "pil": W.pil, "top": W.top, "naam": W.naam, "palm": S2.palm.bind(0, 1.0), "riem": S2.riem.bind(0)}

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_woord2", dingen())
