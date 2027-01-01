# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De woorden van Hup als plaatje, voor in een ballon en in een bol. `bak.sh hup_woord` -> beeld/hup_woord.png + .json. Zet "hup_woord" vooraan in VELLEN van ui/plaatje.gd: dan klopt wat er in de ballon staat met wat het kind in het verhaal ziet.
const Basis_ := preload("res://onderdelen/hup/basis.gd")
const Boot := preload("res://onderdelen/hup/boot.gd")
const S1 := preload("res://onderdelen/hup/spul1.gd")
const S3 := preload("res://onderdelen/hup/spul3.gd")
const Woord := preload("res://onderdelen/hup/woord.gd")
const HUIS := "plekken/slakkenhuis/dingen"

static func dingen() -> Dictionary:
	return {
		# verhaal 1
		"papierboot": Boot.klein, "pan": Woord.pan.bind(false), "pan_om": Woord.pan.bind(true), "pen": S1.pen.bind(true, -0.72, 0.94), "nap": S1.nap.bind(2), "pet": S1.pet.bind(1.0),
		"soep": S1.kom.bind(1, 1.16), "stoel": S1.stoel.bind(0, 0.0, 0.84), "sok": S3.sok.bind(0), "zeef": S1.sok_zeef.bind(0), "volle_maan": Woord.maan,
		# verhaal 2
		"mat": Woord.mat, "muts": Woord.stuk.bind(HUIS, "muts#0"), "mand": Woord.stuk.bind(HUIS, "mand#0", [31, 38]), "lamp": Woord.stuk.bind(HUIS, "lampje#0", range(4, 20)), "koffer": Woord.stuk.bind(HUIS, "koffer#0"),
		"halte": S3.halte.bind(0, 0, 0.56),
		# verhaal 3
		"kom": S3.kom_groot.bind("", 0.98), "mok": S3.mok.bind(1.45), "o": S3.o_rolt.bind(0),
	}

static func bak(uit: String) -> void: Basis_.bak(uit, "hup_woord", dingen())
