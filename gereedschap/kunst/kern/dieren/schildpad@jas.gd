# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/schildpad@rood.gd"
## HUIB met de oude wollen jas over zijn armen (Bron, verhaal 2, hoofdstukje 2): de jas is stijf als een plank, dus hij steekt aan twee kanten uit. Zijn portret is dat van schildpad@rood.gd.
## Hangt de jas aan de lamp (`bron_broers` `jas_lamp`), neem dan gewoon schildpad@rood.
const WOL := Color("#7C6A58")
const WOL_D := Color("#5F5148")
const HAAK := Color("#8E93A8")
const HOUT := Color("#CC9C68")
const KNOOPJE := Color("#A8744F")
const HOUDT := ["rust", "knipper", "kijk", "praatA", "praatB", "sip", "schrikA", "schrikB", "loopA", "loopM", "loopB", "omhoog", "omhoog_knipper", "omlaag", "omlaag_knipper", "omlaag_praatA", "omlaag_praatB", "zuchtA", "zuchtB"]
const ARM_J := {"draagtD": [Vector3(2.0, 4.0, 7.2), Vector3(7.8, 4.4, 4.6)], "draagtV": [Vector3(2.6, 4.2, 6.8), Vector3(8.4, 4.6, 4.2)]}

func houdingen() -> Array: return HOUDT
func armen() -> Dictionary: return super().merged(ARM_J, true)

func gegevens() -> Dictionary:
	var g := super()
	g["ook"] = {"zucht": "zuchtA"}
	return g

func doe() -> Dictionary:
	var d := super().duplicate(true)
	for h: String in d: d[h]["arm"] = ["draagtD", "draagtV"]
	return d

func _erbij_hem(t: Transform3D) -> void:
	_T = t * _stelsel(Vector3(9.0, 6.6, 0.0), 0.10, 0.30, 0.05)
	_doos(Vector3(0, 0, -1.0), Vector3(4.3, 1.25, 8.6), WOL, "jas", 1.0)                          # het lijf van de jas, dwars over zijn armen
	for i in 6: _kleur(Vector3(0, 0, -8.0 + i * 2.8), Vector3(9, 9, 0.5), WOL.darkened(0.10), "jas")
	_kleur(Vector3(0.4, 1.2, -1.0), Vector3(0.45, 1.2, 9.0), WOL_D, "jas")
	for z: float in [-6.0, -2.4, 1.2]: _bol(Vector3(1.5, 1.2, z), Vector3(0.7, 0.5, 0.7), KNOOPJE, "knoop%d" % int(z))
	for x: float in [-1.0, 1.0]:                                                            # de mouwen steken stijf vooruit langs de zoom
		_staf(Vector3(x * 3.6, 0.3, 4.6), Vector3(x * 5.0, 0.5, -4.6), 1.7, 1.8, WOL, "mouw%d" % int(x))
		_staf(Vector3(x * 5.0, 0.5, -4.6), Vector3(x * 5.1, 0.5, -5.6), 1.9, 1.9, WOL_D, "boord%d" % int(x))
	_bol(Vector3(0, 0.9, 7.6), Vector3(2.9, 1.3, 1.7), WOL_D, "kraag")
	_staf(Vector3(-3.0, 0.9, 8.0), Vector3(3.0, 0.9, 8.0), 0.5, 0.5, HOUT, "hanger")
	_staf(Vector3(0, 1.0, 8.6), Vector3(0, 1.4, 11.2), 0.42, 0.42, HAAK, "haak")
	_staf(Vector3(0, 1.4, 11.2), Vector3(1.6, 1.4, 12.0), 0.42, 0.42, HAAK, "haak")
	_T = Transform3D.IDENTITY
