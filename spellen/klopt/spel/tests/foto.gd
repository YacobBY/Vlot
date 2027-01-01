# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een hoofdstukje met een nagedaan kind op een scherm dat er niet is, en maakt foto's van elke stap. Vlugger dan een bouw in de browser.
##   xvfb-run -a godot --path spel --rendering-driver opengl3 --script res://tests/foto.gd -- <hoofdstuk> <map> [vanaf] [360x640] [max tellen] [vlug 0/1] [vondst | stil | mis:reiger]
var nr := 1
var map := ""
var teller := 0
var was := ""
var bezig := false
var vond := false
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	nr = int(a[0])
	map = a[1]
	var maat := (a[3] if a.size() > 3 else "360x640").split("x")
	root.size = Vector2i(int(maat[0]) * 2, int(maat[1]) * 2)
	root.content_scale_size = Vector2i(int(maat[0]), int(maat[1]))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	DirAccess.make_dir_recursive_absolute(map)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://foto_%d.json" % nr
	staat.begin_opnieuw()
	root.get_node("Brug").proef = {"vanaf": a[2] if a.size() > 2 else "0"}
	root.get_node("Oor").nu = "geen"
	load("res://hoofd.gd").set("vlug", a.size() > 5 and a[5] == "1")
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	load("res://hoofd.gd").set("vlug", a.size() > 5 and a[5] == "1")
	for i in 20: await process_frame
	root.get_node("Oor").nu = "geen"
	if nr == 0:
		await foto("titel")
		quit()
		return
	h.speel(nr)
	var begin := Time.get_ticks_msec()
	var tot := (float(a[4]) if a.size() > 4 else 60.0) * 1000.0
	if a.size() > 6 and a[6].begins_with("mis:"):            # het kind veegt het vel weg en tikt op iets anders (mis:reiger), en doet dan niets meer: komt de hulp terug?
		while not is_instance_valid(h.regie) or h.regie._wacht["soort"] != "tik": await process_frame
		await create_timer(1.0).timeout
		await h.regie.doek.naar(-22.0, 0.3)
		h.regie._op_tik(h.regie.echt.dier(a[6].get_slice(":", 1)).vlak().get_center(), false)
	if a.size() > 6 and (a[6] == "stil" or a[6].begins_with("mis:")):                       # het kind doet niets: elke drie tellen een foto van wat het spel dan doet
		while Time.get_ticks_msec() - begin < tot:
			await create_timer(3.0).timeout
			await foto("stil_%ds_%s" % [(Time.get_ticks_msec() - begin) / 1000, h.regie._spreekt if is_instance_valid(h.regie) else ""])
		quit()
		return
	while Time.get_ticks_msec() - begin < tot:
		await process_frame
		var r: Node = h.regie
		if r == null or not is_instance_valid(r):
			if staat.is_uit(nr) or Time.get_ticks_msec() - begin > 5000: break
			continue
		var w: Dictionary = r._wacht
		var nu := "%s-%s-%s-%s" % [r._stap, w.get("soort", ""), str(w.get("wat", "")).left(18), r._spreekt]
		if nu != was:
			was = nu
			await create_timer(0.55).timeout
			await foto(nu)
			continue
		if a.size() > 6 and w.get("soort", "") == "tik" and r.vondsten.has(a[6]) and not vond:      # eerst iets kleins: een vondst, met een foto
			vond = true
			r.vondsten[a[6]].call()
			await create_timer(1.3).timeout
			await foto("vondst_" + a[6])
			break
		if not bezig: _speel(r, w)
	await foto("eind")
	quit()

func foto(naam: String) -> void:
	await RenderingServer.frame_post_draw
	var schoon := ""
	for c in naam: schoon += c if c.to_lower() in "abcdefghijklmnopqrstuvwxyz0123456789_-" else "_"
	root.get_texture().get_image().save_png("%s/%02d-%s.png" % [map, teller, schoon.left(70)])
	teller += 1

## Het nagedane kind: het tikt waar het op wacht, en schuift als er te schuiven valt.
func _speel(r: Node, w: Dictionary) -> void:
	match w.get("soort", ""):
		"tik":
			bezig = true
			await create_timer(0.5).timeout
			if is_instance_valid(r) and r._wacht["soort"] == "tik": r._getikt = str(r._wacht["wat"]).get_slice("|", 5 if str(r._wacht["wat"]).contains("vel_meeuwen") and teller % 2 == 0 else 0)
			bezig = false
		"kaart":
			bezig = true
			await create_timer(1.2).timeout
			await foto("kaart")
			for k: Node in r.zaak.boven.get_children(): if k.has_signal("gekozen") and k.name == "kaart": k.emit_signal("gekozen", 0)
			bezig = false
		"vel":
			bezig = true
			await create_timer(0.6).timeout
			for v: Node in r.zaak.boven.get_children(): if v.has_signal("gelezen"): v.emit_signal("gelezen")
			bezig = false
		"veeg":
			bezig = true
			for x: float in [200.0, 130.0, 60.0, 140.0, 220.0]:
				await r.doek.naar(x, 0.35)
				await foto("veeg_%d" % x)
			bezig = false
		"zoek", "stroken", "pas", "film", "rijm", "leg", "bladen", "sleep", "typ", "stapel", "haakjes", "baan", "mos", "wis", "briefje":
			bezig = true
			await create_timer(0.7).timeout
			if is_instance_valid(r):
				r.proef_stap()
				await create_timer(0.5).timeout
				await foto("na_%s" % w["soort"])
			bezig = false
