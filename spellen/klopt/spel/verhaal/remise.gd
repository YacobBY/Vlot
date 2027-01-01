# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De remise in zaak 3: de oude tram met zijn twee lampen, en langs de balk een rij ijzeren haken waar niets meer aan hangt.
const HAKEN := [Vector2(238, 44), Vector2(196, 44), Vector2(150, 44), Vector2(104, 44), Vector2(58, 44)]      ## van de deur naar achteren
const STANG := Vector2(135, 84)          ## hier komt de draad op het dak van de tram
const STUUR := Vector2(135, 196)         ## hier zit de bestuurder, achter het raam

static func zet(r: Regie) -> void:
	r.echt.toon("pet", false)                                 # die is blauw; Schildpad heeft een rode, en die heeft ze op of hij hangt er (`petje`)
	for i in HAKEN.size(): r.echt.zet_ding("haak%d" % i, "klopt_tram", "haak", HAKEN[i], 1300)
	r.vak("haken", Rect2(44, 36, 210, 34))
	r.vak("lampen", Rect2(88, 214, 94, 36))
	r.vak("bel", Rect2(124, 86, 24, 24))
	r.vak("spin", Rect2(82, 170, 24, 22))
	r.vak("stuur", Rect2(100, 130, 70, 56))

## Schildpad achter het stuur: je ziet haar door het raam.
static func in_de_tram(r: Regie, houding := "zit") -> void:
	r.echt.haal_weg("schildpad")
	var d := r.echt.zet_dier("schildpad", "schildpad@tram", r.px(STUUR.x, STUUR.y), 0, houding)
	d.zet_schaduw(false)
	d.z_index = 3
