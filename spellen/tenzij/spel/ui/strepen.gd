# SPDX-License-Identifier: GPL-3.0-or-later
class_name Strepen
extends Node2D
## Strepen die een vinger op de grond trekt: met krijt (wit, blijft), of met een natte vinger (donker, en droogt op).     s.begin("krijt")     s.verder(punt)     s.lang() -> zo lang is de nieuwste, in kunstpixels
const KLEUR := {"krijt": Color("fffaf0"), "nat": Color(0.16, 0.13, 0.3, 0.5), "tomaat": Color("d8472f")}
const DROOGT := 16.0
var lijnen: Array = []                  ## [soort, punten, t]

func begin(soort: String, p: Vector2) -> void: lijnen.append([soort, PackedVector2Array([p.round()]), 0.0])
func verder(p: Vector2) -> void:
	if lijnen.is_empty() or lijnen[-1][1][-1].distance_to(p) < 2.0: return
	var l: PackedVector2Array = lijnen[-1][1]
	l.append(p.round())
	lijnen[-1][1] = l
	queue_redraw()
func lang() -> float:
	if lijnen.is_empty(): return 0.0
	var l: PackedVector2Array = lijnen[-1][1]
	var v := Rect2(l[0], Vector2.ZERO)
	for p in l: v = v.expand(p)
	return v.size.length()
func midden() -> Vector2:
	if lijnen.is_empty(): return Vector2.INF
	var l: PackedVector2Array = lijnen[-1][1]
	var v := Rect2(l[0], Vector2.ZERO)
	for p in l: v = v.expand(p)
	return v.get_center()
func weg_laatste() -> void:
	if not lijnen.is_empty(): lijnen.pop_back()
	queue_redraw()

func _process(delta: float) -> void:
	var nat := false
	for l: Array in lijnen:
		l[2] += delta
		nat = nat or l[0] == "nat"
	if nat and not Hoofd.rust:
		lijnen = lijnen.filter(func(l: Array) -> bool: return l[0] != "nat" or l[2] < DROOGT)
		queue_redraw()

func _draw() -> void:
	for l: Array in lijnen:
		var k: Color = KLEUR[l[0]]
		if l[0] == "nat": k.a *= clampf((DROOGT - l[2]) / 5.0, 0.0, 1.0)
		var p: PackedVector2Array = l[1]
		for i in range(1, p.size()):
			var n := maxi(1, int(p[i - 1].distance_to(p[i]) / 2.0))
			for j in n:
				var q := p[i - 1].lerp(p[i], j / float(n)).round()
				draw_rect(Rect2(q - Vector2(1, 1), Vector2(3, 3) if l[0] != "nat" else Vector2(4, 3)), k)
