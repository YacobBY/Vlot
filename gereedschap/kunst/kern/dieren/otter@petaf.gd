# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/otter@pont.gd"
## Otter met zijn kapiteinspet in zijn handen (Bron, verhaal 1, hoofdstukje 3): hij vaart niet, en kijkt naar het water. Wil hij de pet weer op, neem dan otter@pont met dezelfde houding.
##   zit_kijk, zit_sip, zit_knipper, zit_praatA en B    op de bank;  buigtA en buigtB  hij zit en buigt zich steeds verder voorover, naar wat het kind leest
##   zetop      hij tilt de pet met twee handen boven zijn hoofd (tussen op en af);  groet   hij steekt hem met een hand even op
const Z := {"stand": "zit", "heup": [-2.4, 4.4]}
const ERBIJ := {
	"zit": {"kijk": -0.06, "knik": 0.10}, "zit_knipper": {"knik": 0.10}, "zit_kijk": {"kijk": -0.40, "knik": 0.02, "scheef": 0.08}, "zit_sip": {"knik": 0.30, "kop": [0.5, -1.2], "helt": 0.10},
	"zit_praatA": {"kop": [0.2, 0.4], "knik": -0.04}, "zit_praatB": {"knik": 0.08},
	"buigtA": {"helt": 0.20, "knik": 0.06, "kop": [0.8, -0.4], "kijk": -0.16}, "buigtB": {"helt": 0.40, "knik": 0.10, "kop": [1.6, -1.0], "kijk": -0.22},
	"zetop": {"arm": ["pet", "pet"], "pet": "boven", "knik": 0.04}, "groet": {"arm": ["heup", "zwaaitA"], "pet": "hand", "scheef": 0.06},
}

func gegevens() -> Dictionary:
	var g := super()
	(g["eigen"] as Dictionary).merge({"zit_knipper": {"oog": 3}, "zit_kijk": {}, "zit_sip": {"oog": 2, "mond": 2, "oor": "hang"}, "zit_praatA": {"mond": 3}, "zit_praatB": {"mond": 0}, "buigtA": {"oog": -1}, "buigtB": {"oog": -1}, "zetop": {}, "groet": {"mond": 1}})
	return g

func houding(naam: String) -> Dictionary:
	var h := super(naam)
	if naam == "zit" or naam.begins_with("zit_") or naam.begins_with("buigt"): h.merge(Z, true)
	var arm: Array = h["arm"].duplicate()
	h["pet"] = "voor"
	for i in 2: if arm[i] in ["", "slap", "zit", "schrikt", "voor", "achter", "pet", "hap"] or (i == 0 and arm[i] != "buik"): arm[i] = "buik"
	h["arm"] = arm
	h.merge(ERBIJ.get(naam, {}), true)
	return h

func _kapiteinspet(_t: Transform3D) -> void: pass

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	if str(s["pet"]) == "voor" and a == ARM["buik"]: a = [Vector3(3.0, 5.6, 7.6), Vector3(10.4, 2.2, 4.0)] if s["stand"] != "zit" else [Vector3(3.2, 6.4, 7.6), Vector3(11.0, 4.0, 4.0)]
	super(t, a, kant)

func _rechtop() -> void:
	super()
	var rond := Transform3D(Basis(Vector3.UP, -0.10 if not achter else 0.0), Vector3.ZERO)
	var lijf := rond * _stelsel(Vector3(s["heup"][0], s["heup"][1] + s["op"], 0), s["helt"], 0.0, s["hoek"])
	match str(s["pet"]):
		"voor":                                                       # een eind voor zich uit: tegen zijn trui zou het wit wegvallen
			var t := lijf * _stelsel(Vector3(13.6, 2.4, -1.6) if s["stand"] != "zit" else Vector3(14.4, 4.2, -1.6), -0.40 - float(s["helt"]) * 0.9, 0.30)
			_pet(t)
			for z: float in [-1.0, 1.0]: _bol(Vector3(-1.2, -0.2, z * 5.6), Vector3(1.9, 1.8, 1.7), C["t"], "poot%d" % int(z))
		"boven": _pet(lijf * _stelsel(Vector3(1.0, 27.4, 0.0), -0.20))
		"hand": _pet(lijf * _stelsel(Vector3(3.2, 23.0, -10.4), -0.10, 0.2, -0.3))

func _pet(t: Transform3D) -> void:
	_T = t
	_bus(Vector3.ZERO, 1.1, 4.8, 5.0, MARINE, "band", 0.4)
	_bus(Vector3(-0.2, 2.1, 0), 1.2, 5.3, 5.8, Color("#FFFDF8"), "pet", 1.1)
	_blad(Vector3(4.8, -0.9, 0), Vector3(1, -0.10, 0), Vector3(0, 0, 1), Vector3(2.4, 3.9, 0.65), MARINE_D, "klep")
	_wijs("teken", Vector3(5.0, 0.6, 0))
