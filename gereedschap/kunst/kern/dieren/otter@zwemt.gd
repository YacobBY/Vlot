# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/otter@pont.gd"
## Otter in het water, zonder pet (Bron, verhaal 1, hoofdstukje 5): zijn kop en zijn schouders steken eruit, met rimpels eromheen. Het voetpunt ligt op het water.
##   touwA en touwB    hij zwemt met het touw in zijn bek;  duikA  alleen zijn rug en zijn staart nog;  duikB  alleen de rimpels
const Water := preload("res://onderdelen/bron/water.gd")
const TOUW := Color("#DCC293")

func gegevens() -> Dictionary:
	var g := super()
	(g["eigen"] as Dictionary).merge({"touwA": {}, "touwB": {"oog": -1}, "duikA": {}, "duikB": {}})
	return g

func houding(naam: String) -> Dictionary:
	var h := super(naam)
	if naam.begins_with("touw") or naam.begins_with("loop"): h.merge({"helt": 0.22, "knik": -0.20, "arm": ["slap", "slap"], "loop": 0}, true)
	elif not naam in ["wijs", "wuifA", "wuifB", "praatA", "praatB", "juichA", "juichB"]: h["arm"] = ["slap", "slap"]
	h["op"] = {"juichA": 2.0, "schrikA": 2.0, "touwB": -0.8, "loopB": -0.8, "loopM": -0.4, "blijB": 0.6}.get(naam, 0.0)
	return h

func _kapiteinspet(_t: Transform3D) -> void: pass

func _kop(t: Transform3D) -> void:
	super(t)
	if str(s["naam"]).begins_with("touw"):
		_T = t
		_staf(Vector3(7.6, 0.9, -3.4), Vector3(7.6, 0.9, 3.2), 0.85, 0.85, TOUW, "touw")
		var weg: Array = [Vector3(7.6, 0.9, 3.2), Vector3(2.0, -3.4, 8.6), Vector3(-7.0, -8.0, 12.6)] if not achter else [Vector3(7.6, 0.9, 3.2), Vector3(3.0, 0.2, 7.6), Vector3(-4.0, -4.0, 8.4), Vector3(-9.0, -9.5, 5.0)]
		for i in weg.size() - 1: _staf(weg[i], weg[i + 1], 0.85, 0.85, TOUW, "touw", 0.3)

func plaat(naam: String, rot: int) -> Art.Plaat:
	var n := 1 if naam.ends_with("B") else 0
	if naam.begins_with("duik"):
		var leeg := Art.Plaat.new(Image.create_empty(2, 2, false, Image.FORMAT_RGBA8), 0, -2)
		_kasten.clear()                                               # anders raken de glansjes van de ene houding op de andere
		if naam == "duikB": _kas = [naam, {"v": [], "ogen": [Vector3.ZERO, Vector3.ZERO], "merken": {}, "zicht": {}}]
		if naam == "duikB": return Water.in_water(leeg, 0, 13.0, 1)
		var pl := super("glijdtB", rot)                             # zijn kop is al onder: alleen zijn achterkant is er nog
		var k := 1.0 if rot in [0, 1] else -1.0
		var img: Image = pl.img.duplicate()
		for y in img.get_height(): for x in img.get_width(): if (x + pl.dx) * k > (-7.0 - (y + pl.dy + 12) * 0.25 if rot in [0, 3] else 30.0) or (rot in [1, 2] and y + pl.dy < -22): img.set_pixel(x, y, Color(0, 0, 0, 0))
		return Water.in_water(Art.Plaat.new(img, pl.dx, pl.dy), -9, 11.0, 0, (-13.0 if rot in [0, 3] else -6.0) * k)
	if naam.begins_with("duikB"): _kasten.clear()
	if naam in ["slaaptA", "slaaptB", "glijdtA", "glijdtB"]: return Water.in_water(super(naam, rot), -5, 26.0, n, -2.0 if rot in [0, 1] else 2.0)
	if naam == "zit":
		naam = "rust"
		_kasten.clear()
	return Water.in_water(super(naam, rot), -19, 15.5, n, 0.0)
