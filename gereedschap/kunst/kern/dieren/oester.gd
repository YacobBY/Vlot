# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## OESTER bewaart geheimen. Haar schelp staat nooit verder open dan nodig is, er hangt een gouden slotje aan, en vraag je iets wat ze niet zeggen mag: klap. Grijspaars met ribbels, van binnen parelmoer, en daarin een zacht mintgroen gezichtje.
## Ze heeft een plat flapje, daar wijst en zwaait ze mee. Lopen is klapperen: bij elke klap een sprongetje. Hoe ver haar schelp open is zegt hoe ze zich voelt (`open`).
##   klapt (A en B)    haar grapje: ze wil het net gaan zeggen, en dan gaat ze dicht
##   kier (A en B)     alleen twee ogen in het donker;  kier_praat (A en B)
##   toont (A en B)    vooruit dan: haar parel;  het ankerpunt `parel` zegt waar
## Ankers in de .json: bek, rug, slot en parel. Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,4 kunstpixel (recht opzij 2).

const SCHELP := Color("#A49CC0")
const SCHELP_D := Color("#7F76A0")
const SCHELP_L := Color("#CFC8E2")
const MOER := Color("#F4EDF6")                 ## parelmoer
const MOER_L := Color("#FBDDE6")
const DONKER := Color("#4C4164")
const GOUD := Color("#F2C653")
const GOUD_D := Color("#B9853A")
const PAREL := Color("#FDF6F4")

## open: hoe ver haar schelp open staat (0 dicht, 1,2 wijd); op: van de vloer; rol: opzij; draai: erbij, naar de kijker; kop: [omhoog, opzij]; voet: [] = binnen, anders waar haar flapje heen gaat [vooruit, omhoog, opzij];
## parel: 1 = je ziet hem; donker: 1 = alleen haar ogen; klap: 1 = streepjes in de lucht, van de klap; slot: hoe ver het slotje slingert.
const STIL := {"open": 1.30, "op": 0.0, "rol": 0.0, "draai": 0.0, "kop": [0.0, 0.0], "voet": [], "parel": 0, "donker": 0, "klap": 0, "slot": 0.0}
const DOE := {
	"kijk": {"open": 1.16, "draai": -0.20, "kop": [0.0, -0.9], "rol": 0.04}, "praatA": {"open": 1.52, "kop": [0.5, 0.0], "slot": 0.10}, "praatB": {"open": 1.06, "kop": [-0.3, 0.0], "slot": -0.06},
	"blijA": {"open": 1.5, "rol": 0.08, "kop": [0.5, 0.6], "slot": 0.20}, "blijB": {"open": 1.22, "rol": -0.08, "op": 0.8, "kop": [0.2, -0.6], "slot": -0.20},
	"juichA": {"open": 1.6, "op": 4.4, "kop": [1.0, 0.0], "voet": [2.0, 8.0, 7.6], "slot": 0.3}, "juichB": {"open": 1.24, "kop": [0.2, 0.0], "voet": [3.0, 5.0, 9.6], "slot": -0.2},
	"schrikA": {"open": 1.56, "op": 3.0, "rol": 0.05, "kop": [0.8, 0.0], "slot": 0.3}, "schrikB": {"open": 0.72, "kop": [-0.8, 0.0], "slot": -0.1},
	"sip": {"open": 0.62, "kop": [-1.2, 0.0], "rol": 0.03}, "wijs": {"open": 1.26, "voet": [5.0, 1.6, 10.6], "rol": -0.04}, "wuifA": {"open": 1.3, "voet": [2.4, 7.4, 8.6], "rol": 0.03}, "wuifB": {"open": 1.3, "voet": [3.2, 4.6, 11.0], "rol": 0.01},
	"zit": {"open": 1.14, "kop": [-0.4, 0.0]}, "loopA": {"open": 0.28, "donker": 1, "slot": 0.14}, "loopM": {"open": 1.2, "op": 4.2, "kop": [0.4, 0.0], "slot": -0.3}, "loopB": {"open": 0.48, "op": 0.8, "kop": [-0.6, 0.0], "slot": 0.2},
	"hap1": {"open": 1.46, "kop": [0.6, 0.0]}, "hap2": {"open": 0.30, "donker": 1}, "slaaptA": {"open": 0.04, "donker": 2}, "slaaptB": {"open": 0.15, "donker": 2},
	"klaptA": {"open": 1.54, "kop": [1.0, 0.0], "slot": 0.2}, "klaptB": {"open": 0.0, "donker": 2, "klap": 1, "slot": 0.45},
	"kierA": {"open": 0.34, "donker": 1}, "kierB": {"open": 0.24, "donker": 1}, "kier_praatA": {"open": 0.44, "donker": 1, "slot": 0.1}, "kier_praatB": {"open": 0.26, "donker": 1, "slot": -0.06},
	"toontA": {"open": 1.26, "kop": [0.0, 0.6], "voet": [4.4, 0.6, 5.4]}, "toontB": {"open": 1.46, "kop": [0.4, 0.8], "voet": [3.4, 3.0, 9.0], "parel": 1},
}

func _init(_pak := "") -> void:
	groot = 0.94
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#BFE4D3"), "d": Color("#82B6A4"), "e": Color("#8ACBB6"), "l": Color("#E6F6EE"), "t": Color("#A6D8C5")},
		"loop": [1.0, 0.24, 3.6],                    # klap, en een sprongetje
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"klaptA": {"mond": 3}, "klaptB": {}, "kierA": {}, "kierB": {"oog": 3}, "kier_praatA": {}, "kier_praatB": {}, "toontA": {"oog": -1}, "toontB": {"oog": 1, "mond": 1}},
	}

func _begin(naam: String) -> Dictionary: return STIL.merged(DOE.get(naam, {}), true)

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var om := 1.0 if not achter else -1.0
	var draai: float = (0.58 + s["draai"]) if not achter else (-0.54 - s["draai"])
	var t := _stelsel(Vector3(0, s["op"], 0), 0.0, draai, float(s["rol"]) * om)
	var open_: float = s["open"]
	# de onderste helft: een kom, met een geschulpte rand
	_T = t
	_bol(Vector3(0, 3.0, 0), Vector3(7.4, 3.1, 8.8), SCHELP, "onder")
	_kleur(Vector3(0, 5.6, 0), Vector3(6.6, 1.5, 8.0), MOER if open_ > 0.3 else DONKER, "onder")
	_ribbels("onder", Vector3(0, 3.0, 0), Vector3(7.4, 3.1, 8.8))
	# de bovenste helft draait om een scharnier aan de achterkant
	_T = t * Transform3D(Basis(Vector3.BACK, open_ - 0.10), Vector3(-6.0, 4.9, 0))
	_bol(Vector3(6.0, 0.9, 0), Vector3(7.6, 2.7, 9.0), SCHELP, "boven")
	_kleur(Vector3(6.2, -1.1, 0), Vector3(6.8, 1.35, 8.0), MOER, "boven")
	_kleur(Vector3(4.0, -1.2, 2.6), Vector3(2.2, 1.5, 1.5), MOER_L, "boven")
	_kleur(Vector3(7.4, -1.2, -3.0), Vector3(1.8, 1.5, 2.2), MOER_L, "boven")
	_ribbels("boven", Vector3(6.0, 0.9, 0), Vector3(7.6, 2.7, 9.0))
	_wijs("rug", Vector3(5.0, 3.8, 0))
	_T = t
	_staf(Vector3(-6.2, 4.6, -3.4), Vector3(-6.2, 4.6, 3.4), 1.5, 1.5, SCHELP_D, "scharnier")
	_gezichtje(t, s, open_, om)
	_slotje(t, s)
	if not (s["voet"] as Array).is_empty(): _flapje(t, s["voet"])
	if s["parel"]:
		var q: Array = s["voet"]
		var m := Vector3(3.6, 5.6, -2.0) + Vector3(q[0], q[1], -float(q[2])) + Vector3(0.2, 3.0, 0.2)        # hij ligt boven op haar flapje
		_T = t
		_bol(m, Vector3.ONE * 2.2, PAREL, "parel")
		_kleur(m + Vector3(0.9, 1.2, -0.4), Vector3.ONE * 0.9, Color.WHITE, "parel")
		_wijs("parel", m)
	_T = Transform3D.IDENTITY
	_ruim.assign([Vector3(0, 32, 0), Vector3(-13, 8, 13), Vector3(13, 8, -13), Vector3(12, 0, 12)])

## Ribbels over de schelp: ze waaieren uit het scharnier naar de rand, en die rand heeft schulpen.
func _ribbels(g: String, m: Vector3, r: Vector3) -> void:
	var boven := 1.0 if g == "boven" else -1.0
	for i in 9:
		var a := (i - 4) * 0.36
		_bol(m + Vector3(cos(a) * r.x * 0.93, -0.9 * boven, sin(a) * r.z * 0.93), Vector3(1.35, 1.0, 1.55), SCHELP_L, g, 0.7)
	for i in 7:
		var rand := Vector2(cos((i - 3) * 0.44) * 0.90, sin((i - 3) * 0.44) * 0.90)           # op de schelp, in delen van zijn straal
		var van := Vector2(-0.86, (i - 3) * 0.07)
		for k in 9:
			var q := van.lerp(rand, 0.18 + k * 0.095)
			var hoog := sqrt(maxf(1.0 - q.length_squared(), 0.02))
			_kleur(m + Vector3(q.x * r.x, hoog * r.y * boven, q.y * r.z), Vector3(0.85, 0.9, 0.42), SCHELP_D, g, Vector3(0, -(rand - van).angle(), 0))

func _gezichtje(t: Transform3D, s: Dictionary, open_: float, om: float) -> void:
	_T = t
	var wat: int = s["donker"]
	for n: String in ["oog", "oog_ver", "bek", "wang", "wang_ver"]: _punt[n] = Vector3(0, -60, 0)
	if wat == 2 or achter and wat == 1:
		_bol(Vector3(0, -60, 0), Vector3.ONE * 0.1, C["b"], "kop")
		_wijs("bek", Vector3(7.0, 5.0, 0))
		return
	var k := Vector3(0.2, 6.8 + s["kop"][0], float(s["kop"][1]) * om)
	if wat == 1:                                                                             # in de kier: een donkere holte, met twee ogen
		k = Vector3(0.6, 5.2, 0)
		_bol(k, Vector3(6.4, 1.0 + open_ * 3.0, 7.4), DONKER, "kop")
		_wijs("oog", Vector3(6.6, 5.9 + open_ * 2.2, 2.3))
		_wijs("oog_ver", Vector3(6.6, 5.9 + open_ * 2.2, -2.3))
		_wijs("bek", Vector3(7.0, 5.0, 0))
		return
	_bol(k, Vector3(4.6, 3.9, 5.6), C["b"], "kop")
	_bol(k + Vector3(0.9, -1.4, 0), Vector3(4.4, 2.8, 5.8), C["b"], "kop", 1.5)
	for i: int in [-2, -1, 0, 1, 2]: _bol(k + Vector3(-0.4 - absf(i) * 0.5, 3.3 - absf(i) * 0.5, i * 1.7), Vector3(1.3, 1.2, 1.2), C["e"], "kop", 0.6)      # een krulletje boven haar gezicht
	_wijs("oog", k + Vector3(4.2, 0.6, 2.4))
	_wijs("oog_ver", k + Vector3(4.2, 0.6, -2.4))
	_wijs("bek", k + Vector3(5.0, -1.5, 0))
	_wijs("wang", k + Vector3(3.6, -1.1, 4.2))
	_wijs("wang_ver", k + Vector3(3.6, -1.1, -4.2))

## Haar slotje hangt aan de rand van de onderste schelp.
func _slotje(t: Transform3D, s: Dictionary) -> void:
	_T = t * Transform3D(Basis(Vector3.RIGHT, float(s["slot"])), Vector3(7.8, 3.6, 1.6))
	for i in 6:
		var a := PI * i / 6.0
		var b := PI * (i + 1) / 6.0
		_staf(Vector3(0.5, -0.9 + sin(a) * 1.3, cos(a) * 1.1), Vector3(0.5, -0.9 + sin(b) * 1.3, cos(b) * 1.1), 0.42, 0.42, GOUD_D, "beugel")
	_doos(Vector3(0.6, -2.3, 0), Vector3(0.7, 1.5, 1.75), GOUD, "slot", 0.5)
	_wijs("slot", Vector3(1.4, -2.2, 0))

## Een flapje dat uit haar schelp komt, plat als een blad, met een geschulpt randje: naar `q` [vooruit, omhoog, opzij].
func _flapje(t: Transform3D, q: Array) -> void:
	_T = t
	var van := Vector3(3.0, 5.4, -3.4)
	var eind := Vector3(3.6, 5.6, -2.0) + Vector3(q[0], q[1], -float(q[2]))
	var w := (eind - van).normalized()
	var kijker := t.basis.inverse() * (Vector3(1, 1, 1) if not achter else Vector3(-1, 1, 1)).normalized()
	var dw := kijker.cross(w).normalized() if kijker.cross(w).length() > 0.25 else Vector3(1, 0, 0)
	var lang := van.distance_to(eind) * 0.5
	_blad(van.lerp(eind, 0.5), w, dw, Vector3(lang + 0.6, 1.7, 0.7), C["b"], "flapje", 0.6)
	for i: int in [-1, 0, 1]: _bol(eind + dw * i * 1.35 - w * absf(i) * 0.9, Vector3(1.25, 1.25, 1.25), C["e"], "flapje", 0.5)

# ------------------------------------------------------------------------------ de klap, en haar gezicht, in pixels

## Als ze dichtklapt springen er streepjes om haar heen.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	if int(doet["klap"]) == 0: return pl
	const R := 14
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	var c := Vector2(img.get_width() * 0.5, img.get_height() * 0.52)
	var rx := pl.img.get_width() * 0.5
	var ry := pl.img.get_height() * 0.5
	for i in 10:
		var a := PI + PI * (i + 0.5) / 10.0
		for k in (5 if i % 2 == 0 else 3):
			var px := Vector2i((c + Vector2(cos(a) * (rx + 3.0 + k), sin(a) * (ry + 3.0 + k))).floor())
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(px) and img.get_pixelv(px).a == 0.0: img.set_pixelv(px, SCHELP_D)
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - R + uit.position.x, pl.dy - R + uit.position.y)

const OOG := {
	0: [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."],
	-1: [".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."],
	1: [".....", ".XXX.", "XX.XX", "X...X", "....."],
	2: [".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."],
	3: [".....", ".....", "X...X", "XX.XX", ".XXX."],
	4: ["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."],
}
## In het donker zie je alleen het wit van haar ogen.
const KIEROOG := {0: [".www.", "wXXww", "wXXww", ".www."], 3: [".....", "wwwww", "....."], 4: ["wwwww", "wwXww", "wwwww"]}
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mmmmm", "mMMMm", ".mtm."], 2: [".ll.", "l..l"], 3: [".mm.", "mMMm", "mttm", ".mm."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#44304A"), "o": Color.WHITE, "w": Color("#FFFDF4"), "d": C["d"], "r": Color("#F0948F"), "l": Color("#A55B62"), "m": Color("#8A3B50"), "M": Color("#6C2A40"), "t": TONG, "k": GOUD_D}
	_erop(img, z, "slot", ["kk", "kk", ".k"], K, o, spiegel)
	var wat: int = doet["donker"]
	if wat == 2: return
	var oog := int(p["oog"])
	if wat == 1:
		for n: String in ["oog_ver", "oog"]: _rij(img, z, n, KIEROOG[oog if KIEROOG.has(oog) else 0], K, o, spiegel)
		return
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rr", "rr"], K, o, spiegel)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel)

## {bek, rug, slot, parel}: per richting [x, y] in kunstpixels vanaf het voetpunt; parel alleen als je hem ziet.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "slot": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		if rot == 0 and _punt.has("parel"): uit["parel"] = []
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
