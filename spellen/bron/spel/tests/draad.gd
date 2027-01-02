# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Het prikbord van hoofdstuk 2: elk paar uit de tabel van de schrijver geeft een vraag, een paar dat elkaar ook bijt houdt de draad vast met een leeg kaartje, en alleen wat elkaar niet bijt valt slap.
##   godot --headless --path spel --script res://tests/draad.gd
var mis := 0
func klopt(wat: String, goed: bool) -> void:
	if not goed: mis += 1
	print("goed  " if goed else "MIS   ", wat)
func _initialize() -> void:
	await process_frame
	root.get_node("Staat").pad = "user://proef_draad.json"
	load("res://hoofd.gd").set("rust", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 12: await process_frame
	var h2: GDScript = load("res://verhaal/hoofdstuk2.gd")
	var d: Node = await h.ga("draad", {"knipsels": h2.KNIPSELS, "paren": h2.PAREN, "bijten": h2.BIJTEN, "nodig": "Beest of boomstam?"})
	for i in 6: await process_frame
	var los := [0]
	d.los.connect(func(_a: String, _b: String) -> void: los[0] += 1)
	d._verbind("krat", "foto")
	klopt("de visser tegen de foto: Niks of iets?", d.gevonden.size() == 1 and d.gevonden[0]["vraag"] == "Niks of iets?")
	d._verbind("krat", "havenboek")
	klopt("de visser tegen het havenboek: de draad blijft hangen, met een leeg kaartje", d.gevonden.size() == 2 and str(d.gevonden[1]["vraag"]).strip_edges() == "" and los[0] == 0)
	d._verbind("havenboek", "krat")
	klopt("hetzelfde paar nog eens telt niet dubbel", d.gevonden.size() == 2)
	d._verbind("hotel", "foto")
	klopt("een bult en een beest bijten elkaar niet: de draad valt slap", d.gevonden.size() == 2 and los[0] == 1)
	klopt("de knop verder is er nog niet", not d._verder.visible)
	d._verbind("havenboek", "foto")
	klopt("beest of boomstam: nu mag je verder", d.gevonden.size() == 3 and d._verder.visible)
	print("DRAAD GOED" if mis == 0 else "DRAAD MIS")
	quit(mis)
