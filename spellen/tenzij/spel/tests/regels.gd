# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## De regelmachine, zonder beeld:  godot --headless --path spel --script res://tests/regels.gd
## Telt van elke regel alle uitwegen na (minstens drie, ook als er al twee gaten dicht zijn), en kijkt of een strookje echt geldt.
var TAS: Array = []                      ## de echte zak van het begin, en wat er op straat staat
var mis := 0
func ok(goed: bool, wat: String) -> void:
	if not goed: mis += 1
	print("goed  " if goed else "MIS   ", wat)

func _initialize() -> void:
	var R: GDScript = load("res://kern/regels.gd")
	var L: Dictionary = R.LEEG
	TAS = R.alles()["zak"] + R.alles()["op_straat"].values()
	for id: String in R.alles()["regels"]:
		if R.regel(id).has("verhaal"): continue                          # de bordjes van de Sluiskade zijn geen raadsels op zichzelf
		R.geleerd = {}
		var w: String = R.regel(id)["leert"]
		var eerst: Array = R.uitwegen(id, TAS)
		ok(eerst.size() >= 3, "%s: %d uitwegen: %s" % [id, eerst.size(), ", ".join(eerst.map(func(q: Array) -> String: return str(q[0].get("ding", "benen %s" % q[0].get("benen")))))])
		ok(not R.mag(id, L), "%s: wie niets doet mag niet" % id)
		for i in 9:                       # een gat vinden, dicht, en het volgende
			var nu: Array = R.uitwegen(id, TAS)
			if R.is_vol(w): break
			R.leer(w, nu[0][0], TAS)
			if not R.is_vol(w): ok(not R.mag(id, nu[0][1]), "   dicht: %s" % R.tekst(w))
		if eerst.size() > 2: ok(R.geleerd[w].size() >= 3, "%s: na twee strookjes was er nog een uitweg" % id)
		if R.is_vol(w): ok(R.mag(id, L), "   en wie alles uitleest mag: %s" % R.tekst(w))
	R.geleerd = {}
	# wat Puntkomma zegt als het net niet klopt
	ok(R.bijna("hoed", L.merged({"boven": "kussen"}, true)) == "Een kussen heeft geen rand; ik heb gevoeld.", R.bijna("hoed", L.merged({"boven": "kussen"}, true)))
	ok(R.bijna("hoed", L.merged({"boven": "emmer"}, true)) == "", "een emmer klopt gewoon: dan zegt hij niets")
	R.leer("hoed", {"ding": "emmer"}, TAS)
	ok(R.bijna("hoed", L.merged({"boven": "emmer"}, true)) == "Een emmer telt niet meer; dat hangt er nu bij.", R.bijna("hoed", L.merged({"boven": "emmer"}, true)))
	ok(R.bijna("boom", L.merged({"benen": 1}, true)).begins_with("Een been"), R.bijna("boom", L.merged({"benen": 1}, true)))
	ok(R.bijna("staan", L) != "" and R.bijna("staan", L.merged({"benen": 1}, true)) == "", R.bijna("staan", L))
	R.geleerd = {}
	for q: Array in [[{"benen": 1, "voet": "bal", "boven": "vis", "hand": "hond"}, "Het is verboden om op een been op een bal te staan met een vis boven je hoofd en een hond in je hand."], [{"benen": 0, "voet": "kussen", "boven": "emmer"}, "Het is verboden om plat op een kussen te liggen met een emmer boven je hoofd."], [{"voet": "slee", "hand": "veer", "boven": "bel"}, "Het is verboden om op een slee te staan met een bel boven je hoofd en een veer in je hand."]]:
		ok(R.verbod(L.merged(q[0], true)) == q[1], R.verbod(L.merged(q[0], true)))
	# wat het verhaal nodig heeft
	ok(R.mag("paraplu", L.merged({"boven": "reiger"}, true)), "Reiger boven je hoofd is een paraplu")
	ok(not R.klopt("paraplu", L.merged({"boven": "puntkomma"}, true)), "Puntkomma is geen voorwerp")
	ok(R.klopt("schuilparaplu", L.merged({"benen": 1, "voet": "puntkomma"}, true)) and not R.klopt("schuilparaplu", L.merged({"benen": 1, "voet": "plant"}, true)), "iemand onder je, op een been: dan ben je een paraplu; met een plant niet")
	ok(R.klopt("handschoen", L.merged({"hand": "puntkomma"}, true)), "om een hand: dan ben je een handschoen")
	ok(R.klopt("niemand", L.merged({"naam": "niemand"}, true)), "niemand is wie zo op zijn formulier staat")
	ok(not R.klopt("overig", L), "overig is op")
	R.leer("rij", {"ding": "vis"}, TAS)
	ok(not R.klopt("rij", L.merged({"hand": "vis"}, true)) and R.klopt("rij", L.merged({"hand": "vis", "boven": "hond"}, true)), "een vis telt niet mee, maar de hond ernaast nog wel")
	R.geleerd = {}
	for id: String in R.alles()["dingen"]: ok(R.een(id).begins_with("een "), "%s heeft een naam: %s" % [id, R.een(id)]) if not R.een(id).begins_with("een ") and not R.een(id).begins_with("twee ") else null
	print("REGELS GOED" if mis == 0 else "REGELS: %d MIS" % mis)
	quit(0 if mis == 0 else 1)
