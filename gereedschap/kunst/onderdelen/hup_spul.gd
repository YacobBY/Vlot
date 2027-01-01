# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen bij verhaal 1 van Hup: wat er uit de bollen ploft, wat de dieren in hun poten krijgen, en wat er op het weggetje en bij Das bij komt. `bak.sh hup_spul` -> beeld/hup_spul.png + .json.
## Waar elk ding hoort staat in de .json onder `plek`, en uitgelegd in productie/gaten-hup.md. Het tekenen zelf staat in onderdelen/hup/.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Boot := preload("res://onderdelen/hup/boot.gd")
const Spul := preload("res://onderdelen/hup/spul1.gd")

## Waar een ding hoort: [plek, x, y in kunstpixels, ligt het plat achter de dieren (`ver`)]. Komt zo in de .json, onder `plek`.
const PLEK := {
	"papierboot": ["beekweg", 160, 212, false],
	"papierboot_achter": ["beekweg", 160, 212, false],
	"papierboot_voor": ["beekweg", 160, 212, false],
	"pan_vuur": ["dashuis", 118, 128, false],
	"sok_zeef": ["dashuis", 112, 112, false],
	"boot_kom": ["dashuis", 52, 238, false],
	"stoel": ["dashuis", 118, 296, false],
}

static func dingen() -> Dictionary:
	var d := {}
	for n in 2:
		d["papierboot#%d" % n] = Boot.heel.bind(0, n)
		d["papierboot_voor#%d" % n] = Boot.voor.bind(0, n)
		d["papierboot_laag_voor#%d" % n] = Boot.voor.bind(1, n)
		d["papierboot_zacht_voor#%d" % n] = Boot.voor.bind(2, n)
	d["papierboot_achter"] = Boot.achter.bind(0)
	d["papierboot_laag_achter"] = Boot.achter.bind(1)
	d["papierboot_zacht_achter"] = Boot.achter.bind(2)
	d["papierboot_zacht"] = Boot.heel.bind(2, 0)
	for n in 4: d["papier#%d" % n] = Boot.vouwen.bind(n)
	d["papierhoed"] = Boot.hoed.bind(-0.14)
	for n in 3: d["boot_kom#%d" % n] = Boot.kom.bind(n)
	d["pen"] = Spul.pen.bind(false)
	d["pen_boven"] = Spul.pen.bind(true)
	for n in 2: d["pen_nep#%d" % n] = Spul.nep.bind(n)
	for n in 4: d["nap#%d" % n] = Spul.nap.bind(n)
	d["pet"] = Spul.pet.bind(1.0)
	for n in 4: d["kom#%d" % n] = Spul.kom.bind(n)
	d["lepel_in_kom"] = Spul.lepel
	for n in 4: d["stoel#%d" % n] = Spul.stoel.bind(n)
	for n in 3: d["sok_zeef#%d" % n] = Spul.sok_zeef.bind(n)
	for n in 4: d["pan_vuur#%d" % n] = Spul.pan_vuur.bind(n)
	for n in 3:
		d["denk_stoel#%d" % n] = Spul.denk_stoel.bind(n)
		d["denk_paraplu#%d" % n] = Spul.denk_paraplu.bind(n)
		d["denk_pannenkoek#%d" % n] = Spul.denk_pannenkoek.bind(n)
		d["denk_kussen#%d" % n] = Spul.denk_kussen.bind(n)
	d["denkwolk"] = Spul.wolk
	return d

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_spul", dingen(), {"plek": PLEK})
