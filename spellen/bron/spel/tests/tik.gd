# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Echte tikken door het hele venster heen, zoals een vinger ze geeft: komt een tik op de foto, op een dier en op het bord ook echt aan?      gereedschap/spel/tik.sh   (op een onzichtbaar scherm: zonder scherm is het venster maar 64 pixels, en dan klopt er geen maat)
var _h: Node
var mis := 0
func _initialize() -> void:
	for i in 3:
		root.size = Vector2i(360, 640)
		await process_frame
	root.content_scale_size = Vector2i(360, 640)
	root.get_node("Staat").pad = "user://proef_tik.json"
	root.get_node("Staat").begin_opnieuw()
	_h = load("res://hoofd.tscn").instantiate()
	root.add_child(_h)
	current_scene = _h
	await wacht(0.3)
	load("res://hoofd.gd").set("vlug", true)
	await tik(_knop("speel"))
	await tot(func() -> bool: return _h.regie != null and _h.regie._wacht["wat"] == "foto", 30.0)
	klopt("het verhaal wacht op de foto", _h.regie != null and _h.regie._wacht["wat"] == "foto")
	if mis > 0: return quit(1)
	await tik(_h.regie.vlakken()["doel"].get_center())
	await tot(func() -> bool: return _h.naam == "krant", 6.0)
	klopt("een tik op de foto opent het bureau", _h.naam == "krant")
	_h.stop_verhaal()
	await wacht(0.3)
	var r: Node = load("res://kern/regie.gd").new()
	_h.regie = r
	_h.add_child(r)
	var u: Dictionary = load("res://kern/stad.gd").lees_tekst("Beest in gracht?")
	r.ochtend({"dag": "donderdag", "kop": u["kop"], "tekst": [], "foto": "", "naam": "", "uitslag": u}, "verder")
	await tot(func() -> bool: return r._wacht["soort"] == "kijk", 12.0)
	await wacht(0.3)
	print("maat ", _h.size, "  geit ", r.vlakken()["kijk:geit"], "  daar ligt ", r.wereld._wat(r.vlakken()["kijk:geit"].get_center()))
	await tik(r.vlakken()["kijk:geit"].get_center())
	await wacht(1.2)
	klopt("een tik op de geit telt", r._bezocht.has("geit"))
	await tik(r.vlakken()["kijk:vandaag"].get_center())
	await wacht(0.6)
	klopt("een tik op het bord opent het bericht", _h.blad() != null)
	if _h.blad() != null: await tik(_h.blad()._weg.get_global_rect().get_center())
	await wacht(0.6)
	klopt("leg weg", _h.blad() == null)
	await tot(func() -> bool: return r.paneel._verder.visible, 30.0)
	klopt("de knop verder komt", r.paneel._verder.visible)
	await tik(r.paneel._verder.get_global_rect().get_center())
	await wacht(0.5)
	klopt("en hij doet het", r._wacht["soort"] != "kijk")
	print("TIK GOED" if mis == 0 else "TIK MIS %d" % mis)
	quit(0 if mis == 0 else 1)

func _knop(naam: String) -> Vector2: return (_h.scherm.find_child(naam, true, false) as Control).get_global_rect().get_center()
func klopt(wat: String, goed: bool) -> void:
	if not goed: mis += 1
	print("goed  " if goed else "MIS   ", wat)
func wacht(s: float) -> void: await tot(func() -> bool: return false, s)
func tot(f: Callable, s: float) -> void:
	var t := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t < s * 1000.0 and not f.call(): await process_frame
func tik(p: Vector2) -> void:
	for neer: bool in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = neer
		e.position = root.get_screen_transform() * p
		e.global_position = e.position
		root.push_input(e)
		await process_frame
		await process_frame
