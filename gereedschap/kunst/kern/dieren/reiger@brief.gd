# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger.gd"
## De reiger met een briefje in zijn snavel. Zo staat hij in Los al vanaf hoofdstukje 1 in de plas, en zo vliegt hij in Bron tegen de stroom in. Praten doet hij er niet mee.
##   geeft (A en B)     hij houdt het je voor, en knikt
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): geeft 700.
const HEEFT := ["rust", "knipper", "kijk", "sip", "blijA", "blijB", "schrikA", "schrikB", "slaaptA", "slaaptB", "wuifA", "wuifB", "zit", "zit_knipper", "beledigd", "loopA", "loopM", "loopB", "vliegA", "vliegB", "landt", "geeftA", "geeftB"]
const PAPIER := Color("#FFF9EA")
const PAPIER_D := Color("#E5D9C4")

func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"zit_knipper": {"oog": 3}, "beledigd": {"oog": 3}, "vliegA": {}, "vliegB": {}, "landt": {}, "geeftA": {}, "geeftB": {"oog": 3}}
	g["ook"] = {"geeft": "geeftA"}
	return g

func _stand_van(naam: String) -> Dictionary:
	if naam == "geeftA": return STIL.merged({"hals": [[4.4, 2.2], [6.0, 6.0], [5.2, 9.6], [6.4, 12.4]], "kop": [10.0, 12.6, 0.4], "knik": 0.10, "draai": 0.24, "pluim": 0.2}, true)
	if naam == "geeftB": return STIL.merged({"hals": [[4.6, 2.0], [6.8, 5.0], [6.6, 7.8], [7.6, 9.6]], "kop": [10.8, 9.4, 0.4], "knik": 0.24, "draai": 0.24, "pluim": 0.2}, true)
	return stand(naam).merged({"bek": 0.0}, true)


func _kop(t: Transform3D) -> void:
	var mond_ := int(p["mond"])
	p["mond"] = 0                      # zijn snavel blijft dicht: anders valt het
	super(t)
	p["mond"] = mond_
	_T = t
	var b := Vector3(11.0, -0.6, 0)
	_T = Transform3D(Basis(Vector3.UP, PI / 4.0) * Basis(Vector3.RIGHT, -0.55), t * b + Vector3(0, -1.9, 0))      # een beetje achterover: dan vangt het licht
	_doos(Vector3.ZERO, Vector3(3.5, 3.0, 0.42), PAPIER, "brief", 0.35)
	_wijs("brief", Vector3(0, -0.6, 0.5))
	_T = Transform3D.IDENTITY

## Drie regels, zonder letters.
func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	_erop(img, z, "brief", ["r.rrrr", "......", "rrr.r."], {"r": Color("#A9A2B4")}, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	uit["brief"] = []
	for r in 4:
		var q := _naar(_punt["brief"], 0 if r in [0, 3] else 1)
		uit["brief"].append([roundi(-q.x if r in [2, 3] else q.x), roundi(q.y)])
	return uit
