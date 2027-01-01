# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De bus van Hup (verhaal 2, hoofdstukje 5): de paddenstoelen waar hij stopt, wie er uit zijn raampje kijkt, de rups die maar naar binnen blijft gaan, de tas van de muis, en het licht van zijn ogen.
## `bak.sh hup_bus` -> beeld/hup_bus.png + .json. De bus zelf is een dier: krul@bus. Waar elk ding hoort staat in de .json onder `plek`, en uitgelegd in productie/gaten-hup.md. Het tekenen staat in onderdelen/hup/spul2.gd en raampje.gd.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Spul := preload("res://onderdelen/hup/spul2.gd")

## Waar een ding hoort: [plek, x, y in kunstpixels, ligt het plat achter de dieren (`ver`)]. Komt zo in de .json, onder `plek`.
const PLEK := {
	"halte1": ["beekweg", 112, 276, false],
	"halte2": ["beekweg", 206, 330, false],
}

static func dingen() -> Dictionary:
	var d := {}
	for nr in 2: for n in 3: d["halte%d#%d" % [nr + 1, n]] = Spul.halte.bind(nr, n)
	for n in 2:
		d["muistas#%d" % n] = Spul.muistas.bind(n)
		d["pootje#%d" % n] = Spul.pootje.bind(n)
	for n in 4: d["rups_staart#%d" % n] = Spul.rups_staart.bind(n)
	d["rups_kop"] = Spul.rups_kop
	for w: String in Spul.Raampje.WIE: d["raam_" + w] = Spul.raam.bind(w)
	d["koplamp"] = Spul.koplamp
	d["ooglicht"] = Spul.ooglicht
	for q: Array in [["olifant", "woorden1c"], ["fiets", "woorden1c"], ["lamp", "woorden1c"]]: d["denk_" + str(q[0])] = Spul.denk.bind(q[1], q[0])
	return d

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_bus", dingen(), {"plek": PLEK})
