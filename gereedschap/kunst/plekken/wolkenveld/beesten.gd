# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/klein/_rond.gd"
## De grote gieter waar de regen uit komt, in gladde vormen. Houdingen: staat, giet.
const BLAUW := Color("#63B3B4")
const DONKER := Color("#4A9098")
const ROOM := Color("#FFF3DC")
const HOUT := Color("#C79A6A")

func houding(_h: String) -> Dictionary: return {"hx": 0, "hy": 0, "oog": 0}

func vorm() -> void:
	C = {"l": ROOM}
	call(naam)

func gieter() -> void:
	var giet := doet != "staat"
	# het houten rek: twee schragen met een as
	for s: float in [-1.0, 1.0]:
		var m := Vector3(0, 0, s * 12.5)
		_staf(m + Vector3(-6.4, 0.6, 0), m + Vector3(0, 19.0, 0), 1.25, 1.0, HOUT, "rek%d" % int(s))
		_staf(m + Vector3(6.4, 0.6, 0), m + Vector3(0, 19.0, 0), 1.25, 1.0, HOUT, "rek%d" % int(s))
		_staf(m + Vector3(-4.0, 7.0, 0), m + Vector3(4.0, 7.0, 0), 0.8, 0.8, HOUT, "rek%d" % int(s))
	# de gieter hangt aan de as, en kan kantelen. Zijn tuit wijst naar +z: naar links onder, over het gat.
	_T = Transform3D(Basis(Vector3.RIGHT, 0.62 if giet else 0.0), Vector3(0, 18.5, 0))
	_bus(Vector3(0, -3.0, -1.0), 7.6, 8.4, 9.2, BLAUW, "kop", 1.2)
	_bus(Vector3(0, -7.6, -1.0), 0.9, 9.0, 9.0, ROOM, "band", 0.5)
	_bus(Vector3(0, 3.8, -1.0), 0.8, 9.6, 9.6, ROOM, "band", 0.5)
	_bus(Vector3(0, 4.9, -2.0), 0.3, 7.4, 7.4, Color("#3E6F7E"), "gat", 0.2)
	# de tuit met de broes
	_staf(Vector3(0, -8.0, 7.0), Vector3(0, 5.0, 19.0), 2.5, 1.5, BLAUW, "kop", 2.0)
	_bol(Vector3(0, 6.6, 20.6), Vector3(3.8, 3.8, 2.3), ROOM, "broes", 0.0, Vector3(-0.72, 0, 0))
	# het handvat
	var vorig := Vector3(0, 4.0, -9.5)
	for i in 9:
		var a := PI * (i + 1) / 9.0
		var q := Vector3(0, 4.0 + sin(a) * 8.5, -1.0 - cos(a) * 8.5)
		_staf(vorig, q, 1.0, 1.0, DONKER, "hengsel")
		vorig = q
	_T = Transform3D.IDENTITY
