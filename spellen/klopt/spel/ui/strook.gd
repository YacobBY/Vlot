# SPDX-License-Identifier: GPL-3.0-or-later
class_name Strook
extends Control
## Een zin als strook papier: uit een verklaring geknipt, met rafels links en rechts. In de lijst is hij klein; in de hand is hij groot en kleuren de woorden mee als het oor ze hoort.
##   Strook.maak("Ik heb het doorgebeten.", 6, 320.0)      .in_de_hand(breed)      await .scheur()      await .veert()
const PX := PixelVak.PX
var tekst := ""
var nr := 0
var breed := 300.0
var groot := false
var kapot := false                       ## een leugen die al gescheurd is: er loopt een rafelrand doorheen
var dof := false:
	set(w):
		dof = w
		modulate.a = 0.45 if w else 1.0
var voor := "%d."
var filter := Control.MOUSE_FILTER_STOP  ## in een lijst PASS: dan kan het kind de lijst schuiven met zijn vinger op een strook
var maat_ := 0                           ## lettergrootte in de rij; 0 = kies zelf
var zin: LeesZin
var _nummer := Label.new()
var _zaad := 0

static func maak(tekst_: String, nr_: int, breed_: float, voor_ := "%d.") -> Strook:
	var s := Strook.new()
	s.tekst = tekst_
	s.nr = nr_
	s.breed = breed_
	s.voor = voor_
	s._zaad = hash(tekst_)
	s._bouw()
	return s

func letter() -> int:
	if not groot and maat_ > 0: return maat_
	return (22 if groot else 17) + (2 if bool(Staat.instelling("grote_letters", false)) else 0) + (2 if breed > 400.0 else 0)

func _bouw() -> void:
	for k in get_children(): remove_child(k); k.queue_free()
	mouse_filter = filter
	var m := letter()
	var in_ := 0.0
	_nummer = Label.new()
	if nr > 0:
		_nummer.text = voor % nr
		_nummer.add_theme_font_size_override("font_size", m)
		_nummer.add_theme_color_override("font_color", Color("b08a5c"))
		_nummer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		in_ = ceilf(Stijl.LEES.get_string_size(_nummer.text, HORIZONTAL_ALIGNMENT_LEFT, -1, m).x) + 7.0
		_nummer.position = Vector2(12, 5)
		add_child(_nummer)
	zin = LeesZin.maak(tekst, m)
	zin.add_theme_color_override("font_color", Color("3d3245"))
	var br := breed - 24.0 - in_
	zin.custom_minimum_size.x = br
	zin.position = Vector2(12.0 + in_, 5)
	zin.size = Vector2(br, 0)
	add_child(zin)
	custom_minimum_size = Vector2(breed, LeesZin.hoogte(tekst, m, br) + 12.0)      # eerst dit: kleiner dan dit kan hij niet
	size = custom_minimum_size
	pivot_offset = size * 0.5
	queue_redraw()

func zet_maat(m: int) -> void:
	maat_ = m
	_bouw()

func in_de_hand(breed_: float) -> void:
	groot = true
	breed = breed_
	_bouw()

func _toeval(i: int) -> float: return absf(fposmod(sin(float(i * 127 + _zaad % 977)) * 43758.5, 1.0))

func _draw() -> void:
	var n := maxi(2, int(size.y / PX))
	for laag in 2:                                            # eerst de schaduw, dan het papier
		for i in n:
			var l := floorf(_toeval(i / 3) * 3.0 + _toeval(i)) * PX
			var r := floorf(_toeval(i / 4 + 50) * 3.0 + _toeval(i + 90)) * PX
			if laag == 0:
				draw_rect(Rect2(l + 2.0, i * PX + 4.0, size.x - l - r, PX + 0.4), Color(0.08, 0.06, 0.14, 0.34))
				continue
			draw_rect(Rect2(l, i * PX, size.x - l - r, PX + 0.4), Color("9a7650") if i > 0 and i < n - 1 else Color("7d5c3e"))
			if i > 0 and i < n - 1: draw_rect(Rect2(l + PX, i * PX, size.x - l - r - 2.0 * PX, PX + 0.4), Color("fffaf0") if i == 1 else Color("fff3d4") if groot else Color("fbeccb"))
	if kapot:                                                 # een lichte scheur: de letters moet je kunnen blijven lezen
		for i in n:
			var x := size.x * 0.62 + (floorf(_toeval(i / 2 + 200) * 7.0) - 3.0) * PX
			draw_rect(Rect2(x, i * PX, PX * 2.0, PX + 0.4), Color("d3ad78"))
			draw_rect(Rect2(x - PX, i * PX, PX, PX + 0.4), Color("fffdf6"))
			draw_rect(Rect2(x + PX * 2.0, i * PX, PX, PX + 0.4), Color("fffdf6"))

## Hij scheurt doormidden: twee helften die wegvallen.
func scheur() -> void:
	Geluid.speel("scheurtje")
	if Hoofd.rust or not is_inside_tree():
		hide()
		return
	var knip := size.x * 0.56
	var ouder: Control = get_parent()
	var helften: Array[Control] = []
	for i in 2:
		var k := Control.new()
		k.clip_contents = true
		k.mouse_filter = Control.MOUSE_FILTER_IGNORE
		k.position = position + Vector2(0.0 if i == 0 else knip, 0)
		k.size = Vector2(knip if i == 0 else size.x - knip, size.y + 6.0)
		var s := Strook.new()
		s.tekst = tekst; s.nr = nr; s.breed = breed; s.groot = groot; s.voor = voor; s._zaad = _zaad
		s._bouw()
		s.mouse_filter = Control.MOUSE_FILTER_IGNORE
		s.zin.kleur_alles()
		s.position = Vector2(0.0 if i == 0 else -knip, 0)
		k.add_child(s)
		k.pivot_offset = Vector2(knip if i == 0 else 0.0, size.y)
		ouder.add_child(k)
		helften.append(k)
	modulate.a = 0.0
	var t := create_tween().set_parallel()
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		t.tween_property(helften[i], "position", helften[i].position + Vector2(kant * 16.0, -6.0), 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(helften[i], "rotation", kant * 0.10, 0.22)
	t.chain().tween_interval(0.18)
	for i in 2:
		var kant := -1.0 if i == 0 else 1.0
		(t.chain() if i == 0 else t).tween_property(helften[i], "position", helften[i].position + Vector2(kant * 90.0, 420.0), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(helften[i], "rotation", kant * 0.7, 0.55)
	await t.finished
	for k in helften: k.queue_free()

## Hij scheurt niet: het papier rekt uit als kauwgom, en veert terug.
func veert() -> void:
	Geluid.speel("rekt")
	if Hoofd.rust or not is_inside_tree(): return
	var t := create_tween()
	t.tween_property(self, "scale", Vector2(0.94, 1.28), 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "scale", Vector2(1.05, 0.86), 0.09)
	t.tween_property(self, "scale", Vector2(0.98, 1.07), 0.09)
	t.tween_property(self, "scale", Vector2.ONE, 0.1)
	await t.finished
