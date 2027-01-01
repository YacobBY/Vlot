# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das_portret.gd"
## Das na de boem, hoort bij das@roet.gd: een zwart gezicht, op twee ronde plekken na waar zijn bril zat.
const Roet := preload("res://kern/dieren/das@roet.gd")

func kop(m: Dictionary) -> void:
	super(m)
	d.bol(44, 66, 27, 20, Roet.ROET, {"op": true})
	for s: float in [-1.0, 1.0]: d.bol(44 + s * 12.0, 59, 9.6, 9.6, C["l"], {"op": true})
	_ogen(m)
	_neus(44, 68.0, 5.0, 3.6, Color("#2F2A33"))
	d.stip(45.5, 66.8, 1.3, 0.9, Color("#9A909A"))
	_mond(m)
	if open_ <= 1.0: d.boog(44, 76.5 + (2.0 if gevoel in ["sip", "boos"] else 0.0), 5.5, 2.0 if gevoel in ["sip", "boos"] else -2.0, Color("#A89CA6"), 1)
	_pet(m["hoed"][0], m["hoed"][1])
