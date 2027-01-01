# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De schaduwen van verhaal 3 van Hup (hoofdstukje 5): de zon is op, en elke schaduw doet iets. `bak.sh hup_schaduw` -> beeld/hup_schaduw.png + .json. Een kleur, dus een heel klein vel.
## <dier>#<houding>: krul (rust, loopA, loopB: hij komt van het hek gekropen), haan (rust, kraaitA, kraaitB: hij kraait zonder geluid), eend (rust, schrikA, juichA), koe (rust: over het halve erf), schaap, geit, haas.
## (0, 0) = het voetpunt van het dier; leg hem eronder. Verandert een dier, bak dit dan opnieuw.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Spul := preload("res://onderdelen/hup/spul3.gd")
const WIE := {"krul": ["rust", "loopA", "loopB"], "haan": ["rust", "kraaitA", "kraaitB"], "eend": ["rust", "schrikA", "juichA"], "koe": ["rust"], "schaap": ["rust"], "geit": ["rust"], "haas": ["rust", "juichA"]}

static func dingen() -> Dictionary:
	var d := {}
	for w: String in WIE: for h: String in WIE[w]: d["%s#%s" % [w, h]] = Spul.schaduw.bind(w, h, 0.62 if w != "koe" else 1.05)
	return d

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_schaduw", dingen())
