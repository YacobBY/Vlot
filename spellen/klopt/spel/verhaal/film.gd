# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De film van zaak 1: wat elke strook laat zien, op papier. De dader is het witte knipsel, want nog niemand weet wie het was.
## Een strook begint in een toestand en eindigt in een andere (VAN en NAAR). Sluiten die niet op elkaar aan, dan verspringt het beeld: dat rekent regie.film uit.
const Trap := preload("res://verhaal/trap.gd")
const STROKEN := [
	{"id": "tik", "t": "Toen kwam er iemand van boven. Ik hoorde: tik. Stil. Tik. Stil."},
	{"id": "geit", "t": "Ik heb het doorgebeten, in drie happen, en daarna bleef het stil.", "kapot": true},
	{"id": "wacht", "t": "En boven heeft hij lang gewacht."},
	{"id": "twaalf", "t": "Vannacht om twaalf kwam iemand langs."},
	{"id": "sok", "t": "En om de klepel kwam een sok."},
	{"id": "bever", "t": "De trap was leeg. Ik kwam onderweg niets en niemand tegen.", "kapot": true},
	{"id": "boven", "t": "Naar boven heb ik niemand gehoord."},
	{"id": "meeuw", "t": "Nee, ik bracht hem naar zee.", "kapot": true},
	{"id": "boink", "t": "Een kwartier later sloeg de klok nog een keer. Dat was de laatste."}]
const VAN := {"twaalf": "buiten", "boven": "beneden", "wacht": "boven", "boink": "wacht", "sok": "geslagen", "tik": "sok"}
const NAAR := {"twaalf": "beneden", "boven": "boven", "wacht": "wacht", "boink": "geslagen", "sok": "sok", "tik": "weg"}
const GOED: Array[String] = ["twaalf", "boven", "wacht", "boink", "sok", "tik"]
const OMHOOG := [[Vector2(64, 316), 0], [Vector2(184, 242), 0], [Vector2(178, 222), 3], [Vector2(92, 168), 3], [Vector2(98, 146), 0], [Vector2(192, 90), 0], [Vector2(214, 72), 0]]
var r: Regie
var _mag := Callable()

func _init(regie: Regie) -> void: r = regie

## Speelt een strook; houdt op zodra `mag` nee zegt.
func speel(id: String, mag: Callable) -> void:
	_mag = mag
	match id:
		"twaalf": await _twaalf()
		"boven": await _trap(OMHOOG, 190.0, false)
		"wacht": await _wacht()
		"boink": await _boink()
		"sok": await _sok()
		"tik":
			var terug := OMHOOG.duplicate()
			terug.reverse()
			for i in terug.size(): terug[i] = [terug[i][0], 3 - int(OMHOOG[mini(OMHOOG.size() - i, OMHOOG.size() - 1)][1])]
			await _trap(terug, 150.0, true)
			if _ok(): r.hoor("deur")
		"geit": await _geit()
		"bever": await _bever()
		"meeuw": await _meeuw()

func _ok() -> bool: return r.op_plek() and _mag.call()
func _s(t: float) -> void: await r.pauze(t)

func _plek(id: String, avond := true) -> void:
	r.versie.zet(id, avond)
	r.doek.zet_niveau()
	if id == "praatplein": Versie.zet(r.versie, {"klok": [12, 0], "dingen": {"zeil": false, "wijzers": false, "kaartjes": false}, "los": [{"id": "wetbord", "plaat": "wetbord", "px": [117, 168], "laag": 1001}]})
	if id == "torentrap":
		r.versie.toon("gat", false)
		r.versie.zet_dier("luiaard", "luiaard", Platen.van_plek(r.versie.plek, Trap.WAAR), 0, "hangt_slaapt").zet_schaduw(false)
	if id == "klokkamer":
		r.versie.toon("klepel_sok", false)
		r.versie.beeld("klepel", "klepel#0")

func _wie(p: Vector2, houding := "sluipM", kijkt := 0) -> Sprite2D:
	r.versie.zet_gat("wie", {"dier": "reiger@kettingsok", "houding": houding, "kijkt": kijkt, "px": [p.x, p.y]})
	return r.versie.gaten["wie"]["s"]

func _vorm(s: Sprite2D, houding: String, kijkt: int) -> void:
	var q := Platen.dier("reiger", houding, kijkt, "kettingsok")
	s.texture = q.tex
	s.offset = q.schuif

func _loop(s: Node2D, weg: Array, v: float, hoorbaar := false, hoog := 0.0) -> void:
	var ver := 0.0
	for i in weg.size() - 1:
		var a: Vector2 = weg[i][0]
		var b: Vector2 = weg[i + 1][0]
		var t := 0.0
		while t < 1.0:
			if not _ok() or not is_instance_valid(s): return
			var d := 1.0 if Hoofd.rust else minf(0.05, r.get_process_delta_time()) * (4.0 if Hoofd.vlug else 1.0)
			t = minf(1.0, t + v * d / maxf(4.0, a.distance_to(b)))
			var was := int(ver / 15.0)
			ver += v * d
			var p := a.lerp(b, t)
			var bij := absf(p.x - Trap.WAAR.x) if absf(p.y - Trap.WAAR.y) < 22.0 and i in [2, 3] else 99.0
			s.position = (p - Vector2(0, hoog * sqrt(maxf(0.0, 1.0 - pow(bij / 46.0, 2.0))) if bij < 46.0 else 0.0)).round()
			var n := int(ver / 15.0)
			if s is Sprite2D: _vorm(s, ["sluipA", "sluipM", "sluipB", "sluipM"][n % 4], weg[i + 1][1])
			if hoorbaar and n != was and n % 4 == 0: r.hoor("klok_tik", -3.0)
			await r.get_tree().process_frame

func _twaalf() -> void:
	_plek("praatplein")
	var s := _wie(Vector2(200, 268), "sluipM", 3)
	await _loop(s, [[Vector2(200, 268), 3], [Vector2(168, 232), 3], [Vector2(142, 196), 3]], 46.0)
	if not _ok(): return
	r.hoor("piept", -6.0)
	r.versie.gaten.erase("wie")
	s.queue_free()
	await _s(0.4)

func _trap(weg: Array, v: float, hoorbaar: bool) -> void:
	_plek("torentrap", false)
	var s := _wie(weg[0][0])
	await _loop(s, weg, v, hoorbaar, 32.0)
	if is_instance_valid(s) and _ok():
		r.versie.gaten.erase("wie")
		s.queue_free()

func _wacht() -> void:
	_plek("klokkamer")
	_wie(Vector2(176, 318), "rust", 3)
	var k := r.versie.zet_klok(12, 0.0, Vector2(232, 84), 3500)
	for i in 16:
		if not _ok(): return
		k.minuut = i
		if i % 3 == 0: r.hoor("tik", -14.0)
		await _s(0.11)
	await _s(0.3)

func _boink() -> void:
	_plek("klokkamer")
	var s := _wie(Vector2(176, 318), "rust", 3)
	await _s(0.35)
	r.hoor("boink", -5.0)
	for i in 14:
		if not _ok(): return
		r.versie.beeld("klok", "klok#%d" % [0, 1, 0, 2][i / 2 % 4])
		r.versie.beeld("klepel", "klepel#%d" % [0, 1, 0, 2][i / 2 % 4])
		if is_instance_valid(s): s.position = Vector2(176 + (2 if i % 2 else -2), 318)
		r.doek.tril = 3.0 - i * 0.2
		await _s(0.07)
	if r.op_plek(): r.doek.tril = 0.0
	await _s(0.5)

func _sok() -> void:
	_plek("klokkamer")
	var s := _wie(Vector2(170, 312), "rust", 3)
	await _s(0.4)
	if not _ok() or not is_instance_valid(s): return
	_vorm(s, "buigtA", 3)
	await _s(0.4)
	if not _ok() or not is_instance_valid(s): return
	r.hoor("plop_los")
	r.versie.toon("klepel", false)
	r.versie.toon("klepel_sok", true)
	r.versie.beeld("klepel_sok", "klepel_sok#0")
	_vorm(s, "sluipM", 3)
	await _s(0.9)

func _geit() -> void:                                        # haar tanden gaan dwars door het touw, en zij ook
	_plek("praatplein")
	var g := r.versie.zet_dier("geit_papier", "geit@cafe", Platen.van_plek(r.versie.plek, Vector2(116, 216)), 3, "")
	for i in 3:
		if not _ok(): return
		g.doe("schrik", 260)
		r.hoor("hap", -4.0)
		r.versie.schuif("touw", Vector2(0, 0))
		await _s(0.34)
	g.vast(true)
	for i in 30:
		if not _ok() or not is_instance_valid(g): return
		g.toon(["loopA", "loopM", "loopB", "loopM"][i / 3 % 4])
		g.position = Vector2(116 - i * 2.6, 216)
		if i == 14: r.hoor("boing", -6.0)
		await _s(0.045)
	await _s(0.4)

func _bever() -> void:                                       # dwars door Luiaard heen
	_plek("torentrap", false)
	var b := r.versie.zet_dier("bever_papier", "bever", Platen.van_plek(r.versie.plek, Vector2(64, 316)), 0, "")
	b.vast(true)
	var i := 0
	for n in 4:
		var a: Vector2 = OMHOOG[n][0]
		var c: Vector2 = OMHOOG[n + 1][0]
		b.draai(OMHOOG[n + 1][1])
		for t in 10:
			if not _ok() or not is_instance_valid(b): return
			i += 1
			b.position = a.lerp(c, t / 10.0).round()
			b.toon(["stapA", "stapM", "stapB", "stapM"][i / 2 % 4])
			if n == 2 and t == 5:
				r.hoor("boing", -6.0)
				if r.versie.dier("luiaard") != null: r.versie.dier("luiaard").houding = "hangt_kijk"
			await _s(0.05)
	await _s(0.5)

func _meeuw() -> void:                                       # hij vliegt weg met de wijzer, en die zit ook nog op de klok
	_plek("praatplein")
	var m := r.versie.zet_dier("meeuw_papier", "meeuw", Platen.van_plek(r.versie.plek, Vector2(150, 110)), 0, "vlieg")
	m.zet_schaduw(false)
	m.diep = 900.0
	r.versie.zet_ding("los", "klopt", "wijzer_lucht", Vector2(160, 116), 3600)
	r.hoor("krijs", -6.0)
	for i in 34:
		if not _ok() or not is_instance_valid(m): return
		m.position = Vector2(150 + i * 4.0, 112 - i * 1.6 + sin(i * 0.5) * 3.0)
		r.versie.schuif("los", Vector2(i * 4.0, -i * 1.6 + sin(i * 0.5) * 3.0))
		await _s(0.045)
	await _s(0.3)
