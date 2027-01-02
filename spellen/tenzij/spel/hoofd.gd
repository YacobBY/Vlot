# SPDX-License-Identifier: GPL-3.0-or-later
class_name Hoofd
extends Control
## De hoofdscene: toont een scherm (schermen/<naam>/<naam>.gd), wisselt met een korte overgang, en legt er bladen overheen.  (Naar hoofd.gd van Baab, veel kleiner.)
##   await Hoofd.nu.ga("wereld", {"plek": "plas"})        ander scherm
##   var u: Dictionary = await Hoofd.nu.vraag("ouder")    een blad eroverheen, tot het klaar is
##   Hoofd.nu.speel(1)   Hoofd.is_er(2)                   een hoofdstukje spelen; is het er al?

signal gewisseld(naam: String)
signal randen_veranderd()

const OVERGANG := 0.16
const LAATSTE := 15                     ## zoveel hoofdstukjes zijn er: 1 tot en met 5 is verhaal 1, 6 tot en met 10 verhaal 2, 11 tot en met 15 verhaal 3
const STRAAT := 90                      ## het vrije stuk straat: geen hoofdstukje, wel te spelen zoals een hoofdstukje

static var nu: Hoofd
static var randen: Array[float] = [0.0, 0.0, 0.0, 0.0]      ## links, boven, rechts, onder: cameragat en veegbalk, in eenheden
static var weet := false                ## voor de proefspeler, ?weet=1: de stand zegt ook wat er bij een regel zou werken
static var vlug := false                ## de stemmen overslaan, met beweging: voor de proefspeler, ?vlug=1
static var rust := false                ## zonder overgangen en wachttijden: voor proeven en voor ?rust=1

var scherm: Scherm
var naam := ""
var regie: Node                         ## de Regie die het hoofdstukje speelt; null = er loopt geen verhaal

var _onder := Control.new()
var _boven := Control.new()
var _doek := ColorRect.new()
var _wisselt := false

func _ready() -> void:
	nu = self
	_zet_breed(Brug.breed())
	theme = Stijl.thema()
	_doek.color = Color("2b4a63")
	_doek.visible = false
	var lagen := {_onder: 0, _boven: 5, _doek: 10}          # bladen en doek in een eigen laag: de dingen in de wereld hebben een hoge z_index
	for c: Control in lagen:
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.theme = theme
		if lagen[c] == 0: add_child(c)
		else:
			var l := CanvasLayer.new()
			l.layer = lagen[c]
			add_child(l)
			l.add_child(c)
		c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Brug.stand_van = stand
	Brug.bericht.connect(_op_bericht)
	rust = rust or Brug.uit_adres("rust") == "1"
	vlug = Brug.uit_adres("vlug") == "1"
	weet = Brug.uit_adres("weet") == "1"
	await ga("titel")
	print("[proef] spel staat ms=%d" % Time.get_ticks_msec())
	Brug.stuur("staat")

func _exit_tree() -> void:
	if nu == self:
		nu = null
		Brug.stand_van = Callable()

static func hoofdstuk(nr: int) -> String: return "res://verhaal/hoofdstuk%d.gd" % nr if nr != STRAAT else "res://verhaal/straat.gd"
static var vanaf := 0                   ## voor proeven en foto's: begin een hoofdstukje bij dit deel (in de browser ?vanaf=2)
static func begin_bij() -> int: return maxi(maxi(vanaf, int(Brug.uit_adres("vanaf"))), int(Staat.gegevens["deel"]))      # of waar het kind de vorige keer was (speel(nr, true))
static func is_er(nr: int) -> bool: return ResourceLoader.exists(hoofdstuk(nr))

func _zet_breed(b: int) -> void:
	if b >= 300: get_window().content_scale_size = Vector2i(b, 640)

func ga(naam_: String, gegevens := {}) -> Scherm:
	while _wisselt: await get_tree().process_frame
	_wisselt = true
	Geluid.zwijg()
	if scherm != null: await _doek_naar(1.0)
	if scherm != null:
		scherm.get_parent().remove_child(scherm)
		scherm.queue_free()
	naam = naam_
	scherm = _maak(naam_)
	_onder.add_child(scherm)
	scherm.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scherm.begin(gegevens)
	Brug.stuur("scherm", {"naam": naam_})
	gewisseld.emit(naam_)
	_wisselt = false
	_doek_naar(0.0)
	return scherm

static func _maak(naam_: String) -> Scherm:
	var s: Scherm
	if ResourceLoader.exists("res://schermen/%s/%s.tscn" % [naam_, naam_]): s = load("res://schermen/%s/%s.tscn" % [naam_, naam_]).instantiate()
	else: s = (load("res://schermen/%s/%s.gd" % [naam_, naam_]) as GDScript).new()
	s.name = naam_
	return s

func _doek_naar(a: float) -> void:
	if rust:
		_doek.visible = false
		return
	_doek.visible = true
	var t := create_tween()
	_doek.color.a = 1.0 - a
	t.tween_property(_doek, "color:a", a, OVERGANG)
	await t.finished
	_doek.visible = a > 0.0

## Een blad over het scherm heen, tot het klaar is.
func vraag(naam_: String, gegevens := {}) -> Dictionary:
	var b := _maak(naam_)
	_boven.add_child(b)
	b.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	b.begin(gegevens)
	var uit: Dictionary = await b.klaar
	b.queue_free()
	return uit

func blad() -> Scherm:
	return _boven.get_child(_boven.get_child_count() - 1) as Scherm if _boven.get_child_count() > 0 else null

## `hervat` = de knop Verder: was het kind al in dit hoofdstukje, dan begint het bij het deel waar het was. Anders vooraan.
func speel(nr: int, hervat := false) -> void:
	stop_verhaal()
	if nr != STRAAT:                                                 # de straat is een uitstapje: daarna ga je verder in het verhaal waar je was
		if not hervat or int(Staat.gegevens["hoofdstuk"]) != nr: Staat.gegevens["deel"] = 0
		Staat.gegevens["hoofdstuk"] = nr
	Staat.bewaar()
	var r: Node = load("res://kern/regie.gd").new()
	regie = r
	add_child(r)
	await r.speel(nr)

func stop_verhaal() -> void:
	if regie != null and is_instance_valid(regie): regie.stop()
	regie = null

func naar_titel() -> void:
	stop_verhaal()
	await ga("titel")

func _op_bericht(soort: String, b: Dictionary) -> void:
	match soort:
		"terug":                                         # de terugknop van de telefoon
			if blad() != null: blad().terug()
			elif naam != "titel": naar_titel()
		"randen":
			var schaal := _onder.size.x / maxf(1.0, float(b.get("breed", _onder.size.x)))
			randen = [float(b.get("links", 0)) * schaal, float(b.get("boven", 0)) * schaal, float(b.get("rechts", 0)) * schaal, float(b.get("onder", 0)) * schaal]
			randen_veranderd.emit()

## Wat er nu te zien en te tikken is, voor de proefspeler. Rechthoeken in pixels van het canvas.
func stand() -> Dictionary:
	var uit := {"scherm": naam, "wisselt": _wisselt, "knoppen": {}}
	var top: Scherm = blad() if blad() != null else scherm
	if top == null: return uit
	uit.merge(top.stand())
	var vlakken := top.vlakken()
	if regie != null and is_instance_valid(regie) and blad() == null:
		uit["regie"] = regie.stand()
		vlakken.merge(regie.vlakken())
	for k: Node in get_tree().get_nodes_in_group("tikbaar") + top.find_children("*", "BaseButton", true, false):
		if k is Control and k.is_visible_in_tree(): vlakken[str(k.name)] = k.get_global_rect()
	var t := get_viewport().get_screen_transform()
	for id: String in vlakken:
		var v: Rect2 = t * (vlakken[id] as Rect2)
		uit["knoppen"][id] = [v.position.x, v.position.y, v.size.x, v.size.y]
	return uit
