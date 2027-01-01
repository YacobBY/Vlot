# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zomerstoep is getekend (gevels.gd, spul.gd); hier staan alleen de lege plaat, de vlinder en het groen vooraan.
const Art := preload("res://kern/art.gd")
const Beestjes := preload("res://kern/gasten_beestjes.gd")
const Spul := preload("spul.gd")
static func tabel() -> Dictionary:
	return {"niets": func(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0),
		"hortensia": func(_p := {}) -> Art.Plaat: return Spul.hortensia(),
		"vlinder": func(p := {}): return Beestjes.plaat("vlinder@geel", ["vliegA", "vliegB", "vliegC", "vliegB"][p.get("beeld", 0)], 0)}
