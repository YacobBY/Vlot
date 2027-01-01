# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen bij verhaal 2 van Hup: wat er onder het huisje van Krul uit steekt, wat er binnen bij komt, en de spullen van Mier (ook aan zee). De bus en zijn haltes staan in hup_bus.
## `bak.sh hup_spul2` -> beeld/hup_spul2.png + .json. Waar elk ding hoort staat in de .json onder `plek`, en uitgelegd in productie/gaten-hup.md. Het tekenen zelf staat in onderdelen/hup/spul2.gd.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Spul := preload("res://onderdelen/hup/spul2.gd")

## Waar een ding hoort: [plek, x, y in kunstpixels, ligt het plat achter de dieren (`ver`)]. Komt zo in de .json, onder `plek`.
const PLEK := {
	"zeeschilderij": ["slakkenhuis", 75, 104, true],
	"raam_binnen": ["slakkenhuis", 191, 50, true],
	"oogjes": ["slakkenhuis", 163, 121, true],
	"palm": ["slakkenhuis", 127, 173, true],
	"kapstok_wip": ["slakkenhuis", 75, 152, true],
}

static func dingen() -> Dictionary:
	var d := {}
	for n in 3:
		d["uit_mat#%d" % n] = Spul.uit_mat.bind(n)
		d["uit_muts#%d" % n] = Spul.uit_muts.bind(n)
		d["riem#%d" % n] = Spul.riem.bind(n)
		d["oogjes#%d" % n] = Spul.oogjes.bind(n)
		d["raam_binnen#%d" % n] = Spul.raam_binnen.bind(n)
	d["uit_mand"] = Spul.uit_mand
	for n in 2:
		d["uit_maan#%d" % n] = Spul.papiermaan.bind(n, false)
		d["uit_zon#%d" % n] = Spul.papiermaan.bind(n, true)
		d["stokmaan#%d" % n] = Spul.papiermaan.bind(n, false, true)
		d["parasol#%d" % n] = Spul.papiermaan.bind(n, true, true)
		d["zwemband#%d" % n] = Spul.zwemband.bind(n)
		d["palm#%d" % n] = Spul.palm.bind(n)
		d["kapstok_wip#%d" % n] = Spul.kapstok.bind(n)
	d["mand_poes"] = Spul.mand_poes.bind(0)
	for n in 4:
		d["zeeschilderij#%d" % n] = Spul.zeeschilderij.bind(n)
	for n: int in [3, 4]: d["streepjes#%d" % n] = Spul.streepjes.bind(n)
	for n in 6: d["kaartje#%d" % n] = Spul.kaartje.bind(n)
	d["emmertje"] = Spul.emmertje
	d["schepje"] = Spul.schepje
	return d

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_spul2", dingen(), {"plek": PLEK})
