# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## "Voor grote mensen": wat het spel is, hoeveel gaten het kind vond, en opnieuw beginnen.
func begin(_g: Dictionary) -> void:
	var fond := ColorRect.new()
	fond.color = Color(Stijl.INKT, 0.55)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	var v := veilig()
	var vel := PanelContainer.new()
	vel.position = v.position + Vector2(14, 14)
	vel.size = v.size - Vector2(28, 28)
	add_child(vel)
	var rol := ScrollContainer.new()
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vel.add_child(rol)
	var k := VBoxContainer.new()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.add_theme_constant_override("separation", 10)
	rol.add_child(k)
	_tekst(k, "Voor grote mensen", 24)
	_tekst(k, "Tenzij is een leesspel voor groep 7 (AVI M7 en E7). In de stad Regelrecht geldt elke regel precies zoals hij er staat. Je kind leest dus heel nauwkeurig, en vindt dan iets waar niemand aan gedacht had.")
	_tekst(k, "Onder een woord met een stippellijn zit een omschrijving. Alles wat klopt met de letter werkt: er is geen lijst met goede antwoorden, en er is niets fout.")
	_tekst(k, "Het spel luistert niet en vraagt geen microfoon. Wat je kind doet en schrijft blijft op dit toestel.")
	_knop(k, "achtergrond", "", func(b: Button) -> void:
		Staat.stel_in("achtergrond", not Staat.instelling("achtergrond", true))
		_achtergrond(b))
	_achtergrond(k.get_node("achtergrond"))
	var n := 0
	for w: String in Regels.geleerd: n += Regels.geleerd[w].filter(func(q: Dictionary) -> bool: return not q.has("vol")).size()
	_tekst(k, "Gaten gevonden in de regels: %s." % ("nog geen" if n == 0 else str(n)))
	var opnieuw := [false]
	_knop(k, "opnieuw", "Begin opnieuw", func(b: Button) -> void:
		if not opnieuw[0]:
			opnieuw[0] = true
			b.text = "Alles vergeten? Tik nog eens"
			return
		Staat.begin_opnieuw()
		klaar.emit({})
		Hoofd.nu.ga("titel"))
	_tekst(k, "Een probeerversie, nog zonder stemmen. Gemaakt met Godot, met stukken van Los, Leesspel en Baab. Licentie: GPL-3.0-or-later.", 14)
	_knop(k, "dicht", "Terug", func(_b: Button) -> void: klaar.emit({}))

func _achtergrond(b: Button) -> void: b.text = "Achtergrondgeluid: " + ("aan" if Staat.instelling("achtergrond", true) else "uit")
func terug() -> bool:
	klaar.emit({})
	return true
func _tekst(k: Control, t: String, maat := 17) -> void:
	var l := Label.new()
	l.text = t
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", maat)
	k.add_child(l)
func _knop(k: Control, naam: String, t: String, f: Callable) -> void:
	var b := Button.new()
	b.name = naam
	b.text = t
	b.theme_type_variation = "Zacht"
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(func() -> void: f.call(b))
	k.add_child(b)
