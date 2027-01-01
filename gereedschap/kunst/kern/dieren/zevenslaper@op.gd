# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol@zwart.gd"
## Zevenslaper op zijn pootjes: zo loopt hij rond in zijn eigen herfst (en in april in jouw verhaal). Zijn eikenblad draagt hij als een mantel, zijn pluimstaart steekt erachter omhoog. Hij loopt met zijn ogen dicht.
##   wakker             zijn ogen open, voor een minuut: hij ziet het ijs. Ook wakker_knipper, wakker_praatA en wakker_praatB
##   rekt (A en B)      hij rekt zich uit, met een geeuw: april
##   zucht (A en B)     zoals altijd
## Opgerold, in zijn bakje, is hij `zevenslaper`; daar staat ook zijn portret (zijn open ogen zijn het gezicht `schrik`). Het skelet en de houdingen komen van mol@zwart.gd.
const Z := preload("res://kern/dieren/zevenslaper.gd")
const GRIJS := Color("#A9A7B3")
const GRIJS_L := Color("#E9E5E6")

func _init() -> void:
	super()
	BOUW = {"groot": 0.92, "hoog": 4.2, "zit": 3.0, "nek": 0.6, "draai": 0.44}
	groot = BOUW["groot"]

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": GRIJS, "d": Z.GRIJS_D, "e": ROZE, "l": GRIJS_L},
		"loop": [0.7, 0.34, 1.6], "staat": "twee", "plek": "praatstraat",
		"alleen_voor": ["wakker", "wakker_knipper", "wakker_praatA", "wakker_praatB", "zit_praatA", "zit_praatB"],
		"eigen": {"wakker": {"oog": 5}, "wakker_knipper": {"oog": 3}, "wakker_praatA": {"oog": 5, "mond": 3}, "wakker_praatB": {"oog": 5}, "rektA": {"oog": 1, "mond": 3}, "rektB": {"oog": 1, "mond": 3}, "zuchtA": {}, "zuchtB": {"mond": 4}, "zit_praatA": {"mond": 3}, "zit_praatB": {}},
		"ook": {"rekt": "rektA", "zucht": "zuchtA"},
	}

func doe() -> Dictionary:
	return HOUD.merged({
		"wakker": {"kop": [0.0, 0.8, 0.0], "knik": -0.06}, "wakker_knipper": {"kop": [0.0, 0.8, 0.0], "knik": -0.06}, "wakker_praatA": {"arm": ["netjes", "praat_laag"], "kop": [0.0, 1.1, 0.0], "knik": -0.12}, "wakker_praatB": {"kop": [0.0, 0.8, 0.0], "knik": -0.04},
		"rektA": {"arm": "juichtB", "kop": [-0.3, 0.6, 0.0], "knik": -0.34, "helt": -0.10}, "rektB": {"arm": "juichtA", "op": 0.6, "kop": [-0.4, 1.2, 0.0], "knik": -0.46, "helt": -0.14, "zij": 0.08},
		"zuchtA": {"kop": [-0.2, 1.2, 0.0], "knik": -0.22, "dik": 1.14}, "zuchtB": {"arm": "slap", "kop": [0.5, -0.6, 0.0], "knik": 0.14, "dik": 0.92},
		"slaaptA": {"stand": "zit", "arm": "zit", "helt": 0.10, "kop": [0.5, -1.2, 0.3], "knik": 0.16, "scheef": 0.20}, "slaaptB": {"stand": "zit", "arm": "zit", "helt": 0.08, "kop": [0.5, -0.7, 0.3], "knik": 0.10, "scheef": 0.20},
	}, true)

func mouw() -> Color: return GRIJS

## Zijn staart, een pluim die achter hem omhoog staat, en het blad over zijn rug.
func _schild(t: Transform3D) -> void:
	_T = Transform3D.IDENTITY
	var zit_: bool = s["stand"] == "zit"
	var op: float = float(s["op"]) * 0.7
	var z := -1.0 if not achter else 1.0                                                                    # hij komt langs de verre kant omhoog, zodat je hem ziet
	var l: Array = [t * Vector3(-3.4, -1.4, 0), Vector3(-7.4, 2.2 + op, 1.6 * z), Vector3(-9.0, 7.6 + op, 3.4 * z), Vector3(-7.6, 13.4 + op, 5.0 * z), Vector3(-9.4, 17.4 + op, 6.4 * z)]
	if zit_: l = [t * Vector3(-3.4, -1.0, 0), Vector3(-7.0, 2.2, 1.6 * z), Vector3(-8.6, 6.4, 3.4 * z), Vector3(-7.4, 11.2, 5.0 * z), Vector3(-9.0, 14.6, 6.0 * z)]
	var was: Vector3 = l[0]
	for i in 18:
		var v := (i + 1.0) / 18.0 * 4.0
		var n := mini(int(v), 3)
		var w := (l[n] as Vector3).cubic_interpolate(l[n + 1], l[maxi(n - 1, 0)], l[mini(n + 2, 4)], v - n)
		var u := (i + 1) / 18.0
		var dik := lerpf(1.2, 2.9, smoothstep(0.0, 0.5, u)) * (1.0 - 0.60 * smoothstep(0.80, 1.0, u))
		_staf(was, w, dik, dik, Z.PLUIM, "staart", 0.5)
		if i % 2 == 0 and i > 4: _bol(w + Vector3(-0.7, 0.2, z * 0.9 * (1.0 if i % 4 else -1.0)) * dik * 0.55, Vector3.ONE * dik * 0.62, Z.PLUIM_L, "staart", 0.3)
		was = w

func _kleed(t: Transform3D, _zit: bool) -> void:
	var d_: float = s.get("dik", 1.0)
	_T = t
	_bol(Vector3(0, 0.2, 0), Vector3(4.3 * d_, 3.7, 4.6 * d_), GRIJS, "lijf")
	_bol(Vector3(0.1, 3.8, 0), Vector3(4.4 * d_, 4.8, 4.7 * d_), GRIJS, "lijf", 2.0)
	_bol(Vector3(0.1, 7.0, 0), Vector3(3.5, 2.5, 3.9), GRIJS, "lijf", 1.6)
	_kleur(Vector3(4.2, 2.4, 0), Vector3(2.6, 5.6, 3.4), GRIJS_L, "lijf")
	# het blad: over zijn rug, met het steeltje als speld onder zijn kin
	_T = t * Transform3D(Basis(Vector3.BACK, 1.34), Vector3(-4.6 * d_, 3.4, 0)) * Transform3D(Basis(Vector3.RIGHT, PI), Vector3.ZERO)
	_mantel()
	_T = t
	for kant: float in [-1.0, 1.0]: _staf(Vector3(-2.6, 8.4, kant * 3.4), Vector3(3.6, 7.2, kant * 1.0), 0.62, 0.50, Z.EIK_D, "speld%d" % kant)
	_bol(Vector3(4.0, 7.0, 0), Vector3.ONE * 0.85, Z.EIK_L, "knoop")
	_T = Transform3D.IDENTITY

func _mantel() -> void:
	var op := func(u: float, v: float) -> Vector3: return Vector3(u, -v * v * 0.075, v)                       # het buigt om zijn schouders
	_blad(Vector3(-0.2, 0.2, 0), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(5.8, 2.5, 0.55), Z.EIK, "eikenblad", 0.2)
	for q: Array in [[3.2, 3.0, 2.1], [-0.6, 3.8, 2.6], [-4.2, 2.8, 1.9]]:
		for k: float in [-1.0, 1.0]:
			var van: Vector3 = op.call(float(q[0]) + 0.6, 0.0)
			var naar: Vector3 = op.call(float(q[0]) - 0.7, k * (float(q[1]) + 1.0))
			_blad(van.lerp(naar, 0.56), naar - van, Vector3(1, 0, 0), Vector3(q[2], 1.65, 0.55), Z.EIK, "eikenblad", 0.1)
	_staf(Vector3(5.4, 0.72, 0), Vector3(-5.8, 0.72, 0), 0.40, 0.34, Z.EIK_L, "nerf")

func _nek(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	_staf(t * Vector3(0.2, 7.4, 0), kop + Vector3(-0.2, -0.6, 0), 2.8, 3.0, GRIJS, "nek", 0.8)

func _benen(heup: Vector3, zit: bool) -> void:
	super(heup, zit)
	for v: Dictionary in _vorm: if v["k"] == PYJ: v["k"] = GRIJS
	for v: Array in _vlek: if v[2] == PYJ_L: v[2] = GRIJS

## Kleine roze handjes.
func _schep(h: Vector3, r: Vector3, kant: float) -> void:
	_bol(h + r * 0.6, Vector3.ONE * 1.20, ROZE, "hand%d" % kant)
	_bol(h + r * 0.8 + Vector3(0.5, 0.7, -kant * 0.5), Vector3.ONE * 0.60, ROZE, "hand%d" % kant, 0.3)

func _kop(t: Transform3D) -> void:
	_T = t
	var mo := int(p["mond"])
	_bol(Vector3(-0.3, 1.2, 0), Vector3(4.5, 4.1, 4.6), GRIJS, "kop")
	_bol(Vector3(3.0, 0.0, 0), Vector3(2.4, 1.9, 2.4), GRIJS_L, "kop", 1.2)
	for kant: float in [-1.0, 1.0]:
		_bol(Vector3(1.6, -0.5, kant * 2.2), Vector3(2.3, 1.9, 2.0), GRIJS_L, "kop", 1.0)
		_kleur(Vector3(2.7, 2.1, kant * 2.6), Vector3(2.3, 1.7, 1.9), Z.KRING, "kop")
		var h: float = {"perk": 0.9, "hang": -0.9, "vooruit": 0.3}.get(str(p["oor"]), 0.0)
		var m := Vector3(-1.2, 4.8 + h * 0.6, kant * (3.7 - h * 0.1))
		_bol(m, Vector3(0.95, 2.1, 2.0), GRIJS, "oor%d" % kant)
		_kleur(m + Vector3(0.85, 0, 0), Vector3(1.1, 1.4, 1.3), ROZE, "oor%d" % kant)
	_bol(Vector3(5.3, 0.6, 0), Vector3(0.85, 0.80, 1.0), ROZE_D, "neus")
	if mo in [1, 3, 4]:
		var laag: float = {1: 0.6, 3: 1.7, 4: 1.4}[mo]
		_bol(Vector3(3.9, -1.4 - laag * 0.5, 0), Vector3(1.6, 0.5 + laag * 0.5, 1.5 if mo != 4 else 1.1), MOND, "keel")
		_bol(Vector3(3.3, -1.8 - laag, 0), Vector3(1.9, 0.85, 1.6), GRIJS_L, "kaak", 0.3)
		if mo == 3: _bol(Vector3(4.6, -1.5 - laag * 0.8, 0), Vector3(1.0, 0.5, 1.0), TONG, "tong")
	_wijs("kop", Vector3(0, 1.2, 0))
	_wijs("oog_ver", Vector3(4.1, 2.1, -2.3))
	_wijs("oog", Vector3(3.5, 2.1, 2.9))
	_wijs("bek", Vector3(4.5, -1.3, 0.3))
	_wijs("snor", Vector3(3.6, -0.3, 2.3))
	_wijs("blos", Vector3(2.0, 0.0, 4.0))
	_wijs("blos_ver", Vector3(3.2, 0.0, -3.4))
	_T = Transform3D.IDENTITY

const OGEN_Z := {                       ## [dichtbij, ver]: dicht, ook als hij loopt. 5 = wakker
	0: [["X...X", ".XXX."], ["X..X", ".XX."]], -1: [["X...X", ".XXX."], ["X..X", ".XX."]], 1: [[".XXX.", "X...X"], [".XX.", "X..X"]], 2: [["...XX", "XXX.."], ["XX..", "..XX"]], 3: [[".....", "XXXXX"], ["....", "XXXX"]], 4: [["X...X", ".X.X.", "..X.."], ["X..X", ".XX."]],
	5: [[".www.", "wXXow", "wXXXw", "wXXXw", ".www."], [".ww.", "wXow", "wXXw", "wXXw", ".ww."]],
}

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if achter: return
	var K := {"X": Z.INKT, "w": Color("#FFFDF4"), "o": Color.WHITE, "p": Color("#E7A3A0"), "m": Color("#6B5A62"), "s": Color("#73707D")}
	for naam: String in ["blos", "blos_ver"]: _rij(img, z, naam, [".pp", "ppp"], K, o, spiegel)
	var oog := int(p["oog"]) if OGEN_Z.has(int(p["oog"])) else 0
	for q: Array in [["oog_ver", 1], ["oog", 0]]: _rij(img, z, q[0], OGEN_Z[oog][q[1]], K, o, spiegel)
	var mo := int(p["mond"])
	if mo == 2: _rij(img, z, "bek", [".mm.", "m..m"], K, o, spiegel)
	elif mo == 0: _rij(img, z, "bek", ["m...", ".mmm"], K, o, spiegel)
	_erop(img, z, "snor", ["..s", "ss.", "..s", "ss."] if not spiegel else ["s..", ".ss", "s..", ".ss"], K, o, spiegel, Vector2i(-4 if not spiegel else 4, 1), true)
