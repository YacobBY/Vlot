# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Bewaakt het recept: wat een woord geeft mag niet zomaar veranderen, want een pluisje blijft bij een kind wonen. Zie LEESMIJ.md.
##   godot --headless --path gereedschap/pluis --script res://toets.gd
const P := preload("res://pluis.gd")

## woord: [lijf, kleur, kleur van zijn buik, kop]
const ZO := {
	"miep": ["muffin", "biet", "", "pluimstaart"], "zoot": ["zak", "rood", "", "takjes"], "boek": ["bol", "groen", "", "konijnenoren"], "ijs": ["iglo", "grijs", "", "sprieten"],
	"Mila": ["muffin", "biet", "paars", "alpacakuif"], "Lina": ["lat", "biet", "paars", "alpacakuif"], "Zoë": ["zak", "rood", "melk", "eekhoornoren"], "Chloé": ["citroen", "rood", "melk", "eekhoornoren"],
	"één": ["ei", "geel", "", "neushoorntje"], "Yusuf": ["yeti", "azuur", "purper", "flaporen"], "Romy": ["rups", "rood", "biet", "yakhoorns"], "Julia": ["jurk", "azuur", "paars", "alpacakuif"],
	"lachen": ["lat", "zalm", "melk", "neushoorntje"], "slang": ["sliert", "zalm", "", "slangenstaart"], "pech": ["peer", "melk", "", "zachte kraag"], "zzz": ["zak", "stil", "", "zebramanen"],
	"haai": ["hooiberg", "paars", "biet", "i-stip"], "ui": ["ufo", "bruin", "", "i-stip"], "me": ["muffin", "melk", "", "eekhoornoren"], "nu": ["nest", "azuur", "", "uilenpluimen"]}

func _initialize() -> void:
	var mis := 0
	for w: String in ZO:
		var r := P.recept(w)
		var q := [r["lijf"], r["kleur"], r["buik"], r["kop"]]
		if q != ZO[w]: mis += 1; print("MIS %s: %s en niet %s" % [w, q, ZO[w]])
	for w in ["", " ", "123", "a", "B", "qqq", "زين", "Łukasz", "x-x", "aardappelsoepterrinedeksel"]:          # alles mag, en er komt altijd een heel beestje
		var g := P.beeld(w, "staan").get_used_rect().size
		if g.x < 16 or g.y < 16: mis += 1; print("MIS '%s' geeft iets van %s" % [w, g])
	if P.beeld("miep", "blij", 1).get_data() != P.beeld("MIEP!", "blij", 1).get_data(): mis += 1; print("MIS: miep is niet twee keer hetzelfde")
	var v := P.vel("zoot")
	if (v["img"] as Image).get_size() != Vector2i(256, 256) or v["platen"].size() != 16: mis += 1; print("MIS: het vel klopt niet")
	for l: String in P.LIJVEN: if not P.VORMEN.has(P.LIJVEN[l]): mis += 1; print("MIS: geen vorm voor ", P.LIJVEN[l])
	for l: String in P.KOPPEN: if not P.new().has_method("_kop_" + (P.KOPPEN[l] as String).replace("-", "_").replace(" ", "_")): mis += 1; print("MIS: geen kop voor ", P.KOPPEN[l])
	print("KLAAR: %s" % ("alles goed" if mis == 0 else "%d keer mis" % mis))
	quit(mini(mis, 1))
