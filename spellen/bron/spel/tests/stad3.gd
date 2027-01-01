# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Rekent de stad van verhaal 3 na: waar gaat de stad heen met deze kop?      godot --headless --path spel --script res://tests/stad3.gd
##   1. elke kop van de schrijver heeft een plek, een bericht, en woorden die je echt kunt knippen     2. elk tafereel gaat open op zijn plek, en iedereen die er staat heeft een zin die bestaat
##   3. zesduizend willekeurige koppen uit de stukken van verhaal 3: altijd een bericht, nooit twee keer achter elkaar hetzelfde, en altijd een tafereel dat er is
const WIL := {"Papegaai!": "gracht:papegaai", "Waar is het brood?": "gracht:vragen", "Lantaarn gemaakt": "kade:ladder", "Hoi": "kade:hoi", "Vergadering verplaatst": "stadhuis:rij", "Wind oost": "kade:zee", "Krant van vandaag": "gracht:vergelijken", "Ik schrijf": "gracht:lezen", "Brood!": "kade:rij", "Twaalf munten": ""}
const TAFEREEL := {
	"gracht": ["lezen", "vragen", "vergelijken", "hoed", "lijst", "eenden", "munten", "papegaai", "stil", "rustig"],
	"kade": ["pont", "rij", "zee", "hoi", "ladder", "ladder_op", "regen"], "stadhuis": ["reiger", "rij"], "brug": ["kk", "dd", "nacht"]}
var mis := 0

func _initialize() -> void:
	await process_frame
	Stad.verhaal = 3
	var bekend := func(t: String) -> bool: return t.contains(":") and t.get_slice(":", 1) in TAFEREEL.get(t.get_slice(":", 0), [])
	for k: String in WIL:
		var u := Stad.lees_tekst(k)
		_zeg(str(u.get("toneel", "")) == WIL[k] and (WIL[k] != "" or int(u.get("verhaal", 1)) != 3), "%s -> %s (wil %s)" % [k, u.get("toneel", "-"), WIL[k]])
	var gevolgen := Stad.gevolgen()
	for h: int in Stad3.TONEEL:
		for k: String in Stad3.TONEEL[h]:
			var u := Stad.lees_tekst(k)
			_zeg(u.get("verhaal", 0) == 3 and u["toneel"] == Stad3.TONEEL[h][k], "kop van de schrijver: %d %s -> %s" % [h, k, u.get("toneel", "-")])
			_zeg(bekend.call(Stad3.TONEEL[h][k]), "onbekend tafereel: " + Stad3.TONEEL[h][k])
			_zeg(Stad2.zelfde(Stad.sleutel(k), gevolgen.get(str(h), {})) != "", "geen bericht van de schrijver: %d %s" % [h, k])
		for k: String in gevolgen.get(str(h), {}): _zeg(Stad2.zelfde(Stad.sleutel(k), Stad3.TONEEL[h]) != "", "geen plek: %d %s" % [h, k])
	for t: String in Stad3.TEKST: _zeg(bekend.call(t), "bericht zonder tafereel: " + t)
	for o: String in Stad3.OVER: _zeg(bekend.call(o) and Stad3.TEKST.has(o), "onderwerp zonder tafereel of bericht: " + o)
	_zinnen()

	var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/stukken.json"))["stukken"]
	var woorden: Array[String] = []
	for id: String in s: if int(s[id]["hoofdstuk"]) > 10: for regel: String in s[id]["tekst"]: for w in regel.split(" "): if Stad.kaal(w) != "": woorden.append(w)
	seed(12)
	var telt := {}
	var eerder: Array = []
	for i in 6000:
		var kop: Array = []
		for n in randi_range(1, Stad.MAX_WOORDEN): kop.append({"w": woorden.pick_random(), "q": randf() < 0.05})
		if randf() < 0.3: kop.append(["!", "?"].pick_random())
		var u := Stad.lees(kop, {"foto": ["", "zee", "fles", "papegaai"].pick_random()})
		var t := str(u.get("toneel", "verhaal %d" % int(u.get("verhaal", 1))))
		telt[t] = int(telt.get(t, 0)) + 1
		var g := Stad.gevolg(u, 11 + i % 5, eerder)
		_zeg(not (g == "" or g.contains("{") or g.contains("null")), "bericht: %s -> %s" % [u["kop"], g])
		_zeg(Stad.sjabloon == "" or eerder.is_empty() or Stad.sjabloon != eerder[-1], "twee keer achter elkaar: %s" % g)
		if u.has("toneel"): _zeg(bekend.call(t), "onbekend tafereel: %s -> %s" % [u["kop"], t])
		if i % 300 == 0: print("   ", t, "   ", u["kop"], "  ->  ", g)
		if Stad.sjabloon != "": eerder = (eerder + [Stad.sjabloon]).slice(-14)
	print("6000 willekeurige koppen: ", telt)
	print("STAD3 GOED" if mis == 0 else "STAD3 MIS: %d" % mis)
	quit(0 if mis == 0 else 1)

func _zeg(goed: bool, t: String) -> void:
	if goed: return
	mis += 1
	if mis < 40: print("MIS ", t)

## Wie er in een tafereel staat, zegt iets dat bestaat en dat bij hem hoort: dit leest het script van de ochtend na.
func _zinnen() -> void:
	var alle := Zinnen.alle()
	var re := RegEx.create_from_string("_mens\\(\"([a-z0-9]+)\", Vector2\\([^)]*\\), -?\\d+, \"([a-z_0-9]+)\"")
	var tekst := FileAccess.get_file_as_string("res://kern/ochtend3.gd")
	var n := 0
	for m in re.search_all(tekst):
		n += 1
		var wie := m.get_string(1)
		var id := m.get_string(2)
		_zeg(alle.has(id), "zin bestaat niet: " + id)
		if alle.has(id): _zeg(str(alle[id]["wie"]) == wie, "%s zegt een zin van %s: %s" % [wie, alle[id]["wie"], id])
	_zeg(n > 25, "te weinig dieren gevonden in ochtend3.gd: %d" % n)
	print("%d dieren met een zin in de taferelen" % n)
