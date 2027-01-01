# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@blauw.gd"
## SIEM met zijn blikken trommeltje tegen zijn borst (Bron, verhaal 2): daar zit alles in wat hij vijftig jaar bewaarde. Zijn portret is dat van schildpad@blauw.gd.
##   geeft              hij houdt het je voor;  geeft_knipper, geeft_praatA en geeft_praatB
const BLIK := Color("#DDB765")
const BLIK_D := PLAAT
const BLIK_L := KNOOP
const KRAS := Color("#B9574C")

const HOUDT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "loopA", "loopM", "loopB", "zit", "slaaptA", "slaaptB", "opzijA", "opzijB", "opzij_knipper", "opzij_praatA", "opzij_praatB",
	"omhoog", "omhoog_knipper", "omlaag", "omlaag_knipper", "omlaag_praatA", "omlaag_praatB", "zuchtA", "zuchtB", "geeft", "geeft_knipper", "geeft_praatA", "geeft_praatB"]
const ARM_T := {"blikD": [Vector3(1.4, 4.2, 7.4), Vector3(6.4, 4.0, 3.0)], "blikV": [Vector3(2.6, 4.6, 6.6), Vector3(7.8, 5.2, 2.2)], "geeftD": [Vector3(2.6, 4.6, 7.0), Vector3(8.6, 4.8, 3.6)], "geeftV": [Vector3(3.8, 5.0, 6.4), Vector3(10.0, 6.0, 2.4)]}

func houdingen() -> Array: return HOUDT
func armen() -> Dictionary: return super().merged(ARM_T, true)

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = (g["eigen"] as Dictionary).merged({"geeft": {}, "geeft_knipper": {"oog": 3}, "geeft_praatA": {"mond": 3}, "geeft_praatB": {}})
	g["ook"] = {"opzij": "opzijA", "zucht": "zuchtA"}
	return g

## Alles wat hij doet, met allebei zijn handen om het trommeltje.
func doe() -> Dictionary:
	var d := super().duplicate(true)
	for h: String in d: d[h]["arm"] = ["blikD", "blikV"]
	d["geeft"] = {"arm": ["geeftD", "geeftV"], "ver": 1, "helt": 0.10, "kop": [0.3, 0.2, 0.0]}
	for h in ["geeft_knipper", "geeft_praatB"]: d[h] = {"als": "geeft"}
	d["geeft_praatA"] = {"als": "geeft", "kop": [0.4, 0.6, 0.0], "knik": -0.08}
	return d

func _erbij_hem(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(10.0, 5.6, 0.6) if s.has("ver") else Vector3(7.6, 5.0, 0.4), 0.0, 0.5)
	_bus(Vector3(0, 0.0, 0), 1.7, 2.9, 2.9, BLIK, "blik", 0.5)
	_kleur(Vector3(0, -0.5, 0), Vector3(9, 0.42, 9), KRAS, "blik")
	_bus(Vector3(0, 1.9, 0), 0.55, 3.15, 3.0, BLIK_D, "deksel", 0.4)
	_kleur(Vector3(0.4, 2.5, 0.2), Vector3(2.0, 0.6, 2.0), BLIK_L, "deksel")
	_bol(Vector3(0, 2.7, 0), Vector3(0.6, 0.5, 0.6), BLIK_L, "knopje")
	_wijs("trommel", Vector3(0, 1.0, 0))
	_T = Transform3D.IDENTITY

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	uit["trommel"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		var q := _naar(_punt["trommel"], 1 if achter else 0)
		uit["trommel"].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
