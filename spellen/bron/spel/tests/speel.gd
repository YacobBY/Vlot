# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een hoofdstuk van begin tot eind, zonder beeld en zonder wachten, met een nagedaan kind dat knipt, plakt en drukt.
##   godot --headless --path spel --script res://tests/speel.gd -- 1 eng [echt]      hoofdstuk 1; eng = "Monster in gracht!"-achtig, eerlijk = bult, leeg = drukt een lege krant, stil = doet zo weinig mogelijk
##   ... -- 7 eng hervat      bij elk nieuw deel houdt het kind op (de pijl terug) en komt terug met de knop verder: het moet bij dat deel verdergaan, en het hoofdstuk moet uitkomen
## Eindigt met UIT en code 0, of met VAST en code 1.
var nr := 1
var hoe := "eng"
const WOORDEN := {"eng": [["foto", "monster"], ["foto", "in"], ["foto", "gracht"]], "eerlijk": [["hotel", "bult"], ["hotel", "in"], ["hotel", "water"]], "leeg": [], "stil": [["foto", "beest"]]}
var gedaan := {}
var hervat := false
var gestopt_bij := {}                   ## bij deze delen hield het kind al een keer op
var mis := 0
var tel := {}
var _stad: GDScript                     ## pas laden als de autoloads er zijn

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0: nr = int(a[0])
	if a.size() > 1: hoe = a[1]
	root.size = Vector2i(360, 780)
	await process_frame
	var staat: Node = root.get_node("Staat")
	staat.pad = "user://proef_%s_%d.json" % [hoe, nr]
	staat.begin_opnieuw()
	hervat = a.size() > 2 and a[2] == "hervat"
	if hervat: staat.pad = "user://proef_%s_%d_hervat.json" % [hoe, nr]
	if hervat: staat.begin_opnieuw()
	var echt := a.size() > 2 and a[2] == "echt"                # met alle beweging, alleen vlugger pratend: vindt fouten die de snelle proef overslaat
	load("res://hoofd.gd").set("rust", not echt)
	var h: Node = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	current_scene = h
	for i in 5: await process_frame
	_stad = load("res://kern/stad.gd")
	if echt: load("res://hoofd.gd").set("vlug", true)
	h.speel(nr)
	var begin := Time.get_ticks_msec()
	var zover := ["", begin]
	while Time.get_ticks_msec() - zover[1] < (8000 if not echt else 15000):
		await process_frame
		var r: Node = h.regie
		if r == null or not is_instance_valid(r):
			if staat.is_uit(nr) or nr == 0 and staat.gegevens["kranten"].size() > 0: break
			continue
		var nu := str(r.stand()) + str(h.scherm.stand() if h.scherm != null else "")
		if nu != zover[0]: zover = [nu, Time.get_ticks_msec()]
		var d := int(staat.gegevens["deel"])
		if hervat and int(staat.gegevens["deel_van"]) == nr and d > 0 and not gestopt_bij.has(d):
			tel[d] = int(tel.get(d, 0)) + 1
			if tel[d] >= 2:                                         # een paar beeldjes het deel in, dan houdt het kind op
				gestopt_bij[d] = true
				var stap: String = r.stand()["stap"]
				var blad: String = str(h.blad().name) if h.blad() != null else ""
				for b: Node in h._boven.get_children(): b.queue_free()      # er lag een blad open: dan kan het kind alleen het spel sluiten. Nagedaan: het blad is weg, en het spel begint opnieuw op het beginscherm
				if blad != "": await process_frame
				await h.naar_titel()
				for i in 6: await process_frame
				var knop: Node = h.scherm.find_child("speel", true, false)
				var goed_: bool = h.naam == "titel" and knop != null and knop.text == "verder" and h.scherm._waar() == nr
				knop.pressed.emit()
				for i in 6: await process_frame
				goed_ = goed_ and h.regie != null and is_instance_valid(h.regie) and h.regie.van() == d and int(staat.gegevens["deel"]) == d
				print("HERVAT deel %d (stap %s%s) -> %s" % [d, stap, ", blad " + blad if blad != "" else "", "verder bij deel %d" % h.regie.van() if goed_ else "MIS"])
				if not goed_: mis += 1
				gedaan = {}
				zover = ["", Time.get_ticks_msec()]
				continue
		_speel(h, r)
		if staat.is_uit(nr) and h.naam == "titel" or nr == 0 and staat.gegevens["kranten"].size() > 2: break
	var goed: bool = staat.is_uit(nr) or nr == 0 and staat.gegevens["kranten"].size() > 0
	print("STAPPEN ", h.regie.stappen if h.regie != null and is_instance_valid(h.regie) else "")
	for k: Dictionary in staat.gegevens["kranten"]: print("KRANT ", k["kop"], " | ", k["tekst"], " | ", k["foto"], " | ", k["naam"], " -> ", k["uitslag"]["tafereel"], " ", k["uitslag"]["verkocht"])
	if not goed and h.blad() != null: print("BLAD OPEN ", h.blad().name)
	print("UIT in %d ms" % (Time.get_ticks_msec() - begin) if goed else "VAST bij %s" % [h.regie.stand() if h.regie != null and is_instance_valid(h.regie) else h.naam])
	if hervat: print("DELEN ", gestopt_bij.keys())
	if hervat and (mis > 0 or gestopt_bij.keys().size() < 3): goed = false
	if hervat and not goed: print("VAST: ophouden en terugkomen ging mis")
	quit(0 if goed else 1)

func _speel(h: Node, r: Node) -> void:
	if h.blad() != null:
		if h.blad().has_method("_leg_weg"): h.blad()._leg_weg()
		return
	var w: Dictionary = r._wacht
	if r.op_bureau(): return _bureau(r.tafel)
	match str(w["soort"]):
		"tik":
			if hoe == "eerlijk" and r._keuzes.size() > 1 and r._vrij.has(r._keuzes[-1]): r._doe_vrij(r._keuzes[-1])      # dit kind kiest het andere: het blauwe pakje, de pers in plaats van de map
			elif r._vrij.has(w["wat"]): r._doe_vrij(w["wat"])
			else: r._op_tik(w["wat"])
		"kijk":
			for id: String in r._vrij: if not r._bezocht.has(id) and r._spreekt == "": return r._doe_vrij(id)
			r._op_paneel("verder")
		"draad": if h.scherm.has_method("proef"): h.scherm.proef()

## Het kind aan het bureau: mappen open, foto om, knippen waar het mag, plakken, en aan de hendel.
func _bureau(k: Node) -> void:
	if k._bezig: return
	var d: Array = k.dicht.keys()
	if not d.is_empty(): return k.toon(d[0])
	var v: Node = k._vel()
	if v != null and v.voorkant():
		k._sla_om(v)
		return
	if k.knippen:
		for q: Array in WOORDEN.get(hoe, []):
			var sleutel := "%d:%s" % [k.get_instance_id(), str(q)]
			if gedaan.has(sleutel) or not k.vellen.has(q[0]): continue
			k.toon(q[0])
			v = k._vel()
			for p in v.aantal():
				v.pagina = p
				for i in v.woorden.size(): if _stad.kaal(v.woorden[i]["t"]) == q[1] and v.zichtbaar(i) and v.woorden[i]["weg"] == null:
					gedaan[sleutel] = true
					v.kies(i, i)
					k._knip_af(v)
					return
			gedaan[sleutel] = true
			print("GEEN WOORD ", q)
			return
		for s: Node in k.hand.duplicate(): if (hoe != "leeg" or s.foto != "") and not gedaan.has(s.name):
			gedaan[s.name] = true
			k._uit = "hand"
			k._pak(s, "hand", Vector2(100, 600))
			k._sleep = null
			k._tik_strook(s)
			return
	var id := "druk%d" % k.get_instance_id()
	if k.drukken and int(gedaan.get(id, 0)) < 3:                  # een lege krant vraagt het een keer na
		gedaan[id] = int(gedaan.get(id, 0)) + 1
		if hoe == "eng": k._laat_vallen(_teken(k, "!"), "kop", Vector2(9999, 9999))
		k._druk_af()

func _teken(k: Node, t: String) -> Node:
	var s: Node = load("res://ui/strook.gd").teken_(t)
	k._strepen.add_child(s)
	return s
