# SPDX-License-Identifier: GPL-3.0-or-later
class_name Dossier
extends Control
## Het mapje: alles wat het kind gelezen heeft, om terug te lezen. Een rij kaartjes; een tik legt het vel open.
static func maak(ids: Array) -> Dossier:
	var d := Dossier.new()
	d._ids = ids
	return d
var _ids: Array = []
func _ready() -> void:
	name = "dossier"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	gui_input.connect(func(e: InputEvent) -> void: if Scherm.is_tik(e): _dicht())
	Geluid.speel("blad")
	var k := VBoxContainer.new()
	k.add_theme_constant_override("separation", 8)
	k.position = Vector2(16, 66 + Hoofd.randen[1])
	k.size.x = minf(size.x - 32.0, 420.0)
	add_child(k)
	for id: String in _ids:
		var g := Regie.vel_van(id)
		var b := Button.new()
		b.name = "vel_" + id
		b.theme_type_variation = "Zacht"
		b.text = str(g.get("naam", g.get("titel", id)))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size = Vector2(k.size.x, 48)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.focus_mode = Control.FOCUS_NONE
		b.pressed.connect(func() -> void:
			var v := Vel.maak(g.merged({"knop": "Terug in de map"}, true))
			add_child(v)
			await v.gelezen
			if is_instance_valid(v): v.weg())
		k.add_child(b)
func sluit() -> void: _dicht()
func _dicht() -> void:
	Geluid.speel("blad")
	queue_free()
func _draw() -> void: draw_rect(Rect2(Vector2.ZERO, size), Color(0.10, 0.09, 0.2, 0.55))
