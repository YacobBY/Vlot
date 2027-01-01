# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Rekent de machine van Bever na, zonder beeld:  godot --headless --path spel --script res://spelletjes/tests/rekenproef.gd
## Elk bouwvel moet lukken als je doet wat er staat, en elke stap die je anders doet moet iets anders opleveren (anders is dat woordje er voor niets).
const R := preload("res://spelletjes/machine/rekenaar.gd")
const V := preload("res://spelletjes/machine/recepten.gd")
func _initialize() -> void:
	var mis := 0
	for r: Dictionary in V.ALLE:
		for regent: bool in ([false, true] if r.get("weer", false) else [false]):
			var s := V.bedoeld(r, regent)
			var goed := R.reken(s)
			print("%-8s %s -> %s   [%s]" % [r["id"], "regen" if regent else "", R.samen(goed["komt"]), R.machine_naam(goed)])
			if V.waar_niet(r, s, regent) != -1:
				print("  MIS: volgens de lijst klopt stap %d niet" % (V.waar_niet(r, s, regent) + 1))
				mis += 1
			if goed["komt"].is_empty(): mis += 1
			# haal van elke stap het verschil weg: dan moet er iets anders uitkomen
			for anders: Dictionary in _anders(r, s):
				var u := R.reken(anders["s"])
				var zelfde := R.gelijk(goed, u)
				print("    %-28s %s%s" % [anders["wat"], "ZELFDE! " if zelfde else "", R.samen(u["komt"]) if not u["komt"].is_empty() else "niets (blijft %d, eraf %d)" % [u["blijft"].size(), u["eraf"].size()]])
				if zelfde: mis += 1
	print("REKENPROEF ", "GOED" if mis == 0 else "MIS %d" % mis)
	quit(0 if mis == 0 else 1)

func _anders(r: Dictionary, s: Dictionary) -> Array:
	var uit := []
	var erbij: Array = r["dingen"].duplicate()
	for e: Dictionary in s["erin"]: erbij.erase(e["ding"])
	if not erbij.is_empty(): uit.append(_maak(s, "alles erin (%s erbij)" % erbij[0], func(q: Dictionary) -> void: q["erin"].append({"ding": erbij[0], "lamp": false, "in": true})))
	uit.append(_maak(s, "wiel andersom", func(q: Dictionary) -> void: q["wiel"] = -q["wiel"]))
	uit.append(_maak(s, "wiel een halve slag verder", func(q: Dictionary) -> void: q["wiel"] += 1 if q["wiel"] < 4 and q["wiel"] > 0 else -1))
	uit.append(_maak(s, "een minder erin", func(q: Dictionary) -> void: q["erin"].pop_back()))
	if s["lamp"]: uit.append(_maak(s, "lamp eerder aan", func(q: Dictionary) -> void: for e: Dictionary in q["erin"]: e["lamp"] = true))
	if s["plek"]["in"] != "": uit.append(_maak(s, "niets in de kist", func(q: Dictionary) -> void: q["plek"]["in"] = ""))
	uit.append(_maak(s, "geen trechter", func(q: Dictionary) -> void: for e: Dictionary in q["erin"]: e["in"] = false))
	if s["wiel"] > 0: uit.append(_maak(s, "zonder uitgang", func(q: Dictionary) -> void:
		q["plek"]["links"] = ""
		q["plek"]["rechts"] = ""))
	if r["id"] == "lied": uit.append(_maak(s, "andere volgorde", func(q: Dictionary) -> void: q["erin"].reverse()
		))
	return uit

func _maak(s: Dictionary, wat: String, f: Callable) -> Dictionary:
	var q := s.duplicate(true)
	f.call(q)
	return {"wat": wat, "s": q}
