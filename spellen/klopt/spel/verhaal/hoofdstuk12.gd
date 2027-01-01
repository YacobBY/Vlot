# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 3, hoofdstukje 2: Het gat. Woord voor woord naar verhalen/uitgeschreven/klopt-3.md.
## In elke versie is hetzelfde wit: een stuk straat voor de eigen deur. Luiaard kan niet liegen, en zette haakjes om wat niet waar is. De vijf witte stukken passen aan elkaar: er lopen rails door de straat, tot
## onder de deuren van een schuur met een slot.
const Plein3 := preload("res://verhaal/plein3.gd")
const MIDDEN := Vector2(134, 248)        ## het midden van de straat: hier komen de baan en de rails te liggen
const WIE := {"hamster": ["hamster", 204, 196, 0], "wolf": ["wolf", 112, 232, 0, "breit"], "reiger": ["reiger@kettingsok", 252, 236, 3], "luiaard": ["luiaard", 212, 262, 3, "ligt"],
	"meeuw1": ["meeuw", 110, 160, 0], "meeuw2": ["meeuw", 130, 151, 0], "meeuw3": ["meeuw", 150, 142, 0], "specht": ["specht", 182, 78, 3]}
const HAAK := Vector2(150, 322)
const VIER := {"hamster": "bakker", "meeuw": "meeuwen", "wolf": "wolf", "reiger": "reiger"}      ## wie -> zijn versie (verhaal/vellen/v_<naam>.json)
const ZEGT := {"hamster": "bakker_niets", "meeuw": "meeuw_niets", "wolf": "wolf_gisteren", "reiger": "reiger_niets"}
const RIJ := [["geit@cafe", 232, 226], ["meeuw", 222, 96], ["meeuw", 184, 112], ["meeuw", 146, 130], ["hamster", 184, 252], ["wolf", 128, 286], ["reiger@kettingsok", 52, 318]]      ## zeven witte gaten, op weg naar het plein; de meeuwen vliegen
var r: Regie

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_vier, _briefje, _luiaard, _die_kant_op, _de_lijn, _op_slot]
	var van := r.vanaf(delen.size())
	Staat.pak("baan/geit")
	Staat.geef("baan_ligt")
	if van == 0: for d: String in VIER: Staat.geef("baan/" + d)
	else: for d: String in VIER: Staat.pak("baan/" + d)
	if van > 4: Staat.pak("baan_ligt")
	await r.begin("praatstraat", {}, _straat.bind(van))
	await r.speel_delen(delen, van)
	await r.klaar()

func _straat(van: int) -> void:
	r.echt.toon("kar", false)
	for id: String in WIE: Plein3.Plein2.zet_wie(r, id, WIE[id])
	for id: String in ["meeuw1", "meeuw2", "meeuw3", "specht"]:
		r.echt.dier(id).zet_schaduw(false)
		r.echt.dier(id).z_index = 3000
	r.echt.dier("specht").z_index = 1500
	for q: Array in [["hamster", "nat_poot", [Vector2(250, 206), Vector2(206, 206)]], ["wolf", "nat_wolf", [Vector2(262, 214), Vector2(132, 244)]], ["reiger", "nat_vogel", [Vector2(268, 250), Vector2(238, 240)]], ["meeuw", "nat_vogel", [Vector2(160, 216), Vector2(140, 212)]]]:
		Plein3.spoor(r.echt, "nat_" + str(q[0]), q[1], q[2], 26.0)
	r.echt.zet_ding("briefje", "klopt_ding", "briefje", Vector2(72, 200), 1700)
	r.vak("goot", Rect2(96, 136, 66, 54))
	r.vak("etalage", Rect2(44, 176, 32, 48))
	r.vak("brood", Rect2(152, 138, 34, 40))
	r.vak("eind", Rect2(0, 270, 56, 66))
	if van > 4: r.echt.zet_ding("rails", "klopt_tram", "rails", MIDDEN, 2)
	r.zet_haak(HAAK)
	r.vondst("goot", func() -> void:
		r.hoor("druppel", -2.0)
		r.echt.deel.strooi("druppel", Vector2(106, 186), 2, 3.0)
		await r.pauze(0.8)
		r.hoor("druppel", -4.0)
		r.echt.deel.strooi("druppel", Vector2(252, 206), 2, 3.0)
		await r.zeg("het_lekt_hier_overal"))
	r.vondst("specht", func() -> void: await r.zeg(["specht_ik_keek_naar_mijn_spijker", "die_heeft_echt_niets_gezien"]))
	r.vondst("brood", func() -> void: await r.zeg("bakker_gebakken"))

# ------------------------------------------------------------------ 1 vier versies, en overal hetzelfde wit

func _vier() -> void:
	r.stap("vier_versies")
	await r.pauze(0.7)
	var keer := 0
	while not r.gestopt:
		var over := VIER.keys().filter(func(d: String) -> bool: return not Staat.heeft("baan/" + d))
		if over.is_empty(): break
		for d: String in over: r.echt.dier("meeuw2" if d == "meeuw" else d).zet_wolk(true)
		var mag: Array = over.filter(func(d: String) -> bool: return d != "meeuw")
		if "meeuw" in over: mag.append_array(["meeuw2", "meeuw1", "meeuw3"])
		var wie := await r.tik(mag, ["hint_zou_het_hier_ook_liggen", func() -> void:
			r.hoor("papier", -6.0)
			for d: String in over: r.doe("meeuw2" if d == "meeuw" else d, "kijk", 700)
			await r.pauze(0.7)])
		if r.gestopt: return
		if wie.begins_with("meeuw"): wie = "meeuw"
		for d: String in over: r.echt.dier("meeuw2" if d == "meeuw" else d).zet_wolk(false)
		keer += 1
		if keer <= 2: await r.zeg(ZEGT[wie])
		if keer == 2: await r.zeg("ik_zeg_het_niet_meer")
		r.hoor("papier")
		await r.leg_versie("v_" + str(VIER[wie]))
		if r.gestopt: return
		r.stap("wit_" + wie)
		await r.tik("baan", [func() -> void:
			r.wijs("baan")
			r.hoor("ritsel", -6.0)
			await r.pauze(0.6), "hint_dat_witte"])
		if r.gestopt: return
		r.versie.gaten[wie] = r.versie.gaten["baan"]             # het stuk heet naar wie het verzwijgt
		r.versie.gaten.erase("baan")
		await r.schaar(wie, Toneel.knipsel(r.versie.plaat_van_gat(wie)))
		Staat.pak("baan/" + wie)
		await r.pauze(0.3)
		if r.op_plek(): await r.doek.haal_vel_weg(0.6)

# ------------------------------------------------------------------ 2 het briefje van Wolf

func _briefje() -> void:
	if r.gestopt: return
	r.stap("briefje")
	await r.haak_naar(Vector2(40, 268))
	await r.tik(["briefje", "etalage"], ["hint_wolf_laat_iets_hangen", func() -> void:
		r.hoor("ritsel", -4.0)
		for i in 10:
			if r.op_plek(): r.echt.schuif("briefje", Vector2(sin(i * 1.4) * 3.0, 0))
			await r.pauze(0.05)])
	if r.gestopt: return
	await r.lees_vel("briefje_wolf")
	await r.zeg("even_weg_vrijdag_zes_uur")
	await r.leg_versie("v_wolf")
	if r.gestopt: return
	var hier := Vector2(74, 202)
	await r.zoek("v_wolf", {"bij": ["briefje", "etalage", "wolf", "klos", "thuis"], "doel": "briefje", "kijk": {"briefje": hier, "etalage": hier, "wolf": hier, "klos": hier, "thuis": hier}, "zoom": 2.0,
		"hints": ["hint_wolf_laat_iets_hangen"], "stroken_hints": ["even_weg_vrijdag_zes_uur", [1]]})
	if r.gestopt: return
	r.stap("dat_hing_er_nog")
	r.houding("wolf", "")
	await r.echt.loop("wolf", r.px(92, 244))
	if not r.op_plek(): return
	r.doe("wolf", "wijs", 700)
	r.hoor("plop_los", -4.0)
	r.echt.weg_ding("briefje")
	r.echt.dier("wolf").draai(0)
	await r.zeg("wolf_dat_hing_er_nog")
	r.houding("wolf", "breit")
	await r.zeg(["wolf_gisteren", "van_wie_niet"])

# ------------------------------------------------------------------ 3 en 4 Luiaard, en zijn haakjes

func _luiaard() -> void:
	if r.gestopt: return
	r.stap("luiaard")
	r.haak_naar(Vector2(140, 300))
	r.echt.dier("luiaard").zet_wolk(true)
	await r.tik("luiaard", [func() -> void:
		r.hoor("gaap", -6.0)
		r.doe("luiaard", "ligt_praat", 700)
		await r.pauze(0.8), "hint_haakjes_om_een_letter"])
	if r.gestopt: return
	r.echt.dier("luiaard").zet_wolk(false)
	await r.zeg("luiaard_zo_kon_ik_het_niet_geven")
	await r.haak_naar(Vector2(150, 262))
	r.houding("haak", "haakjes")
	await r.zeg(["haakjes_daar_weet_ik_alles_van", "tussen_haakjes_nooit_gezegd"])
	r.houding("haak", "")
	r.haak_naar(Vector2(60, 322))
	await r.leg_versie("v_luiaard", func() -> void:
		for m in 5: r.versie.beeld("deur%d" % (m + 1), "deur%d#dicht" % (m + 1)))
	if r.gestopt: return
	await r.klap_haakjes(_verspringt, ["hint_haakjes_om_een_letter"])
	if r.gestopt: return
	r.stap("wat_ik_kan_zeggen")
	Staat.pak("vel/v_luiaard")
	await r.zeg("luiaard_wat_ik_kan_zeggen")
	r.wijs("wit6")
	await r.zeg(["hij_zegt_niet_wie", "luiaard_staat_niet_op_het_blad"])
	# het hoge smalle gat past in het echt op de burgemeester
	r.zaak.praat.stil()
	await r.knip("wit6", [func() -> void:
		r.wijs("wit6")
		r.hoor("knip", -6.0)
		await r.pauze(0.6)])
	if r.gestopt: return
	await r.pas("wit6", "reiger", ["hint_waar_past_het_op"], func(wie: String) -> void:
		r.hoor("plof", -8.0)
		if wie in ["hamster", "wolf"]: await r.zeg(ZEGT[wie])
		elif wie.begins_with("meeuw"): await r.zeg("meeuw_niets"))
	if r.gestopt: return
	await r.zeg("reiger_niets")
	if r.op_plek():
		r.zaak.bakje.weg("wit6")
		r.zaak.zet_bakje()
		await r.doek.haal_vel_weg()

## Wat er in zijn versie verspringt als een paar haakjes dichtklapt.
func _verspringt(stap: int) -> void:
	var v := r.versie
	match stap:
		1:                                                    # er is iets gebeurd: de lantaarn gaat aan, en alle vijf de deuren gaan open
			r.hoor("lichtjes", -4.0)
			for m in 5:
				if not r.op_plek(): return
				v.beeld("deur%d" % (m + 1), "deur%d#open" % (m + 1))
				r.hoor("deur", -10.0)
				await r.pauze(0.16)
			v.deel.strooi("ster", Vector2(34, 268), 8, 16.0)
		2:                                                    # hij is ergens geweest: hier, op de hoek
			v.zet_dier("luiaard", "luiaard", r.px(WIE["luiaard"][1], WIE["luiaard"][2]), 3, "ligt")
			r.hoor("plof", -4.0)
			v.deel.strooi("stof", Vector2(212, 262), 10, 30.0)
			await r.pauze(0.4)
		3:                                                    # en hij zag iemand: er komt een rij langs, en de hele rij is wit
			for i in RIJ.size():
				if not r.op_plek(): return
				var d := str(RIJ[i][0])
				v.zet_gat("wit%d" % i, {"dier": d, "houding": {"meeuw": "vlieg", "reiger@kettingsok": "rust"}.get(d, "loopA"), "kijkt": 0, "px": [RIJ[i][1] - 60, RIJ[i][2] + 30], "laag": 1500 + i * 20})
				var s: Sprite2D = v.gaten["wit%d" % i]["s"]
				var naar := Vector2(RIJ[i][1], RIJ[i][2])
				r.hoor("stap_steen", -8.0)
				if Hoofd.rust: s.position = naar
				else:
					var t := r.create_tween()
					t.tween_property(s, "position", naar, 0.5)
				await r.pauze(0.2)
			await r.pauze(0.4)
		5: await r.pauze(0.2)

# ------------------------------------------------------------------ 5 waar gingen ze heen?

func _die_kant_op() -> void:
	if r.gestopt: return
	r.stap("die_kant_op")
	await r.haak_naar(Vector2(150, 300))
	await r.zeg("waar_gingen_ze_naartoe")
	r.doe("luiaard", "ligt_praat", 1400)
	await r.zeg(["luiaard_die_kant_op", "luiaard_ik_ga_ook", "waarheen", "luiaard_waar_zij_heen_gingen"])

# ------------------------------------------------------------------ 6 de lijn

func _de_lijn() -> void:
	if r.gestopt: return
	r.stap("de_lijn")
	r.zaak.praat.stil()
	r.zaak.bakje.wiebel = 1.0
	await r.pauze(0.7)
	await r.leg_baan(["wolf", "hamster", "geit", "meeuw", "reiger"], Vector2(134, 232), ["hint_kijk_naar_de_randen"])
	if r.gestopt or not r.op_plek(): return
	Staat.pak("baan_ligt")
	for d: String in ["geit", "hamster", "meeuw", "wolf", "reiger"]: r.zaak.bakje.weg(d)
	r.zaak.zet_bakje()
	var s := r.echt.zet_ding("lijn", "klopt_tram", "lijn", MIDDEN, 3)
	r.hoor("papier")
	await r.pauze(1.0)
	if not r.op_plek(): return
	r.hoor("windvlaag")                                        # waar hij ligt waait het zand weg
	r.echt.zet_ding("rails", "klopt_tram", "rails", MIDDEN, 2)
	for i in 9:
		if not r.op_plek(): return
		r.echt.deel.strooi("stof", Vector2(250 - i * 28, 190 + i * 14), 5, 22.0)
		if s != null: s.modulate.a = 1.0 - (i + 1) / 9.0
		await r.pauze(0.11)
	r.echt.weg_ding("lijn")
	r.hoor("glinster")
	r.echt.deel.strooi("ster", Vector2(150, 240), 12, 80.0)
	await r.zeg(["rails", "hier_reed_iets"])

# ------------------------------------------------------------------ 7 het eind van de lijn, en het haakje

func _op_slot() -> void:
	if r.gestopt: return
	r.stap("eind_van_de_lijn")
	r.haak_naar(Vector2(66, 286))
	await r.tik("eind", [func() -> void:
		r.hoor("ting", -8.0)
		r.echt.deel.strooi("ster", Vector2(24, 306), 5, 16.0)
		await r.pauze(0.6)])
	if r.gestopt: return
	await r.begin("schuur", {}, func() -> void:
		r.vak("kier", Rect2(120, 60, 30, 190))
		r.zet_haak(Vector2(80, 300), 0)
		r.vondst("emmer", func() -> void:
			r.hoor("klonk", -4.0)
			await r.pauze(0.4)))
	if r.gestopt: return
	r.stap("op_slot")
	await r.pauze(0.9)
	await r.tik(["slot", "kier"], [func() -> void:
		r.hoor("ratel", -4.0)
		for i in 8:
			if r.op_plek(): r.echt.schuif("slot", Vector2(sin(i * 2.0) * 2.0, 0))
			await r.pauze(0.05)])
	r.hoor("ratel")
	await r.zeg("op_slot")
	await r.haak_naar(Vector2(160, 226))
	await r.tik("kier", [func() -> void:
		r.hoor("wind_terug", -6.0)
		r.echt.deel.strooi("stof", Vector2(135, 200), 4, 10.0)
		r.wijs("kier")
		await r.pauze(0.7)])
	if r.gestopt: return
	await _ogen()
	await r.zeg("het_kijkt")
	await r.pauze(1.2)

## Door de kier: eerst is het donker. Dan wennen je ogen, en kijken er twee grote ronde terug.
func _ogen() -> void:
	if not r.op_plek(): return
	var k := Kijkje.maak("remise", func(t: Toneel) -> void:
		for d: String in ["lantaarn", "stof", "werkbank", "ladder", "emmer", "pet"]: t.toon(d, false), 92.0)
	k.kier = true
	k.tot = r.zaak.vlak.end.y
	r.zaak.boven.add_child(k)
	k.toneel.modulate = Color(0.02, 0.02, 0.05)
	r.hoor("wind_terug", -10.0)
	await r.pauze(1.0)
	if not is_instance_valid(k): return
	var o := Ogen.new()
	o.z_index = 4000
	k.toneel.add_child(o)
	if not Hoofd.rust:
		var t := r.create_tween()
		t.tween_property(k.toneel, "modulate", Color(0.20, 0.20, 0.34), 1.6)
		t.parallel().tween_property(o, "sterk", 1.0, 1.6)
		await t.finished

class Ogen extends Node2D:
	var sterk := 0.0:
		set(w):
			sterk = w
			queue_redraw()
	func _draw() -> void:
		for p: Vector2 in [Vector2(105, 232), Vector2(165, 232)]:
			draw_circle(p, 13.0, Color(3.0, 2.8, 2.0, 0.35 * sterk))
			draw_circle(p, 9.0, Color(4.6, 4.4, 3.4, 0.9 * sterk))
			draw_circle(p + Vector2(-3, -3), 3.0, Color(5.0, 5.0, 5.0, sterk))
