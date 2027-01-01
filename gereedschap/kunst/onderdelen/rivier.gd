# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De kaart van de rivier voor het startblad. Draai startblad/maak/bak.sh: dat roept dit aan en zet het resultaat als webp in startblad/beeld/.
##   RIVIER=staand|liggend|leven|modellen   alleen dat deel (leeg = alles)
##   RIVIER_VAK=x,y,b,h                     alleen dit stuk van het blad, om vlug te kijken
const Kaart := preload("res://onderdelen/rivier_kaart.gd")
const Modellen := preload("res://onderdelen/rivier_modellen.gd")
const Art := preload("res://kern/art.gd")
const Teken := preload("res://kern/teken.gd")

static func bak(uit: String) -> void:
	var wat := OS.get_environment("RIVIER")
	for blad: String in Kaart.BLAD:
		if not wat in ["", blad]: continue
		var k = Kaart.new()
		k.id = "rivier"
		k.map = "res://onderdelen"
		k.blad = blad
		var v := OS.get_environment("RIVIER_VAK")
		if v != "":
			var d := v.split_floats(",")
			k.vak_ = Rect2i(int(d[0]), int(d[1]), int(d[2]), int(d[3]))
		var t := Time.get_ticks_msec()
		k.bouw()
		print("KLAAR %s: gebouwd in %d ms" % [blad, Time.get_ticks_msec() - t])
		var bladen: Array = k.maak_bladen()
		for i in 4: bladen[i].save_png("%s/%s_%s.png" % [uit, blad, ["dag", "nacht", "water", "voor"][i]])
		var f := FileAccess.open("%s/%s.json" % [uit, blad], FileAccess.WRITE)
		f.store_string(JSON.stringify(k.los_, "", false))
		f.close()
		for m in k.meldingen: print("MELDING %s: %s" % [blad, m])
		print("KLAAR %s: %d ms" % [blad, Time.get_ticks_msec() - t])
	if wat in ["", "modellen"]: _modellen(uit)
	if wat in ["", "leven"]: load("res://onderdelen/rivier_leven.gd").bak(uit)

## Een vel met alle modellen, om naar te kijken.
static func _modellen(uit: String) -> void:
	var t := Modellen.tabel()
	var x := 6
	var y := 6
	var rij := 0
	var plek: Array = []
	for naam: String in t:
		var v = t[naam].call({})
		var p: Art.Plaat = v if v is Art.Plaat else Art.bak(v)
		if p == null: continue
		if x + p.img.get_width() > 560:
			x = 6
			y += rij + 14
			rij = 0
		plek.append([p.img, x, y, naam])
		x += maxi(p.img.get_width(), naam.length() * 4) + 8
		rij = maxi(rij, p.img.get_height())
	var img := Image.create_empty(566, y + rij + 14, false, Image.FORMAT_RGBA8)
	img.fill(Color("#BDE09A"))
	for q in plek:
		img.blend_rect(q[0], Rect2i(Vector2i.ZERO, q[0].get_size()), Vector2i(q[1], q[2]))
		Teken.schrijf(img, q[3], q[1], q[2] + q[0].get_height() + 2)
	img.save_png(uit + "/modellen.png")
