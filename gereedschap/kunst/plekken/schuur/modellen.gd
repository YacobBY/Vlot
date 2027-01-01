# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De remise is helemaal getekend (schuur.gd, tram.gd, spul.gd); hier staat alleen de lege plaat.
const Art := preload("res://kern/art.gd")
static func tabel() -> Dictionary: return {"niets": func(_p := {}) -> Art.Plaat: return Art.Plaat.new(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8), 0, 0)}
