# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/vos@hoed.gd"
## VOS DOET WAT ER IN HET VERHAAL STAAT (Los), met zijn hoed op. Alles heeft een A en een B, om en om.
##   lacht    hij rolt om van het lachen: op zijn rug, poten in de lucht, zijn hoed ernaast (hoofdstukje 7)
##   tilt     hij tilt om de beurt een poot op: geen soep en geen stoep (6), en: Punt, ik stond op je (16)
##   kom      hij slaapt met zijn neus in zijn kom (10); de kom zit eraan vast
##   scheel   Punt plakt als zegel op zijn neus, en hij kijkt ernaar met allebei zijn ogen (16). `scheel_praat` (A en B) praat hij erbij
const KOM := Color("#8FBDE6")
const KOM_L := Color("#FBF7EF")
const SOEP := Color("#F2A850")
const ZEGEL := ["kWkWkWkWkWk", "WgggsssgggW", "kggsssssggk", "WgsssssssgW", "kgsfffffsgk", "WgsfzfzfsgW", "kgsffnffsgk", "WgoowoowogW", "kgowoowoogk", "WgggggggggW", "kWkWkWkWkWk"]
const ZEGEL_K := {"W": Color("#FFFFFF"), "k": Color("#B9AEC2"), "g": Color("#BFE3D0"), "s": Color("#8A6A58"), "f": Color("#F8E4CF"), "z": Color("#4A3B3F"), "n": Color("#6B5147"), "o": Color("#DD7B4E"), "w": Color("#E6F4EA")}

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"lachtA": {}, "lachtB": {}, "tiltA": {}, "tiltB": {}, "komA": {}, "komB": {}, "scheelA": {}, "scheelB": {}, "scheel_praatA": {}, "scheel_praatB": {}}
	g["ook"] = {"lacht": "lachtA", "tilt": "tiltA", "kom": "komA", "scheel": "scheelA", "scheel_praat": "scheel_praatA"}
	return g

func houdingen() -> Array: return ["rust", "knipper"] + gegevens()["eigen"].keys()

func houding(naam: String) -> Dictionary:
	var a := naam.ends_with("A")
	var wat := naam.trim_suffix("A").trim_suffix("B")
	match wat:
		"lacht": return super("rust").merged({"doet": wat, "k": 0 if a else 1, "oog": 1, "mond": 3 if a else 1, "oor": "perk", "stand": "lig"}, true)
		"tilt": return super("rust").merged({"doet": wat, "k": 0 if a else 1, "oor": "hang" if a else "rust", "mond": 2, "hy": -1}, true)
		"kom": return super("rust").merged({"doet": wat, "k": 0 if a else 1, "oog": 3, "oor": "hang", "stand": "zit", "adem": 0 if a else 1}, true)
		"scheel", "scheel_praat": return super("rust").merged({"doet": "scheel", "k": 0 if a else 1, "oog": 7, "oor": "vooruit" if a else "perk", "mond": 0 if wat == "scheel" else (3 if a else 1)}, true)
	return super(naam)

func _opgerold() -> void:
	if p.get("doet", "") != "lacht": super(); return
	var k := int(p["k"])
	var w := 0.16 if k == 0 else -0.16
	_lijf = _stelsel(Vector3(-2.0, 4.3, 0), 0.0, 0.0, w)
	_T = _lijf
	_staf(Vector3(-5.0, 0, 0), Vector3(4.6, -0.2, 0), 4.1, 3.9, C["b"], "lijf")
	_kleur(Vector3(1.0, 3.4, 0), Vector3(7.0, 2.6, 2.8), C["l"], "lijf")          # zijn witte buik naar boven
	_wijs("rug", Vector3(-3.0, 4.0, 0))
	for i in 4:
		var voor := i > 1
		var kant := -1.0 if i % 2 == 0 else 1.0
		var z := 1.0 if (i + k) % 2 == 0 else -1.0
		var a := Vector3(4.0 if voor else -4.6, 1.6, kant * 2.4)
		var kn := a + Vector3((1.4 if voor else -1.8) + z * 0.6, 3.8, kant * 1.6)
		var h := kn + Vector3((-0.4 if voor else 0.8) + z * 1.6, 4.0, kant * 0.8)
		var g := "been%d" % i
		_staf(a, kn, 2.2, 1.8, C["b"], g)
		_staf(kn, kn.lerp(h, 0.4), 1.8, 1.65, C["b"], g)
		_staf(kn.lerp(h, 0.4), h, 1.65, 1.6, C["e"], g)
		_bol(h + Vector3(0, 0.5, 0), Vector3(1.9, 1.9, 1.9), C["e"], g, 0.4)
	_T = Transform3D.IDENTITY
	_pluim([Vector3(-8.6, 3.0, 0), Vector3(-12.0, 2.6, 2.6), Vector3(-14.0, 3.4, 6.6), Vector3(-11.6 if k == 0 else -15.4, 4.0, 10.6)], 0.94)
	_staf(Vector3(3.0, 4.4, 0), Vector3(7.0, 5.0, 0.4), 3.4, 3.2, C["b"], "lijf", 1.6)
	_kop(_stelsel(Vector3(8.4, 5.6, 0.8), -0.30, _draai(), 0.44 + w))
	_T = Transform3D(Basis(Vector3.RIGHT, 0.5), Vector3(4.6, 1.2, 13.0))                  # zijn hoed rolde eraf
	_hoedje()

func _zittend() -> void:
	super()
	if p.get("doet", "") != "kom": return
	# zijn kop ligt voorover in de kom: de kop die net getekend is gaat eraf, en komt lager terug
	_vorm = _vorm.filter(func(w: Dictionary) -> bool: return not str(w["g"]) in ["kop", "oor-1", "oor1", "rand", "hoed", "veer"])
	_vlek = _vlek.filter(func(w: Array) -> bool: return not str(w[3]) in ["kop", "oor-1", "oor1", "hoed"])
	var ad := 0.5 if int(p["k"]) == 1 else 0.0
	var kop := Vector3(9.4, 10.4 + ad, 0.4)
	_T = Transform3D.IDENTITY
	_staf(Vector3(3.0, 9.0, 0), kop + Vector3(-1.4, -0.6, 0), 3.4, 3.2, C["b"], "lijf", 1.6)
	_kop(_stelsel(kop, 0.62, _draai(), 0.0))
	_T = Transform3D(Basis.IDENTITY, Vector3(15.6, 0.2, 3.6))
	_bus(Vector3(0, 0.5, 0), 0.5, 2.2, 2.4, KOM, "kom", 0.3)
	_bus(Vector3(0, 2.4, 0), 1.9, 2.6, 5.0, KOM, "kom", 0.6)
	_bus(Vector3(0, 4.5, 0), 0.5, 5.3, 5.4, KOM_L, "komrand", 0.4)
	_bus(Vector3(0, 4.9, 0), 0.25, 4.5, 4.5, SOEP, "komsoep", 0.1)
	_T = Transform3D.IDENTITY

func _op_vier() -> void:
	super()
	if p.get("doet", "") != "tilt": return
	var i := 3 if int(p["k"]) == 0 else 2
	var kant := 1.0 if i == 3 else -1.0
	_vorm = _vorm.filter(func(w: Dictionary) -> bool: return str(w["g"]) != "poot%d" % i)
	var a: Vector3 = _lijf * Vector3(5.4, -1.0, kant * 2.5)
	var kn := a + Vector3(3.6, -1.6, kant * 1.4)
	var h := kn + Vector3(2.0, 2.8 if i == 3 else 3.2, kant * 1.2)
	_T = Transform3D.IDENTITY
	_staf(a, kn, 2.1, 1.75, C["b"], "poot_op")
	_staf(kn, kn.lerp(h, 0.35), 1.75, 1.6, C["b"], "poot_op")
	_staf(kn.lerp(h, 0.35), h, 1.65, 1.6, C["e"], "poot_op")
	_bol(h + Vector3(0.4, 0.3, 0), Vector3(2.0, 2.0, 1.9), C["e"], "poot_op", 0.4)

func _hoofd(t: Transform3D) -> void:
	if p.get("doet", "") != "lacht": super(t)

func _hoedje() -> void:
	_bus(Vector3(0, 0, 0), 0.55, 6.3, 6.5, VILT_D, "rand", 0.5)
	_bus(Vector3(0, 2.7, 0), 2.6, 4.2, 3.4, VILT, "hoed", 1.1)
	_kleur(Vector3(0, 0.9, 0), Vector3(9, 0.9, 9), LINT, "hoed")
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	if p.get("doet", "") != "scheel": super(img, z, o, spiegel); return
	var q := p
	p = p.merged({"oog": 1}, true)
	super(img, z, o, spiegel)
	p = q
	var K := {"w": Color("#FFFFFF"), "z": Color("#4A3336"), "b": C["b"]}
	# twee grote ogen, met de pupillen naar elkaar toe
	_erop(img, z, "oog", [".wwww.", "wwwwww", "wwwwzz", "wwwwzz", "wwwwww", ".wwww."] if int(p["k"]) == 0 else ["bbbbbb", ".wwww.", "wwwwzz", "wwwwzz", "wwwwww", ".wwww."], K, o, spiegel, Vector2i(0, -1))
	_erop(img, z, "oog_ver", [".www.", "wwwww", "zzwww", "zzwww", "wwwww", ".www."] if int(p["k"]) == 0 else ["bbbbb", ".www.", "zzwww", "zzwww", "wwwww", ".www."], K, o, spiegel, Vector2i(0, -1))
	var rijen: Array = ZEGEL.duplicate()
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())
	_erop(img, z, "neus", rijen, ZEGEL_K, o, spiegel, Vector2i(0, 1), true)
