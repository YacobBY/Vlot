# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Maakt foto's van het spel zonder te bouwen, in een onzichtbaar venster (gereedschap/spel/foto.sh). Opdrachten, na elkaar:
##   speel:1  speel:90(de straat)  op:regel (wacht tot het verhaal op een regel wacht; ook leg weg tik lees)  stap:formulier
##   tik:woord:paraplu  tik:figuur  tik:ding:bord3  sleep:vis:boven  neer:vis:boven (slepen en nog niet loslaten)  los  zet:vis:boven  benen:1  pauze:0.5  foto:naam  ga:titel  geleerd:paraplu=vis,hond  klaar
var uit := ""
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	uit = a[0]
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://foto_%d.json" % OS.get_process_id()
	staat.begin_opnieuw()
	AudioServer.set_bus_mute(0, true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	h.set("vlug", true)
	for i in 12: await process_frame
	h.set("vlug", true)
	for o: String in a.slice(1):
		var d := o.split(":")
		var r: Node = h.regie
		match d[0]:
			"speel":
				h.speel(int(d[1]))
				await wacht(func() -> bool: return h.regie != null and h.regie.op_plek() and h.regie.handen != null, 8.0)
				await pauze(0.5)
			"uit": staat.uit(int(d[1]))
			"vanaf": h.set("vanaf", int(d[1]))
			"ga": await h.ga(d[1])
			"op": await wacht(func() -> bool: return h.regie.stand()["wacht"]["soort"] == d[1], 20.0)
			"stap": await wacht(func() -> bool: return h.regie.stand()["stap"] == d[1], 25.0)
			"zegt": await wacht(func() -> bool: return h.regie.stand()["zegt"] != "", 20.0)
			"echt": h.set("vlug", false)
			"vlug": h.set("vlug", true)
			"rust": h.set("rust", d[1] == "1")
			"pauze": await pauze(float(d[1]))
			"zet": r.figuur.zet(d[2], d[1]); r.tas.weg[d[1]] = true
			"benen": r.figuur.stand(int(d[1]))
			"naam": r.figuur.t["naam"] = d[1]
			"tik":
				var v: Rect2 = vlak(r, ":".join(d.slice(1)))
				if d[1] in ["strook", "rij", "hamer", "eraf"]:                # het bordje dat je zelf maakt voelt zijn eigen vingers
					r._script.b.neer(v.get_center())
					r._script.b.op(v.get_center())
					continue
				r.handen.neer(v.get_center())
				r.handen.op(v.get_center())
			"punt":
				r.handen.neer(r.wereld.op_scherm(Vector2(float(d[1]), float(d[2]))))
				r.handen.op(r.wereld.op_scherm(Vector2(float(d[1]), float(d[2]))))
			"sleep", "neer":
				var slot: String = ""
				for q: String in ["boven", "hand", "voet"]: if r.figuur.t[q] == d[1]: slot = q
				for l: String in r.handen.los: if r.handen.los[l] == d[1]: d[1] = l if not l.contains(":") else d[1]
				if slot == "" and not r.vlakken().has("tas:" + d[1]): for l: String in r.handen.los: if r.handen.los[l] == d[1] and l.contains(":"): d[1] = l
				var v := vlak(r, slot) if slot != "" else vlak(r, "tas:" + d[1]) if r.vlakken().has("tas:" + d[1]) else vlak(r, "los:" + d[1])
				r.handen.neer(v.get_center())
				r.handen.schuif(v.get_center() - Vector2(0, 30))
				await pauze(0.15)
				var n: Vector2 = vlak(r, "kring:" + d[2]).get_center() if d[2] in ["boven", "hand", "voet"] else vlak(r, "doel:" + ":".join(d.slice(2))).get_center()
				for i in 8:
					r.handen.schuif((v.get_center() - Vector2(0, 30)).lerp(n, (i + 1) / 8.0))
					await process_frame
				if d[0] == "sleep":
					await pauze(0.1)
					r.handen.op(n)
			"trek":                                                   # trek:118:150:boven   pak wat daar op de plek staat (kunstpixels)
				var v0: Vector2 = r.wereld.op_scherm(Vector2(float(d[1]), float(d[2])))
				r.handen.neer(v0)
				r.handen.schuif(v0 + Vector2(0, 30))
				await pauze(0.15)
				var n0: Vector2 = vlak(r, "kring:" + d[3]).get_center()
				for i in 8:
					r.handen.schuif((v0 + Vector2(0, 30)).lerp(n0, (i + 1) / 8.0))
					await process_frame
				await pauze(0.1)
				r.handen.op(n0)
			"naar":                                                   # naar:sleutel:110:236   sleep iets uit de tas of van de plek naar dit punt van de plek (kunstpixels)
				var v1 := vlak(r, "tas:" + d[1]) if r.vlakken().has("tas:" + d[1]) else vlak(r, "los:" + d[1])
				var n1: Vector2 = r.wereld.op_scherm(Vector2(float(d[2]), float(d[3])))
				r.handen.neer(v1.get_center())
				r.handen.schuif(v1.get_center() - Vector2(0, 30))
				for i in 8:
					r.handen.schuif((v1.get_center() - Vector2(0, 30)).lerp(n1, (i + 1) / 8.0))
					await process_frame
				await pauze(0.1)
				r.handen.op(n1)
			"los": r.handen.op(r.handen._s.get_meta("p"))
			"geleerd":
				var q := d[1].split("=")
				load("res://kern/regels.gd").geleerd[q[0]] = Array(q[1].split(",")).map(func(s: String) -> Dictionary: return {"ding": s} if not s.is_valid_int() else {"benen": int(s)})
			"verboden": staat.gegevens["verboden"].append({"boven": d[1], "hand": d[2], "voet": d[3], "benen": int(d[4]), "naam": ""})
			"druk":
				for b: Node in root.find_children(d[1], "BaseButton", true, false): b.pressed.emit()
			"foto":
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png("%s/%s.png" % [uit, d[1]])
			"stand": print(r.stand())
			"waar": print("WAAR ", r.wereld.dieren().keys().map(func(i: String) -> String: return "%s %s%s" % [i, r.wereld.dier(i).position.round(), " loopt" if r.wereld.dier(i).loopt() else ""]))
	quit(0)
func vlak(r: Node, naam: String) -> Rect2:
	var l: Dictionary = r.vlakken()
	if naam.begins_with("ding:"): return r.wereld.ding_vlak(naam.trim_prefix("ding:"))
	if not l.has(naam): print("FOTO: '%s' is er niet; wel %s" % [naam, l.keys()])
	return l.get(naam, Rect2())
func pauze(s: float) -> void: await create_timer(s).timeout
func wacht(f: Callable, s: float) -> void:
	var t := Time.get_ticks_msec()
	while not f.call() and Time.get_ticks_msec() - t < s * 1000.0: await process_frame
	if not f.call(): print("FOTO: te lang gewacht")
