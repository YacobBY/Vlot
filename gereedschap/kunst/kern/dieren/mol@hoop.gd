# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol@zwart.gd"
## Mol in zijn molshoop, midden op het plein: zijn hoofd en zijn handen steken eruit. Alles wat mol@zwart kan, kan hij hier ook; lopen is de hoop die schuift. Geen portret: dat is mol@zwart.
##   neus (A en B)      alleen zijn neus steekt eruit, en die draait
##   hoop               de hoop, zonder Mol (hij is naar beneden)
const AARDE := Color("#8A6550")
const AARDE_D := Color("#6B4B3F")
const AARDE_L := Color("#A88168")
const RANDJE := {"netjes": [Vector3(1.8, 6.2, 6.0), Vector3(5.6, 7.4, 5.4)], "zit": [Vector3(1.8, 6.2, 6.0), Vector3(5.6, 7.2, 5.4)], "slap": [Vector3(1.8, 5.8, 6.0), Vector3(5.6, 6.6, 5.6)],
	"plat": [Vector3(3.4, 6.4, 6.4), Vector3(8.2, 6.0, 6.0)], "knie": [Vector3(1.8, 6.2, 6.0), Vector3(5.6, 7.4, 5.4)], "stapt": [Vector3(1.8, 6.2, 6.0), Vector3(5.6, 7.6, 5.4)], "stapt_ver": [Vector3(1.8, 6.2, 6.0), Vector3(5.6, 7.0, 5.4)]}

func _init() -> void:
	super()
	BOUW = {"groot": 0.98, "hoog": -1.9, "zit": -2.5, "nek": 0.4, "draai": 0.44}

func gegevens() -> Dictionary:
	var g := super()
	g["loop"] = [0.5, 0.14, 1.0]
	(g["eigen"] as Dictionary).merge({"neusA": {}, "neusB": {}, "hoop": {}})
	(g["ook"] as Dictionary).merge({"neus": "neusA"})
	g["alleen_voor"] = (g["alleen_voor"] as Array) + ["hoop"]
	return g

func doe() -> Dictionary:
	return HOUD.merged({"neusA": {"weg": 1}, "neusB": {"weg": 2}, "hoop": {"weg": 3}, "loopM": {"kop": [0.0, 0.5, 0.0]},
		"voeltA": {"arm": ["plat", "netjes"], "helt": 0.16, "kop": [1.2, -1.2, 1.2], "scheef": 0.50, "neus": [-0.8, 0.0]}, "voeltB": {"arm": ["plat", "netjes"], "helt": 0.20, "kop": [1.3, -1.5, 1.4], "scheef": 0.60, "neus": [0.8, 0.6]}}, true)

func armen() -> Dictionary: return ARMEN.merged(RANDJE, true)

func model() -> void:
	s = p
	if not s.has("weg"): return super()
	_hoop()
	var w: int = s["weg"]
	if w < 3:                                                                       # alleen zijn neus
		var zij := Vector3(1.6, 0, -1.6) if w == 1 else Vector3(-0.4, 0, 1.9)
		_staf(Vector3(0, 3.0, 0), Vector3(0.3, 7.0, 0) + zij * 0.3, 3.0, 1.9, ZWART, "kop", 0.5)
		_staf(Vector3(0.3, 7.0, 0) + zij * 0.3, Vector3(0.6, 9.6, 0) + zij, 1.9, 1.1, ZWART, "kop", 0.6)
		_kleur(Vector3(0.5, 8.8, 0) + zij * 0.7, Vector3.ONE * 2.0, SNUIT, "kop")
		_bol(Vector3(0.7, 10.5, 0) + zij * 1.3, Vector3.ONE * 1.1, ROZE_D, "neus")
	else: _bol(Vector3(0, 4.6, 0), Vector3(3.0, 1.2, 3.0), AARDE_D, "kop")
	for n: String in ["kop", "oog", "oog_ver", "bek", "rug"]: _wijs(n, Vector3(0, 8.0, 0))
	_ruim.append(Vector3(0, 20, 0))

func _benen(_heup: Vector3, _zit: bool) -> void: _hoop()

## Een berg losse aarde, met kluiten die eraf gerold zijn.
func _hoop() -> void:
	_T = Transform3D.IDENTITY
	_bol(Vector3(0, -0.6, 0), Vector3(9.8, 6.2, 9.8), AARDE, "hoop")
	_bol(Vector3(0, 4.9, 0), Vector3(5.9, 1.1, 5.9), AARDE_D, "hoop", 0.6)
	for i in 26:
		var a := i * 2.399963
		var r := 5.6 + fposmod(i * 3.77, 5.4)
		var y := maxf(0.5, -0.6 + 6.2 * sqrt(maxf(0.0, 1.0 - pow(r / 9.8, 2))))
		var m := 0.75 + fposmod(i * 1.37, 0.85)
		_bol(Vector3(cos(a) * r, y, sin(a) * r), Vector3(m * 1.15, m * 0.9, m * 1.15), [AARDE, AARDE_L, AARDE_D][i % 3], "kluit%d" % (i % 5))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if not s.has("weg"): super(img, z, o, spiegel)
