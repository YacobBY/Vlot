# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/plekbouw.gd"
## Wat elke plek nodig heeft die recht van voren getekend is: plekken op de vloer in pixels opschrijven, en losse dingen neerzetten. Zoals in plekken/hotelhal/plek.gd.
## Een plaat van zo'n plek is al op zijn plaats getekend, met pixel (0, 0) van de plek als voetpunt; `_los` zegt op welke rij het ding staat.

## De pixel van voxel (0, 0, 0): de plek zegt welke.
func nul() -> Vector2i: return Vector2i(135, 214)

func _v(px: float, py: float) -> Array:
	var s := py - nul().y
	var q := (px - nul().x) / 2.0
	return [(s + q) / 2.0, (s - q) / 2.0]

func _sta(px: float, py: float, kijkt: int) -> Array: return _v(px, py) + [kijkt]
## Wie ergens achter of bovenop staat: hij hangt in beeld op rij `py`, en telt mee alsof hij op rij `rij` staat.
func _op(px: float, py: float, rij: float, kijkt := 0) -> Array: return _v(px, rij) + [kijkt, (rij - py) / 2.0]
func _verstop(id_: String, px: float, py: float, achter := "") -> Dictionary: return {"id": id_, "x": _v(px, py)[0], "z": _v(px, py)[1], "y": 0, "achter": achter}

func _plaat_erbij(naam: String, q: Art.Plaat) -> void: platen[naam] = q

func _niets() -> void: platen["niets"] = Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)

## Een los ding. `beelden` = de platen die er gewoon te zien zijn (meer dan een: een lus). Alle platen die `id_` heten, of met `id_#` beginnen, schuiven mee naar zijn rij.
func _los(id_: String, beelden: Array, rij: float, op := {}) -> void:
	var w := _v(nul().x, rij)
	for naam: String in platen.keys():
		if naam == id_ or naam.begins_with(id_ + "#"):
			var q: Art.Plaat = platen[naam]
			platen[naam] = Art.Plaat.new(q.img, q.dx - nul().x, q.dy - int(rij))
	dingen.append({"id": id_, "plaat": beelden[0], "x": w[0], "z": w[1], "y": 0, "d": op.get("d", 0), "ver": op.get("ver", false), "beeld": beelden, "ms": op.get("ms", 0), "lus": beelden.size() > 1})

## Hier loopt niemand doorheen: van (x0, y0) tot (x1, y1) in pixels op de vloer, als een rij blokjes.
func _dicht(xa: float, ya: float, xb: float, yb: float) -> void:
	var x := xa
	while x <= xb:
		var y := ya
		while y <= yb:
			var q := _v(x, y)
			blok.append([floori(q[0]) - 1, floori(q[1]) - 1, ceili(q[0]) + 1, ceili(q[1]) + 1])
			y += 6.0
		x += 8.0
