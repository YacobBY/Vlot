# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Rekent de stad na: wat doet hij met deze koppen?      godot --headless --path spel --script res://tests/stad.gd
##   1. de twaalf koppen uit de tabel van de schrijver (verhalen/uitgeschreven/bron-1.md), en een rij andere
##   2. elk woord uit de stukken staat in de lijst (verhaal/woorden.json), of mag ontbreken
##   3. duizenden willekeurige koppen uit de stukken: altijd een tafereel dat bestaat, en nooit iets buiten de maat
const WIL := {
	"Beest in gracht!": ["bang"], "Beest in gracht?": ["kijken"], "„Beest” in gracht": ["beledigd", "meeuw"], "Beest in gracht": ["half"], "Monster in gracht!": ["handel"], "Groot gevaar in gracht": ["bang"],
	"Geen gevaar!": ["bang"], "Geen eend": ["eenden", "eend"], "Fiets in gracht": ["fietsen"], "Burgemeester niet bereikbaar": ["burgemeester"], "Bult in het water": ["rustig"], "Niemand weet iets": ["rustig"], "Gast hoorde plons": ["luisteren"],
	"Geen beest in gracht": ["rustig"], "Misschien beest in gracht": ["kijken"], "Bijna beest in gracht": ["kijken"], "Tak in gracht": ["rustig"], "Boomstam in gracht!": ["rustig"], "Monster in hotel!": ["hotel"], "Niets gezien!": ["kijken"], "Geen beest! Wel feest!": ["kijken"], "Gracht in beest!": ["half", "kijken", "bang"],
	"Beest eet Otter!": ["bang", "otter"], "Otter eet beest": ["kijken", "rustig"], "Meeuw schiet beest": ["beledigd", "meeuw"], "de van het": ["schouders"], "": ["vrij"], "?": ["schouders"], "Monster slaapt in hotel": ["half", "kijken"],
	"Lief beest in gracht": ["kijken"], "Reusachtig beest in gracht": ["bang"], "Beest niet in gracht": ["kijken"], "„Gevaar”": ["beledigd", "reiger"], "Meeuw liegt": ["beledigd", "meeuw"], "Geen beest!": ["half", "bang"],
	"Monster maakt Monding mal": ["handel"], "Iets in gracht": ["kijken"], "Iets donkers in gracht!": ["half", "bang", "kijken"], "Schoen gevonden": ["rustig"], "Er zit niks in": ["rustig"], "Van gevaar is geen sprake?": ["kijken"], "Van gevaar is geen sprake!": ["bang"], "Van gevaar is geen sprake": ["rustig"], "Monster was tak": ["rustig"], "Beest is weg!": ["kijken"], "Pont vaart weer": ["rustig"], "Pontbaas is bang": ["rustig"], "Negen kruimels": ["rustig", "schouders"], "Brood op aan overkant": ["rustig"], "Boomstam in gracht?": ["kijken", "rustig"], "Mevrouw zag bult": ["rustig"]}
const MAG := ["bang", "handel", "half", "kijken", "beledigd", "eenden", "fietsen", "burgemeester", "luisteren", "hotel", "rustig", "schouders", "vrij"]

func _initialize() -> void:
	await process_frame
	var mis := 0
	for k: String in WIL:
		var u := Stad.lees_tekst(k)
		var goed: bool = u["tafereel"] in WIL[k] and (WIL[k].size() < 2 or WIL[k][1] in MAG or u["wie_boos"] == WIL[k][1])
		if not goed: mis += 1
		print("%s %-30s %-12s bang %.1f nieuws %.1f boos %.1f %-8s %-12s verkocht %d roep %d%s" % ["  " if goed else "MIS", u["kop"] if u["kop"] != "" else "(leeg)", u["tafereel"], u["bang"], u["nieuws"], u["boos"], u["wie_boos"], u["grap"], u["verkocht"], u["roep"], " eerlijk" if u["eerlijk"] else ""])
	# elk woord uit de stukken
	var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/stukken.json"))["stukken"]
	var onbekend := {}
	var woorden: Array[String] = []
	for id: String in s: for regel: String in s[id]["tekst"]: for w in regel.split(" "):
		if Stad.kaal(w) == "": continue
		woorden.append(w)
		if not Stad.kent(w): onbekend[Stad.kaal(w)] = true
	print("ONBEKEND (tellen niet mee): ", " ".join(PackedStringArray(onbekend.keys())))
	# zonder kop, en nooit twee keer hetzelfde bericht achter elkaar
	for q: Array in [["Volgens mij is het een beest.", "", ["kijken", "half"]], ["", "bult", ["kijken"]], ["", "", ["vrij"]]]:
		var u := Stad.lees([], {"zin": q[0], "foto": q[1]})
		if not u["tafereel"] in q[2]: mis += 1
		print("%s zonder kop: %s | %s -> %s: %s" % ["  " if u["tafereel"] in q[2] else "MIS", q[0], q[1], u["tafereel"], Stad.gevolg(u, 1)])
	var eerder: Array = []
	for k: String in ["De van het", "Uit bij ook", "Zo snel gewoon", "Er zit niks in", "Niks gezien", "Monster mag!", "Beest mag", "Weer toen"]:
		var t := Stad.gevolg(Stad.lees_tekst(k), 1, eerder)
		var dubbel: bool = Stad.sjabloon in eerder or t == ""
		if dubbel: mis += 1
		print("%s %s -> %s" % ["MIS" if dubbel else "  ", k, t])
		eerder.append(Stad.sjabloon)
	# de eerste letters van de advertentie, op de smalste telefoon
	var v: Node = load("res://ui/vel.gd").open("advertentie")
	v.leg(Vector2(340, 420))
	var eerste := "".join(PackedStringArray(v.eerste.map(func(q: Array) -> String: return str(q[0]).to_upper())))
	var moet: String = str(load("res://ui/vel.gd").los()["eerste_letters"]).replace(" ", "")
	print("EERSTE LETTERS ", eerste, " ", "goed" if eerste == moet else "MIS, moet %s zijn" % moet)
	if eerste != moet: mis += 1
	v.free()
	# willekeurige koppen
	var telt := {}
	seed(7)
	for i in 6000:
		var kop: Array = []
		for n in randi_range(1, Stad.MAX_WOORDEN): kop.append({"w": woorden.pick_random(), "q": randf() < 0.06})
		if randf() < 0.3: kop.append(["!", "?"].pick_random())
		var u := Stad.lees(kop)
		telt[u["tafereel"]] = int(telt.get(u["tafereel"], 0)) + 1
		var g := Stad.gevolg(u, 1 + i % 5)
		if g == "" or g.contains("{") or g.contains("null"):
			mis += 1
			print("MIS bericht: ", u["kop"], " -> ", g)
		elif i % 400 == 0: print("   bericht  ", u["kop"], "  ->  ", g)
		if not u["tafereel"] in MAG or u["bang"] < 0.0 or u["bang"] > 3.0 or u["nieuws"] < 0.0 or u["nieuws"] > 3.0 or is_nan(u["bang"]) or u["verkocht"] < 0:
			mis += 1
			print("MIS ", u)
	print("6000 willekeurige koppen: ", telt)
	print("STAD GOED" if mis == 0 else "STAD MIS: %d" % mis)
	quit(0 if mis == 0 else 1)
