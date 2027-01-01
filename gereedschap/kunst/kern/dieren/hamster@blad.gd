# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/hamster.gd"
## Hamster met een getypt blad papier in haar poten (Klopt, zaak 2: ze is daar Bakker, en op haar blad staat dat het een oven is). Alles wat ze kan komt van hamster.gd; hier staat alleen wat ze met een blad erbij doet.
##   rust, praat, loop ...   het blad in allebei haar poten, voor haar buik
##   omhoog (A en B)         ze steekt het de lucht in: hier staat het! Met _praatA en _praatB
## De regels zijn streepjes. Waar het midden van het blad zit staat in de .json bij `anker` als `blad`: daar kan het spel een echte letter of een veeg inkt op tekenen.
## Een eigen portret heeft ze niet: het is dezelfde hamster.

const PAPIER := Color("#FFFCF3")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "zit", "loopA", "loopM", "loopB", "kauwtA", "kauwtB", "sliktA", "sliktM", "sliktB", "omhoogA", "omhoogB", "omhoog_praatA", "omhoog_praatB"]

func gegevens() -> Dictionary:
	return super().merged({
		"eigen": {"kauwtA": {"oog": 0, "mond": 5}, "kauwtB": {"oog": 0, "mond": 0}, "sliktA": {"oog": 0, "mond": 5}, "sliktM": {"oog": 3, "mond": 2}, "sliktB": {"oog": 0, "mond": 1}, "omhoogA": {"oog": 0, "mond": 1}, "omhoogB": {"oog": 0, "mond": 1}, "omhoog_praatA": {"oog": 0, "mond": 3}, "omhoog_praatB": {"oog": 0, "mond": 0}},
		"ook": {"omhoog": "omhoogA", "slikt": "sliktA", "kauwt": "kauwtA", "kwispelA": "kauwtA", "kwispelB": "kauwtB", "omhoog_praat": "omhoog_praatA"},
	}, true)

func houdingen() -> Array: return HEEFT

const ARM_BLAD := {
	"bladd": [Vector3(3.0, 1.6, 8.8), Vector3(7.0, 1.6, 7.4)], "bladv": [Vector3(4.6, 1.6, 6.6), Vector3(9.6, 1.8, 0.2)], "blad": [Vector3(3.4, 1.6, 7.8), Vector3(8.0, 1.6, 4.0)],
	"omhoog": [Vector3(1.0, 5.8, 10.2), Vector3(2.6, 12.2, 12.2)],
}
func _armstand(wat: String) -> Array: return ARM_BLAD[wat] if ARM_BLAD.has(wat) else super(wat)

func houding(naam: String) -> Dictionary:
	var q := super(naam)
	var hoog := naam.begins_with("omhoog")
	q.merge({"blad": 2 if hoog else 1, "arm": ["buik", "omhoog"] if hoog else "blad"}, true)
	match naam:
		"omhoogA", "omhoog_praatA": q.merge({"kop": [0.1, 0.5], "knik": -0.08}, true)
		"omhoogB": q.merge({"op": 1.2, "scheef": 0.06}, true)
		"omhoog_praatB": q.merge({"kop": [0.1, 0.1]}, true)
		"blijA", "blijB", "schrikA": q["blad"] = 1
	return q

## Een blad, naar ons toe gedraaid: voor haar buik, of hoog in haar verre poot.
func _papier(t: Transform3D, hoe: int) -> void:
	var m := Vector3(9.0, 3.0, 0).rotated(Vector3.UP, -0.36 if not achter else 0.0) if hoe == 1 else Vector3(3.2, 17.2, -12.8)
	var draai := (-0.36 if not achter else 0.0) if hoe == 1 else (-0.62 if not achter else 0.62)
	_T = t * Transform3D(Basis(Vector3.UP, draai), m)
	_doos(Vector3.ZERO, Vector3(0.34, 3.9, 3.3), PAPIER, "blad", 0.12, Vector3(0, 0, 0.16 if hoe == 1 else 0.36))
	_wijs("blad", Vector3(0.5, 0, 0))
	if hoe == 2: _ruim.append(_T * Vector3(0, 6, 0))

func _erbij(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	_rij(img, z, "blad", ["lllllll", ".......", "lllll..", ".......", "llllll.", ".......", "llll..."], {"l": Color("#A9A3AE")}, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	uit["blad"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		var q := _naar(_punt["blad"], 1 if achter else 0)
		uit["blad"].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
