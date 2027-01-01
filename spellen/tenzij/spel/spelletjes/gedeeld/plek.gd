# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Een plek uit de kast (kast/plekken/<id>) als toneel van een spelletje: de achtergrond, de losse dingen op hun eigen plaats, en wat ze doen als je ze aantikt.
##   var p := Plek.new("stadspoort", 100.0)      rij 0 van de plek ligt op rij 100 van het toneel
##   p.leg(kunst, 0)                             de achtergrond, met de lucht erboven
##   p.zet(kunst, "bel", 90)                     een ding uit plek.json, op laag 90      p.beeld("poort", "poort#open")   een andere plaat
##   p.tik(Vector2(220, 200)) -> true            daar zat iets, en het deed iets ("grapjes" in plek.json; de derde keer soms iets anders)
## De plek staat in spelletjes/plekken/, of in plekken/ als het verhaal hem ook gebruikt.

var id := ""
var y := 0.0
var dingen := {}                     ## naam -> Sprite2D
var _achter := {}
var _map := ""
var _plek := {}
var _keer := {}                      ## grapje -> hoe vaak al
var _bezig := {}
var _rust := {}                      ## ding -> de plaat die erbij hoort als het niets bijzonders doet
var stil: Array = []                 ## dingen die nu niet op een tik reageren

func _init(id_: String, y_ := 0.0) -> void:
	id = id_
	y = y_
	_map = "spelletjes/plekken/%s/" % id
	if not FileAccess.file_exists("res://%splek.json" % _map): _map = "plekken/%s/" % id
	_plek = Platen._json("res://%splek.json" % _map)

func plaat(naam: String) -> Platen.Plaat: return Platen.plaat("../%sdingen" % _map, naam)

func leg(op: Node, z := 0) -> void:
	for q: Array in [["boven", y - 120.0], ["achter", y]]:
		var s := _los(op, z)
		s.texture = achtergrond(q[0])
		s.position.y = q[1]
		_achter[q[0]] = s
	var hoger := _los(op, z)                          # op een heel lange telefoon is er nog meer lucht nodig: de bovenste rij, uitgerekt
	hoger.texture = Platen._textuur("res://%sboven.png" % _map)
	hoger.region_enabled = true
	hoger.region_rect = Rect2(0, 0, 270, 1)
	hoger.scale.y = 400.0
	hoger.position.y = y - 519.5
	_achter["hoger"] = hoger

func achtergrond(naam: String) -> Texture2D: return Platen._textuur("res://%s%s.png" % [_map, naam])

## Avond, als de plek die heeft: andere lucht, donkere dingen, en de lantaarn brandt.
func avond(aan: bool) -> void:
	_achter["achter"].texture = achtergrond("avond" if aan else "achter")
	for n: String in ["boven", "hoger"]: _achter[n].texture = achtergrond("boven_avond" if aan else "boven")
	var q: Array = _plek.get("avond", {}).get("tint", [0.4, 0.45, 0.7])
	for d: Dictionary in _plek.get("dingen", []):
		if not dingen.has(d["id"]): continue
		dingen[d["id"]].modulate = Color(q[0], q[1], q[2]) if aan and not d.has("avond") else Color.WHITE
		if d.has("avond"): beeld(d["id"], d["avond"] if aan else d["plaat"])

func zet(op: Node, naam: String, z: int, plaat_ := "") -> Sprite2D:
	for d: Dictionary in _plek.get("dingen", []):
		if d["id"] != naam: continue
		var s := _los(op, z)
		s.position = Platen.op_plek(_plek, d["x"], d["z"], d["y"]) + Vector2(0, y)
		dingen[naam] = s
		beeld(naam, plaat_ if plaat_ != "" else str(d["plaat"]))
		if d.get("lus", false) and plaat_ == "":
			var t := s.create_tween().set_loops()
			for b: String in d["beeld"]:
				t.tween_callback(_lus.bind(naam, b))
				t.tween_interval(float(d["ms"]) / 1000.0)
		return s
	push_error("Plek %s heeft geen %s" % [id, naam])
	return null

func _los(op: Node, z: int) -> Sprite2D:
	var s := Sprite2D.new()
	s.centered = false
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	s.z_index = z
	op.add_child(s)
	return s

## Zo staat het ding er vanaf nu bij. Is het net met een grapje bezig, dan pas daarna.
func beeld(naam: String, plaat_: String) -> void:
	_rust[naam] = plaat_
	if not _bezig.has(naam): _teken(naam, plaat_)

func _teken(naam: String, plaat_: String) -> void:
	var q := plaat(plaat_)
	if q == null or not is_instance_valid(dingen.get(naam)): return
	dingen[naam].texture = q.tex
	dingen[naam].offset = q.schuif

func _lus(naam: String, plaat_: String) -> void: if not _bezig.has(naam): beeld(naam, plaat_)

# ------------------------------------------------------------------ aantikken

func tik(p: Vector2) -> bool:
	for g: Dictionary in _plek.get("grapjes", []):
		var naam: String = g.get("ding", "")
		if naam in stil or not is_instance_valid(dingen.get(naam)) or not dingen[naam].is_visible_in_tree(): continue
		var v: Array = g["vlak"]
		if not Rect2(v[0], v[1] + y, v[2], v[3]).grow(4.0).has_point(p): continue
		if not _bezig.has(naam): _speel(g, naam)
		return true
	return false

## De stappen van een grapje achter elkaar: beeld, geluid, schuif, schud en terug, elk met zijn eigen duur. Aan het eind staat alles weer zoals het was.
func _speel(g: Dictionary, naam: String) -> void:
	_bezig[naam] = true
	_keer[g["id"]] = int(_keer.get(g["id"], 0)) + 1
	var s: Sprite2D = dingen[naam]
	var thuis := s.position
	Geluid.speel(str(g.get("geluid", "")), -6.0)
	var t := s.create_tween()
	for stap: Dictionary in (g["derde"] if g.has("derde") and _keer[g["id"]] % 3 == 0 else g["doet"]):
		if stap.has("geluid"): t.tween_callback(func() -> void: Geluid.speel(stap["geluid"], -6.0))
		if stap.has("beeld"): t.tween_callback(_teken.bind(naam, stap["beeld"]))
		if stap.has("schud"): for i in 6: t.tween_property(s, "position", thuis + Vector2([2, -2, 1][i % 3] * float(stap["schud"]), 0), 0.05)
		if stap.has("schuif"): t.tween_property(s, "position", thuis + Vector2(stap["schuif"][0], stap["schuif"][1]), float(stap.get("ms", 200)) / 1000.0)
		elif stap.has("terug"): t.tween_property(s, "position", thuis, 0.15)
		elif stap.has("ms"): t.tween_interval(float(stap["ms"]) / 1000.0)
	t.tween_callback(func() -> void:
		s.position = thuis
		_bezig.erase(naam)
		_teken(naam, _rust[naam]))
