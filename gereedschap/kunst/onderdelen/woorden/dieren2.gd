# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden: nog meer dieren die er al waren, klein genoeg voor een vakje van 64 x 64. Koe, kip, haas, eend en geit zijn die van Hup (kern/dieren/), de egel is Punt, het konijn is jij
## in Leesspel, en de ezel komt uit de kast. Een dier met een eigen vel in een spel gaat voor: dat kan bewegen.
const Art := preload("res://kern/art.gd")
const Dier := preload("res://kern/dier.gd")
const Dieren := preload("res://onderdelen/woorden/dieren.gd")

static func tabel() -> Dictionary: return {"koe": _van.bind("koe", 0.76, 23), "kip": _van.bind("kip", 1.0, 16), "haas": _van.bind("haas", 0.88, 14), "eend": _van.bind("eend", 1.0, 16),
	"geit": _van.bind("geit", 0.92, 20), "ezel": _van.bind("ezel", 0.84, 20), "konijn": konijn, "egel": egel, "kind": kind}

static func _van(id: String, schaal: float, breed: float) -> Art.Plaat:
	var d = Dier.laad(id)
	d.groot *= schaal
	return Dieren.grond(d.plaat("rust", 0), breed, breed * 0.40, -2, 1)

static func konijn() -> Art.Plaat: return Dieren.grond(Art.dier("konijn", "rust", 0), 22, 8, -3, 1)
## Het kleine vosje met de bolle wangen uit het lenteverhaal van Los: van *wind* wordt hij *kind*.
static func kind() -> Art.Plaat: return Dieren.grond(Dier.laad("vosje").plaat("rust", 0), 16, 6, -2, 1)
static func egel() -> Art.Plaat: return Dieren.grond(Art.dier("egel", "rust", 0), 22, 8, -3, 1)

static func ruim_op() -> void:
	load("res://kern/gast/konijn.gd")._laatst = ["", null]
	load("res://kern/klein/maatjes.gd")._alle.clear()
	var g = load("res://kern/gasten.gd")
	g._gast.clear()
	g._laatst = ["", {}]
