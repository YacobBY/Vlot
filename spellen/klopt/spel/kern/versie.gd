# SPDX-License-Identifier: GPL-3.0-or-later
class_name Versie
extends RefCounted
## Zet een toneel zoals een getuige het zegt. De gegevens staan bij de verklaring zelf (verhaal/vellen/<id>.json, onder "versie"):
##   "avond": true                                      het was nacht
##   "dingen": {"touw": false, "touw_kapot": true, "cel": "cel#1"}      weg, erbij, of een ander plaatje
##   "los": [{"id", "vel", "plaat", "px", "laag"}]      iets wat hier anders niet ligt
##   "dieren": [{"id", "plaat", "px" of "waar", "kijkt", "houding"}]
##   "gaten": [{"id", "dier" of "ding", "houding", "kijkt", "px", "past"}]      wat hij verzwijgt
##   "regen": "pijpen"                                  letterlijk waar
##   "klok": [12, 0]                                    hoe laat het is
static func zet(t: Toneel, g: Dictionary) -> void:
	for id: String in g.get("dingen", {}):
		var w: Variant = g["dingen"][id]
		if w is bool: t.toon(id, w)
		else:
			t.toon(id, true)
			t.beeld(id, str(w))
	for q: Dictionary in g.get("los", []): t.zet_ding(q["id"], str(q.get("vel", "klopt")), str(q["plaat"]), Vector2(q["px"][0], q["px"][1]), int(q.get("laag", -1)))
	for q: Dictionary in g.get("dieren", []):
		var waar: Variant = Platen.van_plek(t.plek, Vector2(q["px"][0], q["px"][1])) if q.has("px") else str(q.get("waar", ""))
		t.zet_dier(str(q["id"]), str(q.get("plaat", q["id"])), waar, int(q.get("kijkt", 0)), str(q.get("houding", "")))
	for q: Dictionary in g.get("gaten", []): t.zet_gat(str(q["id"]), q)
	t.regen(str(g.get("regen", "")))
	if g.has("klok"): t.zet_klok(int(g["klok"][0]), float(g["klok"][1]), KLOK, KLOK_LAAG)

const KLOK := Vector2(137.5, 115.5)      ## het midden van de wijzerplaat op het praatplein
const KLOK_LAAG := 1160
