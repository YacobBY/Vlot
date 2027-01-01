# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het menuutje van de spelletjes: een wegwijzer met vier borden. Een spelletje staat in spelletjes/<naam>/<naam>.tscn en draait in dit scherm; zijn pijl terug komt weer hier uit.
##   Hoofd.nu.ga("spelletjes")      Hoofd.nu.ga("spelletjes", {"spel": "mits"})      meteen dat spelletje
const Wijzer := preload("res://spelletjes/gedeeld/wegwijzer.gd")
const SPELLEN := [["mits", "Het losse woordje"], ["sluizenvaart", "De sluizenvaart"], ["raaf", "Raaf dicht"], ["dubbelzin", "Dubbelzin"]]
var spel: Scherm
var _wijzer: Control

## Vangt de terugknop van de telefoon als er een spelletje open is: dan ga je naar de wegwijzer, en niet meteen naar het begin. Voor de proefspeler geeft hij door wat er te zien is.
class Vanger extends Scherm:
	var menu: Control
	func _init() -> void: mouse_filter = Control.MOUSE_FILTER_IGNORE
	func terug() -> bool: return menu.spel.terug() if menu.spel != null else false
	func stand() -> Dictionary: return menu.stand()
	func vlakken() -> Dictionary: return menu.vlakken()
var _vanger: Vanger

func begin(g: Dictionary) -> void:
	_haal_geluid()
	_wijzer = Wijzer.new()
	_wijzer.name = "wegwijzer"
	add_child(_wijzer)
	_wijzer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_wijzer.begin(SPELLEN)
	_wijzer.gekozen.connect(open)
	_wijzer.weg.connect(func() -> void: Hoofd.nu.naar_titel())
	if str(g.get("spel", "")) != "": open(g["spel"])

## Geluiden uit de kast die alleen de spelletjes gebruiken liggen in spelletjes/geluid/; daarna doen ze gewoon mee met de rest van Geluid.
func _haal_geluid() -> void:
	var l := Platen._json("res://spelletjes/geluid/lijst.json")
	for n: String in l:
		if Geluid._lijst["geluiden"].has(n): continue
		var keer := int(l[n][1])
		var namen := [n] if keer == 1 else range(1, keer + 1).map(func(i: int) -> String: return "%s_%d" % [n, i])
		if not namen.all(func(f: String) -> bool: return ResourceLoader.exists("res://spelletjes/geluid/%s.ogg" % f)): continue
		for f: String in namen: Geluid._kas[f] = load("res://spelletjes/geluid/%s.ogg" % f)
		Geluid._lijst["geluiden"][n] = l[n]

func open(naam: String, g := {}) -> void:
	if spel != null: return
	var pad := "res://spelletjes/%s/%s.tscn" % [naam, naam]
	if not ResourceLoader.exists(pad): return
	Geluid.sfeer("")
	spel = load(pad).instantiate()
	spel.name = naam
	add_child(spel)
	spel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	spel.begin(g)
	spel.weg.connect(dicht)
	_wijzer.hide()
	_wijzer.process_mode = Node.PROCESS_MODE_DISABLED
	if "_boven" in Hoofd.nu and _vanger == null:
		_vanger = Vanger.new()
		_vanger.menu = self
		Hoofd.nu._boven.add_child(_vanger)
	_overgang()

func dicht() -> void:
	if spel == null: return
	spel.queue_free()
	spel = null
	if _vanger != null: _vanger.queue_free()
	_vanger = null
	_wijzer.show()
	_wijzer.process_mode = Node.PROCESS_MODE_INHERIT
	_wijzer.terug_van_spel()
	_overgang()

func _exit_tree() -> void: if _vanger != null and is_instance_valid(_vanger): _vanger.queue_free()

func _overgang() -> void:
	if Hoofd.rust: return
	var d := ColorRect.new()
	d.color = Color("2b4a63")
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	d.z_index = 4090
	d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(d)
	var t := create_tween()
	t.tween_property(d, "color:a", 0.0, 0.25)
	t.tween_callback(d.queue_free)

func stand() -> Dictionary: return {"spel": "", "knoppen": {}} if spel == null else spel.stand()
func vlakken() -> Dictionary:
	if spel != null: return spel.vlakken().merged(_knoppen(spel))
	return _wijzer.vlakken()
func _knoppen(n: Node) -> Dictionary:
	var uit := {}
	for k: Node in n.find_children("*", "BaseButton", true, false): if k is Control and k.is_visible_in_tree(): uit[str(k.name)] = k.get_global_rect()
	return uit
