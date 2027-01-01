# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dier_rond.gd"
## HET SPOOK (Los, lente, hoofdstukje 14; en in de zinnenmolen): wit, zacht en beleefd, met een pleister op zijn kop. Het was een spoor, en het wil weer een spoor zijn: in de plek spoorlijn ligt het languit onder de trein (ding `spook`).
## Dit is het spook als los figuur: het zweeft een stukje boven de grond, en zijn zoom golft mee.
##   au (A en B)      er rijdt iets over hem heen      zingt (A en B)   mond wijd open, heen en weer      danst (A en B)   armen omhoog, en zwieren
const WIT := Color("#FBFBFF")
const PLEISTER := Color("#F3CF9C")
const PLEISTER_D := Color("#DDB179")

var _kassen := [[], []]
var _achter := false

func _init() -> void: groot = 0.94

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": WIT, "d": Color("#C9D0F0"), "e": Color("#F9C6D0"), "l": Color("#FFFFFF"), "t": WIT},
		"loop": [1.0, 0.30, 1.6], "staat": "twee", "plek": "spoorlijn",
		"eigen": {"auA": {"au": 1, "oog": 1, "mond": 3}, "auB": {"au": 2, "oog": 0, "mond": 2}, "zingtA": {"zing": 1, "mond": 3, "oog": 1, "hy": 1}, "zingtB": {"zing": 2, "mond": 1, "oog": 1}, "danstA": {"dans": 1, "mond": 1, "oog": 1, "hop": 2.0}, "danstB": {"dans": 2, "mond": 1, "oog": 1}},
		"ook": {"zingt": "zingtA", "danst": "danstA", "au": "auA"},
	}

func model() -> void:
	var hop := float(p.get("hop", 0))
	var arm := int(p.get("poot", 0))
	var juicht: bool = arm > 1 and p.get("steiger", 0)
	var schrik: bool = int(p["oog"]) == 4
	var stap := int(p["stap"])
	var hoog := 17.0
	var leun := 0.0
	var zij := 0.0
	var golf := 0.0
	var y0 := 2.6 + hop
	if p["lig"]: hoog = 8.6 + (0.8 if p.get("adem", 0) else 0.0); y0 = 0.9
	elif p["zit"] > 0: hoog = 13.0; y0 = 0.9
	elif float(p["hy"]) < -3.0: hoog = 13.6; leun = 0.34
	if schrik: hoog = 19.0; leun = -0.08
	if p["mond"] == 2: hoog -= 2.2
	if stap == 1: leun = 0.16; golf = 1.0
	elif stap == 2: leun = 0.10; golf = 2.2
	if p.get("zweef", 0): y0 += 1.0; golf = 1.6
	match int(p.get("au", 0)):
		1: hoog = 12.0; y0 = 1.2
		2: hoog = 15.4; zij = 0.06
	match int(p.get("zing", 0)):
		1: zij = 0.12; hoog = 18.4; golf = 0.8
		2: zij = -0.10; golf = 2.0
	match int(p.get("dans", 0)):
		1: zij = 0.20; golf = 1.0
		2: zij = -0.20; golf = 2.4
	zij += {"kijk": 0.10}.get(str(p.get("naam", "")), 0.0)
	_T = _stelsel(Vector3(hx * 0.3, y0, 0), leun, 0.0, zij)
	var L := _T
	_staf(Vector3(0, 6.2, 0), Vector3(0.2, hoog - 5.4, 0), 6.9, 5.9, WIT, "kop")
	for i in 9:                                             # de golvende zoom
		var a := i * TAU / 9.0 + 0.2
		var q := Vector3(cos(a) * 5.3, 4.0, sin(a) * 5.3)
		_staf(q, q + Vector3(cos(a) * 1.2 - golf * 0.4, -3.4 + sin(i * 2.1 + golf * 1.7) * 0.9, sin(a) * 1.2), 2.3, 0.55, WIT, "kop", 0.9)
	_staf(Vector3(-0.6, hoog - 0.4, 0.2), Vector3(-3.4, hoog + 2.4, -0.6), 1.7, 0.5, WIT, "kop", 1.2)          # een flard boven op zijn kop
	# zijn armen: twee zachte stompjes
	for kant: float in [-1.0, 1.0]:
		var dicht := kant > 0.0                             # de arm die je ziet zit wat naar achteren, anders hangt hij voor zijn gezicht
		var s := Vector3(-2.2 if dicht else 1.0, hoog * (0.40 if dicht else 0.50), kant * 5.6)
		var h := s + Vector3(-0.6 if dicht else 1.6, -2.0, kant * 3.0)
		if arm == 1 and kant < 0.0: h = s + Vector3(6.4, 1.2, kant * 2.4)
		elif juicht or int(p.get("dans", 0)) > 0: h = s + Vector3(-1.6 if dicht else 0.6, 6.4 if dicht else 5.4, kant * 4.2)
		elif arm > 1 and kant < 0.0: h = s + Vector3(0.8 if arm == 2 else 2.8, 5.2, kant * 3.4)
		elif schrik: h = s + Vector3(-0.8 if dicht else 2.4, 5.0 if dicht else 3.6, kant * 3.4)
		elif int(p.get("au", 0)) == 1: h = s + Vector3(-1.2 if dicht else 2.2, 5.2, kant * 3.2)
		elif p["mond"] in [1, 3]: h = s + Vector3(-0.4 if dicht else 2.4, 0.6, kant * 3.2)
		if p["lig"]: h = s + Vector3(-1.0 if dicht else 3.0, -1.4, kant * 2.6)
		_staf(s, h, 2.0, 1.6, WIT, "arm%d" % kant)
		_bol(h, Vector3(1.8, 1.7, 1.8), WIT, "arm%d" % kant, 0.3)
	_T = L
	var f := func(hoek: float, y: float, r := 5.9) -> Vector3: return Vector3(cos(hoek) * r, y, sin(hoek) * r)
	var oogy := (hoog - 6.0 if not p["lig"] else hoog - 3.4) + hy * 0.4
	_wijs("oog", f.call(0.98, oogy))
	_wijs("oog_ver", f.call(-0.14, oogy))
	_wijs("bek", f.call(0.44, oogy - 3.9, 6.4))
	_wijs("wang", f.call(1.30, oogy - 3.0))
	_wijs("wang_ver", f.call(-0.50, oogy - 3.0))
	_wijs("pleister", f.call(1.20, oogy + 4.2, 5.0))
	_wijs("rug", Vector3(-4.6, hoog - 5.0, 0))
	_ruim.assign([L * Vector3(0, hoog + 4.0, 0), L * Vector3(8, 0, 8)])

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"p": Color("#F9C6D0"), "b": PLEISTER, "B": PLEISTER_D, "w": Color("#FBE9CF"), "m": MOND, "t": TONG, "l": Color("#6A6480"), "x": Color("#46405C")}
	_erop(img, z, "wang", [".ppp.", "ppppp", ".ppp."], K, o, spiegel)
	_erop(img, z, "wang_ver", ["ppp", "ppp"], K, o, spiegel)
	_ogen_erop(img, z, o, spiegel)
	_erop(img, z, "pleister", [".....bb", "...bwwb", ".bbwwb.", "bBwbb..", "bb....."], K, o, spiegel)
	if int(p["oog"]) == 2: for naam: String in ["oog", "oog_ver"]: _erop(img, z, naam, ["..ll", "ll.."] if naam == "oog" else ["ll..", "..ll"], K, o, spiegel, Vector2i(0, -6))
	_erop(img, z, "bek", {1: ["m....m", ".mmmm.", "..tt.."], 2: [".ll.", "l..l"], 3: [".mmmm.", "mmmmmm", "mmttmm", ".mttm."]}.get(int(p["mond"]), ["l....l", ".llll."]), K, o, spiegel)
