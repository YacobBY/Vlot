# SPDX-License-Identifier: GPL-3.0-or-later
class_name Regen
extends Node2D
## Regen over de plek, in kunstpixels: schuine streepjes, en kringetjes waar ze neerkomen. `hard` 0 tot 1; zet hem op 0 en het wordt vanzelf droog.
var hard := 0.0
var _nu := 0.0
var _t := 0.0
var _drup: Array = []
var _kring: Array = []
func _ready() -> void:
	z_index = 3950
	for i in 46: _drup.append([Vector2(randf() * 300.0, randf() * 480.0 - 120.0), randf_range(0.8, 1.25)])
func _process(dt: float) -> void:
	_t += dt
	_nu = move_toward(_nu, hard, dt * 0.9)
	var n := int(_nu * _drup.size())
	for i in n:
		_drup[i][0] += Vector2(-46, 330) * dt * _drup[i][1]
		if _drup[i][0].y > 200.0 + fmod(i * 53.0, 160.0):
			if i % 2 == 0: _kring.append([_drup[i][0], 0.0])
			_drup[i][0] = Vector2(randf() * 320.0, -130.0)
	for k: Array in _kring: k[1] += dt
	_kring = _kring.filter(func(k: Array) -> bool: return k[1] < 0.35)
	queue_redraw()
func _draw() -> void:
	for i in int(_nu * _drup.size()):
		var p: Vector2 = _drup[i][0]
		for j in 4: draw_rect(Rect2((p + Vector2(j * 0.5, -j * 3.0)).round(), Vector2(1, 3)), Color(0.86, 0.94, 1.0, 0.85 - j * 0.17))
	for k: Array in _kring:
		var r: float = 1.5 + k[1] * 14.0
		draw_arc((k[0] as Vector2).round(), r, 0.0, TAU, 12, Color(0.9, 0.96, 1.0, 0.8 * (1.0 - k[1] / 0.35)), 1.0)
