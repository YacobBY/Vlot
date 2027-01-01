# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul@pan.gd"
## KRUL MET DE PAN, EN TWEE DINGEN DIE HIJ ERMEE DOET (Hup, verhaal 1). Voor de rest is hij krul@pan: dezelfde namen, dus verwissel gewoon het id.
##   rek (A, M, B)  bij de deur van Das: hij rekt zich uit, recht omhoog, zo lang als hij is. Hij komt tot de onderste plank. rekB = het hoogst
##   zakt (A, B)    de pan zakt over zijn ogen; je ziet alleen nog zijn mond. (Hij zet hem weer recht met `rust`.)
const ERBIJ := ["rekA", "rekM", "rekB", "zaktA", "zaktB"]
const EXTRA := {
	"rekA": {"kop": [7.0, 11.0], "knik": -0.10, "voor": 6.6, "staart": -11.4, "ver": [0.6, 7.0, 1.6, 0.3], "dicht": [0.0, 7.0, 1.8, 0.3]},
	"rekM": {"kop": [7.2, 16.4], "knik": -0.18, "voor": 6.4, "staart": -10.4, "ver": [1.0, 8.4, 1.4, 0.2], "dicht": [0.4, 8.4, 1.6, 0.2], "huis": [-3.4, 8.8, -0.06]},
	"rekB": {"kop": [7.6, 21.4], "knik": -0.26, "voor": 6.2, "staart": -9.6, "ver": [1.8, 10.0, 1.0, 0.0], "dicht": [1.0, 10.0, 1.2, 0.0], "huis": [-3.2, 8.7, -0.10]},
	"zaktA": {"kop": [7.6, 8.2], "knik": 0.06, "zakt": 1.0},
	"zaktB": {"kop": [7.8, 8.8], "knik": -0.06, "zakt": 1.0},
}

func houdingen() -> Array: return HEEFT + ERBIJ

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = (g["eigen"] as Dictionary).merged({"rekA": {"oog": 0}, "rekM": {"oog": 0}, "rekB": {"oog": 4}, "zaktA": {"mond": 0}, "zaktB": {"mond": 1}}, true)
	g["ook"] = {}
	return g

func _begin(naam: String) -> Dictionary:
	if EXTRA.has(naam): return super("rust").merged(EXTRA[naam], true)
	return super(naam)

func _kop(t: Transform3D) -> void:
	if not doet.has("zakt"): return super(t)
	_T = t
	_bol(Vector3(0, 0, 0), Vector3(4.2, 3.9, 4.3), C["b"], "kop")
	_bol(Vector3(1.0, -0.9, 0), Vector3(3.6, 2.9, 3.9), C["b"], "kop", 1.5)
	_wijs("bek", Vector3(4.6, -1.5, 0))
	_wijs("wang", Vector3(3.5, -0.9, 3.0))
	_wijs("wang_ver", Vector3(3.8, -0.9, -2.8))
	_op_kop(t * Transform3D(Basis.IDENTITY, Vector3(0.5, -4.3, 0)))
	_T = Transform3D.IDENTITY
	for n: String in ["oog", "oog_ver"]: _wijs(n, Vector3(0, -60, 0))
