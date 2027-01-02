# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een hoofdstukje van begin tot eind, zonder beeld en zonder wachten, met een nagedaan kind dat leest en doet.
##   godot --headless --path spel --script res://tests/speel.gd -- 1              hoofdstukje 1 (90 = de vrije straat)
##   ... -- 1 traag      het kind doet eerst een hele tijd niets (alle hints), en dan iets verkeerds
##   ... -- 1 hervat 2 [60]   het kind houdt op zodra het bij deel 2 is (60 beeldjes later), en drukt dan op Verder: het moet bij dat deel verdergaan en uitkomen
## Eindigt met UIT en code 0, of met VAST en code 1.
var nr := 1
var traag := false
var wachtte := 0
var vorige := ""
var gedaan := 0
var rondjes := 0
var per_bord := 0
var hervat := -1
var hervat_na := 40
var hervat_tel := 0

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if not a.is_empty(): nr = int(a[0])
	traag = a.size() > 1 and a[1] == "traag"
	if a.size() > 2 and a[1] == "hervat": hervat = int(a[2])
	if a.size() > 3: hervat_na = int(a[3])
	root.size = Vector2i(360, 780)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://proef_%d_%s_%d_%d.json" % [nr, traag, hervat, hervat_na]
	staat.begin_opnieuw()
	load("res://hoofd.gd").set("rust", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	h.speel(nr)
	var begin := Time.get_ticks_msec()
	var zover := ["", begin]                              # tien tellen niets nieuws = vast
	while Time.get_ticks_msec() - zover[1] < 10000:
		await process_frame
		var r: Node = h.regie
		if r == null or not is_instance_valid(r):
			if staat.is_uit(nr): break
			continue
		if staat.is_uit(nr): break
		var nu_ := str(r.stand())
		if nu_ != zover[0]: zover = [nu_, Time.get_ticks_msec()]
		if hervat >= 0 and int(staat.gegevens["deel"]) >= hervat:
			hervat_tel += 1
			if hervat_tel > hervat_na:                              # het kind houdt op, en komt terug met Verder
				print("HERVAT bij deel ", staat.gegevens["deel"], ", stap ", r.stand()["stap"])
				hervat = -1
				await h.naar_titel()
				for i in 5: await process_frame
				h.speel(nr, true)
				zover = ["", Time.get_ticks_msec()]
				vorige = ""
				wachtte = 0
				continue
		_speel(r)
	var r2: Node = h.regie
	print("STAPPEN ", r2.stappen if is_instance_valid(r2) else [])
	print("GELEERD ", staat.gegevens["geleerd"])
	if staat.is_uit(nr): print("UIT in %d ms" % (Time.get_ticks_msec() - begin))
	else: print("VAST bij ", r2.stand() if is_instance_valid(r2) else "niets")
	staat.begin_opnieuw()
	quit(0 if staat.is_uit(nr) or not staat.gegevens.is_empty() and Time.get_ticks_msec() - zover[1] < 10000 else 1)

func _speel(r: Node) -> void:
	var w: Dictionary = r.stand()["wacht"]
	var hier := str(w)
	if hier != vorige:
		vorige = hier
		wachtte = 0
	wachtte += 1
	if w["soort"] == "" or wachtte < (4 if not traag else 130): return
	var R: GDScript = load("res://kern/regels.gd")
	var kind: Array = r.stand()["kind"]                        # het hoofdstukje zegt zelf wat een kind hier kan doen
	if not kind.is_empty():
		if wachtte % 6 == 0 and not r.gesprek.visible:
			if OS.has_environment("KIJK"): print("KIND ", kind[gedaan % kind.size()], " ", w)
			_doe(r, kind[gedaan % kind.size()])
			if OS.has_environment("KIJK"): print("     -> ", r.figuur.t, " los ", r.handen.los, " herkomst ", r.handen._herkomst)
			gedaan += 1
		return
	match w["soort"]:
		"tik": r._op_tik(w["wat"])
		"lees": r._op_tik("blad")
		"weg": r._uitgang = w["wat"]
		"leg":
			if traag and wachtte == 130: r.handen.gelegd.emit("vis", w["wat"])
			elif wachtte % 5 == 0:
				gedaan += 1
				r.handen.gelegd.emit(w["mag"][gedaan % w["mag"].size()], w["wat"])
		"zetgoed": if wachtte % 6 == 0:
			if w["wat"] == "ladder": r._op_tik("ladder")
			elif w["wat"] == "bus": r._op_tik("luikje")
			else: r.figuur.zet("hand", "handschoen")
		"plat": r.figuur.stand(0)
		"worden":                                                  # hoofdstukje 3: iemand onder je, op een been
			if wachtte % 5 == 0:
				r.figuur.stand(1)
				r.figuur.zet("voet", "plant" if gedaan % 2 == 0 else "puntkomma")
				gedaan += 1
		"woord": if wachtte % 5 == 0: r.bord.open_woord(w["wat"])
		"kies": if wachtte % 7 == 0 and r.keuze != null and is_instance_valid(r.keuze):
			if OS.has_environment("KIJK"): print("KIEST ", r.keuze.opties[gedaan % r.keuze.opties.size()])
			r.keuze.kies(gedaan % r.keuze.opties.size())
			gedaan += 1
		"borden":
			if wachtte % 5 != 0: return
			var l := ["bord2", "bord1", "bord3", "bord6", "bord4", "bord7", "bord8"] if nr != 90 else ["bord1", "bord2", "bord3", "bord4", "bord6", "bord7", "bord8", "boom"]
			r._op_tik(l[gedaan % l.size()])
			gedaan += 1
		"otter":
			if wachtte % 6 == 0: r._op_tik("otter")
			elif wachtte > 14 and wachtte % 6 == 3: r.handen.gelegd.emit("friet", "otter")
		"regel":
			if nr == 90 and wachtte % 5 == 0:                              # de vrije straat: bij elk bord twee gaten, dan het volgende, en aan het eind naar huis
				if per_bord >= 2:
					per_bord = 0
					rondjes += 1
					if rondjes >= 8: r._uitgang = "loketten"
					else: r._op_tik(["bord1", "bord2", "bord3", "bord4", "bord6", "bord7", "bord8", "boom"][rondjes % 8])
					return
				per_bord += 1
			if wachtte % 5 != 0: return
			r.bord.open_woord(R.regel(w["wat"])["leert"])
			var spul: Array = r.tas.spullen.duplicate()
			var l: Array = R.uitwegen(w["wat"], spul)
			if l.is_empty(): return
			var t: Dictionary = l[gedaan % l.size()][1]
			gedaan += 1
			r.figuur.stand(t["benen"])
			for p: String in R.PLEKKEN:
				var was: String = r.figuur.haal(p)
				if was != "": r.handen.terug_naar(was)
				if t[p] != "": r.figuur.zet(p, t[p])

## Echte aanrakingen: ["tik", "dier:bever"], ["sleep", "tas:emmer", "kring:hand"], ["veeg", "steen"] of ["roep", ...] (het hoofdstukje doet het zelf).
func _doe(r: Node, a: Array) -> void:
	if a[0] == "roep": return r._script.roep(a[1])
	var k: Dictionary = current_scene.scherm.vlakken()
	k.merge(r.vlakken(), true)
	for n: String in a.slice(1): if not k.has(n):
		print("NIET IN BEELD ", a, "  ", k.keys())
		return
	var mid := func(n: String) -> Vector2: return (k[n] as Rect2).get_center()
	var p: Vector2 = mid.call(a[1])
	if a[1].begins_with("strook:") or a[1].begins_with("rij:") or a[1] in ["hamer", "eraf"]:      # het bordje dat je zelf maakt voelt zijn eigen vingers
		r._script.b.neer(p)
		r._script.b.op(p)
		return
	r.handen.neer(p)
	if a[0] == "sleep":
		r.handen.schuif(p + Vector2(12, -12))
		r.handen.schuif(mid.call(a[2]))
		r.handen.op(mid.call(a[2]))
	elif a[0] == "veeg":
		for i in 8: r.handen.schuif(Vector2(k[a[1]].position.x + k[a[1]].size.x * (0.1 if i % 2 else 0.9), p.y + i * 3.0))
		r.handen.op(p)
	else: r.handen.op(p)
