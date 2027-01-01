# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## DAS MET ZIJN BRIL OP (Los, verhaal 2): twee grote ronde glazen in een rood montuur. Alle houdingen zijn die van das.gd. Waar de bril zit staat in de .json bij `anker` als `bril`.
## kijkdoor: hij houdt hem voor je op: kijk maar door mijn bril.
const MONTUUR := Color("#D9534A")
const MONTUUR_D := Color("#A83A3C")
const GLAS := Color("#DCEFF6")

##   groet (A en B)   hij tikt tegen zijn pet, en buigt even
##   oren (A en B)    zijn poten over zijn oren: het tikt overal. In B doet hij er een voorzichtig open
##   sleept (A en B)  hij trekt aan de steel van de kast (ding `kast` op molenberg): `anker.hand` = waar hij hem vasthoudt
##   zonder (rust_zonder, praat_zonderA ...) is er niet: geeft hij zijn bril weg, neem dan das.gd en het losse ding `bril`
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {
		"groetA": {"hx": 0, "hy": 0, "oor": "perk", "arm": [Vector3(1.6, 17.4, 9.2), Vector3(3.4, 2.4, -7.0)]}, "groetB": {"hx": 0, "hy": -1, "oor": "rust", "oog": 1, "arm": [Vector3(2.0, 16.2, 9.0), Vector3(3.4, 2.4, -7.0)]},
		"orenA": {"hx": 0, "hy": -1, "oor": "hang", "oog": 1, "mond": 2, "arm": [Vector3(0.6, 16.2, 9.0), Vector3(0.6, 16.2, -9.0)]}, "orenB": {"hx": 0, "hy": 0, "oor": "rust", "arm": [Vector3(1.6, 12.6, 10.6), Vector3(0.6, 16.6, -9.0)]}}
	g["eigen"]["sleeptA"] = {"hx": 0, "hy": -1, "oor": "hang", "schuin": -0.16, "stap": 1, "arm": [Vector3(8.4, 8.0, 4.0), Vector3(8.4, 11.0, -2.4)]}
	g["eigen"]["sleeptB"] = {"hx": 0, "hy": 0, "oor": "rust", "oog": 1, "mond": 3, "schuin": -0.26, "stap": 2, "arm": [Vector3(8.6, 7.4, 4.0), Vector3(8.6, 10.4, -2.4)]}
	g["ook"] = {"groet": "groetA", "oren": "orenA", "sleept": "sleeptA"}
	return g

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for rot in 4:
		if not _punt.has("bril"): break
		var q := _naar(_punt["bril"], 1 if rot in [1, 2] else 0)
		uit.get_or_add("bril", []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
		if naam.begins_with("sleept"):
			q = _naar(((_punt["hand"] as Vector3) + _punt["hand_ver"]) * 0.5, 1 if rot in [1, 2] else 0)
			uit.get_or_add("hand", []).append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	return uit

func _kop(t: Transform3D) -> void:
	super(t)
	_T = t
	_wijs("bril", Vector3(6.6, 4.8, 0))
	for kant: float in [-1.0, 1.0]: _staf(Vector3(4.6, 5.4, kant * 5.2), Vector3(-0.6, 6.0, kant * 6.5), 0.42, 0.42, MONTUUR, "poot_bril%d" % kant)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"r": MONTUUR, "d": MONTUUR_D, "w": Color("#F7FCFF"), "g": GLAS}
	var dicht := int(p["oog"]) in [1, 3]
	# het glas van dichtbij is negen breed, dat ernaast acht
	_erop(img, z, "oog", ["...rrrr...", ".rr....rr.", ".r......r.", "r........r", "r........r", "r........r", "r........r", ".r......r.", ".dd....dd.", "...dddd..."], K, o, spiegel, Vector2i(0, 1 if dicht else 0), true)
	_erop(img, z, "oog_ver", ["..rrrr...", ".r....rr.", "r......r.", "r.......r", "r.......r", "r.......r", "r......r.", ".d....dd.", "..dddd..."], K, o, spiegel, Vector2i(0, 1 if dicht else 0), true)
	_erop(img, z, "oog", ["w.", ".w"], K, o, spiegel, Vector2i(3, -3), true)
	_erop(img, z, "oog_ver", ["w"], K, o, spiegel, Vector2i(2, -2), true)
