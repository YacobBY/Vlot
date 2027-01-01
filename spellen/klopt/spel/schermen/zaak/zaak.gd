# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## Het scherm waar een zaak speelt: bovenaan de plek (ui/doek.gd), eronder wie er praat (ui/praat.gd), linksboven het dossier met alles wat het kind las.
## Wat er gebeurt regelt de regie (kern/regie.gd).

signal dossier()

const HOOG_MIN := 146.0
var doek := Doek.new()
var praat := Praat.new()
var bakje := Bakje.new()
var boven := Control.new()               ## vellen en stroken: over de plek heen, onder de knoppen
var vlak := Rect2()                      ## waar de plek staat
var _map := Button.new()
var _uit := Button.new()
var _fond := ColorRect.new()

func begin(g: Dictionary) -> void:
	_fond.color = Praat.NACHT
	_fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boven.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boven.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for c: Control in [_fond, doek, praat]: add_child(c)
	for q: Array in [[_map, "map"], [_uit, "terug"]]:
		q[0].name = q[1]
		q[0].theme_type_variation = "Rond"
		q[0].focus_mode = Control.FOCUS_NONE
		q[0].size = Vector2(48, 48)
		q[0].draw.connect(_teken_knop.bind(q[0], q[1]))
		add_child(q[0])
	add_child(bakje)
	add_child(boven)
	add_child(praat_laag)
	praat_laag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_map.pressed.connect(func() -> void: dossier.emit())
	_uit.pressed.connect(func() -> void: if not terug(): Hoofd.nu.naar_titel())
	resized.connect(_leg)
	Hoofd.nu.randen_veranderd.connect(_leg)
	Staat.plek = str(g.get("plek", "praatplein"))
	doek.echt.zet(Staat.plek, bool(g.get("avond", false)))
	_leg()

## De plek krijgt de grootste hele vergroting waarbij er onderaan genoeg over blijft om te praten; op een lange telefoon komt er lucht bij.
func _leg() -> void:
	var r := Hoofd.randen
	var vol := size.x / 270.0
	var keer := maxi(1, roundi(vol * get_viewport().get_screen_transform().get_scale().x)) if is_inside_tree() else 1
	var s := vol
	for n in range(keer, 0, -1):
		s = vol * n / keer
		if 360.0 * s <= size.y - r[3] - HOOG_MIN: break
	var over := size.y - r[3] - Praat.HOOG - 360.0 * s
	var meer := clampf(floorf(over / s), 0.0, Toneel.LUCHT)
	vlak = Rect2(0, 0, size.x, (360.0 + meer) * s)
	doek.leg(vlak, s, 360.0 + meer)
	praat.position = Vector2(0, vlak.end.y)
	praat.size = Vector2(size.x, size.y - vlak.end.y)
	praat.leg()
	if _onder != null and is_instance_valid(_onder):
		_onder.position = praat.position
		_onder.size = praat.size
	bakje.leg(vlak, s)
	_map.position = Vector2(8 + r[0], 8 + r[1])
	_uit.position = Vector2(size.x - 56 - r[2], 8 + r[1])

var praat_laag := Control.new()           ## hier hangt het praatvak als het over de stroken heen komt
var _weg := false
## Het praatvak schuift weg om plaats te maken voor de stroken, en komt er even overheen als iemand iets zegt.
func praat_weg() -> void:
	if _weg: return
	_weg = true
	await _schuif_praat(size.y + 10.0)
	praat.reparent(praat_laag)
func praat_kom() -> void:
	if not _weg: return
	_weg = false
	await _schuif_praat(vlak.end.y)
func praat_terug() -> void:
	_weg = false
	if praat.get_parent() != self:
		praat.reparent(self)
		move_child(praat, doek.get_index() + 1)
	await _schuif_praat(vlak.end.y)
func _schuif_praat(y: float) -> void:
	if Hoofd.rust or not is_inside_tree():
		praat.position.y = y
		return
	var t := create_tween()
	t.tween_property(praat, "position:y", y, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await t.finished

## Bij de film ligt er een blad over het hele scherm; dan komen het mapje en het kruisje erbovenop.
func knoppen_boven(ja: bool) -> void:
	for b: Button in [_map, _uit]: move_child(b, -1 if ja else bakje.get_index())

## Iets op de plek van het praatvak: het getypte blad onder de tekening. Het bakje en de knoppen blijven erboven.
var _onder: Control
func leg_onder(c: Control) -> void:
	if _onder != null and is_instance_valid(_onder): _onder.queue_free()
	_onder = c
	add_child(c)
	move_child(c, praat.get_index() + 1)
	_leg()

func zet_bakje() -> void: bakje.leg(vlak, doek.schaal)

func zet_knoppen(ja: bool) -> void: for b: Button in [_map, _uit]: b.visible = ja
func map_plek() -> Vector2: return _map.position + _map.size * 0.5

func _teken_knop(b: Button, wat: String) -> void:
	var c := b.size * 0.5 + Vector2(0, 2.0 if b.button_pressed else 0.0)
	if wat == "map":
		var q := Platen.plaat("klopt", "dossier")
		if q != null: b.draw_texture_rect(q.tex, Rect2(c - q.maat() * 0.62, q.maat() * 1.24), false)
		return
	for k: float in [-1.0, 1.0]: b.draw_line(c + Vector2(-8, -8 * k), c + Vector2(8, 8 * k), Stijl.RAND, 4.0)

## Liggen er stroken, een vel of het dossier, dan gaat eerst dat weg; pas daarna het hoofdstukje uit.
var terug_van := Callable()              ## f() -> bool: de regie zet dit
func terug() -> bool:
	for c in boven.get_children(): if c is Dossier:
		c.sluit()
		return true
	return terug_van.is_valid() and terug_van.call()
