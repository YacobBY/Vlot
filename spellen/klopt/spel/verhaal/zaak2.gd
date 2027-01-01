# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Wat de hoofdstukjes van zaak 2 delen: hoe het met een getuige gaat, en wat er beweegt in zijn versie. Hoofdstuk 6 tot en met 10 beginnen met `extends "res://verhaal/zaak2.gd"`.
## Elke getuige heeft een blad van de machine (getypt) en zijn eigen uitleg eronder. Het kind knipt uit zijn versie wat er echt op het blad staat; de rest heeft hij erbij bedacht. En een van zijn zinnen
## kan niet: dat voel, hoor of zie je aan het echte ding.
const Plein2 := preload("res://verhaal/plein2.gd")
var r: Regie
var _leeft := ""

## g: "blad" en "vel" (verhaal/vellen), "eerst" = wat Haak zegt als de versie er ligt, "goed" / "bedacht" / "romp" / "hints" (Regie.knip_delen), "na" = wat er dan gezegd wordt,
##    en voor de zin die niet kan: "raak", "doel", "bij", "kijk", "zoom", "zoek_hints", "stroken_hints" (Regie.zoek); "vlug" = de eerste hint komt meteen (bij de eerste getuige: dan weet het kind hoe het gaat)
func getuige(g: Dictionary) -> void:
	if r.gestopt: return
	await r.lees_vel(g["blad"])
	await r.in_versie(g["vel"], func() -> void: _leef(g["vel"]))
	if r.gestopt: return
	r.vondst("lijn", _lijn)
	await r.pauze(0.5)
	await r.zeg(g.get("eerst", []))
	await r.knip_delen(g["blad"], g["goed"], g["bedacht"], g["romp"], g["hints"])
	await r.zeg(g.get("na", []))
	if g.get("vlug", false) and r.op_plek():
		await r.pauze(0.6)
		r.zaak.praat.stil()
	await r.zoek(g["vel"], {"raak": g["raak"], "versie": "hint_raak_het_echte", "doel": g.get("doel", "zeil"), "bij": g.get("bij", ["zeil", "slinger", "wielen", "rode_touw"]), "kijk": g.get("kijk", {}), "zoom": g.get("zoom", 1.6),
		"hints": g["zoek_hints"], "stroken_hints": g["stroken_hints"]})
	_leeft = ""
	r.vondsten.erase("lijn")

func _lijn() -> void:
	var al := Staat.heeft("knip/lijn")
	await r.knip_lijn()
	if not al: await r.zeg("die_neem_ik_mee")

## Een onderdeel in de versie rammelt even.
func _rammel(id: String) -> void:
	r.hoor("rommel", -8.0)
	for i in 12:
		if not r.op_plek() or not r.versie.dingen.has(id): return
		r.versie.schuif(id, Vector2(sin(i * 2.0) * 2.0, 0))
		await r.pauze(0.045)
	if r.op_plek(): r.versie.schuif(id, Vector2.ZERO)

# ------------------------------------------------------------------ zo leeft een versie

func _leef(id: String) -> void:
	_leeft = id
	if Hoofd.rust: return
	var v := r.versie
	var i := 0
	while _leeft == id and r.op_plek():
		await r.get_tree().create_timer(0.15).timeout
		if not r.op_plek() or _leeft != id: return
		i += 1
		if not r.doek.aan: continue
		match id:
			"bakker":
				if i % 4 == 0 and v.heeft("schoorsteen"): v.deel.strooi("stof", Vector2(108, 146), 2, 4.0)
				for n in 3: v.schuif("brood%d" % (n + 1), Vector2(0, sin(i * 0.28 + n * 2.0) * 3.0))
			"meeuwen2":
				if i % 6 == 0 and v.heeft("pijpen"): v.deel.strooi("noot", Vector2(126 + (i * 7) % 40, 70 + (i * 11) % 50), 1, 8.0)
				if i % 3 == 0: v.deel.strooi("druppel", Vector2([24, 52, 70][i % 9 / 3], [150, 138, 146][i % 9 / 3]), 1, 5.0)
			"wolf":
				v.schuif("naald", Vector2(0, [0, 5, 10, 5][i % 4]))
				if i % 4 == 2 and v.heeft("naald") and r.doek.scheur > 60.0: r.hoor("klik", -17.0)
				for n in 2: if i % 8 == n * 4: v.deel.strooi("stof", Vector2(66 - n * 24, 214 - n * 14), 1, 4.0)
			"specht": if i % 2 == 0: v.deel.strooi("kruimel", Vector2(150, 226), 2, 12.0)
			"schildpad":
				v.schuif("wagen", Vector2([0, -2, -4, -6, -8, -10, -12, -12, -12, -6, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][i % 20], [0, -1, -2, -3, -4, -5, -6, -6, -6, -3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0][i % 20]))
				if i % 20 == 8 and v.heeft("bel2") and r.doek.scheur > 120.0: r.hoor("ting", -16.0)
