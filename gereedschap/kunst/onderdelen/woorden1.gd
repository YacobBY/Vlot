# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## Plaatjes van woorden, deel 1 (Los "het lege bord" en Hup): staat het woord er, dan staat het ding er. Elke plaat heet precies zoals het woord, is ongeveer 48 x 48
## kunstpixels (hoogstens 64), heeft geen achtergrond en neemt zijn eigen schaduw mee. Voetpunt: midden op de vloer.
##   ./bak.sh woorden1       deel 1, de lijst: de dingen, en de dieren die hier zelf getekend zijn
##   ./bak.sh woorden1b      deel 1, de lijst: de dieren die er al waren (kat, vos, hond ...): die hebben hun eigen kleuren, en een vel heeft er hoogstens 256
##   ./bak.sh woorden1c      erbij: woorden uit de spelletjes van Hup en de verhalen van Los, en leeswoorden van drie en vier klanken
##   ./bak.sh woorden2       erbij: nog meer leeswoorden van Los (spel/spelletjes/gemeen/woorden.json), met de cijfers een tot zes en tien als dobbelstenen, en een mannetje dat laat zien hoe hij zich voelt
##   ./bak.sh woorden2b      erbij: de dieren die de andere tekenaars maakten, klein (koe, kip, haas ...; `kind` is het vosje)
##   ./bak.sh woorden3       erbij: woorden van twee tot vijf stukken (tijger, krokodil, lieveheersbeestje), kleuren, familie, wat je doet (loop, zing, slaap), en de laatste leeswoorden van Los.
##                           Sommige woorden krijgen hetzelfde plaatje: lees en lezen, zie en kijk, oud en opa (in `tabel` van groep21 en 22).
##                           Dit vel is groot: als de computer druk is, zet er BAK_TIJD=120 voor
## Geen plaat heet naar een woord dat ook een kindernaam is (rob, mees, bas, toon): in Los krijgt een kind dat zo heet op het lege bord zijn eigen beestje (NAMEN in bord.gd). Daarom zeehond, koolmees en contrabas.
## Geen woord staat in twee vellen. Los zoekt in alle zes, Hup in woorden1, 1b en 1c.
## De modellen staan per groep van ongeveer vijfentwintig in onderdelen/woorden/groep<nr>.gd; hoe ze getekend worden staat in onderdelen/woorden/klei.gd.
## Alleen kijken, zonder iets in kast/ te veranderen:  WOORDEN=vis,boom BAK_UIT=<map> ./bak.sh woorden1
const Teken := preload("res://kern/teken.gd")
const GROEPEN := ["groep1", "groep2", "groep3", "groep4", "groep5", "groep6"]

static func bak(uit: String) -> void: maak(uit, "woorden1", GROEPEN)

static func maak(uit: String, naam: String, groepen: Array, tegelijk := 5) -> void:
	var tabel := {}
	for g: String in groepen: if FileAccess.file_exists("res://onderdelen/woorden/%s.gd" % g): tabel.merge(load("res://onderdelen/woorden/%s.gd" % g).tabel())
	var alleen := OS.get_environment("WOORDEN")
	var namen: Array = tabel.keys()
	if alleen != "": namen = namen.filter(func(n: String) -> bool: return n in alleen.split(","))
	var uitkomst: Array = []
	uitkomst.resize(namen.size())
	var een := func(i: int) -> void: uitkomst[i] = (tabel[namen[i]] as Callable).call()
	if tegelijk < 2: for i in namen.size(): een.call(i)                # dieren laden zelf scripts, en dat mag niet in een eigen draad
	else: WorkerThreadPool.wait_for_group_task_completion(WorkerThreadPool.add_group_task(een, namen.size(), tegelijk))
	var platen := {}
	for i in namen.size():
		if uitkomst[i] == null: push_error("%s: %s is leeg" % [naam, namen[i]])
		else:
			platen[namen[i]] = uitkomst[i]
			var g: Vector2i = uitkomst[i].img.get_size()
			if g.x > 64 or g.y > 64: print("MELDING %s is groot: %d x %d" % [namen[i], g.x, g.y])
	var at := Teken.atlas(platen)
	Teken.bewaar(at[0], uit + "/%s.png" % naam)
	var r := PackedStringArray()
	for n: String in at[1]: r.append("  " + JSON.stringify(n) + ":" + JSON.stringify(at[1][n], "", false))
	var f := FileAccess.open(uit + "/%s.json" % naam, FileAccess.WRITE)
	f.store_string("{\n \"platen\":{\n" + ",\n".join(r) + "\n }\n}\n")
	f.close()
