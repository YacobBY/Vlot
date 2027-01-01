# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/poes_rond.gd"
## DE POES VAN HUP (`hup_poes`: een naam met poes@ ervoor is van Leesspel). Ze kwam uit een woord (`p · oe · s`) en bleef. Dezelfde rode vacht als de poes van Leesspel, maar zonder tas en halsdoek, en met groene ogen: ze zegt alleen miauw, en kijkt.
##   likt (A, B)     ze zit en wast een poot
##   schudt (A, B)   ze schudt een natte poot af, naar jou
##   drinkt (A, B)   voorover, uit een nap (of uit de zee)
##   gluurt (A, B)   ze slaapt, maar er is een oog open: half, en helemaal
##   duwt            een poot tegen wie er naast haar zit
##   snuif, strek (ze rekt zich uit), sluip (A, B), kwispel (A, B)   van de poes van Leesspel: dat doet ze ook uit zichzelf
## De gewone houdingen `schrik` (een hoge rug) en `zit` heeft ze van de poes. Anker in de .json: kop (voor de denkwolk, of wat erop valt).
const GROEN := Color("#8ED08A")
const GROEN_D := Color("#4E9A62")

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#F0B070"), "d": Color("#D98F4E"), "e": Color("#F7C9B6"), "l": Color("#FFEBD0"), "i": GROEN},
		"loop": [1.3, 0.46, 2.1],
		"plek": "beekweg",
		"eigen": {
			"liktA": {"zit": 1, "oog": 3, "mond": 1, "poot": 2}, "liktB": {"zit": 1, "oog": 3, "mond": 0, "poot": 3},
			"schudtA": {"zit": 1, "oog": 2, "poot": 1, "oor": "hang"}, "schudtB": {"zit": 1, "oog": 2, "poot": 1, "oor": "hang", "hx": 1},
			"drinktA": {"hx": 2, "hy": -7, "oor": "vooruit", "oog": 2, "mond": 1}, "drinktB": {"hx": 2, "hy": -6, "oor": "vooruit", "oog": 2, "mond": 0},
			"gluurtA": {"lig": 1, "oog": 3, "oor": "hang"}, "gluurtB": {"lig": 1, "oog": 3, "oor": "hang", "adem": 1},
			"duwt": {"zit": 1, "oog": 2, "poot": 1, "hx": 1},
			"snuif": Gasten.POSE["snuif"], "strek": Gasten.POSE_EXTRA["strek"], "sluipA": Gasten.POSE_EXTRA["sluipA"], "sluipB": Gasten.POSE_EXTRA["sluipB"], "kwispelA": Gasten.POSE_EXTRA["kwispelA"], "kwispelB": Gasten.POSE_EXTRA["kwispelB"],
		},
	}

func _stand() -> Dictionary:
	var naam: String = p["naam"]
	if naam.begins_with("drinkt"): p["naam"] = "hap2"
	var s := super()
	p["naam"] = naam
	match naam:
		"liktA", "liktB":                                       # een poot voor haar mond
			s["knie"][2] = Vector3(6.4, 11.6, -4.6)
			s["poot"][2] = Vector3(9.4, 15.6 if naam == "liktA" else 17.2, -2.6)
			s["los"] = [2]
			s["knik"] = 0.20
			s["kop"] += Vector3(0.6, -1.4, 0)
			s["scheef"] = -0.10
		"schudtA", "schudtB":
			s["poot"][2] = Vector3(12.4, 9.0 if naam == "schudtA" else 12.6, -4.6)
			s["knie"][2] = Vector3(7.0, 9.4, -4.2)
			s["kop"] += Vector3(-0.6, 0.4, 0)
		"duwt":
			s["poot"][2] = Vector3(13.6, 10.6, -3.4)
			s["knie"][2] = Vector3(7.4, 10.0, -3.8)
	return s

func model() -> void:
	super()
	_wijs("kop", Vector3(0, 7.0, 0))
	if str(p["naam"]).begins_with("schudt"):
		_T = Transform3D.IDENTITY
		for q: Array in ([[16.0, 8.0, -3.0], [14.6, 5.6, -7.0]] if p["naam"] == "schudtA" else [[17.0, 12.0, -2.0], [16.0, 15.0, -6.4], [18.4, 8.6, -5.0]]): _bol(Vector3(q[0], q[1], q[2]), Vector3(0.8, 1.1, 0.8), Color("#A4DAE8"), "spat")

## Groene ogen, met een smalle pupil.
func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"g": GROEN, "G": GROEN_D, "X": Ogen.OOG, "w": Color.WHITE}
	var oog := int(p["oog"])
	var naam: String = p["naam"]
	if naam.begins_with("gluurt"):
		var rij: Array = ["XXXXX", "GGXgG", ".GXg."] if naam == "gluurtA" else [".XXX.", "ggXwg", "GgXgG", ".GGG."]
		if spiegel: rij = rij.map(func(r: String) -> String: return r.reverse())
		_erop(img, z, "oog", rij, K, o, spiegel)
		return
	if oog == 0 or oog == -1:
		_twee(img, z, [".XXX.", "XgXwX", "XgXgX", "XGXGX", ".XXX."], [".XX.", "XXwX", "XXgX", "XXGX", ".XX."], K, o, spiegel)
	elif oog == 2:
		_twee(img, z, ["XXXXX", "XgXwX", "XGXGX", ".XXX."], ["XXXX", "XXwX", "XXGX", ".XX."], K, o, spiegel)

func _twee(img: Image, z: Dictionary, dicht: Array, ver: Array, K: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if spiegel:
		dicht = dicht.map(func(r: String) -> String: return r.reverse())
		ver = ver.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, "oog", dicht, K, o, spiegel)
	_erop(img, z, "oog_ver", ver, K, o, spiegel, Vector2i(1, 0) if spiegel else Vector2i.ZERO)      # een even breed plaatje valt in spiegelbeeld een pixel verkeerd
