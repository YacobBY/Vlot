# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/heremiet.gd"
## Heremiet in een vogelhuisje: lichtgroene planken, een rood dak dat omhoog kan, en een raampje waar licht brandt. Gluren doet hij door het ronde deurtje. Een bordje hangt er niet: dat heeft hij aan een ander verkocht. Alle houdingen zijn die van heremiet.gd.
const MUUR := Color("#CDE3B4")
const MUUR_D := Color("#A4C292")
const DAK := Color("#D8695C")
const DAK_D := Color("#B04E4E")
const LICHT := Color("#FFE39A")
const HOUT := Color("#9A7450")

func _huis(los: float) -> void:
	if doet["gluurt"]: los = 0.5
	_doos(Vector3(0, 1.1, 0), Vector3(6.4, 1.0, 6.4), HOUT, "voet", 0.4)
	_doos(Vector3(0, 6.6, 0), Vector3(5.4, 5.4, 5.4), MUUR, "pot", 0.5)
	_doos(Vector3(0, 11.2, 0), Vector3(5.2, 3.8, 3.8), MUUR, "pot", 0.3, Vector3(PI * 0.25, 0, 0))                     # de punt van de gevel
	for y: float in [3.6, 6.4, 9.2]: _kleur(Vector3(0, y, 0), Vector3(40, 0.28, 40), MUUR_D, "pot")
	for kant: float in [-1.0, 1.0]:
		_doos(Vector3(0, 14.6 + los, kant * 3.7), Vector3(6.9, 0.8, 5.6), DAK, "dak%d" % int(kant), 0.4, Vector3(kant * 0.74, 0, 0))
		for x: float in [-4.4, -1.5, 1.5, 4.4]: _kleur(Vector3(x, 14.6 + los, kant * 3.7), Vector3(0.34, 9, 9), DAK_D, "dak%d" % int(kant))
	_staf(Vector3(-6.6, 18.4 + los, 0), Vector3(6.6, 18.4 + los, 0), 0.9, 0.9, DAK_D, "nok")
	if los > 0.5: _kleur(Vector3(0, 15.0, 0), Vector3(4.4, 3.0, 2.6), DIEP, "pot")
	_doos(Vector3(-3.4, 18.4 + los, 2.6), Vector3(1.1, 2.4, 1.1), HOUT, "pijp", 0.3)                                  # een schoorsteentje
	for m: Vector3 in [Vector3(0.4, 7.4, 5.5), Vector3(-5.5, 7.4, 0.4)]:                                               # een raampje waar licht brandt
		_kleur(m, Vector3(2.3, 2.3, 1.2) if m.z > 2.0 else Vector3(1.2, 2.3, 2.3), HOUT, "pot")
		_kleur(m, Vector3(1.7, 1.7, 1.2) if m.z > 2.0 else Vector3(1.2, 1.7, 1.7), LICHT, "pot")
	_deur(Vector3(5.5, 5.0, 0), Vector3(1.6, 3.0, 3.0), "pot", HOUT)

func _boven() -> Vector3: return Vector3(0, 18.4 + (float(doet["deksel"]) if not doet["gluurt"] else 0.5), 0)
func _kijkgat() -> Transform3D: return _stelsel(Vector3(4.4, 5.2, 0), 0.0, 0.16)
