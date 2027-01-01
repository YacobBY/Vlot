# SPDX-License-Identifier: GPL-3.0-or-later
extends SceneTree
## Speelt alle spelletjes van Hup zonder beeld, veel te vlug, en zegt of ze van begin tot eind lopen:  gereedschap/kunst/spelletjes/proef.sh
var h: Node
var goed := true
func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	await process_frame
	load("res://hoofd.gd").rust = true
	h = load("res://hoofd.tscn").instantiate()
	root.add_child(h)
	for i in 5: await process_frame
	Engine.time_scale = 24.0
	for n: String in (a if not a.is_empty() else PackedStringArray(["stapstenen", "waslijn", "plakspoor", "put", "aftellen"])):
		await h.ga("spelletjes", {"spel": n})
		for i in 4: await process_frame
		var t0 := Time.get_ticks_msec()
		var uit: String = await call(n)
		print("%s  %s  %s  (%.1f s)" % ["goed" if uit == "" else "FOUT", n, uit, (Time.get_ticks_msec() - t0) / 1000.0])
		goed = goed and uit == ""
	quit(0 if goed else 1)
func s() -> Dictionary: return h.scherm.stand()
func v() -> Dictionary: return h.scherm.vlakken()
func op(wat: Callable, ms := 9000) -> bool:
	var tot := Time.get_ticks_msec() + ms
	while not wat.call():
		if Time.get_ticks_msec() > tot: return false
		await process_frame
	return true
func raak(p: Vector2, ja: bool) -> void:
	var e := InputEventScreenTouch.new()
	e.index = 0; e.pressed = ja; e.position = p
	h.scherm.spel._gui_input(e)
func tik(p: Vector2) -> void:
	raak(p, true)
	await process_frame
	raak(p, false)
	await process_frame
func veeg(van: Vector2, naar: Vector2) -> void:
	raak(van, true)
	for i in 10:
		await process_frame
		var e := InputEventScreenDrag.new()
		e.index = 0; e.position = van.lerp(naar, (i + 1) / 10.0)
		h.scherm.spel._gui_input(e)
	raak(naar, false)
	await process_frame

## Twee rondjes: eerst van elk woord een klop te veel of te weinig, dan goed.
func stapstenen() -> String:
	for ronde in 2:
		for w in 6:
			for poging in [1 if w % 2 else -1, 0]:
				if not await op(func() -> bool: return s()["fase"] == "klop"): return "komt niet aan de beurt: %s" % s()
				var n := maxi(1, int(s()["stukken"]) + poging)
				for i in n:                                  # allemaal in een beeld: op een drukke computer springt hij anders al tussen twee kloppen
					raak(v()["krul"].get_center(), true)
					raak(v()["krul"].get_center(), false)
				if int(s()["kloppen"]) != n: return "telt %s kloppen in plaats van %d" % [s()["kloppen"], n]
				var goed_: bool = n == int(s()["stukken"])
				var al: int = s()["kleed"]
				if not await op(func() -> bool: return s()["fase"] == "spring"): return "springt niet: %s" % s()
				if not await op(func() -> bool: return s()["fase"] in ["klop", "feest", "opnieuw"] and int(s()["kleed"]) == al + (1 if goed_ else 0)): return "na %d kloppen blijft het hangen: %s" % [n, s()]
				if goed_: break
		if not await op(func() -> bool: return s()["fase"] == "opnieuw"): return "geen picknick: %s" % s()
		await tik(v()["krul"].get_center())
		raak(v()["krul"].get_center(), true)
		for i in 3: await process_frame
		raak(v()["krul"].get_center(), false)
	return ""

## Alle acht de rijtjes, met tussendoor iets dat niet rijmt.
func waslijn() -> String:
	var had := {}
	for beurt in 60:
		if not await op(func() -> bool: return not s()["bezig"] and s()["hangt"] < s()["plekken"]): return "blijft bezig: %s" % s()
		had[s()["rijtje"]] = true
		if had.size() == 8 and int(s()["hangt"]) == int(s()["plekken"]) - 1: return ""
		var k: Dictionary = v()
		if not k.has("rijmt"): return "er ligt niets in de mand dat rijmt: %s" % s()
		var was: int = s()["hangt"]
		if beurt % 3 == 1 and k.has("anders"):
			await veeg(k["anders"].get_center(), k["lijn"].get_center())
			if not await op(func() -> bool: return not s()["bezig"]): return "Geit eet niet: %s" % s()
			if int(s()["hangt"]) != was: return "wat niet rijmt bleef hangen: %s" % s()
		else:
			await veeg(k["rijmt"].get_center(), k["lijn"].get_center())
			if not await op(func() -> bool: return int(s()["hangt"]) != was or int(s()["hangt"]) == int(s()["plekken"])): return "wat rijmt blijft niet hangen: %s" % s()
	return "maar %d rijtjes" % had.size()

## Alle vijf de klanken: eerst langs iets dat niet plakt, dan alles ophalen.
func plakspoor() -> String:
	var had := {}
	for beurt in 40:
		if not await op(func() -> bool: return not s()["bezig"] and s()["mee"] < 4): return "blijft bezig: %s" % s()
		had[s()["klank"]] = true
		var was: int = s()["mee"]
		var k: Dictionary = v()
		if was == 0 and beurt % 2 == 0 and k.has("rest"): await veeg(k["krul"].get_center(), k["rest"].get_center())
		for poging in 4:
			if s()["bezig"] or int(s()["mee"]) > was or not v().has("hoort"): break
			await veeg(v()["krul"].get_center(), v()["hoort"].get_center())
			await op(func() -> bool: return int(s()["mee"]) > was or h.scherm.spel.pad.is_empty(), 3000)
		if int(s()["mee"]) == was and not s()["bezig"]: return "het plakt niet: %s" % s()
		if had.size() == 5: return ""
	return "maar %d klanken" % had.size()

func put() -> String:
	for w in ["geit", "haas", "eend", "kat", "haan", "krul", "mic"]:
		if not await op(func() -> bool: return not s()["bezig"]): return "blijft bezig: %s" % s()
		await tik(v()[w].get_center())
		if not s()["bezig"]: return "%s roept niet" % w
		if w == "haan" and not await op(func() -> bool: return s()["kikker"]): return "er komt geen kikker"
	return "" if await op(func() -> bool: return not s()["bezig"]) else "blijft bezig"

## Tot iedereen zwemt, en ze er weer uit klimmen.
func aftellen() -> String:
	for beurt in 7:
		if not await op(func() -> bool: return not s()["bezig"] and int(s()["tel"]) == 0): return "begint niet opnieuw: %s" % s()
		if beurt == 6: return "" if int(s()["zwemt"]) == 0 else "ze komen er niet uit: %s" % s()
		var k: Array = v().keys().filter(func(n: String) -> bool: return n != "terug")
		if k.size() != 6 - beurt: return "er staan er %d" % k.size()
		for i in 5: await tik(v()[k[i % k.size()]].get_center())      # een ronde is vijf kloppen
		if not await op(func() -> bool: return int(s()["zwemt"]) == (beurt + 1) % 6 or int(s()["zwemt"]) == beurt + 1): return "springt niet: %s" % s()
	return ""
