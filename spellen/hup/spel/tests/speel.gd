# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een hoofdstukje van Hup van begin tot eind, zonder beeld en zonder wachten, met een nagedaan kind.
##   godot --headless --path spel --script res://tests/speel.gd -- goed 1     het kind plakt meteen het goede; hoofdstukje 1
##   ... -- anders    plakt eerst elke andere volgorde die er is              ... -- stil    doet lang niets: alle hints komen langs; dan pas het goede
## Eindigt met UIT en code 0, of met VAST en code 1.
var hoe := "goed"
var nr := 1
var gedaan := {}                        ## per vraag: welke volgordes al geprobeerd zijn
var stil := 0
var vraag := ""
var geplakt: Array = []
var hints := 0

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if not a.is_empty(): hoe = a[0]
	if a.size() > 1: nr = int(a[1])
	root.size = Vector2i(360, 640)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://proef_%s_%d.json" % [hoe, nr]
	staat.begin_opnieuw()
	load("res://hoofd.gd").set("rust", true)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	h.speel(nr)
	var begin := Time.get_ticks_msec()
	var zover := ["", begin]                              # [waar het is, sinds wanneer]: acht tellen niets nieuws = vast
	while Time.get_ticks_msec() - zover[1] < 8000:
		await process_frame
		var r: Node = h.regie
		if r == null or not is_instance_valid(r):
			if staat.is_uit(nr): break
			continue
		var nu_: String = str(r.stand())
		if nu_ != zover[0]: zover = [nu_, Time.get_ticks_msec()]
		geplakt = r.geplakt
		_kind(r)
		if staat.is_uit(nr) and h.naam == "titel": break
	print("GEPLAKT ", geplakt)
	var r2: Node = h.regie
	if staat.is_uit(nr): print("UIT in %d ms" % (Time.get_ticks_msec() - begin))
	else: print("VAST bij ", r2.stand() if is_instance_valid(r2) else "niets")
	if not mist.is_empty(): print("VAST niet te raken: ", mist.keys())
	quit(0 if staat.is_uit(nr) and mist.is_empty() else 1)

func _kind(r: Node) -> void:
	var w: Dictionary = r._wacht
	var nu := "%s:%s:%d" % [w["soort"], w["wat"], r.geplakt.size()]
	if nu != vraag:
		vraag = nu
		stil = 0
	stil += 1
	if hoe == "stil" and stil < 160: return               # zoveel beelden niets doen: in een proef duurt een beeld een kwart tel
	match w["soort"]:
		"tik":
			_raak(r, w["wat"])
			r._op_tik(w["wat"])
		"hou": r._hou_s = 0.8
		"houvast": r._hou_s += 0.6
		"los": if not r.harm.bezig: r.harm.los()
		"sleep": r._ver += 20.0
		"breng":
			_raak(r, w["wat"])
			_raak(r, w["naar"])
			r._gebracht = true
		"trek":
			var h: Control = r.harm
			if h.visible and h.balg and not h.bezig and not h._groepen.is_empty(): h._balg_open(h._groepen[0])
		"plak":
			var h: Control = r.harm
			if not h.visible or h.bezig or h._heel_bezig or h.bollen.is_empty() or h.bollen.any(func(b) -> bool: return b.groei < 1.0): return
			var doel: Array = _volgorde(h, w["wat"], "%s:%s" % [r._stap, w["wat"]])
			if h.vol() and h.klanken() == doel: return
			if h.vol(): h.los()
			_hang(h, doel)

## Is wat het kind moet aantikken ook echt te raken? Een ding zonder vlak kan niemand aantikken, ook al ging de proef anders gewoon door.
func _raak(r: Node, wat: String) -> void:
	if r.dier(wat) != null or r.wereld == null or not is_instance_valid(r.wereld) or not r.wereld.is_inside_tree(): return
	if r.px_vlak(wat).size.x < 8.0: mist[wat] = true
var mist := {}

## Welke volgorde dit kind nu plakt: het goede, of eerst alle andere, een voor een.
func _volgorde(h: Control, goed: String, bij: String) -> Array:
	var vast: Array = h.klanken()
	vast.sort()                                          # altijd dezelfde rij van volgordes, hoe ze nu ook hangen
	var alle := _wissel(vast)
	var als := func(v: Array) -> String: return "".join(PackedStringArray(v))
	if hoe == "anders":
		if not gedaan.has(bij): gedaan[bij] = geplakt.size()
		var n: int = geplakt.size() - int(gedaan[bij])
		var ander := alle.filter(func(v: Array) -> bool: return als.call(v) != goed)
		if n < ander.size(): return ander[n]
	for v: Array in alle: if als.call(v) == goed: return v
	return h.klanken()

func _wissel(l: Array) -> Array:
	if l.size() < 2: return [l]
	var uit := []
	for i in l.size():
		var rest := l.duplicate()
		rest.remove_at(i)
		for q: Array in _wissel(rest): uit.append([l[i]] + q)
	return uit

func _hang(h: Control, doel: Array) -> void:
	var over: Array = h.bollen.duplicate()
	for i in doel.size():
		for b in over: if b.klank == doel[i]:
			b.p = Vector2(135 + (i - (doel.size() - 1) * 0.5) * h.straal * h.naast, h._vak.get_center().y)
			b.v = Vector2.ZERO
			b.net_los = null
			over.erase(b)
			break
