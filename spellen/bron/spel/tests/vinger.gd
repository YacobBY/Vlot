# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Het bureau met echte vingerbewegingen en op echt tempo: vegen, een punt, slepen, te veel, aanhalingstekens, losmaken, terug in het gat, en de hendel.
##   godot --headless --path spel --script res://tests/vinger.gd
var _h: Node
var k: Node
var mis := 0
func _initialize() -> void:
	root.size = Vector2i(360, 640)
	await process_frame
	root.get_node("Staat").pad = "user://proef_vinger.json"
	root.get_node("Staat").begin_opnieuw()
	_h = load("res://hoofd.tscn").instantiate()
	root.add_child(_h)
	current_scene = _h
	await wacht(0.2)
	k = await _h.ga("krant", {"dag": "donderdag", "stukken": ["foto", "hotel", "stadhuis", "krat"], "dicht": ["hotel"], "foto": "bult", "nu": "foto"})
	await wacht(0.3)
	await tik(k._blad.get_center() - Vector2(0, 60))
	klopt("foto omgedraaid", k._vel().pagina == 1)
	var v: Node = k._vel()
	await veeg(woord("iets"), woord("iets", 1))
	klopt("drie woorden geknipt", k.hand[-1].woorden.size() >= 2)
	await tik(k._blad.position + k.hand[-1].doel * 0.0 + woord_plek(v, k.hand[-1].woorden[0]["nr"]))
	klopt("terug in het gat", k.hand.size() == 1)
	for w: String in ["beest", "in", "gracht"]: await tik(woord(w))
	klopt("drie losse woorden", k.hand.size() == 4 and k.hand[1].tekst() == "beest")
	var i := -1                                                  # op een kleine telefoon staat deze zin op het tweede blad: eerst omslaan
	for n in v.woorden.size(): if v.woorden[n]["t"] == "niet.": i = n
	while not v.zichtbaar(i): await tik(k._blad.position + v.hoek_vlak().get_center())
	var r: Rect2 = v.woorden[i]["r"]
	await tik(k._blad.position + Vector2(r.end.x - 1.0, r.end.y - 5.0))
	klopt("een punt geeft de hele zin", k.hand[-1].zin and k.hand[-1].tekst() == "Scherp is hij niet.")
	await tik(k._mappen["krant"].get_center())
	await wacht(0.4)
	await sleep(hand("beest"), vak("kop"))
	klopt("gesleept naar de kop", k.kop.size() == 1)
	for w: String in ["in", "gracht"]: await tik(hand(w))
	klopt("kop staat er", k.uitslag["kop"] == "Beest in gracht")
	await sleep(k._lood["„”"].get_center(), k._blad.position + k.kop[0].doel + Vector2(0, 30))
	klopt("aanhalingstekens", k.uitslag["kop"] == "„Beest” in gracht" and k.uitslag["tafereel"] == "beledigd")
	await tik(k._lood["?"].get_center())
	klopt("vraagteken", str(k.uitslag["kop"]).ends_with("?"))
	klopt("en het staat achteraan, op dezelfde regel als het laatste woord", k.kop[-1].teken == "?" and absf(k.kop[-1].doel.y - k.kop[-2].doel.y) < 8.0)
	await sleep(hand("Scherp is hij niet."), vak("tekst"))
	await wacht(0.8)
	klopt("een zin in de regels", k.tekst.size() == 1 and k.woorden_in_kop() == 3)
	await sleep(hand(""), vak("kader"))
	klopt("foto in het kader", k.kader != null)
	await tik(k._blad.position + k.kop[0].midden())
	klopt("een tik haalt niets weg", k.woorden_in_kop() == 3 and k.kop[0].aangehaald)
	await tik(k._kruis_plek())
	klopt("het kruisje wel", k.woorden_in_kop() == 2 and not k.hand[-1].aangehaald)
	await sleep(k.hand[-1].midden(), k._mappen["foto"].get_center(), 0.6)
	var uit := [{}]
	k.gebeurd.connect(func(w: String, q: Variant) -> void: if w == "gedrukt": uit[0] = q)
	await sleep(k._hendel.get_center() - Vector2(0, 20), k._hendel.get_center() + Vector2(0, 44))
	await wacht(4.0)
	klopt("gedrukt", not uit[0].is_empty() and uit[0]["foto"] == "bult")
	print("VINGER GOED" if mis == 0 else "VINGER MIS %d" % mis)
	quit(0 if mis == 0 else 1)

func klopt(wat: String, goed: bool) -> void:
	if not goed: mis += 1
	print("goed  " if goed else "MIS   ", wat, "" if goed else "   kop=%s hand=%s" % [k.uitslag.get("kop"), k.hand.map(func(s: Node) -> String: return s.tekst())])
func nr_van(w: String, keer := 0) -> int:
	var v: Node = k._vel()
	for i in v.woorden.size(): if load("res://kern/stad.gd").kaal(v.woorden[i]["t"]) == w and v.zichtbaar(i) and v.woorden[i]["weg"] == null:
		if keer == 0: return i
		keer -= 1
	return 0
func woord_plek(v: Node, i: int) -> Vector2: return v.woorden[i]["r"].get_center()
func woord(w: String, keer := 0) -> Vector2: return k._blad.position + woord_plek(k._vel(), nr_van(w, keer))
func hand(t: String) -> Vector2:
	for s: Node in k.hand: if (t == "" and s.foto != "") or (t != "" and s.tekst() == t): return s.midden()
	return Vector2.ZERO
func vak(n: String) -> Vector2: return k._blad.position + load("res://ui/voorpagina.gd").vakken(k._blad.size)[n].get_center() + Vector2(0, 24)
func wacht(s: float) -> void:
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < s * 1000.0: await process_frame
func _e(p: Vector2, neer: Variant) -> void:
	var e: InputEvent
	if neer == null:
		e = InputEventScreenDrag.new()
		e.position = p
	else:
		e = InputEventScreenTouch.new()
		e.position = p
		e.pressed = neer
	k._gui_input(e)
func tik(p: Vector2) -> void:
	_e(p, true)
	await process_frame
	_e(p, false)
	await wacht(0.45)
func sleep(a: Vector2, b: Vector2, rust_ := 0.0) -> void:
	_e(a, true)
	for i in 8:
		_e(a.lerp(b, (i + 1) / 8.0), null)
		await process_frame
	if rust_ > 0.0: await wacht(rust_)
	_e(b, false)
	await wacht(0.45)
func veeg(a: Vector2, b: Vector2) -> void: await sleep(a, b)
