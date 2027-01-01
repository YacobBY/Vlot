# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/speel.gd"
## Loopt midden in het verhaal weg naar het beginscherm, op steeds een ander moment, en begint weer:   godot --headless --path spel --script res://tests/weg.gd -- <hoofdstuk> [snel|echt]
## Alles wat nog liep moet dan stil ophouden. Goed = geen SCRIPT ERROR in de uitvoer, en KLAAR aan het eind.
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	nr = int(a[0]) if not a.is_empty() else 1
	var echt := a.size() > 1 and a[1] == "echt"
	root.size = Vector2i(360, 640)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://weg_%d.json" % nr
	staat.begin_opnieuw()
	load("res://hoofd.gd").set("rust", not echt)
	load("res://hoofd.gd").set("vlug", echt)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	var begin := Time.get_ticks_msec()
	var keer := 0
	while Time.get_ticks_msec() - begin < (34000 if echt else 24000) and keer < 60:
		keer += 1
		h.speel(nr)
		var anders := 0
		var was := ""
		var t := Time.get_ticks_msec()
		while anders < keer * (1 if echt else 2) and Time.get_ticks_msec() - t < 9000:
			await process_frame
			var r: Node = h.regie
			if r == null or not is_instance_valid(r) or h.naam == "titel" and anders > 2: break
			var nu := str(r.stand())
			if nu != was:
				was = nu
				anders += 1
			if r.wereld != null and is_instance_valid(r.wereld): _kind(r)
		h.naar_titel()
		for i in 12: await process_frame
	print("KLAAR na %d keer weglopen" % keer)
	quit()
