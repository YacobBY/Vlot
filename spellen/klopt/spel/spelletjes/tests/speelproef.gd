# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een spelletje zonder beeld:  godot --headless --path spel --script res://spelletjes/tests/speelproef.gd -- machine       (of dader, alibi, sporen)
##   eerst zoals het bedoeld is, tot het eind;  daarna tikt en sleept een aap tien tellen lang overal op. Eindigt met GOED en code 0.
##   ... -- geluid      kijkt of elk geluid waar een spelletje om vraagt er ook is
var sch: Control
var spel: Control
var mis := 0
func _initialize() -> void:
	var welk: String = (OS.get_cmdline_user_args() + PackedStringArray(["machine"]))[0]
	root.size = Vector2i(360, 640)
	root.content_scale_size = Vector2i(360, 640)
	await process_frame
	root.get_node("Staat").pad = "user://speelproef_%s.json" % welk
	root.get_node("Staat").begin_opnieuw()
	if welk == "geluid":
		(load("res://spelletjes/basis.gd") as GDScript).laad_geluid()
		_geluid("res://spelletjes")
		_geluid("res://schermen/spelletjes")
		return _eind(welk)
	Engine.time_scale = 12.0
	sch = (load("res://schermen/spelletjes/spelletjes.gd") as GDScript).new()
	root.add_child(sch)
	sch.size = Vector2(360, 640)
	sch.begin({"spel": welk})
	spel = sch.spel
	spel.size = Vector2(360, 640)
	await process_frame
	await call("_" + welk)
	await _aap(10.0)
	_eind(welk)
func _eind(welk: String) -> void:
	print("SPEELPROEF %s %s" % [welk, "GOED" if mis == 0 else "MIS %d" % mis])
	quit(0 if mis == 0 else 1)
func _eis(goed: bool, wat: String) -> void:
	if goed: return
	mis += 1
	print("  MIS: ", wat, "   ", str(sch.stand()).left(300) if sch != null else "")
func _tot(f: Callable, s := 90.0) -> bool:
	var t := 0.0
	while not f.call() and t < s:
		await process_frame
		t += root.get_process_delta_time()
	return f.call()

func _machine() -> void:
	var V: GDScript = load("res://spelletjes/machine/recepten.gd")
	for r: Dictionary in V.ALLE:
		spel.begin_recept(r)
		await process_frame
		var b: Dictionary = V.bedoeld(r, spel.regent)
		spel.s["plek"] = b["plek"].duplicate()
		for e: Dictionary in b["erin"]: spel.s["erin"].append({"ding": e["ding"], "lamp": false, "slot": -1, "in": true, "val": 0.0, "van": Vector2.ZERO})
		spel.s["wiel"] = b["wiel"]
		spel.s["lamp"] = b["lamp"]
		spel._haal_over()
		_eis(await _tot(func() -> bool: return spel._verder.visible), "%s: komt niet bij 'volgende'" % r["id"])
		_eis(sch.stand()["goed"], "%s: niet goed" % r["id"])
	spel.begin_recept(V.WERKBANK)
func _dader() -> void:
	for i in 3:
		spel._ga_tekenen()
		if i > 0: spel.zet_goed()
		if i == 2: spel.zelf = true
		spel._ga_lopen()
		_eis(await _tot(func() -> bool: return spel.fase == ("teken" if i == 0 else "af")), "dader %d: loopt niet af" % i)
		if i == 0: _eis(spel._tekst._wijst >= 0, "de getuige wijst geen zin aan")
		if i < 2: spel.nieuwe_zaak()
func _alibi() -> void:
	for i in 4:
		if i % 2: spel.kies_goed()
		else: spel.kies_mis()
		spel._film()
		_eis(await _tot(func() -> bool: return spel.fase == "af"), "alibi %d: de film loopt niet af" % i)
		_eis((spel.botsingen.size() == 0) == bool(i % 2), "alibi %d: botsingen %d" % [i, spel.botsingen.size()])
		if i % 2: spel.nieuwe_ronde()
		else: spel._kiezen()
func _sporen() -> void:
	for i in 3:
		spel.opnieuw()
		spel.poot = ["beer", "laars", "vogel"][i]
		spel.stap = i
		spel.staart = i
		spel._neer(spel.op_scherm(Vector2(40, 330)))
		for q in 20: spel._sleep(spel.op_scherm(Vector2(40 + q * 9, 330 - q * 3)))
		spel._los(Vector2.ZERO)
		spel._naar_briefje()
		spel.wie = spel.WIE[i * 2][0]
		spel.hoe = spel.HOE[i][0]
		_eis(spel._gemeten()["lang"] == i, "sporen %d: stapgrootte gemeten als %d" % [i, spel._gemeten()["lang"]])
		spel._komt_langs()
		_eis(await _tot(func() -> bool: return spel.fase == "loopt" and spel._regel.contains("Zie je wel")), "sporen %d: hij loopt het spoor niet af" % i)

func _aap(s: float) -> void:
	var t := 0.0
	var r := RandomNumberGenerator.new()
	r.seed = 3
	while t < s * 12.0:
		await process_frame
		t += root.get_process_delta_time()
		var v: Array = sch.vlakken().values()
		var knoppen: Array = spel.find_children("*", "BaseButton", true, false).filter(func(k: Node) -> bool: return k.is_visible_in_tree() and k.name != "terug")
		if not knoppen.is_empty() and r.randf() < 0.2:
			knoppen[r.randi() % knoppen.size()].pressed.emit()
			continue
		var a := Vector2(r.randf() * 360.0, r.randf() * 640.0)
		var b := Vector2(r.randf() * 360.0, r.randf() * 640.0)
		if not v.is_empty() and r.randf() < 0.75: a = v[r.randi() % v.size()].get_center()
		if not v.is_empty() and r.randf() < 0.75: b = v[r.randi() % v.size()].get_center()
		if r.randf() < 0.4: b = a
		_muis(a, true)
		for i in 4: _beweeg(a.lerp(b, (i + 1) / 4.0))
		_muis(b, false)
		if r.randf() < 0.01: spel._hint(r.randi() % 3)
func _muis(p: Vector2, neer: bool) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = neer
	e.position = p
	spel._gui_input(e)
func _beweeg(p: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.position = p
	spel._gui_input(e)

func _geluid(map: String) -> void:
	var g: Node = root.get_node("Geluid")
	var re := ["Geluid.speel(", "Geluid.toon("]
	for m in DirAccess.get_directories_at(map): _geluid(map.path_join(m))
	for f in DirAccess.get_files_at(map):
		if not f.ends_with(".gd") or map.ends_with("tests"): continue
		for regel in FileAccess.get_file_as_string(map.path_join(f)).split("\n"):
			for begin: String in re:
				var i := regel.find(begin)
				while i >= 0:
					var stuk := regel.substr(i + begin.length(), 90).get_slice(")", 0)
					var w := stuk.split("\"")
					for j in range(1, w.size(), 2): if not (g.bestaat(w[j]) or g.bestaat(w[j].trim_suffix("_1")) or g.bestaat(w[j].replace("%d", "1"))) and not w[j] in ["op", "in", "stamp", "stuiter", "loop", "stempel", "weg", "veer", "toon", "plek", "vrij"]: _eis(false, "geluid '%s' is er niet (%s)" % [w[j], f])
					i = regel.find(begin, i + 5)
