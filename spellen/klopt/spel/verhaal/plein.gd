# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Het praatplein op de middag van zaak 1, zoals het in hoofdstukje 1 en 2 klaarstaat: wie waar staat, en waar je iets kunt aantikken zonder dat er een los ding ligt.
const RIJ := {"geit": [174, 300, 0], "bever": [121, 307, 0], "meeuw1": [70, 318, 0], "meeuw2": [45, 300, 0], "meeuw3": [26, 326, 0]}
const PLAAT := {"geit": "geit@cafe", "bever": "bever", "meeuw1": "meeuw", "meeuw2": "meeuw", "meeuw3": "meeuw", "reiger": "reiger@kettingsok"}
const OP_DE_CEL := Vector2(238, 205)
const VOOR := Vector2(150, 334)          ## hier staat Haak als hij tegen jou praat
const TAFEL := Vector2(44, 211)

static func zet(r: Regie, minuut := 14.0, wie: Array = ["geit", "bever", "meeuw1", "meeuw2", "meeuw3", "reiger"]) -> void:
	var t := r.echt
	for d: String in ["zeil", "wijzers", "kaartjes"]: t.toon(d, false)
	t.zet_klok(3, minuut, Versie.KLOK, Versie.KLOK_LAAG)
	t.zet_ding("taart", "klopt", "taart", TAFEL, 1352)
	t.zet_ding("wetbord", "klopt", "wetbord", Vector2(117, 168), 1001)
	for id: String in wie: if RIJ.has(id): t.zet_dier(id, PLAAT[id], r.px(RIJ[id][0], RIJ[id][1]), RIJ[id][2])
	if "reiger" in wie: t.zet_dier("reiger", PLAAT["reiger"], Vector2(62, 24), 3)
	r.vak("torendeur", Rect2(122, 140, 30, 42))
	r.vak("bogen", Rect2(78, 54, 70, 32))
	r.vak("klok", Rect2(116, 88, 42, 52))
	r.vak("poot", Rect2(162, 202, 20, 26))
