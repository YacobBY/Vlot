# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Een krant met een los woord en geen foto: de eerste keer trekken laat zien wat er nog bij kan, de tweede keer drukt hij.      godot --headless --path spel --script res://tests/karig.gd
func _initialize() -> void:
	await process_frame
	root.get_node("Staat").pad = "user://proef_karig.json"
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 20: await process_frame
	var k: Node = await h.ga("krant", {"dag": "", "stukken": ["hotel"], "foto": "bult", "nu": "krant"})
	k._laat_vallen(_strook(k), "kop", Vector2.ZERO)
	var gedrukt := [0]
	k.gebeurd.connect(func(w: String, _v: Variant) -> void: if w == "gedrukt": gedrukt[0] += 1)
	k._druk_af()
	await create_timer(0.8).timeout
	var eerst: bool = gedrukt[0] == 0 and not k._bezig and k._ballon.visible
	k._druk_af()
	await create_timer(5.0).timeout
	var goed: bool = eerst and gedrukt[0] == 1
	print("KARIG ", "GOED" if goed else "MIS", " eerst ", eerst, " gedrukt ", gedrukt[0])
	quit(0 if goed else 1)
func _strook(k: Node) -> Node:
	var s: Node = load("res://ui/strook.gd").knip("hotel", "brief", [{"t": "hoorden", "nr": 20}])
	k._strepen.add_child(s)
	return s
