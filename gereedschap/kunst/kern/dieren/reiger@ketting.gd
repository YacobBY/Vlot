# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/reiger.gd"
## Burgemeester Reiger (Klopt): een gouden ambtsketting met een blauwe penning. Alle houdingen van reiger.gd, en `betrapt` (A en B): dan zie je twee poten. Een is bloot, en aan de andere zit een lange
## gestreepte sok. In de film: `sluip2` (A, M, B) naar boven, met nog twee sokken aan, en `sluip` weer naar beneden, met een.
## Staat hij op een been, dan is dat de blote, en zit de sok weggestopt. Wie dat andersom wil (hij staat op zijn sok, en verbergt zijn blote voet): reiger@kettingsok.gd.
const GOUD := Color("#F3BE48")
const GOUD_D := Color("#C98A2E")
const GOUD_L := Color("#FFE9A6")

func sok() -> String: return "weg"
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = (g["eigen"] as Dictionary).merged({"sluip2A": {}, "sluip2M": {}, "sluip2B": {}})
	return g.merged({"plek": "praatplein"}, true)

func _stand_van(naam: String) -> Dictionary: return stand(naam.replace("sluip2", "sluip")).merged({"sokken": 2} if naam.begins_with("sluip2") else {}, true)

func _erbij_aan(_lijf: Transform3D, _kop_: Transform3D, keel: Vector3, _as: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var n := 18
	for i in n:                                        # de schakels: een lus om zijn hals, die van voren laag over zijn borst hangt
		var h := TAU * i / n
		var voor := (cos(h) + 1.0) * 0.5
		var q := keel + Vector3(cos(h) * 3.5 - 0.3 + voor * 0.8, 0.9 - voor * voor * 5.4, sin(h) * 3.9 + voor * 0.5)
		_bol(q, Vector3(0.95, 0.85, 0.95), GOUD if i % 2 else GOUD_D, "ketting%d" % (i % 2), 0.0)
	var m := keel + Vector3(4.3, -5.6, 0.7)
	_blad(m, Vector3(0, 1, 0), Vector3(-0.7, 0, 0.7), Vector3(2.5, 2.4, 0.9), GOUD, "penning")
	_wijs("penning", m + Vector3(0.5, 0.0, 0.5))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var rijen := [".gggg.", "gGbbbd", "gbBbbd", "gbbbbd", ".dddd."]
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, "penning", rijen, {"g": GOUD, "G": GOUD_L, "d": GOUD_D, "b": Color("#3F7CC0"), "B": Color("#A9D0F0")}, o, spiegel)
