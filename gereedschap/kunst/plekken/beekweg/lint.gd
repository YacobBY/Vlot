# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gebied.gd"
## Een lint op de grond dat onderweg breder en smaller wordt (het pad, de beek): punten [x, z, breedte] in voxels.
var p := PackedVector2Array()
var w := PackedFloat32Array()

func _init(punten: Array) -> void:
	var ruim := 0.0
	for q in punten:
		p.append(Vector2(q[0], q[1]))
		w.append(q[2] / 2.0)
		ruim = maxf(ruim, q[2] / 2.0)
	kader = Rect2(p[0], Vector2.ZERO)
	for q in p: kader = kader.expand(q)
	kader = kader.grow(ruim)

func _af(x: float, z: float) -> float:
	var q := Vector2(x, z)
	var uit := 1e9
	for i in p.size() - 1:
		var d := p[i + 1] - p[i]
		var t := clampf((q - p[i]).dot(d) / d.length_squared(), 0.0, 1.0)
		uit = minf(uit, q.distance_to(p[i] + d * t) - lerpf(w[i], w[i + 1], t))
	return uit
