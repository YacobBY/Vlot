# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het praatplein in zaak 3: de machine staat er nog, en zoemt. Achter iedereen loopt een rij natte afdrukken, steeds alleen een linkervoet.
const Plein2 := preload("res://verhaal/plein2.gd")
const VEL := "klopt_tram"
const STEEG := Vector2(-6, 282)          ## daar komen alle natte sporen vandaan: uit het steegje naast het cafe
const NAT := {"geit": "nat_hoef", "hamster": "nat_poot", "wolf": "nat_wolf", "reiger": "nat_vogel", "meeuw1": "nat_vogel"}

static func zet(r: Regie, wie: Dictionary, uur := 9, minuut := 10.0) -> void:
	var t := r.echt
	for d: String in ["zeil", "wijzers", "kaartjes"]: t.toon(d, false)
	t.zet_klok(uur, minuut, Versie.KLOK, Versie.KLOK_LAAG)
	t.zet_ding("snoer", Plein2.VEL, "snoer", Plein2.C, 1200)
	t.zet_ding("stopcontact", Plein2.VEL, "stopcontact", Plein2.STOPCONTACT, 1090)
	t.zet_ding("stekker", Plein2.VEL, "stekker_in", Plein2.STOPCONTACT, 1091)
	t.zet_ding("machine", Plein2.VEL, "machine#0", Plein2.C, Plein2.LAAG)
	for id: String in wie: Plein2.zet_wie(r, id, wie[id])

## Een rij afdrukken over de keien: van, naar, en hoe ver de stappen uit elkaar liggen. Geeft hun namen.
static func spoor(t: Toneel, naam: String, plaat: String, punten: Array, stap := 30.0) -> Array:
	var uit := []
	var over := 0.0
	for i in range(1, punten.size()):
		var a: Vector2 = punten[i - 1]
		var b: Vector2 = punten[i]
		var l := a.distance_to(b)
		while over < l:
			var id := "%s_%d" % [naam, uit.size()]
			t.zet_ding(id, VEL, plaat, a.lerp(b, over / l).round(), 3)
			uit.append(id)
			over += stap
		over -= l
	return uit
