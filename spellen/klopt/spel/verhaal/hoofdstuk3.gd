# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Zaak 1, hoofdstukje 3: Bever. Woord voor woord naar verhalen/uitgeschreven/klopt-1.md.
## Nieuw: het witte gat. Wat Bever niet vertelt is uit het papier geknipt; het kind haalt het eruit, en zoekt op wie het past.
const Plein := preload("res://verhaal/plein.gd")
const Trap := preload("res://verhaal/trap.gd")
const GAT := Vector2(146, 206)
var r: Regie
var _getallen: Node2D

func speel(regie: Regie) -> void:
	r = regie
	var delen: Array[Callable] = [_vel, _versie, _uitknippen, _passen, _zin, _verzweeg, _haakje]
	var van := r.vanaf(delen.size())
	if van > 0: await _naar_de_trap()
	if van > 1 and van < 5: await r.leg_versie("bever", _zet_getallen)
	if van in [3, 4]: r.al_geknipt("gat")
	await r.speel_delen(delen, van)
	await r.klaar()

func _vel() -> void:
	r.stap("vel")
	await r.begin("praatplein", {}, func() -> void:
		Plein.zet(r, 31.0, ["reiger"])
		r.echt.zet_dier("bever", "bever", r.px(166, 300), 0, "tikt")
		r.echt.zet_dier("geit", "geit@cafe", r.px(92, 244), 3, "kauwt")
		for m: Array in [["meeuw1", 210, 226, 3], ["meeuw2", 240, 222, 3], ["meeuw3", 28, 318, 0]]: r.echt.zet_dier(m[0], "meeuw", r.px(m[1], m[2]), m[3])
		r.echt.zet_ding("tekening", "klopt", "tekening", Vector2(112, 306), 2330)
		r.echt.zet_ding("vel_bever", "klopt", "vel", Vector2(192, 284), 2400)
		r.zet_haak(Vector2(146, 336)))
	if r.gestopt: return
	await r.pauze(0.5)
	r.echt.dier("bever").zet_wolk(true)
	r.wijs("vel_bever")
	await r.tik(["vel_bever", "bever", "tekening"], [func() -> void: r.doe("bever", "wuif", 1100)])
	if r.gestopt: return
	r.echt.dier("bever").zet_wolk(false)
	r.echt.weg_ding("vel_bever")
	await r.lees_vel("bever")
	await r.haak_naar(Vector2(140, 212))
	await r.zeg("op_de_trap_bekijken")
	await r.tik("torendeur", ["hint_daar_gaan_wij_kijken", func() -> void: r.hoor("piept")])
	r.hoor("deur")
	await _naar_de_trap()

func _naar_de_trap() -> void:
	await r.begin("torentrap", {}, func() -> void:
		Trap.zet(r)
		r.zet_haak(Vector2(200, 322))
		r.vondst("spin", func() -> void:
			r.echt.grapje("spin")
			await r.zeg("zij_kan_er_wel_langs"))
		for k: String in ["kraak1", "kraak2"]: r.vondst(k, func() -> void:
			r.hoor("krak")
			r.echt.grapje(k)
			await r.pauze(0.5)
			await r.zeg("luiaard_binnen")))

# ------------------------------------------------------------------ 2 haar versie

func _versie() -> void:
	r.stap("versie")
	await r.pauze(0.7)
	await r.leg_versie("bever", _zet_getallen)
	if r.gestopt: return
	await r.pauze(0.4)
	await r.haak_naar(Vector2(206, 236))
	r.doe("haak", "kijk", 900)
	await r.zeg(["wit_daar_was_iets", "een_gat_kun_je_uitknippen"])

## Op elke tree een klein getal in potlood: Bever telde mee, tot 88.
func _zet_getallen() -> void:
	_getallen = Getallen.new()
	_getallen.z_index = 2
	r.versie.add_child(_getallen)

class Getallen extends Node2D:
	const CIJFER := ["757557", "262227", "717447", "717117", "557111", "747117", "747757", "711111", "757757", "757117"]      # drie breed, vijf hoog (de eerste rij dubbel)
	func _draw() -> void:
		var nr := 0
		for q: Array in [[Vector2(66, 306), Vector2(182, 236), 11], [Vector2(178, 214), Vector2(92, 164), 9], [Vector2(96, 142), Vector2(184, 88), 10]]:
			for i in int(q[2]):
				nr += 1
				var p: Vector2 = (q[0] as Vector2).lerp(q[1], i / float(q[2] - 1)).round()
				_getal(mini(88, roundi(nr * 88.0 / 30.0)), p)
	func _getal(n: int, p: Vector2) -> void:
		for c in str(n):
			var rijen: String = CIJFER[int(c)]
			for y in 5: for x in 3: if int(rijen[y if y == 0 else y + 1]) & (4 >> x): draw_rect(Rect2(p + Vector2(x, y), Vector2.ONE), Color("3a2a30"))
			p.x += 4

# ------------------------------------------------------------------ 3 uitknippen, 4 passen

func _uitknippen() -> void:
	r.stap("uitknippen")
	await r.knip("gat", ["hint_dat_witte_ding", func() -> void:
		for i in 14:
			if not r.op_plek(): return
			r.versie.gaten["gat"]["s"].position = Vector2(142, 199) + Vector2(sin(i * 1.7), cos(i * 2.1)) * 1.4
			if i % 5 == 0: r.hoor("schuif", -8.0)
			await r.pauze(0.05)])

func _passen() -> void:
	r.stap("passen")
	if r.gestopt: return
	r.vak("gatplek", Rect2(108, 176, 84, 64))
	r.vondst("luiaard", func() -> void:
		await Trap.oog(r, true)
		await r.zeg(["luiaard_sinds_woensdag", "hangt_de_luiaard_uit"])
		await Trap.oog(r, false))
	r.zaak.bakje.wiebel = 1.4
	if r.doek.scheur > 120.0: await r.doek.naar(150.0, 0.8)      # door het gat zie je al een stukje van wie er hangt
	await r.pas("gat", "luiaard", ["hint_lange_armen", func() -> void:
		r.zaak.bakje.wiebel = 1.2
		r.hoor("snurk")
		await Trap.zwaai(r)], func(wie: String) -> void:
			if wie == "haak": await r.zeg("ik_heb_geen_armen")
			else: r.hoor("rekt", -8.0))
	await r.zeg("het_past_rugzak")

# ------------------------------------------------------------------ 5 de zin die niet kan

func _zin() -> void:
	r.stap("zoeken")
	if r.gestopt: return
	r.vak("gatplek", Rect2(108, 176, 84, 64))
	await r.zoek("bever", {"bij": ["gatplek", "luiaard", "gat"], "doel": "gatplek", "kijk": {"gatplek": GAT, "luiaard": GAT, "gat": GAT}, "hints": ["hint_wat_schrijft_zij"], "stroken_hints": ["hint_wat_schrijft_zij", [3]]})

# ------------------------------------------------------------------ 6 wat ze verzweeg

func _verzweeg() -> void:
	if r.gestopt: return
	r.stap("verzweeg")
	r.hoor("piept")
	await r.haak_naar(Vector2(96, 326))
	if not r.op_plek(): return
	r.zaak.bakje.weg("gat")                                   # het knipsel heeft zijn werk gedaan; zo staat Bever vrij
	r.zaak.zet_bakje()
	r.echt.zet_dier("bever", "bever", r.px(204, 304), 3, "sip")
	r.hoor("deur", -4.0)
	await r.echt.loop("bever", r.px(166, 310))
	r.houding("bever", "sip")
	await r.pauze(0.5)
	await r.zeg(["bever_niet_geweest", "bever_wel_geoefend", "bever_past_niet_door_de_deur", "stap_vier_geen_taart", "bever_een_klein_stukje"])

# ------------------------------------------------------------------ het haakje

func _haakje() -> void:
	if r.gestopt: return
	r.stap("haakje")
	await Trap.oog(r, true)
	r.doek.kijk_op(Vector2(150, 200), 1.9, 0.5, 1.2)
	await r.zeg("luiaard_wel_iemand_langs")
	await r.pauze(1.2)
	await r.zeg("luiaard_niet_bever")
	await Trap.oog(r, false)
	await r.haak_naar(Vector2(204, 214))
	r.doe("haak", "schrik", 800)
	await r.zeg("niet_gaan_slapen")
	await r.pauze(0.6)
