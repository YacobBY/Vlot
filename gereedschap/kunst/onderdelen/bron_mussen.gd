# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zes mussen van het gerucht: van dichtbij (`mus1/rust` ... `mus6/slaapt`) en klein, voor op de luifel van de gracht (`mus1_klein/rust` ...). `bak.sh bron_mussen` -> beeld/bron_mussen.png + .json.
## Wie wie is staat boven in onderdelen/bron/mus.gd; waar ze zitten in `plek`.
const B := preload("res://onderdelen/bron/basis.gd")
const Mus := preload("res://onderdelen/bron/mus.gd")
const Klein := preload("res://onderdelen/bron/musklein.gd")

static func een(n: int, h: String) -> Object: return Mus.new(n).plaat(h, 0)

static func dingen() -> Dictionary:
	var d := {}
	for n in range(1, 7):
		for h: String in Mus.NAMEN: d["mus%d/%s" % [n, h]] = een.bind(n, h)
	d.merge(Klein.dingen())
	return d

## Waar ze zitten, in kunstpixels: klein op de voorrand van de luifel in plekken/gracht; groot op de rand van bron_luifel.
const PLEK := {"gracht": [[55, 156], [63, 152], [71, 148], [79, 144], [87, 140], [95, 136]]}

static func bak(uit: String) -> void: B.bak(uit, "bron_mussen", dingen(), {"plek": PLEK})
