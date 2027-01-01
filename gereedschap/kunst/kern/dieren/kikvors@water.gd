# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/kikvors.gd"
## Kikvors in het water: een eiland met wenkbrauwen. In rust zie je alleen zijn kruin en zijn ogen; als hij iets te zeggen heeft komt hij een stuk omhoog. Zijn voetpunt ligt op het water, en wat eronder zit zie je niet.
##   loert (A en B)     alleen zijn ogen nog, en dan een paar bellen: net of er niemand is
const WATER := Color("#D5F3F2")
## Hoe diep hij ligt, per houding; wat er niet in staat is als `rust`.
const DIEP := {"rust": 18.6, "knipper": 18.6, "kijk": 17.4, "praatA": 13.8, "praatB": 14.4, "blijA": 15.4, "blijB": 14.8, "juichA": 9.6, "juichB": 12.4, "schrikA": 10.4, "schrikB": 12.8, "sip": 19.6, "wijs": 13.4, "wuifA": 12.6, "wuifB": 12.6,
	"zit": 18.6, "loopA": 17.4, "loopM": 18.8, "loopB": 17.0, "hap1": 14.4, "hap2": 15.6, "slaaptA": 18.2, "slaaptB": 17.4, "zweltA": 12.6, "zweltB": 9.0, "brultA": 13.0, "brultB": 11.6, "loertA": 20.8, "loertB": 22.2}

func _init(pak_ := "") -> void:
	super(pak_)
	zwemt = true

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"zweltA": {"oog": 0}, "zweltB": {"oog": 4}, "brultA": {"oog": 0}, "brultB": {"oog": 3, "mond": 3}, "loertA": {"oog": 0}, "loertB": {"oog": 0}}
	g["loop"] = [0.9, 0.24, 0.8]
	return g

func _begin(naam: String) -> Dictionary:
	var s := super(naam)
	_naam = naam
	s["op"] = 0.0
	if naam.begins_with("loert"): s["lid"] = 0.3
	if naam == "praatB": s["dicht" if achter else "ver"] = [7.4, 12.4, 15.6, 12.2, 15.4, 15.4, 0.7, 0.5, 0.5]           # zijn hand blijft boven water: anders drijft er een losse vingertop
	if naam in ["rust", "knipper", "kijk", "zit", "sip", "loopA", "loopM", "loopB", "slaaptA", "slaaptB", "loertA", "loertB"]: s.merge({"ver": [6.0, 2.0, 12.0, 9.0, -6.0, 8.0, 0.5, -1.0, 0.0], "dicht": [6.0, 2.0, 12.0, 9.0, -6.0, 8.0, 0.5, -1.0, 0.0]}, true)
	return s

var _naam := "rust"
func _diep() -> float: return DIEP.get(_naam, 18.6)

## Kringen om hem heen: hoe breed hij op de waterlijn is hangt af van hoe diep hij ligt.
func _erbij(_t: Transform3D) -> void:
	_T = Transform3D(Basis(Vector3.UP, -0.62 if not achter else 0.60), Vector3(-1.0, 0, 0))
	var y := _diep() - 21.4                         # de waterlijn, gemeten vanaf het midden van zijn kop
	var f := sqrt(maxf(1.0 - pow(y / 6.4, 2), 0.16)) if y > 0.0 else 1.0
	var verder: float = {"slaaptA": 0.6, "slaaptB": 2.8}.get(_naam, 0.0 if _naam in ["knipper", "praatB", "blijB", "loopB", "loertB", "juichB"] else 0.8)
	var vrij := _naam in ["sip", "slaaptA", "slaaptB", "loertB"]      # daar zie je de kring ook achter hem langs; anders piept er alleen een donker randje boven zijn kop uit, en dan laten we dat stuk weg
	for laag in 2:
		var rx := 9.6 * f + 1.6 + laag * 2.4 + verder
		var rz := 12.6 * f + 1.6 + laag * 2.6 + verder
		for i in 32:
			if (i + laag * 3) % 8 in ([7] if laag == 0 else [0, 1, 2, 3, 7]): continue
			var a := TAU * i / 32.0
			var b := TAU * (i + 1) / 32.0
			var v := Vector3(cos(a) * rx, 0.0, sin(a) * rz)
			var w := Vector3(cos(b) * rx, 0.0, sin(b) * rz)
			var m := _T.basis * ((v + w) * 0.5)
			if not vrij and (m.x if not achter else -m.x) + m.z < -0.45 * (rx + rz): continue
			_staf(v, w, 0.45, 0.45, WATER, "kring%d" % laag)
	if _naam == "loertB" and not achter:
		for q: Array in [[9.4, 3.0, 1.0], [10.6, -1.6, 1.4], [8.4, -4.8, 0.8]]: _bol(Vector3(q[0], q[2] * 0.6, q[1]), Vector3.ONE * q[2], WATER, "bel%d" % int(q[1]))
