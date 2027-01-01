# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger.gd"
## De reiger na Klopt: hoofd van alle loketten (Tenzij) en woordvoerder (Bron). Hij staat op die ene gestreepte sok, oker met blauw, en heeft het platte petje van het loket op. Alle houdingen van reiger.gd, en:
##   stempelt (A en B)   een stempel in zijn snavel. A: omhoog; B: bonk, op de toonbank van de loketten
##   verrekijker         hij kijkt erdoor ("De otter zag de reiger met de verrekijker"). Met _knipper: hij laat hem even zakken
##   paraplu (A en B)    je houdt hem boven je hoofd: zijn vleugels rond uitgespreid, zijn snavel de punt, zijn sok het handvat. Hij vindt er iets van. (0, 0) = zijn voet, in jouw hand
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): stempelt 320, paraplu 900.
const PET := Color("#3F5E92")
const PET_D := Color("#2E4570")
const BIES := Color("#E2A83C")
const HOUT := Color("#DBA468")
const HOUT_D := Color("#6E4A42")
const RUBBER := Color("#8E3B46")
const KIJKER := Color("#4A4E66")
const KIJKER_L := Color("#63698A")

func sok() -> String: return "sta"
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = (g["eigen"] as Dictionary).merged({"stempeltA": {}, "stempeltB": {"oog": 3}, "verrekijker": {}, "verrekijker_knipper": {"oog": 3}, "parapluA": {}, "parapluB": {"oog": 3}})
	g["ook"] = (g["ook"] as Dictionary).merged({"stempelt": "stempeltA", "paraplu": "parapluA"})
	return g.merged({"plek": "loketten"}, true)

const ERBIJ := {
	"stempeltA": {"hals": [[2.6, 4.2], [1.6, 9.6], [-1.6, 13.4], [-1.6, 17.4]], "kop": [1.8, 20.6, 0.0], "knik": 0.10, "draai": 0.10, "pluim": 0.5, "stempel": true},
	"stempeltB": {"hals": [[4.4, 2.6], [7.2, 6.0], [7.0, 9.0], [7.2, 10.2]], "kop": [9.4, 8.6, 0.0], "knik": 0.92, "draai": 0.10, "pluim": 1.1, "stempel": true},
	"verrekijker": {"hals": [[4.2, 2.0], [4.8, 6.0], [-1.0, 8.0], [-1.8, 10.0]], "kop": [1.4, 12.4, 0.0], "knik": -0.02, "draai": 0.22, "punt": [0.55, 1.0, 0.10], "kijker": true},
	"verrekijker_knipper": {"hals": [[4.2, 2.0], [4.8, 6.0], [-1.0, 8.0], [-1.8, 10.0]], "kop": [1.4, 13.0, 0.0], "knik": -0.06, "draai": 0.22, "punt": [0.55, 1.0, 0.10], "kijker": true, "laag_": true},
	"parapluA": {"scherm": 0.0, "hals": [[0.6, 1.4], [0.3, 3.0], [0.0, 4.6], [-0.2, 6.0]], "kop": [0.2, 7.6, 0.0], "knik": -0.92, "draai": -0.84, "pluim": 0.9},
	"parapluB": {"scherm": 0.13, "hals": [[0.6, 1.4], [0.3, 2.8], [0.0, 4.2], [-0.2, 5.4]], "kop": [0.2, 7.0, 0.0], "knik": -0.86, "draai": -0.84, "pluim": 0.7},
}

func _stand_van(naam: String) -> Dictionary: return STIL.merged(ERBIJ[naam], true) if ERBIJ.has(naam) else stand(naam)

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	if not s.has("scherm"): return super(t, kant)
	if kant < 0.0: return
	# het scherm van de paraplu: een koepel van veren, om en om licht en donker, met een geschulpte rand
	var m: Vector3 = t * Vector3(5.2, 0.9, 0)
	_T = Transform3D.IDENTITY
	for i in 12:
		var h := TAU * (i + 0.5) / 12.0
		var uit := Vector3(cos(h), 0, sin(h))
		var v := (uit * cos(0.46 + float(s["scherm"])) - Vector3(0, sin(0.46 + float(s["scherm"])), 0)).normalized()
		_blad(m + v * 8.8 + Vector3(0, 0.9, 0), v, Vector3.UP.cross(uit), Vector3(9.4, 3.9, 0.9), BLAUW_D if i % 2 else LEI_L, "baan%d" % i, -0.35)
		_kleur(m + v * 18.2, Vector3(3.4, 3.4, 3.4), LEI, "baan%d" % i)
	_bol(m + Vector3(0, 0.9, 0), Vector3(5.0, 1.8, 5.0), BLAUW, "lijf", 1.0)

func _jabot(lijn: Array) -> void: if not s.has("scherm"): super(lijn)

func _erbij_aan(_lijf: Transform3D, kop: Transform3D, _keel: Vector3, _as: Vector3) -> void:
	_T = kop * _stelsel(Vector3(-0.6, 5.0, 0), -0.06)
	_bus(Vector3(0, 1.3, 0), 1.0, 3.9, 4.5, PET, "pet", 0.6)
	_bus(Vector3(0, 0.1, 0), 0.62, 3.9, 3.9, BIES, "petband", 0.3)
	_blad(Vector3(3.9, -0.5, 0), Vector3(1, -0.30, 0), Vector3(0, 0, 1), Vector3(2.5, 3.1, 0.55), PET_D, "klep")
	_bol(Vector3(3.9, 1.3, 0.2), Vector3(0.7, 0.9, 0.9), Color("#FFE9A6"), "speld")
	if s.has("stempel"):                             # het steeltje in zijn snavel, de stempel eronder
		var b: Vector3 = kop * Vector3(11.4, -0.4, 0)
		_T = Transform3D(Basis.IDENTITY, b)
		_bol(Vector3(0, 0.9, 0), Vector3(1.9, 1.8, 1.9), HOUT, "stempel")
		_staf(Vector3(0, 0.0, 0), Vector3(0, -3.0, 0), 0.75, 1.0, HOUT, "stempel", 0.2)
		_bus(Vector3(0, -4.2, 0), 1.25, 3.4, 2.9, HOUT_D, "stempelvoet", 0.35)
		_bus(Vector3(0, -5.7, 0), 0.5, 3.5, 3.5, RUBBER, "rubber", 0.2)
	if s.has("kijker"):
		_T = kop * _stelsel(Vector3(2.9, 2.3 if not s.has("laag_") else -3.8, 0.3), 0.0 if not s.has("laag_") else 0.5)
		for kant: float in [-1.0, 1.0]:
			_staf(Vector3(0.0, 0, kant * 2.7), Vector3(2.6, 0, kant * 2.5), 1.75, 1.60, KIJKER, "kijker%d" % kant)
			_staf(Vector3(3.4, 0, kant * 2.5), Vector3(5.4, 0, kant * 2.5), 2.05, 2.35, KIJKER_L, "kijkers%d" % kant)
			_bol(Vector3(6.9, 0, kant * 2.5), Vector3(1.0, 1.9, 1.9), Color("#9CD0EA"), "glas%d" % kant)
			_staf(Vector3(2.7, 0, kant * 2.5), Vector3(3.0, 0, kant * 2.5), 2.0, 2.0, BIES, "ring%d" % kant)
		_staf(Vector3(1.8, 0.5, -2.4), Vector3(1.8, 0.5, 2.4), 0.8, 0.8, KIJKER, "brug")
	_T = Transform3D.IDENTITY
