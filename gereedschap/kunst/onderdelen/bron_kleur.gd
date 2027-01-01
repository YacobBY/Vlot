# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Acht dingen in vijf kleuren, voor het spelletje Erbij geweest van Bron. `bak.sh bron_kleur` -> beeld/bron_kleur.png + .json. Waar hun nulpunt ligt staat boven in onderdelen/bron/kleur.gd.
const B := preload("res://onderdelen/bron/basis.gd")
const Kleur := preload("res://onderdelen/bron/kleur.gd")
static func bak(uit: String) -> void: B.bak(uit, "bron_kleur", Kleur.dingen())
