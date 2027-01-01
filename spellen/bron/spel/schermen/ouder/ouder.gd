# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## "Voor grote mensen": wat het spel is, wat het onthoudt, en opnieuw beginnen.
func begin(_g: Dictionary) -> void:
	var fond := ColorRect.new()
	fond.color = Color(Stijl.INKT, 0.7)
	add_child(fond)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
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
	_tekst(k, "Bron is een leesspel voor groep 8 (11 en 12 jaar, AVI Plus). Je kind maakt de krant van een havenstad: het leest brieven, verklaringen en berichten, knipt er woorden uit en plakt een voorpagina. De volgende ochtend gedraagt de stad zich naar de kop.")
	_tekst(k, "Het spel rekent echt uit wat er staat: welke woorden, in welke volgorde, met welk leesteken. Er is geen goed of fout, geen klok en geen score. Wat een kop aanricht zie je, en daar kun je samen over praten.")
	_tekst(k, "Alles blijft op dit toestel: er gaat niets naar buiten, en er is geen microfoon bij nodig.")
	_knop(k, "achtergrond", "", func(b: Button) -> void:
		Staat.stel_in("achtergrond", not Staat.instelling("achtergrond", true))
		_achtergrond(b))
	_achtergrond(k.get_node("achtergrond"))
	var g: Dictionary = Staat.gegevens["gelezen"]
	var lang := g.keys().filter(func(w: String) -> bool: return w.length() > 5)
	_tekst(k, "Kranten gemaakt: %d. Stukken gelezen: %d.%s" % [Staat.gegevens["kranten"].size(), Staat.gegevens["stukken"].size(), (" Uitgeknipt, onder meer: " + ", ".join(PackedStringArray(lang.slice(-14))) + ".") if not lang.is_empty() else ""])
	var opnieuw := [false]
	_knop(k, "opnieuw", "Begin opnieuw", func(b: Button) -> void:
		if not opnieuw[0]:
			opnieuw[0] = true
			b.text = "Alle kranten weg? Tik nog eens"
			return
		Staat.begin_opnieuw()
		klaar.emit({})
		Hoofd.nu.ga("titel"))
	_tekst(k, "Een eerste versie (januari 2027), nog zonder stemmen. Vrije software: GPL-3.0. Gemaakt met Godot. Letters: Noto Serif en Andika (OFL), Nunito (OFL), FreeMono (GPL met letteruitzondering). Beeld en geluid zijn voor Vlot gemaakt.", 15)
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
	b.custom_minimum_size.y = 46
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.pressed.connect(func() -> void: f.call(b))
	k.add_child(b)
