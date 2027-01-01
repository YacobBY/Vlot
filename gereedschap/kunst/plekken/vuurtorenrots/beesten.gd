# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## De zeehond die af en toe boven water komt, en de bel aan zijn paal. Gladde vormen, zoals de andere kleine beesten.
## zeehond: kijkt, duikt (alleen zijn kruin nog)      bel: stil, links, rechts
const GRIJS := Color("#A9A9B8")
const VLEK := Color("#8A8A9E")
const SNUIT := Color("#E6DDDC")
const HOUT := Color("#9C7658")
const KOPER := Color("#E8B65C")

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func vorm() -> void:
	C = {"l": SNUIT}
	call(naam)

func zeehond() -> void:
	var y := 0.0 if doet == "kijkt" else -6.4
	_lijf(0.30)
	_bol(Vector3(-1.6, 1.0 + y, 0), Vector3(6.2, 6.4, 5.8), GRIJS, "kop", 2.0)
	_bol(Vector3(0.4, 7.0 + y, 0), Vector3(5.2, 4.8, 5.0), GRIJS, "kop", 1.6)
	_bol(Vector3(4.6, 5.4 + y, 0), Vector3(2.6, 2.1, 3.1), SNUIT, "kop", 1.0)
	for q: Array in [[-3.0, 10.4, 2.0, 1.2], [-4.6, 8.0, 3.2, 1.3], [-1.0, 11.2, -0.8, 1.1], [-5.6, 3.6, 3.6, 1.4], [-2.4, 2.4, 5.0, 1.2]]: _kleur(Vector3(q[0], q[1] + y, q[2]), Vector3.ONE * q[3], VLEK, "kop")
	if doet == "kijkt":
		_kijkers(Vector3(3.8, 8.2, 2.9), "open")
		_stip(Vector3(7.0, 6.2, 0), ["nnn", ".n."], {"n": Color("#4F4658")})
		_stip(Vector3(6.6, 4.6, 2.2), ["..ss", "ss.."], {"s": Color("#FFFFFF")})
	_nat = [7.4, 10.4] if doet == "kijkt" else [5.0, 7.0]

func bel() -> void:
	# een paal met een arm, en daaraan de mistbel
	_doos(Vector3(0, 0.8, 0), Vector3(4.2, 1.0, 4.2), Color("#7E6253"), "voet", 0.5)
	_staf(Vector3(0, 0.6, 0), Vector3(0, 31.0, 0), 1.9, 1.6, HOUT, "kop")
	_staf(Vector3(-1.0, 29.0, 0.6), Vector3(7.6, 29.0, -7.6), 1.3, 1.1, HOUT, "arm")
	_staf(Vector3(0, 22.0, 0), Vector3(4.8, 28.6, -4.8), 0.9, 0.9, HOUT, "arm")
	_bus(Vector3(0, 31.6, 0), 0.6, 2.4, 1.6, Color("#F2E6D4"), "knop", 0.4)
	var zwaai: float = {"stil": 0.0, "links": 0.42, "rechts": -0.42}[doet]
	var as_ := Vector3(7.0, 28.0, -7.0)
	_T = Transform3D(Basis(Vector3(0.7071, 0, 0.7071), zwaai), as_)
	_staf(Vector3(0, 0, 0), Vector3(0, -2.4, 0), 0.6, 0.6, Color("#6B6E8C"), "haak")
	_bus(Vector3(0, -6.0, 0), 3.2, 5.0, 3.0, KOPER, "bel", 1.2)
	_bus(Vector3(0, -9.4, 0), 0.7, 5.9, 5.5, KOPER, "bel", 0.5)
	_bol(Vector3(0, -2.9, 0), Vector3(2.8, 1.8, 2.8), KOPER, "bel", 1.0)
	_bol(Vector3(0, -11.0, 0), Vector3(1.5, 1.4, 1.5), Color("#6B6E8C"), "klepel")
	_staf(Vector3(0, -12.0, 0), Vector3(-zwaai * 3.0, -18.0, 0), 0.4, 0.4, Color("#F2E6D4"), "touw")
	_bol(Vector3(-zwaai * 3.0, -18.6, 0), Vector3(1.1, 1.3, 1.1), Color("#E07466"), "touw")
	_T = Transform3D.IDENTITY
