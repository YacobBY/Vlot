# SPDX-License-Identifier: GPL-3.0-or-later
extends Node2D
## Wie het geweest moet zijn: een dier met andermans poten. Het dier is het gewone plaatje, zonder zijn eigen poten (de onderste rand eraf), en daaronder komen de poten van het spoor.
##   l.wie = "eend"   l.poot = "beer"   l.lang = 2 (0 kort, 1 gewoon, 2 stelten)   l.hoe = "tas"   l.staart = 1 (een veter) of 2 (een plank)
const Vel := preload("res://spelletjes/vel.gd")
const VEL := "figuur/beeld"
## Zoveel pixels eigen poot gaan eraf, en waar de heupen zitten.
const LIJF := {"eend": [9, [-4, 6]], "kip": [9, [-3, 5]], "meeuw": [10, [-3, 5]], "geit@cafe": [15, [-11, -3, 6, 13]], "reiger@ketting": [28, [-3, 4]], "bever": [7, [-7, 8]]}
const HOOG := [13, 19, 32]
var wie := "eend"
var poot := "beer"
var lang := 1
var hoe := ""
var staart := 0
var kijkt := 1
var loopt := false
var gang := 0.0
var zichtbaar := 1.0                    ## de tekening groeit van onder naar boven
var hup := 0.0                          ## 1 = hij springt op van schrik
var _t := 0.0

func _process(dt: float) -> void:
	_t += dt
	hup = move_toward(hup, 0.0, dt * 2.2)
	queue_redraw()

func hoog() -> float: return HOOG[lang] + 44.0

func _draw() -> void:
	var z := float(kijkt)
	var q := Platen.dier(wie.get_slice("@", 0), "rust" if fmod(_t, 3.1) > 0.13 else "knipper", 0 if kijkt > 0 else 3, wie.get_slice("@", 1) if wie.contains("@") else "")
	var s: Array = LIJF[wie]
	var b := q.maat()
	var h: float = HOOG[lang]
	var op := 0.0
	var heup: Array = s[1]
	if loopt:
		op = absf(sin(gang * PI)) * (9.0 if hoe == "dans" else 2.0)
		if hoe == "stiekem": h -= 4.0
	var spring := sin(hup * PI) * 16.0
	op += spring
	draw_set_transform(Vector2.ZERO, 0.0, Vector2(1, 0.36))
	draw_circle(Vector2(0, 2), 19.0, Color(0.25, 0.32, 0.5, 0.25))
	draw_set_transform(Vector2.ZERO)
	if staart > 0: Vel.teken(self, VEL, "staart/veter" if staart == 1 else "staart/pan", Vector2(-10.0 * z, -4.0), Vector2(z, 1), Color("b58763"))
	for achter: bool in [true, false]:
		for i in heup.size():
			if (i % 2 == 0) != achter: continue
			var fase := gang * PI + (PI if i % 2 else 0.0) + (PI * 0.5 if i > 1 else 0.0)
			var v := Vector2(sin(fase) * (4.0 + lang * 2.0), -maxf(0.0, cos(fase)) * (3.0 + lang)) if loopt else Vector2.ZERO
			Vel.teken(self, VEL, "poot/%s/%d" % [poot, lang], Vector2(roundf(float(heup[i]) * z + v.x * z), roundf(-HOOG[lang] + v.y - (op if hoe == "dans" else spring))), Vector2(z, 1), Color(0.86, 0.84, 0.9) if achter else Color.WHITE)
		if achter:
			var r := Rect2(q.tex.region.position, Vector2(b.x, b.y - float(s[0])))
			var waar := Vector2(q.schuif.x, -h - r.size.y + 3.0 - op).round()
			draw_texture_rect_region(q.tex.atlas, Rect2(waar, r.size), r)
			if hoe == "tas":                                # een zware tas op zijn rug
				var t := waar + Vector2(r.size.x * (0.1 if kijkt > 0 else 0.9) - 9.0, r.size.y * 0.42)
				for k: Array in [[t, Vector2(19, 17), "4f3a33"], [t + Vector2(1, 1), Vector2(17, 15), "b0744a"], [t + Vector2(1, 1), Vector2(17, 5), "cf9160"], [t + Vector2(8, 5), Vector2(3, 4), "edba4e"]]: draw_rect(Rect2((k[0] as Vector2).round(), k[1]), Color(str(k[2])))
	if zichtbaar < 1.0: return
