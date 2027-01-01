# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Een plek uit res://plekken/<id> als decor: de achtergrond, de losse dingen op hun diepte, en wat vooraan staat. Zonder het hele wereldscherm eromheen.
##   var p := Plekje.maak("praatstraat", ["kar"])      zonder de kar       p.laag_van(px) = de laag van iemand die daar staat
const DierScript := preload("res://schermen/wereld/dier.gd")
var id := ""
var plek := {}
var dingen := {}
var _lus: Array = []
var _t := 0.0

static func maak(id_: String, zonder := [], avond := false) -> Node2D:
	var p := (load("res://spelletjes/plekje.gd") as GDScript).new() as Node2D
	p._zet(id_, zonder, avond)
	return p

func _sprite(t: Texture2D, waar: Vector2, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = t
	s.centered = false
	s.position = waar
	s.z_index = z
	add_child(s)
	return s

func _zet(id_: String, zonder: Array, avond: bool) -> void:
	id = id_
	plek = Platen.plek(id)
	var a := Platen.beeld(id, "avond") if avond else null
	_sprite(a if a != null else Platen.beeld(id), Vector2.ZERO, 0)
	for d: Dictionary in plek.get("dingen", []):
		if d["id"] in zonder or d["plaat"] == "niets": continue
		var naam: String = d["avond"] if avond and d.has("avond") else d["plaat"]
		var q := Platen.ding(id, naam)
		if q == null: continue
		var s := _sprite(q.tex, Platen.op_plek(plek, d["x"], d["z"], d.get("y", 0.0)) + q.schuif, 1 if d.get("ver", false) else DierScript.laag(Platen.diepte(d["x"], d["z"], d.get("d", 0.0))))
		dingen[d["id"]] = s
		if d.get("lus", false) and d["beeld"].size() > 1: _lus.append([s, d["beeld"], float(d["ms"]), Platen.op_plek(plek, d["x"], d["z"], d.get("y", 0.0))])
	var v := Platen.beeld(id, "voor")
	if v != null: _sprite(v, Vector2.ZERO, 3980)

func _process(dt: float) -> void:
	_t += dt
	for l: Array in _lus:
		var q := Platen.ding(id, l[1][int(_t * 1000.0 / l[2]) % l[1].size()])
		if q == null: continue
		l[0].texture = q.tex
		l[0].position = l[3] + q.schuif

func laag_van(px: Vector2) -> int: return DierScript.laag(px.y - float(plek["oorsprong"][1]))
