# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://tests/speel.gd"
## Een kind dat alleen maar tikt en nooit sleept (zo begon de proefspeler, 1 januari 2027). Ook dat komt er: een getikte bol hupst naar zijn buur, en de harmonica van Haas springt bij elke tik verder open.
##   godot --headless --path spel --script res://tests/tikkind.gd -- <hoofdstuk> [vanaf] [s]        zegt hoe ver het kwam
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	nr = int(a[0]) if not a.is_empty() else 1
	root.size = Vector2i(360, 640)
	seed(11)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://tik_%d.json" % nr
	staat.begin_opnieuw()
	load("res://hoofd.gd").set("vlug", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	root.get_node("Brug").set_meta("vanaf", a[1] if a.size() > 1 else "")
	h.speel(nr)
	var begin := Time.get_ticks_msec()
	while Time.get_ticks_msec() - begin < (float(a[2]) if a.size() > 2 else 45.0) * 1000.0 and not staat.is_uit(nr):
		await create_timer(0.35).timeout
		var r: Node = h.regie
		if r == null or not is_instance_valid(r) or r.wereld == null or not is_instance_valid(r.wereld): continue
		geplakt = r.geplakt
		var m: Control = r.harm
		if r._wacht["soort"] == "tik": r._op_tik(r._wacht["wat"])
		elif r._wacht["soort"] == "hou": r._hou_s = 0.35
		elif r._wacht["soort"] == "sleep": r._ver += 12.0
		elif m != null and m.visible and not m.bollen.is_empty() and r._wacht["soort"] in ["plak", "trek"]:
			m.pak(m.bollen.pick_random().p)
			await create_timer(0.08).timeout
			if is_instance_valid(m): m.laat()
	print("GEPLAKT ", geplakt)
	print("UIT met alleen tikken" if staat.is_uit(nr) else "KWAM TOT %s" % h.regie.stand()["stap"])
	quit()
