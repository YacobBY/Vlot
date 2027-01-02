# SPDX-License-Identifier: GPL-3.0-or-later
extends Scherm
## "Voor grote mensen": wat het spel is, voorlezen (voor wie de stemmen niet hoort), het achtergrondgeluid, en opnieuw beginnen. Het enige scherm met letters.
func begin(_g: Dictionary) -> void:
	var fond := ColorRect.new()
	fond.color = Color(Stijl.INKT, 0.55)
	fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fond)
	var v := veilig()
	var vel := PanelContainer.new()
	var boven := 58.0 if OS.has_feature("web") else 14.0      # in de browser zit rechtsboven de knop voor het hele scherm: die lag over de hoek van het blad
	vel.position = v.position + Vector2(14, boven)
	vel.size = v.size - Vector2(28, boven + 14.0)
	add_child(vel)
	var rol := ScrollContainer.new()
	rol.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	vel.add_child(rol)
	var k := VBoxContainer.new()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.add_theme_constant_override("separation", 10)
	rol.add_child(k)
	_tekst(k, "Voor grote mensen", 24)
	_tekst(k, "Hup is voor groep 2: kinderen van 5 en 6 jaar. Er wordt niets gelezen en er staat nergens een letter. Je kind schuift losse klanken naar elkaar toe tot het een woord is: s - oe - p, soep. Dat plakken is precies wat het straks nodig heeft om te leren lezen.")
	_tekst(k, "Hoe dichter de bollen bij elkaar hangen, hoe vlugger het woord klinkt. De volgorde telt: achterstevoren is soep een poes. Fout bestaat niet, en er loopt geen klok.")
	_tekst(k, "De dieren praten met stemmen uit de computer. Versta je ze niet goed, of staat het geluid uit? Zet \"Ik lees voor\" aan: dan staat klein onderaan wie er praat en wat hij zegt, en alles wacht wat langer op jou.")
	_knop(k, "voorlezen", "", func(b: Button) -> void:
		Staat.stel_in("voorlezen", not Staat.instelling("voorlezen", false))
		_voorlezen(b))
	_voorlezen(k.get_node("voorlezen"))
	_knop(k, "achtergrond", "", func(b: Button) -> void:
		Staat.stel_in("achtergrond", not Staat.instelling("achtergrond", true))
		_achtergrond(b))
	_achtergrond(k.get_node("achtergrond"))
	var opnieuw := [false]
	_knop(k, "opnieuw", "Begin opnieuw", func(b: Button) -> void:
		if not opnieuw[0]:
			opnieuw[0] = true
			b.text = "Alles vergeten? Tik nog eens"
			return
		Staat.begin_opnieuw()
		klaar.emit({})
		Hoofd.nu.ga("titel"))
	_tekst(k, "Wat het spel onthoudt staat alleen op dit toestel. De stemmen en de losse klanken komen uit de computer: Humaneness Voice van LAION (CC BY 4.0), door ons gekozen en geknipt. Gemaakt met Godot, met stukken van Los, Leesspel en Baab. Licentie: GPL-3.0-or-later.", 14)
	_knop(k, "dicht", "Terug", func(_b: Button) -> void: klaar.emit({}))

func _voorlezen(b: Button) -> void: b.text = "Ik lees voor: " + ("aan" if Staat.instelling("voorlezen", false) else "uit")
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
