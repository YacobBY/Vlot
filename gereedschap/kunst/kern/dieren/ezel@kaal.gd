# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/ezel.gd"
## EZEL zonder zijn strohoed (weggewaaid, kwijt, of in zee). Verder is hij precies ezel.gd. Tussen zijn oren staat een plukje overeind, met een deuk erin van de hoed.

func _hoed() -> void:
	for i in 4:
		var x := 2.6 - i * 1.7
		_staf(Vector3(x, 5.0, 0), Vector3(x + [1.6, 0.9, 0.2, -1.0][i], [7.2, 8.0, 7.6, 7.0][i], [0.5, -0.3, 0.4, -0.2][i]), 1.45, 0.75, MANEN, "pluk", 0.5)
