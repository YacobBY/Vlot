# SPDX-License-Identifier: GPL-3.0-or-later
class_name Weggetje
extends RefCounted
## De kleine dingen om te vinden op het weggetje langs de beek, in elk hoofdstukje dat daar speelt: elke stapsteen een toon, de put, het brievenbusje, en het huis van Das in de verte.
##   Weggetje.klaar()            voor r.begin("beekweg"): zet ze op de plek          Weggetje.tik(r, id) -> true = dit was er een van
const TONEN := [0, 2, 4, 7, 9]           ## de stapstenen, van laag naar hoog
const SCHOORSTEEN := Vector2(198, 70)

const KIJKT := [{"schud": 1, "ms": 260}, {"wacht": 500}, {"geluid": "plons", "deeltjes": "druppel"}, {"wacht": 300}, {"beeld": "put#1", "ms": 500}, {"beeld": "put#2", "ms": 1700, "geluid": "kwaak"}, {"beeld": "put#1", "ms": 260}, {"beeld": "put#0", "ms": 100}]
## put_vol = in Boot staat alles onder water: de kikker zit dan op het dak (hoofdstuk3.gd), en komt niet ook nog uit de put kijken
static func klaar(extra: Array = [], put_vol := false) -> void:
	var p := Platen.plek("beekweg")
	if not p.get("hup", false):
		p["hup"] = true
		for i in 5: p["grapjes"].append({"id": "steen%d" % (i + 1), "ding": "steen%d" % (i + 1), "doet": [{"wacht": 60}]})
		p["grapjes"].append({"id": "dashuis", "vlak": [184, 72, 48, 44], "doet": [{"wacht": 60}]})
		for g: Dictionary in p["grapjes"]:
			match g["id"]:
				"put":                                        # de emmer valt, heel lang; en de derde keer komt er iemand kijken wie dat steeds doet
					g["geluid"] = ""
					g["doet"] = [{"schud": 1, "ms": 260}, {"wacht": 700}, {"geluid": "plons", "deeltjes": "druppel"}, {"wacht": 400}]
					g["derde"] = KIJKT
				"busje": g["derde"] = [{"schud": 2, "geluid": "klik"}, {"wacht": 250}, {"schud": 2, "geluid": "klik"}]
	for g: Dictionary in p["grapjes"]: if g["id"] == "put": g["derde"] = g["doet"] if put_vol else KIJKT
	p["grapjes"] = p["grapjes"].filter(func(g: Dictionary) -> bool: return not g.get("even", false))      # wat alleen bij een ander hoofdstukje hoorde
	for g: Dictionary in extra: p["grapjes"].append(g.merged({"even": true}))

static func tik(r: Regie, id: String) -> bool:
	if id.begins_with("steen"):
		var n := int(id.right(1)) - 1
		Geluid.toon("noot_1", TONEN[n], -2.0)
		if n == 4 and r.op_plek(): r.wereld.speel_grapje("vis")
		return true
	if id == "dashuis" and r.op_plek():
		r.hoor("lepel")
		r.wereld.deeltjes().strooi("stof", SCHOORSTEEN, 4, 5.0)
		return true
	return id in ["put", "busje", "blad", "vis", "riet"]
