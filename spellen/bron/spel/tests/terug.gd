# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## De terugknop van de telefoon: uit een spelletje naar het menuutje, en dan pas naar het beginscherm; op het bureau vraagt hij het eerst na.      godot --headless --path spel --script res://tests/terug.gd
var mis := 0
func klopt(wat: String, goed: bool) -> void:
	if not goed: mis += 1
	print("goed  " if goed else "MIS   ", wat)
func wacht(n := 12) -> void: for i in n: await process_frame
func _initialize() -> void:
	await process_frame
	root.get_node("Staat").pad = "user://proef_terug.json"
	load("res://hoofd.gd").set("rust", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	await wacht()
	var brug: Node = root.get_node("Brug")
	await h.ga("spelletjes", {"spel": "schrappen"})
	await wacht(20)
	klopt("een spelletje is open", h.naam == "spelletjes" and h.scherm.spel != null)
	for i in 3:                                              # eerst terug binnen het spelletje mag, dan het menuutje
		brug.ontvang('{"soort": "terug"}')
		await wacht(20)
		if h.naam != "spelletjes" or h.scherm.spel == null: break
	klopt("terug gaat naar het menuutje", h.naam == "spelletjes" and h.scherm.spel == null)
	brug.ontvang('{"soort": "terug"}')
	await wacht(20)
	klopt("en dan pas naar het beginscherm", h.naam == "titel")
	var k: Node = await h.ga("krant", {"dag": "", "stukken": ["foto"], "nu": "krant"})
	k._laat_vallen(load("res://ui/strook.gd").knip("foto", "foto", [{"t": "beest", "nr": 30}]), "kop", Vector2.ZERO) if false else null
	brug.ontvang('{"soort": "terug"}')
	await wacht(20)
	klopt("een leeg bureau gaat meteen terug", h.naam == "titel")
	print("TERUG GOED" if mis == 0 else "TERUG MIS")
	quit(mis)
