# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Rekent bij elke kop elke greep uit de woorden na: bestaat elk dier, elke houding en elk ding, en is er iemand die er iets van vindt?  Met "vel" erachter: een vel met foto's.
const Koppen := preload("res://spelletjes/schrappen/koppen.gd")
const Vel := preload("res://spelletjes/gemeen/vel.gd")
const KIES := {
	"water": ["", "bijna", "burgemeester", "in het water", "bijna in het water", "gevallen bijna", "water gevallen|", "burgemeester water|"],
	"brood": ["", "oud brood naar hongerige", "oud brood naar", "bakker", "naar hongerige meeuwen", "gooit oud brood naar hongerige meeuwen", "gooit brood naar hongerige meeuwen", "oud brood"],
	"krant": ["", "hele krant van", "hele", "eet", "eet hele krant van buurman", "eet van buurman op", "geit eet hele krant van", "van buurman op"],
	"reiger": ["", "drie uur lang", "helemaal niets", "lang helemaal niets", "zegt drie uur helemaal niets", "zegt drie uur lang", "reiger zegt drie uur lang", "drie uur lang helemaal niets"],
	"piano": ["", "met een poot op", "zware piano met", "tilt", "wezel tilt zware", "wezel", "tilt zware piano", "zware piano met een poot op"],
	"ring": ["", "maar brengt hem netjes terug", "ring uit maar brengt hem netjes terug", "ring uit etalage maar brengt netjes terug", "ring uit etalage maar netjes", "steelt", "steelt ring uit etalage maar brengt hem netjes", "ekster maar brengt hem netjes terug"],
	"brug": ["", "niet", "vandaag niet open", "vandaag niet open voor grote boot", "open voor grote boot", "grote niet", "brug gaat vandaag niet open voor", "vandaag niet open voor"],
	"zeehond": ["", "al dagen bed van", "van burgemeester", "slaapt al dagen", "slaapt al dagen in bed van", "al dagen in bed van burgemeester", "slaapt al dagen in bed van burgemeester", "zeehond slaapt al dagen in"],
	"storm": ["", "hoeden van", "storm blaast", "storm blaast hoeden van", "hoeden van hele markt", "blaast hoeden van hele markt", "de zee in", "hoeden van de zee in"],
	"kaas": ["", "vindt verloren koffer terug", "vindt koffer vol kaas terug", "vindt verloren koffer kaas terug", "vol kaas", "verloren koffer vol", "vindt verloren koffer vol kaas", "vos"],
	"friet": ["", "zak friet van", "zak friet van tafel bij", "zak friet", "friet van tafel bij snackbar", "zak friet van tafel bij snackbar", "meeuw pikt", "pikt zak friet"],
	"band": ["", "nooit", "nooit meer", "nooit meer zonder", "zonder zwemband", "meer zonder zwemband", "otter", "vaart nooit meer"],
	"pan": ["", "boze vis uit grote", "vis uit grote", "boze vis uit", "kok laat boze", "boze vis uit grote pan", "laat boze ontsnappen", "boze"],
	"broek": ["", "eigenaar van", "eigenaar van heel grote", "zoekt eigenaar van", "zoekt eigenaar van heel grote", "agent zoekt", "heel", "heel grote"],
	"kat": ["", "na dagen zoeken onder eigen bed gevonden", "gevonden", "na drie dagen zoeken onder eigen bed", "kat na drie dagen zoeken onder eigen", "onder eigen bed gevonden", "kat", "na drie dagen"],
}

func _initialize() -> void:
	if "vel" in OS.get_cmdline_user_args(): _vel.call_deferred()
	else:
		var fout := _reken()
		print("FOUTEN %d" % fout)
		quit(1 if fout else 0)

func _reken() -> int:
	var fout := 0
	var totaal := 0
	for k: Dictionary in Koppen.lijst():
		var w: PackedStringArray = (k["kop"] as String).split(" ")
		if w.size() != (k["soort"] as String).length():
			print("SOORT KLOPT NIET ", k["id"])
			fout += 1
		var lezers := {}
		for m in range(1, 1 << w.size()):
			var over := {}
			for i in w.size(): if m & (1 << i): over[w[i].to_lower()] = true
			var u: Dictionary = (k["beeld"] as Callable).call(over)
			totaal += 1
			lezers[u["lezer"][1]] = true
			if Vel.hoofd(u["lezer"][0]).is_empty():
				print("GEEN HOOFD ", k["id"], " ", u["lezer"][0]); fout += 1
			for d: Dictionary in u["delen"]:
				if d.has("teken"): continue
				if d.has("dier"):
					if Vel.dier(d["dier"]).is_empty():
						print("GEEN DIER ", d["dier"]); fout += 1
					elif not d.get("schim", false) and not Vel.kan(d["dier"], d["h"]) and not Vel.kan(d["dier"], str(d["h"]) + "A"):
						print("GEEN HOUDING ", k["id"], " ", d["dier"], " ", d["h"]); fout += 1
				elif Vel.ding(d["ding"]).is_empty():
					print("GEEN DING ", k["id"], " ", d["ding"]); fout += 1
		print("%-8s %3d grepen, %2d verschillende lezers" % [k["id"], (1 << w.size()) - 1, lezers.size()])
	print("samen ", totaal)
	return fout

func _vel() -> void:
	root.size = Vector2i(1060, 1520)
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	for i in 3: await process_frame
	var wie: PackedStringArray = OS.get_cmdline_user_args()
	var Toneel: GDScript = load("res://spelletjes/gemeen/toneel.gd")
	var vakken: Array = []
	var rij := 0
	for k: Dictionary in Koppen.lijst():
		if wie.size() > 2 and not k["id"] in wie: continue
		var kol := 0
		for weg: String in KIES[k["id"]]:
			var over := {}
			var los: PackedStringArray = weg.trim_suffix("|").split(" ", false)
			for w: String in (k["kop"] as String).split(" "):
				var erin := los.has(w.to_lower())
				if (not erin) if not weg.ends_with("|") else erin: over[w.to_lower()] = true
			var tekst := PackedStringArray()
			for w: String in (k["kop"] as String).split(" "): if over.has(w.to_lower()): tekst.append(w)
			var t: Control = Toneel.new()
			t.size = Vector2(252, 168)
			t.position = Vector2(4 + kol % 4 * 264, 4 + (rij + kol / 4) * 188)
			root.add_child(t)
			var u: Dictionary = (k["beeld"] as Callable).call(over)
			t.decor = u["decor"]
			t.weer = u.get("weer", "")
			t.zet(u["delen"], true)
			t.tijd = 1.3
			var l := Label.new()
			l.text = " ".join(tekst)
			l.position = t.position + Vector2(0, 167)
			l.add_theme_font_size_override("font_size", 12)
			l.add_theme_color_override("font_color", Color.BLACK)
			root.add_child(l)
			kol += 1
		rij += 2
	await create_timer(0.4).timeout
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(wie[1])
	quit()
