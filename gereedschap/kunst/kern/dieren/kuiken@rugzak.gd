# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol@zwart.gd"
## HET KUIKEN MET DE RUGZAK (Leesspel, het latere verhaal *Wie las dat?*): een geel pluizig kuiken met een rugzak die bijna zo groot is als hijzelf. Er zitten kaartjes in, elk kaartje dat jij liet liggen. Het leert lezen, en het is nog niet snel.
##   leest (A en B)     hij houdt een kaartje vast en gaat met zijn snavel langs de regels; ook leest_knipper, leest_praatA en leest_praatB. Waar het kaartje zit staat bij `anker` als `kaart`; er staan streepjes op, het spel zet er zelf letters op
##   geeft              hij houdt je een leeg kaartje voor
##   duikt              met zijn hoofd in zijn rugzak: zoeken
## Het skelet en de houdingen komen van mol@zwart.gd. Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet).
const GEEL := Color("#F8D56A")
const GEEL_D := Color("#DDA944")
const GEEL_L := Color("#FFEFB4")
const SNAVEL_ := Color("#F0914A")
const SNAVEL_D := Color("#C96E34")
const TAS := Color("#5E8FB5")
const TAS_D := Color("#426C92")
const TAS_L := Color("#8DB8D4")
const RIEM := Color("#B5764A")
const KAART := Color("#FFFAEC")
const KAART_D := Color("#DDD5C4")
const INKT := Color("#3A2C2E")

const MEER := {
	"netjes": [Vector3(0.0, 4.6, 5.6), Vector3(1.6, 1.8, 5.6)], "zit": [Vector3(0.0, 4.4, 5.6), Vector3(1.8, 1.6, 5.4)],
	"kaartD": [Vector3(2.4, 4.0, 5.2), Vector3(5.8, 3.8, 3.6)], "kaartV": [Vector3(2.4, 4.0, 5.2), Vector3(5.8, 3.8, 3.6)],
	"geeft": [Vector3(3.0, 5.0, 5.0), Vector3(7.4, 5.6, 4.4)],
}

func _init() -> void:
	super()
	BOUW = {"groot": 0.90, "hoog": 3.6, "zit": 2.0, "nek": -0.6, "draai": 0.44}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": GEEL, "d": GEEL_D, "e": SNAVEL_, "l": GEEL_L},
		"loop": [0.9, 0.50, 2.0], "staat": "twee", "plek": "marktplein",
		"alleen_voor": ["leestA", "leestB", "leest_knipper", "leest_praatA", "leest_praatB", "geeft", "zit_praatA", "zit_praatB"],
		"eigen": {"leestA": {"oog": -1}, "leestB": {"oog": -1}, "leest_knipper": {"oog": 3}, "leest_praatA": {"oog": -1, "mond": 3}, "leest_praatB": {"oog": -1}, "geeft": {"mond": 1}, "duikt": {}, "zit_praatA": {"mond": 3}, "zit_praatB": {}},
		"ook": {"leest": "leestA"},
	}

func doe() -> Dictionary:
	return HOUD.merged({
		"leestA": {"arm": ["kaartD", "kaartV"], "kaart": 1, "knik": 0.20, "kop": [0.4, -0.3, 0.3]}, "leestB": {"arm": ["kaartD", "kaartV"], "kaart": 1, "knik": 0.24, "kop": [0.5, -0.5, -0.5], "draai": -0.10}, "leest_knipper": {"als": "leestA"},
		"leest_praatA": {"arm": ["kaartD", "kaartV"], "kaart": 1, "knik": 0.14, "kop": [0.4, 0.0, 0.2]}, "leest_praatB": {"als": "leestA"},
		"geeft": {"arm": ["netjes", "geeft"], "kaart": 2, "helt": 0.06, "kop": [0.2, 0.4, 0.0]},
		"duikt": {"duikt": 1, "helt": -0.10},
		"slaaptA": {"stand": "zit", "arm": "zit", "helt": 0.10, "kop": [0.4, -1.4, 0.6], "knik": 0.24, "scheef": 0.24}, "slaaptB": {"stand": "zit", "arm": "zit", "helt": 0.08, "kop": [0.4, -0.9, 0.6], "knik": 0.20, "scheef": 0.24},
	}, true)

func armen() -> Dictionary: return ARMEN.merged(MEER, true)

## Zijn rugzak: van blauw doek, met een klep en een gesp, en kaartjes die eruit steken.
func _schild(t: Transform3D) -> void:
	_T = t
	_doos(Vector3(-5.8, 4.0, 0), Vector3(2.5, 4.6, 4.2), TAS, "tas", 1.4)
	_doos(Vector3(-7.9, 2.2, 0), Vector3(1.0, 2.2, 3.0), TAS_L, "zak", 0.7)
	for q: Array in [[-5.0, 9.6, -1.9, 0.20], [-6.2, 10.2, 0.3, -0.10], [-5.2, 9.4, 2.3, -0.30]]:                 # de kaartjes
		var T := _T
		_T = T * Transform3D(Basis(Vector3.RIGHT, q[3]) * Basis(Vector3.UP, -PI / 4.0 if not achter else PI / 4.0), Vector3(q[0], q[1], q[2]))
		_doos(Vector3.ZERO, Vector3(0.4, 2.1, 1.7), KAART, "kaart%d" % int(float(q[2]) * 10.0), 0.15)
		_T = T
	_bol(Vector3(-5.9, 8.0, 0), Vector3(2.9, 1.2, 4.4), TAS_D, "klep")
	_bol(Vector3(-8.6, 6.4, 0), Vector3(0.6, 0.9, 0.9), Color("#F0C660"), "gesp")
	for kant: float in [-1.0, 1.0]:                                                                         # de banden om zijn schouders
		_staf(Vector3(-3.6, 7.2, kant * 2.9), Vector3(1.8, 7.4, kant * 3.4), 0.62, 0.62, RIEM, "band%d" % kant)
		_staf(Vector3(1.8, 7.4, kant * 3.4), Vector3(3.2, 3.6, kant * 3.9), 0.62, 0.62, RIEM, "band%d" % kant)
	_T = Transform3D.IDENTITY

func _kleed(t: Transform3D, _zit: bool) -> void:
	_T = t
	_bol(Vector3(0, 2.4, 0), Vector3(4.7, 4.7, 4.9), GEEL, "lijf")
	_bol(Vector3(0.4, 5.6, 0), Vector3(3.9, 3.4, 4.1), GEEL, "lijf", 1.4)
	_kleur(Vector3(4.0, 2.0, 0), Vector3(2.4, 3.8, 3.2), GEEL_L, "lijf")
	_T = Transform3D.IDENTITY

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(0.4, 6.0, 0), kop, 3.2, 3.2, GEEL, "nek", 0.8)

func _benen(heup: Vector3, zit: bool) -> void:
	_T = Transform3D.IDENTITY
	for kant: float in [-1.0, 1.0]:
		var q: Array = s["voetd"] if kant > 0.0 else s["voetv"]
		var v := Vector3(0.6 + float(q[0]), float(q[1]) + float(s["op"]) * 0.8, kant * 2.0)
		if zit: v = Vector3(4.8, 0.2, kant * 2.3)
		else: _staf(heup + Vector3(0, -1.4, kant * 1.8), v + Vector3(0, 0.8, 0), 0.62, 0.56, SNAVEL_D, "been%d" % kant)
		for i in [-1, 0, 1]: _staf(v + Vector3(-0.3, 0.55, 0), v + Vector3(2.4 - absf(i) * 0.5, 0.45, i * 1.3), 0.58, 0.48, SNAVEL_, "voet%d" % kant, 0.2)

## Een vleugeltje: kort, met een rafelrandje.
func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var sp := Vector3(1, 1, kant)
	var e := (a[0] as Vector3) * sp
	var h := (a[1] as Vector3) * sp
	var van := Vector3(0.2, 5.6, 3.8) * sp
	_staf(van, e, 1.7, 1.6, GEEL, "arm%d" % kant)
	_staf(e, h, 1.6, 0.95, GEEL, "arm%d" % kant, 0.4)
	var r := (h - e).normalized()
	for i in [-1, 1]: _staf(h - r * 0.6, h + r * 1.0 + Vector3(0.2 * i, -0.5 - 0.3 * i, 0.5 * i), 0.8, 0.42, GEEL_D if i < 0 else GEEL, "arm%d" % kant, 0.3)
	_T = Transform3D.IDENTITY

func _erbij_hem(t: Transform3D) -> void:
	var n := int(s.get("kaart", 0))
	if n == 0: return
	var m := Vector3(6.8, 4.6, 0.2) if n == 1 else Vector3(8.6, 7.4, -3.4)
	_T = Transform3D(Basis(Vector3.UP, PI / 4.0 if not achter else -PI / 4.0) * Basis(Vector3.RIGHT, -0.62 if n == 1 else -0.20), t * m)
	_doos(Vector3.ZERO, Vector3(3.4, 2.5, 0.36), KAART, "kaart", 0.15)
	_wijs("kaart", Vector3(0, 0, 0.5))
	_wijs("blad", Vector3(0, 0, 0.5))                                                                       # zo heet het bij schildpad@tram.gd
	_T = Transform3D.IDENTITY

func _kop(t: Transform3D) -> void:
	_T = t
	var mo := int(p["mond"])
	if s.has("duikt"):                                                                                      # zijn hoofd zit in zijn rugzak: je ziet alleen zijn kuif erboven
		_T = Transform3D(Basis.IDENTITY, Vector3(-4.6, 12.6, 0))
		_bol(Vector3(0, 0, 0), Vector3(3.6, 2.6, 3.7), GEEL, "kop")
	else:
		_bol(Vector3(0, 1.0, 0), Vector3(4.3, 4.1, 4.4), GEEL, "kop")
		for kant: float in [-1.0, 1.0]: _bol(Vector3(1.4, -0.6, kant * 2.3), Vector3(2.3, 2.0, 2.0), GEEL, "kop", 1.0)
		var o: float = {3: 1.5, 1: 0.5, 4: 1.1}.get(mo, 0.0)
		_bol(Vector3(4.7, 0.3 + o * 0.20, 0), Vector3(1.9, 0.95, 1.5), SNAVEL_, "snavel")
		if o > 0.0:
			_bol(Vector3(4.3, -0.5 - o * 0.35, 0), Vector3(1.3, 0.3 + o * 0.4, 1.1), MOND, "keel")
			_bol(Vector3(4.3, -0.8 - o * 0.75, 0), Vector3(1.5, 0.6, 1.2), SNAVEL_D, "ondersnavel")
		else: _bol(Vector3(4.3, -0.5, 0), Vector3(1.5, 0.6, 1.2), SNAVEL_D, "ondersnavel")
	for i in 3: _staf(Vector3(-0.4, 3.6 if s.has("duikt") == false else 2.0, 0), Vector3(-2.4 + i * 1.5, (7.6 if i == 1 else 6.9) - (1.6 if s.has("duikt") else 0.0), (i - 1) * 1.1), 0.85, 0.34, GEEL, "kop", 0.4)      # een kuifje
	_wijs("kop", Vector3(0, 1.0, 0))
	_wijs("oog_ver", Vector3(3.6, 2.0, -2.6))
	_wijs("oog", Vector3(3.0, 2.0, 3.0))
	_wijs("bek", Vector3(5.6, 0.0, 0.4))
	_wijs("blos", Vector3(2.2, -0.4, 4.0))
	_wijs("blos_ver", Vector3(3.6, -0.4, -3.4))
	_T = Transform3D.IDENTITY

const OGEN_K := {
	0: [[".XX.", "XXoX", "XXoX", "XXXX", ".XX."], [".X.", "XoX", "XoX", "XXX", ".X."]], -1: [["....", ".XX.", "XXXX", "XXoX", ".XX."], ["...", ".X.", "XXX", "XoX", ".X."]], 1: [["....", ".XX.", "X..X", "....", "...."], ["...", ".X.", "X.X", "...", "..."]],
	2: [["....", "dddd", "XXoX", "XXXX", ".XX."], ["...", "ddd", "XoX", "XXX", ".X."]], 3: [["....", "....", "X..X", ".XX.", "...."], ["...", "...", "X.X", ".X.", "..."]], 4: [[".XXXX.", "XwwwwX", "XwXXwX", "XwXXwX", "XwwwwX", ".XXXX."], [".XXX.", "XwwwX", "XwXwX", "XwXwX", "XwwwX", ".XXX."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter or s.has("duikt"): return
	var K := {"X": INKT, "o": Color.WHITE, "w": Color("#FFFDF4"), "d": GEEL_D, "p": Color("#F5A878"), "k": Color("#8D8A94")}
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	var oog := int(p["oog"]) if OGEN_K.has(int(p["oog"])) else 0
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN_K[oog][q[1]], K, o, spiegel)
	if int(s.get("kaart", 0)) == 1: _rij(img, z, "kaart", ["kkkkkkk.", "........", "kkkkk..."], K, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	if not (naam.begins_with("leest") or naam == "geeft"): return uit
	uit["kaart"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		var q := _naar(_punt["kaart"], 1 if achter else 0)
		uit["kaart"].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
