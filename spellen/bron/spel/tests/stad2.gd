# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Rekent de stad van verhaal 2 na: wat doen de broers en de stad met deze koppen?      godot --headless --path spel --script res://tests/stad2.gd
##   1. wie er blij mee is en wie niet, en waar het over gaat     2. bij elke kop van de schrijver staat iets op de brug, en elke zin en elk dier daarin bestaat
##   3. zesduizend willekeurige koppen uit de stukken: altijd een bericht, altijd ramen die bestaan, en nooit twee keer achter elkaar hetzelfde
const WIL := {"Huib was er": [["huib"], ["siem"], ""], "Siem was er": [["siem"], ["huib"], ""], "Huib was er niet": [[], ["huib"], ""], "Siem en Huib op de brug": [["huib", "siem"], [], "brug"], "Allebei koppig": [[], ["huib", "siem"], "ruzie"],
	"Wie stond op de brug?": [[], [], "wachten"], "„Hij is niet gekomen”": [[], ["huib", "siem"], "wachten"], "Kletsnat!": [[], [], "weer"], "Sterren": [[], [], "sterren"], "Roeiboot voor twee": [[], [], "boot"], "Laatste tram": [[], [], "tram"], "Jas ruikt naar gracht": [[], [], "jas"], "Twee briefjes": [[], [], "briefje"], "De jas ruikt naar de gracht": [[], [], "jas"], "": [[], [], ""]}
var _b: GDScript
const DIER := ["meeuw", "reiger", "eend"]
func _initialize() -> void:
	await process_frame
	Stad.verhaal = 2
	_b = load("res://kern/brugochtend.gd")                        # pas laden als de autoloads er zijn
	var mis := 0
	for k: String in WIL:
		var u := Stad.lees_tekst(k)
		var goed: bool = u["voor"] == WIL[k][0] and u["tegen"] == WIL[k][1] and u["onderwerp"] == WIL[k][2]
		if not goed: mis += 1
		print("%s %-28s voor %-18s tegen %-18s %-9s %-10s verkocht %3d  %s  %s" % ["  " if goed else "MIS", u["kop"] if u["kop"] != "" else "(leeg)", u["voor"], u["tegen"], u["onderwerp"], u["soort2"], u["verkocht"], Stad2.toneel(u, 6)["r"], Stad.gevolg(u, 6)])
	var zinnen := Zinnen.alle()
	for h: int in Stad2.TONEEL: for k: String in Stad2.TONEEL[h]:
		var t := Stad2.toneel(Stad.lees_tekst(k), h)
		var u := Stad.lees_tekst(k)
		if not Stad.gevolgen()[str(h)].has(Stad.sleutel(u["kop"])) or t["r"] != Stad2.TONEEL[h][k]["r"]:
			mis += 1
			print("MIS kop van de schrijver: ", h, " ", k, " -> ", Stad.sleutel(u["kop"]))
		mis += _goed(t, zinnen, k)
	for h: String in ["6", "7", "8", "9", "10"]: for k: String in Stad.gevolgen()[h]: if not Stad2.TONEEL[int(h)].has(k):
		mis += 1
		print("MIS geen toneel: ", h, " ", k)
	var s: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://verhaal/stukken.json"))["stukken"]
	var woorden: Array[String] = []
	for id: String in s: if int(s[id]["hoofdstuk"]) > 5: for regel: String in s[id]["tekst"]: for w in regel.split(" "): if Stad.kaal(w) != "": woorden.append(w)
	seed(11)
	var telt := {}
	var eerder: Array = []
	for i in 6000:
		var kop: Array = []
		for n in randi_range(1, Stad.MAX_WOORDEN): kop.append({"w": woorden.pick_random(), "q": randf() < 0.05})
		if randf() < 0.3: kop.append(["!", "?"].pick_random())
		var u := Stad.lees(kop, {"foto": ["", "nachten", "brug"].pick_random()})
		telt[u["onderwerp"] if u["soort2"] == "" else u["soort2"]] = int(telt.get(u["onderwerp"] if u["soort2"] == "" else u["soort2"], 0)) + 1
		var g := Stad.gevolg(u, 6 + i % 5, eerder)
		if g == "" or g.contains("{") or g.contains("null") or Stad.sjabloon != "" and eerder.size() > 0 and Stad.sjabloon == eerder[-1]:
			mis += 1
			print("MIS bericht: ", u["kop"], " -> ", g)
		elif i % 300 == 0: print("   bericht  ", u["kop"], "  ->  ", g)
		if Stad.sjabloon != "": eerder = (eerder + [Stad.sjabloon]).slice(-14)
		mis += _goed(Stad2.toneel(u, 6 + i % 5), zinnen, str(u["kop"]))
	print("6000 willekeurige koppen: ", telt)
	print("STAD2 GOED" if mis == 0 else "STAD2 MIS: %d" % mis)
	quit(0 if mis == 0 else 1)

func _goed(t: Dictionary, zinnen: Dictionary, k: String) -> int:
	var fout: bool = str(t["r"]).length() != 2 or not _b.RAAM.has(t["r"][0]) or not _b.RAAM.has(t["r"][1]) or not _b.ZEGT.has(t["v"]) and t["v"] != "geen" or not t.has("b") or not zinnen.has(t["b"][1]) or not t["b"][0] in DIER or zinnen[t["b"][1]]["wie"] != t["b"][0]
	if fout: print("MIS toneel: ", k, " ", t)
	return int(fout)
