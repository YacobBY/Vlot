# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul.gd"
## KRUL MET EEN VOL HUISJE (Hup, verhaal 2, hoofdstukje 2): mat, muts, mand en maan, en wie weet wat nog meer. Hij is doorgezakt, zijn huisje hangt scheef, en hij komt niet vooruit.
##   rek (A, M, B)     doe("rek"): hij rekt zich helemaal uit, zijn huisje blijft liggen waar het lag, en dan veert hij terug
##   plat              pfff: plat op de grond; alleen zijn ogen steken nog omhoog. plat_praat (A, B), plat_knipper
## De gewone houdingen zijn die van Krul, maar dan zwaar: laag, met een dikke rug en zijn huisje naar achteren.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "zit", "rekA", "rekM", "rekB", "plat", "plat_praatA", "plat_praatB", "plat_knipper", "klopA", "klopB"]
const ZWAAR := {
	"rust": {"kop": [8.6, 6.6], "knik": 0.10, "huis": [-4.4, 7.4, -0.30], "ver": [1.0, 6.4, 1.6, 0.5], "dicht": [0.4, 6.4, 1.9, 0.5]},
	"kijk": {"kop": [8.6, 7.0], "huis": [-4.4, 7.4, -0.28], "ver": [3.0, 6.6, 1.2, 0.6], "dicht": [-3.6, 5.6, 2.8, -0.6]},
	"praatA": {"kop": [8.8, 7.2], "knik": 0.02, "huis": [-4.4, 7.5, -0.30]},
	"praatB": {"kop": [8.6, 6.6], "knik": 0.10, "huis": [-4.4, 7.4, -0.28]},
	"blijA": {"kop": [8.4, 7.6], "huis": [-4.4, 7.5, -0.26]}, "blijB": {"kop": [8.4, 8.2], "huis": [-4.4, 7.7, -0.34]},
	"sip": {"huis": [-4.4, 7.2, -0.34]}, "schrikA": {"huis": [-4.4, 7.6, -0.40]}, "schrikB": {"huis": [-4.4, 7.4, -0.34]},
	"wijs": {"kop": [10.4, 7.2], "huis": [-4.4, 7.4, -0.30]}, "zit": {"kop": [7.0, 5.8], "huis": [-4.2, 7.0, -0.28]},
	"klopA": {"kop": [8.4, 7.2], "huis": [-4.4, 7.4, -0.44]}, "klopB": {"kop": [8.4, 7.2], "huis": [-4.4, 7.4, -0.14]},
	"rekA": {"kop": [17.6, 5.8], "knik": 0.10, "voor": 16.6, "staart": -12.0, "huis": [-4.6, 7.3, -0.24], "ver": [3.6, 5.0, 1.5, 0.8], "dicht": [3.0, 5.0, 1.8, 0.8]},
	"rekM": {"kop": [20.4, 5.2], "knik": 0.14, "voor": 19.4, "staart": -11.0, "huis": [-4.4, 7.4, -0.16], "ver": [4.6, 4.2, 1.5, 0.9], "dicht": [4.0, 4.2, 1.8, 0.9]},
	"rekB": {"kop": [3.6, 9.6], "knik": -0.24, "voor": 4.2, "staart": -10.6, "huis": [-4.6, 7.8, -0.44], "ver": [-2.6, 6.8, 2.0, -0.8], "dicht": [-3.2, 6.8, 2.2, -0.8]},
	"plat": {"kop": [9.6, 3.5], "knik": 0.10, "voor": 9.6, "staart": -13.6, "huis": [-4.4, 6.8, -0.36], "ver": [0.6, 7.4, 1.5, 0.2], "dicht": [0.0, 7.4, 1.8, 0.2]},
}

func houdingen() -> Array: return HEEFT

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"rekA": {"oog": 2}, "rekM": {"oog": 3, "mond": 2}, "rekB": {"oog": 4, "mond": 3}, "plat": {"oog": 2, "mond": 2}, "plat_praatA": {"oog": 2, "mond": 3}, "plat_praatB": {"oog": 2, "mond": 0}, "plat_knipper": {"oog": 3, "mond": 2}, "klopA": {}, "klopB": {}}
	g["ook"] = {}
	return g

func _begin(naam: String) -> Dictionary:
	var kort := "plat" if naam.begins_with("plat") else ("rust" if naam == "knipper" else naam)
	var s: Dictionary = super(kort).merged(ZWAAR.get(kort, {}), true)
	if naam == "plat_praatA": s["kop"] = [9.6, 4.1]
	return s
