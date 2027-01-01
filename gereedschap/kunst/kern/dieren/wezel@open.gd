# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/wezel.gd"
## Puntkomma met zijn jasje open (Tenzij, verhaal 2 hoofdstukje 5 en verhaal 3 hoofdstukje 5): de voering hangt vol strookjes met woorden. Van dichtbij is dat `voering` in beeld/tenzij_spul.
## Open in alle houdingen waarin hij staat en praat (rust, knipper, kijk, praat, blij, sip), en:
##   wijs               een pand open, met zijn andere poot wijst hij een strookje aan
##   dicht              hij slaat het dicht; daarna is hij weer gewoon `wezel`
## Rennen, springen, schrikken, zitten en slapen doet hij met zijn jasje dicht, zoals wezel.gd.
const ZIJDE := Color("#A94E66")
const ZIJDE_D := Color("#8A3B54")
const STROOK := Color("#FFF8E6")
const BIES := Color("#F4CB58")

## Hoe ver elk pand openstaat: [ver, dichtbij]; 0 = recht opzij, hoger = meer naar voren. -9 = dicht.
const PAND := {
	"rust": [0.10, 0.10], "knipper": [0.10, 0.10], "kijk": [0.16, 0.06], "praatA": [-0.06, 0.02], "praatB": [0.22, 0.24], "blijA": [0.0, 0.30], "blijB": [0.30, 0.0], "sip": [0.42, 0.42],
	"wijs": [-9.0, -0.04], "dicht": [0.95, 0.95],
}

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = (g["eigen"] as Dictionary).merged({"dicht": {"oog": -1, "mond": 0}})
	return g

func houding(naam: String) -> Dictionary:
	var h := super(naam)
	if PAND.has(naam): h["pand"] = PAND[naam]
	if naam == "dicht": h.merge({"hoog": 0.10, "knik": 0.14, "kop": [0.4, -0.3]}, true)
	return h

func _open(kant: float) -> float: return float((s["pand"] as Array)[1 if kant > 0.0 else 0]) if s.has("pand") else -9.0

func _jas(onder: Transform3D, boven: Transform3D) -> void:
	if not s.has("pand"): return super(onder, boven)
	# de rug van het jasje, en daarvoor zijn buik met het lange witte befje
	_T = onder
	_bus(Vector3(-1.1, 0.9, 0), 4.0, 5.2, 3.8, JAS, "jas", 1.0)
	_kleur(Vector3(-1.1, -2.7, 0), Vector3(9, 0.75, 9), JAS_D, "jas")
	_bol(Vector3(1.2, 2.0, 0), Vector3(3.7, 4.8, 3.6), C["b"], "buik", 1.0)
	_T = boven
	_staf(Vector3(-1.0, -2.4, 0), Vector3(-0.7, 4.6, 0), 3.7, 3.3, JAS, "jas", 2.4)
	_staf(Vector3(1.2, -3.4, 0), Vector3(1.0, 5.4, 0), 3.3, 2.8, C["b"], "buik", 1.5)
	_kleur(Vector3(4.4, 0.6, 0), Vector3(2.6, 9.4, 2.1), C["l"], "buik")
	for kant: float in [-1.0, 1.0]: _bol(Vector3(-0.3, 5.6, kant * 3.2), Vector3(2.6, 1.7, 2.7), JAS, "jas", 1.4)
	for kant: float in [-1.0, 1.0]: _pand(boven, kant)
	_wijs("knoop", Vector3(0, -60, 0))
	_wijs("zak", Vector3(0, -60, 0))

## Een pand: van buiten jas, van binnen zijde met een gouden biesje, en drie strookjes.
func _pand(t: Transform3D, kant: float) -> void:
	var a := _open(kant)
	var g := "pand%d" % kant
	if a < -5.0:                                            # deze kant zit dicht
		_T = t
		_staf(Vector3(1.0, -8.0, kant * 2.2), Vector3(1.2, 4.4, kant * 1.9), 3.3, 2.5, JAS, "jas", 1.0)
		return
	_T = t * Transform3D(Basis(Vector3.UP, kant * a) * Basis(Vector3.RIGHT, -kant * 0.05), Vector3(1.0, -1.5, kant * 2.7))
	_doos(Vector3(-0.1, 0, kant * 4.9), Vector3(0.75, 7.5, 5.0), JAS, g, 0.6)
	_doos(Vector3(0.75, 0.1, kant * 4.7), Vector3(0.45, 6.7, 4.2), BIES, g, 0.2)
	_doos(Vector3(1.0, 0.1, kant * 4.6), Vector3(0.45, 6.2, 3.8), ZIJDE, g, 0.2)
	_kleur(Vector3(1.4, 0.1, kant * 0.8), Vector3(1.2, 9.0, 1.2), ZIJDE_D, g)                # in de vouw is het donker
	for i in 3: _doos(Vector3(1.6, 3.6 - i * 3.9, kant * (4.7 + (0.3 if i % 2 == 0 else -0.3))), Vector3(0.28, 0.95, 2.9 - (0.6 if i == 1 else 0.0)), STROOK, "strook%d%d" % [i, kant], 0.1)
	_T = t

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	if not s.has("pand"): return super(t, a, kant)
	var o := _open(kant)
	if o < -5.0: return super(t, [Vector3(4.2, 2.6, 5.0), Vector3(7.2, 1.6, -3.4)], kant)      # deze poot wijst een strookje aan, op het andere pand
	# zijn poot houdt de bovenhoek van het pand vast
	var h := Vector3(1.0 + sin(o) * 9.6, 5.2, 2.7 + cos(o) * 9.6)
	super(t, [Vector3(-0.8 + sin(o) * 3.0, 5.4, 6.0), h - Vector3(0.9, 0.6, 1.6)], kant)
