# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Een tik naast het lopende witte gat (hoofdstukje 4) is ook goed, en dan staat het stil.   godot --headless --path spel --script res://tests/gat.gd
func _initialize() -> void:
	await process_frame
	root.get_node("Staat").pad = "user://proef_gat.json"
	root.get_node("Staat").begin_opnieuw()
	root.get_node("Brug").proef = {"vanaf": "3"}
	root.get_node("Oor").met_pagina = func() -> bool: return false
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	h.speel(4)
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < 20000 and not (is_instance_valid(h.regie) and h.regie._wacht["soort"] == "tik" and h.regie._wacht["wat"] == "gat"): await process_frame
	await create_timer(1.0).timeout
	var r: Node = h.regie
	var s: Sprite2D = r.versie.gaten["gat"]["s"]
	var liep := s.position
	await create_timer(0.5).timeout
	var loopt := s.position.distance_to(liep) > 3.0
	r._op_tik(r.versie.vlak_van("gat").get_center() + Vector2(46, 30), true)
	var hier := s.position
	await create_timer(0.8).timeout
	var stil := is_instance_valid(s) and s.position == hier
	print("LIEP %s, EN STAAT NA EEN TIK ERNAAST STIL %s" % [loopt, stil])
	quit(0 if loopt and stil else 1)
