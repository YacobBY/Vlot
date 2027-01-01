# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een spelletje met een lijstje opdrachten en maakt foto's (foto.sh roept hem):
##   w1.5 wacht   x8 acht keer zo vlug   fnaam foto   tkrul tik op het vlak "krul"   Vrijmt>lijn sleep van vlak naar vlak   Wfase=klop wacht tot de stand dat zegt   S zeg de stand
##   Raart waslijn: dit rijtje helemaal vol   P3 stapstenen: drie woorden goed   A2 aftellen: twee keer het versje
var h: Node
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	await process_frame
	var H: GDScript = load("res://hoofd.gd")
	H.rust = true
	h = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	for i in 6: await process_frame
	if OS.get_environment("BREED") != "": h._zet_breed(int(OS.get_environment("BREED")))
	for i in 3: await process_frame
	await h.ga("spelletjes", {"spel": a[0]} if a[0] != "menu" else {})
	for i in 4: await process_frame
	var nr := 0
	for s in a.slice(2):
		var w := s.substr(1)
		match s[0]:
			"w": await create_timer(float(w)).timeout
			"x": Engine.time_scale = float(w)
			"f":
				await process_frame
				await RenderingServer.frame_post_draw
				root.get_texture().get_image().save_png(a[1].path_join("%02d-%s.png" % [nr, w]))
				nr += 1
			"t":
				var v: Dictionary = h.scherm.vlakken()
				if not v.has(w): print("GEEN VLAK ", w, " ", v.keys())
				else: await tik(v[w].get_center())
			"T": await tik(Vector2(float(w.split(",")[0]), float(w.split(",")[1])))
			"V":                                    # sleep van een vlak naar een ander vlak: Vsok>lijn
				var v: Dictionary = h.scherm.vlakken()
				var d := w.split(">")
				if v.has(d[0]) and v.has(d[1]): await veeg(v[d[0]].get_center(), v[d[1]].get_center())
				else: print("GEEN VLAK ", w, " ", v.keys())
			"D":
				var q := Array(w.split(",")).map(func(n: String) -> float: return float(n))
				await veeg(Vector2(q[0], q[1]), Vector2(q[2], q[3]))
			"W":
				var d := w.split("=")
				var tot := Time.get_ticks_msec() + 25000
				while str(h.scherm.stand().get(d[0])) != d[1] and Time.get_ticks_msec() < tot: await process_frame
				if Time.get_ticks_msec() >= tot: print("WACHT TE LANG ", w, " ", h.scherm.stand())
			"R":                                    # waslijn: laat dit rijtje helemaal hangen, zoals het er vol uitziet
				var sp: Node = h.scherm.spel
				sp.bezig = true
				sp.rijtje = w
				sp.leg()
				sp.lijn.clear()
				for n: String in sp.RIJTJES[w]: sp.lijn.append({"naam": n, "mond": 0.3 if sp.lijn.size() % 2 else 0.0, "nr": sp.lijn.size()})
				sp.schommel = 0.3
				for i in 3: sp.mand[i] = {"naam": sp.ANDERS[(w.length() * 3 + i * 5 + w.unicode_at(0)) % sp.ANDERS.size()], "p": sp.mand_plek(i), "wiebel": 0.0, "mond": 0.0}
				await process_frame
			"A":                                    # aftellen: zoveel keer het hele versje
				for i in int(w):
					while h.scherm.stand()["bezig"] or int(h.scherm.stand()["tel"]) > 0: await process_frame
					for k in 17:
						var vl: Dictionary = h.scherm.vlakken()
						vl.erase("terug")
						await tik(vl[vl.keys()[k % vl.size()]].get_center())
			"P":                                    # stapstenen: zoveel woorden meteen goed
				for i in int(w):
					while h.scherm.stand()["fase"] != "klop": await process_frame
					for k in int(h.scherm.stand()["stukken"]): await tik(h.scherm.vlakken()["krul"].get_center())
					while h.scherm.stand()["fase"] == "klop": await process_frame
			"S": print(h.scherm.stand())
	print("KLAAR ", h.scherm.stand())
	quit()
func raak(p: Vector2, ja: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0; e.pressed = ja; e.position = root.get_screen_transform() * p
	root.push_input(e, false)
func tik(p: Vector2) -> void:
	raak(p, true)
	await create_timer(0.06).timeout
	raak(p, false)
	await create_timer(0.16).timeout
func veeg(van: Vector2, naar: Vector2) -> void:
	raak(van, true)
	for i in 24:
		await create_timer(0.03).timeout
		var e := InputEventScreenDrag.new()
		e.index = 0; e.position = root.get_screen_transform() * van.lerp(naar, (i + 1) / 24.0)
		root.push_input(e, false)
	await create_timer(0.1).timeout
	raak(naar, false)
	await create_timer(0.1).timeout
