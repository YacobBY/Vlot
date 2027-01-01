# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat er in verhaal 1 van Hup op een plek bij komt die er al is: op het weggetje (beekweg) en voor het raam van Das (dashuis). `bak.sh hup_weg` -> beeld/hup_weg.png + .json.
## Waar elk ding hoort staat in de .json onder `plek` (kunstpixels en voxels), en uitgelegd in productie/gaten-hup.md. Het tekenen zelf staat in onderdelen/hup/weggetje.gd en boot.gd.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Boot := preload("res://onderdelen/hup/boot.gd")
const Weg := preload("res://onderdelen/hup/weggetje.gd")

## Waar een ding hoort: [plek, x, y in kunstpixels, ligt het plat achter de dieren (`ver`)]. Komt zo in de .json, onder `plek`.
const PLEK := {
	"damp_kom": ["beekweg", 201, 76, true],
	"busje_pissebed": ["beekweg", 98, 290, false],
	"regenplas1": ["beekweg", 168, 308, true],
	"regenplas2": ["beekweg", 70, 318, true],
	"regenplas3": ["beekweg", 108, 272, true],
	"eilandje": ["beekweg", 92, 276, true],
	"spiegelhuis": ["beekweg", 208, 166, true],
	"spoor_lus": ["beekweg", 84, 303, true],
	"spoor_kring": ["beekweg", 124, 286, true],
	"maan_weg": ["beekweg", 0, 0, true],
	"maan_vol": ["beekweg", 235, 34, true],
	"maan_voor": ["beekweg", 0, 0, true],
	"boot_tak": ["beekweg", 270, 140, false],
	"raam_nacht": ["dashuis", 0, 0, true],
}

static func dingen() -> Dictionary:
	var d := {}
	for nr in 3: for n in 3: d["regenplas%d#%d" % [nr + 1, n]] = Weg.plas.bind(nr, n)
	for n in 2:
		d["eilandje#%d" % n] = Weg.eilandje.bind(n)
		d["spiegelhuis#%d" % n] = Weg.spiegelhuis.bind(n)
	for n in 3:
		d["damp_kom#%d" % n] = Weg.damp_kom.bind(n)
		d["busje_pissebed#%d" % n] = Weg.busje.bind(n)
		d["donker_krul#%d" % n] = Weg.ogen_krul.bind(n)
	for n in 4:
		d["spoor_lus#%d" % n] = Weg.spoor_lus.bind(n)
		d["spoor_kring#%d" % n] = Weg.spoor_kring.bind(n)
		d["donker_poes#%d" % n] = Weg.oog_poes.bind(n)
		d["raam_nacht#%d" % n] = Weg.raam.bind(n)
	d["maan_vol"] = Weg.maan
	d["maan_weg"] = Weg.maan_weg
	d["maan_voor"] = Weg.maan_voor
	for q: Array in [["krul", "krul"], ["eend", "eend"], ["haas", "haas"], ["poes", "hup_poes"]]:
		for n in 2: d["bult_%s#%d" % [q[0], n]] = Weg.bult.bind(q[1], ["slaaptA", "slaaptB"][n], false)
		d["bult_%s#licht" % q[0]] = Weg.bult.bind(q[1], "slaaptA", true)
	for n in 3: d["boot_tak#%d" % n] = Boot.aan_tak.bind(n)
	return d

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_weg", dingen(), {"plek": PLEK})
