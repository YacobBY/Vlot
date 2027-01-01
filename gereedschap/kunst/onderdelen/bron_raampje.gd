# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het ronde raampje van de woonboot van Meeuw, van dichtbij (Bron, verhaal 1, hoofdstukje 4). `bak.sh bron_raampje` -> beeld/bron_raampje.png + .json. De standen staan boven raampje() in onderdelen/bron/schip.gd.
const B := preload("res://onderdelen/bron/basis.gd")
const Schip := preload("res://onderdelen/bron/schip.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_raampje", Schip.raampjes())
