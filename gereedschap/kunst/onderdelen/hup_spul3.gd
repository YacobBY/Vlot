# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Losse dingen bij verhaal 3 van Hup (Lekukeku): de vier brokken, de kom en de mok, de kromme paal, wat er uit de wol valt, sterren in de drinkbak, de zon die knippert, en de o die voorbij rolt.
## `bak.sh hup_spul3` -> beeld/hup_spul3.png + .json. Waar elk ding hoort staat in de .json onder `plek`, en uitgelegd in productie/gaten-hup.md. Het tekenen zelf staat in onderdelen/hup/spul3.gd.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Spul := preload("res://onderdelen/hup/spul3.gd")

## Waar een ding hoort: [plek, x, y in kunstpixels, ligt het plat achter de dieren (`ver`)]. Komt zo in de .json, onder `plek`.
const PLEK := {
	"paal_krom": ["erf", 141, 253, false],
	"zon_knipper": ["erf", 209, 99, true],
	"zon_knipper_scheef": ["erf", 209, 99, true],
	"zon_knipper_om": ["erf", 209, 99, true],
	"zon_tong": ["erf", 209, 99, true],
	"zon_randje": ["erf", 209, 137, true],
	"hek_hap": ["erf", 0, 0, false],
	"hek_hap_nacht": ["erf", 0, 0, false],
	"ster_bak": ["erf", 60, 306, false],
}

static func dingen() -> Dictionary:
	var d := {}
	for w: Array in [["ku_koe", "koe"], ["ke", "eend"], ["le", "schaap"], ["ku_geit", "geit"]]:
		for h in 3: for z in 2: d["brok_%s%s#%d" % [w[0], ["", "_roze", "_rood"][h], z]] = Spul.brok.bind(w[1], h, z == 1)
	d["kom_groot"] = Spul.kom_groot.bind("")
	d["kom_groot_voor"] = Spul.kom_groot.bind("voor")
	d["mok"] = Spul.mok
	for n in 4:
		d["paal_krom#%d" % n] = Spul.paal_krom.bind(n)
		d["ster_bak#%d" % n] = Spul.ster.bind(n)
		d["o#%d" % n] = Spul.o_rolt.bind(n)
		d["muts_waait#%d" % n] = Spul.muts_waait.bind(n)
	for n in 3:
		d["zon_randje#%d" % n] = Spul.randje.bind(n)
		d["slik#%d" % n] = Spul.slik.bind(n)
	for n in 2:
		d["knijper#%d" % n] = Spul.knijper.bind(n)
		d["sok#%d" % n] = Spul.sok.bind(n)
		d["veer#%d" % n] = Spul.veer.bind(n)
		d["hek_hap#%d" % n] = Spul.hek_hap.bind(n, false)
		d["hek_hap_nacht#%d" % n] = Spul.hek_hap.bind(n, true)
	for q: Array in [["ei", "woorden1"], ["brood", "woorden1"], ["maan", "woorden1"]]: d["denk_" + str(q[0])] = Spul.denk.bind(q[1], q[0])
	d["zon_knipper"] = Spul.zon.bind("")
	d["zon_knipper_scheef"] = Spul.zon.bind("scheef")
	d["zon_knipper_om"] = Spul.zon.bind("om")
	d["zon_tong"] = Spul.zon.bind("om", true)
	return d

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_spul3", dingen(), {"plek": PLEK})
