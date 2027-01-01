# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/poes_rond.gd"
## KAT DOET WAT HET KIND LEEST (Los): de poes van de speler (poes_rood, met haar blauwe doek en haar tas), op de beeldpunt dezelfde als poes@speler, met houdingen die daar niet bij zitten. Alles heeft een A en een B, om en om.
##   eet       ik eet soep.                      ze zit, met de grote lepel van Koe
##   niest     een vlok op mijn neus.            A inhouden, B hatsjoe
##   trekt     ik trek aan de staart.            op haar achterpoten, naar achteren; `anker.hand` = waar ze trekt
##   hangt     ik pak de vent.                   ze hangt aan haar voorpoten te bungelen; `anker.hand` = waar ze hangt
##   klimt     ik klim op de ladder (adder, staart).   van achteren te zien (kijkt 1 of 2)
##   aait      ik aai de adder.
##   reikt     ik zet de vlag op het dak. ik pak het vest.   op haar tenen, poten omhoog
##   springt   van afdruk naar afdruk (een beeldje)
##   gluurt    ik kijk in de kist. ik kijk in de zak.   voorpoten op de rand, kop erin
##   duwt      ze duwt de slak een eind vooruit; `anker.hand` = tegen zijn huisje
##   zegel     de zegel plakt op kat: Punt zit op haar voorhoofd, en ze kijkt omhoog en ziet hem net niet
##   languit   de poot is groot.                 op haar rug, met haar poten in de lucht
const HOUT_L := Color("#D8A262")
const HOUT_LD := Color("#A9744A")
const SOEP := Color("#F7BE62")
const DOET := ["eetA", "eetB", "niestA", "niestB", "trektA", "trektB", "hangtA", "hangtB", "klimtA", "klimtB", "aaitA", "aaitB", "reiktA", "reiktB", "springt", "gluurtA", "gluurtB", "languitA", "languitB", "duwtA", "duwtB", "zegelA", "zegelB"]

func _init() -> void:
	super()
	pak = "speler"

func gegevens() -> Dictionary:
	return {
		"kleuren": load("res://kern/gasten.gd").palet("poes", "poes_rood"), "loop": [1.3, 0.46, 2.1], "staat": "twee", "plek": "dorpsplein",
		"eigen": {
			"eetA": {"zit": 1, "oor": "vooruit"}, "eetB": {"zit": 1, "oor": "perk", "oog": 1, "mond": 1},
			"niestA": {"oor": "perk", "oog": 3, "mond": 1}, "niestB": {"oor": "hang", "oog": 1, "mond": 3},
			"trektA": {"oor": "vooruit"}, "trektB": {"oor": "hang", "oog": 1, "mond": 2},
			"hangtA": {"oor": "perk", "staart": "l"}, "hangtB": {"oor": "perk", "staart": "r", "mond": 1},
			"klimtA": {"oor": "vooruit", "staart": "l"}, "klimtB": {"oor": "vooruit", "staart": "r"},
			"aaitA": {"zit": 1, "oor": "perk", "mond": 1}, "aaitB": {"zit": 1, "oor": "perk", "mond": 1, "oog": 1},
			"reiktA": {"oor": "perk"}, "reiktB": {"oor": "perk", "mond": 1},
			"springt": {"oor": "vooruit", "mond": 1, "staart": "r"},
			"gluurtA": {"oor": "vooruit"}, "gluurtB": {"oor": "perk", "mond": 1},
			"duwtA": {"oor": "vooruit"}, "duwtB": {"oor": "hang", "oog": 1, "mond": 2},
			"zegelA": {"oor": "vooruit"}, "zegelB": {"oor": "perk", "oog": 1},
			"languitA": {"oor": "perk", "mond": 1}, "languitB": {"oor": "perk", "mond": 1, "oog": 1}},
		"ook": {"eet": "eetA", "niest": "niestA", "trekt": "trektA", "hangt": "hangtA", "klimt": "klimtA", "aait": "aaitA", "reikt": "reiktA", "gluurt": "gluurtA", "languit": "languitA", "duwt": "duwtA", "zegel": "zegelA"},
	}

func houdingen() -> Array: return ["rust", "knipper"] + DOET

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for rot in 4:
		var zicht := 1 if rot in [1, 2] else 0
		_bouw(naam + ("~" if zicht == 1 else ""))
		if not _punt.has("hand"): break
		var q := _naar(_punt["hand"], zicht)
		uit.get_or_add("hand", []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

func _op(s: Dictionary, heup: Vector3, borst: Vector3, kop: Vector3, knik := 0.0) -> void:
	s["soort"] = "op"
	s["heup"] = heup
	s["borst"] = borst
	s["rh"] = 4.1
	s["rb"] = 3.6
	s["kop"] = kop
	s["knik"] = knik
	s["poot"] = {0: Vector3(1.4, 0, -2.9), 1: Vector3(0.6, 0, 2.9)}
	s["los"] = [2, 3]
	var tz := -2.0 if p["staart"] == "l" else 2.0
	s["staart"] = [heup + Vector3(-3.4, -1.0, 0), heup + Vector3(-7.6, -2.4, tz * 0.3), heup + Vector3(-11.2, -1.0, tz * 0.8), heup + Vector3(-12.0, 2.8, tz * 1.2), heup + Vector3(-14.0, 5.8, tz * 1.6)]

func _voor(s: Dictionary, ver: Vector3, dicht: Vector3, kver: Vector3, kdicht: Vector3) -> void:
	s["poot"][2] = ver
	s["poot"][3] = dicht
	s["knie"][2] = kver
	s["knie"][3] = kdicht

func _stand() -> Dictionary:
	var s := super()
	var naam: String = p["naam"]
	var a := naam.ends_with("A")
	match naam.trim_suffix("A").trim_suffix("B"):
		"eet":
			s["poot"][3] = Vector3(9.6, 8.6, 6.2) if a else Vector3(8.4, 11.4, 6.8)
			s["knie"][3] = Vector3(5.2, 7.6, 6.0)
			s["los"] = [3]
			s["lepel"] = [Vector3(16.4, 1.4, 5.4), Vector3(5.6, 13.4, 7.2)] if a else [Vector3(11.6, 15.6, 3.2), Vector3(4.6, 8.0, 10.4)]
			if a: s["knik"] = 0.16; s["kop"] += Vector3(0.8, -1.0, 0)
			else: s["knik"] = -0.04
		"niest":
			if a: s["kop"] = Vector3(6.8, 20.0, 0); s["knik"] = -0.34
			else:
				s["kop"] = Vector3(11.8, 13.6, 0)
				s["knik"] = 0.30
				s["borst"].y -= 1.4
				s["staart"] = [Vector3(-9.4, 11.4, 0), Vector3(-12.6, 13.8, 0), Vector3(-13.4, 18.0, 0), Vector3(-12.4, 22.0, 0), Vector3(-13.6, 25.6, 0)]
				s["staartdik"] = 2.4
		"trekt":
			_op(s, Vector3(-3.4 if a else -4.6, 6.0, 0), Vector3(-3.6 if a else -6.2, 12.8 if a else 11.8, 0), Vector3(-1.6 if a else -4.4, 20.4 if a else 19.0, 0), -0.06 if a else -0.16)
			s["poot"][0].x = 2.6; s["poot"][1].x = 2.0
			_voor(s, Vector3(7.8, 17.2, -1.6), Vector3(7.6, 15.4, 2.0), Vector3(2.4, 13.6, -3.6), Vector3(2.0, 12.4, 4.2))
		"hangt":
			var z := -1.6 if a else 1.6
			_op(s, Vector3(z * 0.9, 9.6, 0), Vector3(0.6, 16.6, 0), Vector3(3.4, 22.4, 0.4), -0.20)
			s["poot"][0] = Vector3(z * 1.5 + 1.4, 1.8 if a else 2.8, -2.8)
			s["poot"][1] = Vector3(z * 1.5 + 0.2, 2.8 if a else 1.6, 2.8)
			_voor(s, Vector3(2.2, 36.4, -2.0), Vector3(0.6, 36.4, 3.6), Vector3(2.0, 27.0, -5.4), Vector3(-0.8, 26.4, 7.4))
		"klimt":
			_op(s, Vector3(-1.4, 9.2, 0), Vector3(1.0, 16.4, 0), Vector3(3.0, 23.4, 0), -0.36)
			s["poot"][0] = Vector3(4.0, 5.4 if a else 1.2, -3.0)
			s["poot"][1] = Vector3(4.0, 1.2 if a else 5.4, 3.0)
			s["knie"][0] = Vector3(3.6, 8.2 if a else 6.0, -4.2)
			s["knie"][1] = Vector3(3.6, 6.0 if a else 8.2, 4.2)
			_voor(s, Vector3(6.8, 23.0 if a else 31.0, -4.4), Vector3(6.8, 31.0 if a else 23.0, 4.4), Vector3(4.6, 18.4 if a else 22.6, -5.8), Vector3(4.6, 22.6 if a else 18.4, 5.8))
		"aait":
			s["poot"][2] = Vector3(13.0, 9.6, -5.4) if a else Vector3(14.4, 7.4, -2.0)
			s["knie"][2] = Vector3(7.4, 9.6, -4.8)
			s["los"] = [2]
			s["kop"] += Vector3(1.0, -0.6, 0)
			s["knik"] = 0.10
			s["scheef"] = 0.08
		"reikt":
			_op(s, Vector3(-0.6, 7.6, 0), Vector3(1.4, 14.8, 0), Vector3(3.2, 22.2, 0), -0.26)
			_voor(s, Vector3(8.6, 32.0 if a else 34.0, -4.0), Vector3(5.0, 32.0 if a else 34.0, 2.6), Vector3(5.6, 22.6, -6.0), Vector3(1.6, 22.6, 7.0))
		"springt":
			s["heup"] = Vector3(-6.0, 11.6, 0)
			s["borst"] = Vector3(4.2, 14.2, 0)
			s["kop"] = Vector3(8.4, 21.0, 0)
			s["knik"] = -0.10
			s["poot"] = {0: Vector3(-14.4, 8.6, -2.8), 1: Vector3(-13.6, 7.2, 3.0), 2: Vector3(14.4, 14.2, -3.4), 3: Vector3(13.6, 12.6, 3.2)}
			s["knie"] = {0: Vector3(-10.4, 9.2, -2.8), 1: Vector3(-9.8, 8.2, 3.0), 2: Vector3(9.4, 12.2, -3.2), 3: Vector3(8.8, 11.0, 3.0)}
			s["los"] = [0, 1, 2, 3]
			s["staart"] = [Vector3(-9.0, 13.2, 0), Vector3(-12.4, 15.2, 0), Vector3(-15.0, 19.0, 0), Vector3(-18.6, 21.2, 0), Vector3(-21.6, 20.2, 0)]
		"gluurt":
			_op(s, Vector3(-4.8, 7.4, 0), Vector3(2.4, 12.6, 0), Vector3(8.0 if a else 7.2, 15.4 if a else 17.2, 0), 0.42 if a else 0.12)
			s["poot"][0] = Vector3(-3.4, 0, -2.9); s["poot"][1] = Vector3(-4.4, 0, 2.9)
			_voor(s, Vector3(9.4, 8.6, -4.2), Vector3(9.0, 8.6, 4.6), Vector3(5.8, 10.2, -4.6), Vector3(5.2, 10.0, 5.2))
		"zegel": s["knik"] = -0.16; s["scheef"] = 0.08 if a else -0.06
		"duwt":
			_op(s, Vector3(-5.0 if a else -3.6, 7.0, 0), Vector3(1.6 if a else 3.6, 11.8, 0), Vector3(5.6 if a else 7.0, 18.0 if a else 16.6, 0), 0.10 if a else 0.22)
			s["poot"][0] = Vector3(-5.4, 0, -2.9); s["poot"][1] = Vector3(-8.2, 0, 2.9)
			_voor(s, Vector3(11.6 if a else 13.4, 11.4, -3.2), Vector3(11.2 if a else 13.0, 10.6, 3.2), Vector3(6.6, 11.0, -4.4), Vector3(6.2, 10.4, 4.8))
		"languit":
			s["soort"] = "lig"
			s["heup"] = Vector3(-7.4, 4.0, 0)
			s["borst"] = Vector3(3.0, 3.9, 0)
			s["rh"] = 4.2
			s["rb"] = 3.9
			s["kop"] = Vector3(9.6, 5.4, 0.6)
			s["knik"] = -0.34
			s["scheef"] = 0.30 if a else 0.16
			s["draai"] = 0.56
			s["poot"] = {0: Vector3(-11.0, 10.4, -3.6), 1: Vector3(-9.6, 9.6 if a else 11.0, 5.0), 2: Vector3(4.6, 11.8, -4.4), 3: Vector3(2.4, 11.0 if a else 12.4, 5.4)}
			s["knie"] = {0: Vector3(-9.4, 7.0, -3.4), 1: Vector3(-7.8, 6.8, 4.6), 2: Vector3(4.0, 8.0, -4.0), 3: Vector3(2.0, 7.6, 4.8)}
			s["los"] = [0, 1, 2, 3]
			s["staart"] = [Vector3(-11.4, 3.0, 0), Vector3(-14.6, 2.0, 1.0), Vector3(-17.0, 1.8, 3.6), Vector3(-18.8, 1.8, 6.6), Vector3(-17.6 if a else -20.4, 2.2, 9.4)]
	return s

func model() -> void:
	super()
	var naam: String = p["naam"]
	_T = Transform3D.IDENTITY
	if S.has("lepel"): _lepel(S["lepel"][0], S["lepel"][1], naam == "eetB")
	if naam == "niestB":
		for q: Array in [[17.6, 9.6, 3.0, 1.3], [20.4, 8.4, 0.6, 1.0], [19.6, 11.4, 4.6, 0.9], [22.6, 10.0, 3.2, 0.7]]: _bol(Vector3(q[0], q[1], q[2]), Vector3(q[3], q[3], q[3]), Color("#F2FAFF"), "hatsjoe%d" % int(q[0]))
	if naam in DOET and S["poot"].has(3):
		var los: Array = S.get("los", [])
		_wijs("hand", ((S["poot"][2] as Vector3) + S["poot"][3]) * 0.5 if 2 in los and 3 in los else S["poot"][2] if 2 in los else S["poot"][3])

## Dezelfde houten lepel als die van Koe (koe@kok), vol of leeg.
func _lepel(kom: Vector3, eind: Vector3, vol: bool) -> void:
	var langs := (kom - eind).normalized()
	_staf(eind, kom - langs * 1.8, 0.75, 0.75, HOUT_L, "lepel")
	var kijk := Vector3(1, 1, 1) if not p["achter"] else Vector3(-1, 1, 1)
	var dwars := langs.cross(kijk)
	_blad(kom, langs, dwars, Vector3(3.0, 2.3, 1.1), HOUT_L, "lepel", 0.4)
	var vl := _vlak(langs, dwars)
	var plat := vl.z if vl.z.dot(kijk) > 0.0 else -vl.z
	_vlek.append([Transform3D(vl, kom + plat * 1.1).affine_inverse(), Vector3(2.1, 1.5, 1.3), SOEP if vol else HOUT_LD, "lepel"])
	_ruim.append(kom + langs * 3.0)

const Zegel := preload("res://kern/dieren/vos@doet.gd")

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	if str(p["naam"]).begins_with("zegel"): _wijs("voorhoofd", Vector3(4.0, 4.6, 0.4))

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if not str(p["naam"]).begins_with("zegel"): return
	var rijen: Array = Zegel.ZEGEL.duplicate()
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	if str(p["naam"]) == "zegelA":                       # haar pupillen gaan omhoog
		for naam: String in ["oog", "oog_ver"]: _erop(img, z, naam, [".zz.", "zwwz", "zzzz", "wwww", ".ww."] if naam == "oog" else ["zz.", "wwz", "zzz", "www", "ww."], {"z": Color("#4A3336"), "w": Color.WHITE}, o, spiegel, Vector2i(0, 0))
	_erop(img, z, "voorhoofd", rijen, Zegel.ZEGEL_K, o, spiegel, Vector2i(0, -3), true)
