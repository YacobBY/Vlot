# SPDX-License-Identifier: GPL-3.0-or-later
class_name Donker
extends ColorRect
## Het is bijna zwart, en waar licht is zie je een rondje van wat daar ligt.   var d := Donker.new(); d.bron = func() -> Array: return [[plek in kunstpixels, straal, hoe fel], ...]
var bron := Callable()
var diep := 0.95
var _verf := ShaderMaterial.new()
func _init() -> void:
	name = "donker"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_verf.shader = load("res://ui/donker.gdshader")
	material = _verf
func _process(_dt: float) -> void:
	var l: Array = bron.call() if bron.is_valid() else []
	var v := PackedVector4Array()
	for i in 8: v.append(Vector4(l[i][0].x, l[i][0].y, l[i][1], l[i][2]) if i < l.size() else Vector4.ZERO)
	_verf.set_shader_parameter("licht", v)
	_verf.set_shader_parameter("n", mini(l.size(), 8))
	_verf.set_shader_parameter("diep", diep)
	_verf.set_shader_parameter("maat", size / maxf(0.1, size.x / 270.0))
