# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het beeld door de bril van Das (Los, hoofdstukje 7): twee ronde glazen over de hele plek. Apart van los_spul, want het is een plaat van 270 x 360. `bak.sh los_bril` -> beeld/los_bril.png + .json
const Basis_ := preload("res://onderdelen/los/basis.gd")
const Plein := preload("res://onderdelen/los/plein.gd")
static func bak(uit: String) -> void: Basis_.bak(uit, "los_bril", {"brilkijk": Plein.brilkijk}, {"plek": {"brilkijk": ["dorpsplein", 0, 0, "over alles heen; boven en onder (hoge telefoon) dezelfde kleur als de hoek"]}})
