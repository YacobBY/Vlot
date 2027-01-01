# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/zilver.gd"
## De koffer van meneer Zilver, los op de grond. Geen dier, maar hij hoort bij hem en is net zo gemaakt: alle gewone houdingen zijn de dichte koffer; in `open` ligt het deksel achterover en zie je wat erin zit, een jaar lang opgeraapte knopen.
const KNOPEN := ["#E5A33F", "#5E9CC4", "#D9534B", "#7FB069", "#F2E6CF", "#B07FB8", "#E88FA0", "#4E8C93"]

func _init(pak_ := "") -> void:
	super(pak_)
	los = true

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"open": {}}
	g["ook"] = {}
	g["alleen_voor"] = []
	return g

func _begin(naam: String) -> Dictionary: return STIL.merged({"wit": 1, "open": naam == "open"}, true)

func model() -> void:
	_T = Transform3D(Basis.IDENTITY, Vector3(0, 0.6, 0))
	if not doet["open"]:
		_koffer(false)
		_bol(Vector3(0, 6.0, 0), Vector3.ONE, LEER, "kop")                                                  # zit binnenin: elk dier moet een kop hebben
	else: _open()
	_T = Transform3D.IDENTITY
	for naam: String in ["kop", "bek", "oog", "oog_ver"]: _wijs(naam, Vector3(0, 8.0, 0))
	if not _punt.has("handvat"): _wijs("handvat", Vector3(0, 3.0, 4.4))
	_wijs("rug", Vector3(0, 13.0, 0))
	_ruim.append(Vector3(0, 18.0, 0))

func _open() -> void:
	var z := -1.0 if not achter else 1.0
	_doos(Vector3(0, 3.0, 0), Vector3(6.9, 2.9, 4.6), LEER, "kop", 0.8)
	_kleur(Vector3(0, 6.0, 0), Vector3(6.3, 0.9, 4.0), Color("#8E5A62"), "kop")                            # de voering
	var T := _T
	_T = T * Transform3D(Basis(Vector3.RIGHT, 0.24 * z), Vector3(0, 9.6, 5.2 * z))
	_doos(Vector3(0, 0, 0), Vector3(6.9, 4.4, 1.0), LEER, "deksel", 0.7)
	_kleur(Vector3(0, 0, -1.0 * z), Vector3(6.1, 3.6, 0.9), Color("#8E5A62"), "deksel")
	_T = T
	for x: float in [-3.6, 3.6]: _kleur(Vector3(x, 2.0, 0), Vector3(0.85, 4.0, 20), LEER_D, "kop")
	for x: float in [-6.6, 6.6]: for zz: float in [-4.3, 4.3]: _bol(Vector3(x, 0.9, zz), Vector3.ONE * 1.05, KOPER, "hoek")
	for i in 30:                                                                                            # knopen, een hele berg
		var a := i * 2.399963
		var r := sqrt((i + 0.5) / 30.0)
		var m := Vector3(cos(a) * r * 5.8, 6.2 + (1.0 - r * r) * 2.6, sin(a) * r * 3.6)
		_bol(m, Vector3(1.15, 0.62, 1.15), Color(KNOPEN[(i * 7 + i / 5) % KNOPEN.size()]), "knoop%d" % i)
	_staf(Vector3(-1.9, 2.6, -4.8 * z), Vector3(1.9, 2.6, -4.8 * z), 0.62, 0.62, ROODK, "handvat")
