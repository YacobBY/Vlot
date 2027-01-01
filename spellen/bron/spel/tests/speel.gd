# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt een hoofdstuk van begin tot eind, zonder beeld en zonder wachten, met een nagedaan kind dat knipt, plakt en drukt.
##   godot --headless --path spel --script res://tests/speel.gd -- 1 eng [echt]      hoofdstuk 1; eng = "Monster in gracht!"-achtig, eerlijk = bult, leeg = drukt een lege krant, stil = doet zo weinig mogelijk
## Eindigt met UIT en code 0, of met VAST en code 1.
var nr := 1
var hoe := "eng"
const WOORDEN := {"eng": [["foto", "monster"], ["foto", "in"], ["foto", "gracht"]], "eerlijk": [["hotel", "bult"], ["hotel", "in"], ["hotel", "water"]], "leeg": [], "stil": [["foto", "beest"]]}
var gedaan := {}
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
		_speel(h, r)
		if staat.is_uit(nr) and h.naam == "titel" or nr == 0 and staat.gegevens["kranten"].size() > 2: break
	var goed: bool = staat.is_uit(nr) or nr == 0 and staat.gegevens["kranten"].size() > 0
	print("STAPPEN ", h.regie.stappen if h.regie != null and is_instance_valid(h.regie) else "")
	for k: Dictionary in staat.gegevens["kranten"]: print("KRANT ", k["kop"], " | ", k["tekst"], " | ", k["foto"], " | ", k["naam"], " -> ", k["uitslag"]["tafereel"], " ", k["uitslag"]["verkocht"])
	if not goed and h.blad() != null: print("BLAD OPEN ", h.blad().name)
	print("UIT in %d ms" % (Time.get_ticks_msec() - begin) if goed else "VAST bij %s" % [h.regie.stand() if h.regie != null and is_instance_valid(h.regie) else h.naam])
	quit(0 if goed else 1)

func _speel(h: Node, r: Node) -> void:
	if h.blad() != null:
		if h.blad().has_method("_leg_weg"): h.blad()._leg_weg()
		return
	var w: Dictionary = r._wacht
	if r.op_bureau(): return _bureau(r.tafel)
	match str(w["soort"]):
		"tik":
			if r._vrij.has(w["wat"]): r._doe_vrij(w["wat"])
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
