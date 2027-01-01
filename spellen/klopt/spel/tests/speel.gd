# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een hoofdstukje van begin tot eind, zonder beeld en zonder wachten, met een nagedaan kind dat eerst een strook pakt die niet klopt, en dan de goede.
##   godot --headless --path spel --script res://tests/speel.gd -- doet 1      het kind doet wat er gevraagd wordt
##   ... -- hardop 2     het kind leest de strook voor, en het nagedane oor verstaat het: er wordt niets geveegd
##   ... -- stil 1       het kind wacht steeds tot er een hint komt          ... -- doet 3 4     begin bij deel 4 (waar het kind ophield)
## Eindigt met UIT en code 0, of met VAST en code 1.
var hoe := "doet"
var nr := 1
var sinds := 0
var was := ""
var leest := false
var hardop := 0

## Het kind leest voor wat er gevraagd wordt, woord voor woord, en het oor verstaat alles.
func _lees_voor(oor: Node) -> void:
	leest = true
	var beurt: int = oor._nr
	var zin: String = root.get_node("Brug").verstuurd[-1]["zinnen"][0]
	var n := zin.split(" ").size()
	await process_frame
	oor._op_bericht("microfoon", {"nr": beurt, "stand": "open"})
	for i in n + 1:
		await process_frame
		if oor._nr != beurt: break
		oor._op_bericht("tussen", {"nr": beurt, "praat": true, "sterkte": 0.3, "zinnen": [{"raak": range(n).map(func(k: int) -> bool: return k < i)}]})
	oor._op_bericht("uitslag", {"nr": beurt, "praat": false, "zinnen": [{"raak": range(n).map(func(_k: int) -> bool: return true)}], "keuze": 0, "reden": "alles"})
	hardop += 1
	leest = false

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if not a.is_empty(): hoe = a[0]
	if a.size() > 1: nr = int(a[1])
	if a.size() > 2: root.get_node("Brug").proef = {"vanaf": a[2]}
	root.size = Vector2i(360, 640)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://proef_%s_%d_%s.json" % [hoe, nr, a[2] if a.size() > 2 else ""]
	staat.begin_opnieuw()
	var oor: Node = root.get_node("Oor")
	oor.met_pagina = func() -> bool: return hoe == "hardop"
	load("res://hoofd.gd").set("rust", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	if hoe == "hardop": oor.nu = "klaar"
	h.speel(nr)
	var begin := Time.get_ticks_msec()
	sinds = begin
	while Time.get_ticks_msec() - sinds < 9000:
		await process_frame
		if staat.is_uit(nr) and h.naam == "titel": break
		var r: Node = h.regie
		if r == null or not is_instance_valid(r): continue
		var nu := str(r.stand())
		if nu != was:
			was = nu
			sinds = Time.get_ticks_msec()
		if hoe == "stil" and Engine.get_process_frames() % 90 != 0: continue
		var w: Dictionary = r._wacht
		if hoe == "hardop":
			if oor.nu == "opent" and not leest: _lees_voor(oor)
			if w["soort"] == "stroken" and r.stroken != null and is_instance_valid(r.stroken) and r.stroken.hand != null: continue      # de strook ligt in de hand: nu leest het kind
			if w["soort"] == "rijm" and not r.gelezen.is_empty() and str(r.gelezen[-1]) == "rijm:tas": continue
		match w["soort"]:
			"tik": r._getikt = str(w["wat"]).get_slice("|", 5 if str(w["wat"]).contains("vel_meeuwen") and randi() % 3 == 0 else 0)
			"vel": for v: Node in r.zaak.boven.get_children(): if v.has_signal("gelezen"): v.emit_signal("gelezen")
			"veeg": r.doek.scheur = 20.0 if r.doek.scheur > 100.0 else 260.0
			_: r.proef_stap()
	var goed: bool = staat.is_uit(nr)
	print("STAPPEN ", h.regie.stappen if h.regie != null and is_instance_valid(h.regie) else "klaar", "  MAP ", staat.gegevens["tas"])
	if hoe == "hardop": print("HARDOP %d zinnen" % hardop)
	print("UIT in %d ms" % (Time.get_ticks_msec() - begin) if goed else "VAST bij " + was)
	quit(0 if goed else 1)
