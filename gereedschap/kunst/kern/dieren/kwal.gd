# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## KWAL drijft door de lucht, en denkt dat het water is. Roomgeel als een lampenkap, met een koraalrode rok van golfjes, lange slierten, en binnenin een licht. Iemand heeft haar met een touwtje aan een ankertje gezet, anders waait ze weg. Prikken doet ze niet; kietelen wel.
## Lopen is zweven: ze knijpt zich samen en het ankertje stuitert achter haar aan. Hoe ze zich voelt zie je aan hoe hoog ze hangt.
##   gloeit (A en B)    haar grapje: ze gaat aan. Het ankerpunt `lamp` is het midden van haar licht: zet daar in het spel een lampje
##   kietelt (A en B)   met al haar slierten naar voren
## Zonder anker, met een los touwtje om vast te houden, is ze kwal@los (kwal@los.gd).
## Ankers in de .json: bek, rug, lamp, en touw (waar het touwtje ophoudt). Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.

const ROK := Color("#F0998B")
const ROK_D := Color("#CF7470")
const SLIERT := Color("#F8C6B2")
const LICHT_IN := Color("#FFF9DE")
const TOUW := Color("#A07B55")
const IJZER := Color("#6C86A0")
const IJZER_D := Color("#4F677F")
const STRAAL := Color("#FFD27A")               ## Palet.LICHT_D

## hoog: hoe hoog ze hangt; weg: [vooruit, opzij] vanaf haar anker; knijp: 1 = smal en hoog, -1 = plat en wijd; helt: voorover; scheef: opzij; golf: waar haar slierten zijn in hun golf; wijd: hoe ver ze uit elkaar staan;
## ver en dicht: [] = gewoon een sliert, anders waar die heen gaat [vooruit, omhoog, opzij] vanaf haar rand; anker: [vooruit, omhoog, kantelt]; stemming: "" "aan" "uit"; stralen: 0, 1 of 2.
const STIL := {"hoog": 0.0, "weg": [0.0, 0.0], "knijp": 0.0, "helt": 0.0, "scheef": 0.0, "golf": 0.0, "wijd": 0.0, "ver": [], "dicht": [], "anker": [0.0, 0.0, 0.0], "stemming": "", "stralen": 0}
const DOE := {
	"knipper": {"golf": 0.4}, "kijk": {"hoog": 1.4, "scheef": -0.14, "golf": 1.2, "weg": [0.4, -0.8]},
	"praatA": {"hoog": 0.8, "knijp": 0.35, "golf": 0.9, "ver": [1.0, 2.6, 3.8]}, "praatB": {"hoog": -0.2, "knijp": -0.2, "golf": 1.8, "ver": [1.4, 0.4, 4.4]},
	"blijA": {"hoog": 2.6, "knijp": 0.5, "scheef": 0.13, "golf": 1.0, "ver": [0.6, 4.0, 3.6], "dicht": [0.6, 2.6, 4.2], "stemming": "aan"}, "blijB": {"hoog": 0.4, "knijp": -0.6, "scheef": -0.13, "golf": 2.6, "ver": [0.6, 2.6, 4.2], "dicht": [0.6, 4.0, 3.6], "stemming": "aan"},
	"juichA": {"hoog": 4.6, "knijp": 0.9, "golf": 0.6, "wijd": 0.6, "ver": [0.0, 7.4, 3.0], "dicht": [0.0, 7.4, 3.4], "anker": [0.0, 2.6, 0.3], "stemming": "aan", "stralen": 1}, "juichB": {"hoog": 1.0, "knijp": -0.8, "golf": 2.4, "ver": [0.0, 4.4, 5.4], "dicht": [0.0, 4.4, 5.8], "stemming": "aan"},
	"schrikA": {"hoog": 5.0, "knijp": 1.0, "golf": 0.0, "wijd": 1.6, "ver": [1.0, 3.4, 4.8], "dicht": [1.0, 3.4, 5.2], "anker": [0.0, 1.8, -0.3], "stemming": "uit"}, "schrikB": {"hoog": 3.6, "knijp": 0.6, "golf": 1.0, "wijd": 1.0, "stemming": "uit"},
	"sip": {"hoog": -9.6, "knijp": -0.5, "helt": 0.20, "golf": 0.2, "stemming": "uit"},
	"wijs": {"hoog": 0.4, "ver": [3.4, 0.9, 6.6], "scheef": -0.07, "golf": 0.7}, "wuifA": {"hoog": 0.8, "ver": [0.2, 7.0, 4.6], "scheef": 0.07, "golf": 0.6}, "wuifB": {"hoog": 0.4, "ver": [0.2, 7.2, 1.6], "scheef": 0.02, "golf": 1.4},
	"zit": {"hoog": -13.6, "knijp": -0.7, "golf": 0.5, "wijd": 0.8},
	"loopA": {"hoog": 0.8, "weg": [4.4, 0.0], "knijp": 0.9, "helt": 0.26, "golf": 0.2, "anker": [-2.4, 0.0, 0.42]}, "loopM": {"hoog": 1.8, "weg": [3.2, 0.0], "knijp": 0.1, "helt": 0.16, "golf": 1.5, "anker": [-1.0, 2.0, 0.14]}, "loopB": {"hoog": 0.0, "weg": [2.0, 0.0], "knijp": -0.8, "helt": 0.10, "golf": 2.8, "anker": [0.2, 0.0, -0.10]},
	"hap1": {"hoog": -5.4, "helt": 0.30, "weg": [1.2, 0.0], "golf": 0.8, "ver": [4.4, -1.6, -2.6]}, "hap2": {"hoog": -3.6, "knijp": 0.5, "helt": 0.10, "weg": [0.6, 0.0], "golf": 1.6, "ver": [4.4, 2.2, -4.6]},
	"slaaptA": {"hoog": -14.8, "knijp": -0.9, "scheef": 0.16, "golf": 0.2, "wijd": 1.0, "stemming": "uit"}, "slaaptB": {"hoog": -14.2, "knijp": -0.5, "scheef": 0.16, "golf": 0.5, "wijd": 1.0, "stemming": "uit"},
	"gloeitA": {"hoog": 1.8, "knijp": 0.6, "golf": 0.8, "stemming": "aan", "stralen": 1}, "gloeitB": {"hoog": 2.6, "knijp": -0.6, "golf": 2.0, "wijd": 0.5, "stemming": "aan", "stralen": 2},
	"kieteltA": {"hoog": -0.6, "helt": -0.16, "golf": 0.3, "ver": [7.0, 0.4, -1.4], "dicht": [7.4, -2.4, -2.4], "weg": [0.6, 0.0]}, "kieteltB": {"hoog": -0.2, "helt": -0.10, "golf": 1.9, "ver": [7.4, -2.4, -2.4], "dicht": [7.0, 0.4, -1.4], "weg": [0.9, 0.0]},
}
const STEMMING := {"aan": {"b": Color("#FFEFB4"), "t": Color("#FFD89A")}, "uit": {"b": Color("#DCD3DA"), "t": Color("#C4B9C9")}}

var los := false                  ## geen ankertje: het touwtje hangt los (kwal@los.gd)

func _init(_pak := "") -> void:
	groot = 0.95
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#FBE6BE"), "d": ROK_D, "e": ROK, "l": SLIERT, "t": Color("#F7CFA0")},
		"loop": [1.1, 0.30, 1.6],                    # ze zweeft, met schokjes
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"gloeitA": {"oog": 1, "mond": 1}, "gloeitB": {"oog": 1, "mond": 3}, "kieteltA": {"oog": 1, "mond": 1}, "kieteltB": {"oog": 1, "mond": 3}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	C = (geg["kleuren"] as Dictionary).merged(STEMMING.get(s["stemming"], {}), true)
	if achter: s.merge({"ver": s["dicht"], "dicht": s["ver"]}, true)                        # van achteren is rechts haar andere kant
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var om := 1.0 if not achter else -1.0
	var naar := Basis(Vector3.UP, -PI * 0.25 if not achter else -PI * 0.75)                  # recht naar de kijker: zo zie je het ankertje als een anker
	var a: Array = s["anker"]
	var m := Vector3(s["weg"][0], 28.8 + s["hoog"], float(s["weg"][1]) * om)
	var t := _stelsel(m, s["helt"], 0.0, float(s["scheef"]) * om)
	var onder := t * Vector3(0, -3.4, 0)
	var ring := Vector3(a[0] - sin(float(a[2])) * 6.0, a[1], sin(float(a[2])) * 6.0 * om) + Vector3(0, 9.4 * cos(float(a[2])), 0)
	if los: ring = onder + Vector3(-0.6 - s["weg"][0] * 0.5, -maxf(minf(onder.y - 5.0, 21.0), 0.5), 1.4)
	else: _anker(Transform3D(naar * Basis(Vector3.RIGHT, a[2]), Vector3(a[0], a[1], 0)))
	_touwtje(ring, onder)
	_slierten(t, s)
	_koepel(t, s)
	for kant: float in [-1.0, 1.0]:
		var q: Array = s["ver"] if kant < 0.0 else s["dicht"]
		if not q.is_empty(): _arm(t, q, kant)
	_T = Transform3D.IDENTITY
	_wijs("touw", ring)
	_wijs("lamp", m)
	_ruim.assign([Vector3(0, 44, 0), Vector3(-13, 24, 13), Vector3(13, 24, -13), Vector3(8, 0, 8)])

## Een klein ijzeren anker, met een ring bovenaan.
func _anker(t: Transform3D) -> void:
	_T = t
	_staf(Vector3(0, 0.9, 0), Vector3(0, 7.4, 0), 0.66, 0.56, IJZER, "anker")
	_staf(Vector3(0, 6.2, -2.2), Vector3(0, 6.2, 2.2), 0.50, 0.50, IJZER, "anker")
	for kant: float in [-1.0, 1.0]:
		_staf(Vector3(0, 0.8, 0), Vector3(0, 1.3, kant * 2.7), 0.66, 0.60, IJZER, "anker", 0.2)
		_staf(Vector3(0, 1.3, kant * 2.7), Vector3(0, 3.4, kant * 4.5), 0.60, 0.46, IJZER, "anker", 0.2)
		_staf(Vector3(0, 3.9, kant * 4.9), Vector3(0, 2.9, kant * 3.3), 0.30, 0.95, IJZER_D, "anker")
	for i in 8:
		var a := TAU * i / 8.0
		var b := TAU * (i + 1) / 8.0
		_staf(Vector3(0, 8.6 + cos(a) * 1.05, sin(a) * 1.05), Vector3(0, 8.6 + cos(b) * 1.05, sin(b) * 1.05), 0.36, 0.36, IJZER_D, "ring")

## Het touwtje is een draadje van een beeldpunt: hier staan alleen de punten, _teken() trekt het.
func _touwtje(a: Vector3, b: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var slap := maxf(0.0, 10.0 - a.distance_to(b)) * 0.42                                     # hangt ze laag, dan ligt het touwtje in een bocht
	for i in 9:
		var u := i / 8.0
		var w := a.lerp(b, u) + Vector3(1, 0, 1).normalized() * sin(u * PI) * slap + Vector3(-0.7, 0, 0.7) * sin(u * PI * 2.0) * (0.5 + slap * 0.3)
		w.y = maxf(w.y, 0.4)
		_wijs("draad%d" % i, w)

## Haar koepel, met vier lichte ogen van licht erin, en een rok van golfjes.
func _koepel(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var kn: float = s["knijp"]
	var r := Vector3(7.7 - kn * 0.9, 6.5 + kn * 0.9, 7.7 - kn * 0.9)
	_bol(Vector3(0, 0.2, 0), r, C["b"], "kop")
	_kleur(Vector3(0, -2.6, 0), Vector3(20, 1.5, 20), C["t"], "kop")
	for i in 4:
		var a := TAU * (i + 0.5) / 4.0
		_kleur(Vector3(cos(a) * r.x * 0.44, r.y * 0.86, sin(a) * r.x * 0.44), Vector3(r.x * 0.22, 2.6, r.x * 0.22), LICHT_IN, "kop")        # effen: met een kern erin werd het op deze maat een hartje
	var flap := 0.5 - kn * 0.5
	for i in 13:
		var a := TAU * i / 13.0
		_bol(Vector3(cos(a) * (r.x - 0.5 + flap), -3.2 - kn * 0.4 + sin(i * 2.4 + float(s["golf"])) * 0.3, sin(a) * (r.x - 0.5 + flap)), Vector3(1.75, 1.45, 1.75), C["e"], "rok", 0.5)
	_T = t * _stelsel(Vector3.ZERO, 0.0, 0.52 if not achter else -0.4)
	_wijs("oog", Vector3(r.x * 0.87, 2.3, 2.7))
	_wijs("oog_ver", Vector3(r.x * 0.87, 2.3, -2.7))
	_wijs("bek", Vector3(r.x * 0.99, 0.3, 0))
	_wijs("wang", Vector3(r.x * 0.82, 0.4, 4.5))
	_wijs("wang_ver", Vector3(r.x * 0.82, 0.4, -4.5))
	_T = t
	_wijs("rug", Vector3(0, r.y + 0.4, 0))

## Een sliert door een paar punten, die dunner wordt. Wat de vloer raakt schuift naar buiten.
func _sliert(l: Array, ra: float, rb: float, k: Color, g: String, uit: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var q: Array = []
	for p_: Vector3 in l:
		var onder := maxf(0.7 - p_.y, 0.0)
		q.append(Vector3(p_.x, maxf(p_.y, 0.7), p_.z) + uit * onder * 0.55)
	var n := q.size() - 1
	const N := 9
	var vorig: Vector3 = q[0]
	for i in N:
		var u := (i + 1.0) / N * n
		var a := mini(int(u), n - 1)
		var w := (q[a] as Vector3).cubic_interpolate(q[a + 1], q[maxi(a - 1, 0)], q[mini(a + 2, n)], u - a)
		_staf(vorig, w, lerpf(ra, rb, float(i) / N), lerpf(ra, rb, (i + 1.0) / N), k, g, 0.3)
		vorig = w

func _slierten(t: Transform3D, s: Dictionary) -> void:
	var golf: float = s["golf"]
	var wijd: float = s["wijd"]
	for i in 4:                                                                              # vier dikke, met plooien, in het midden
		var a := TAU * (i + 0.5) / 4.0
		var uit := Vector3(cos(a), 0, sin(a))
		var dw := Vector3(-uit.z, 0, uit.x)
		var l: Array = []
		for k in 4: l.append(t * (uit * (2.3 + k * 0.35 * (1.0 + wijd)) + dw * sin(golf * 1.3 + i * 1.7 + k * 1.5) * (0.5 + k * 0.45) + Vector3(0, -3.0 - k * 3.1, 0)))
		_sliert(l, 1.75, 0.75, C["l"], "dik%d" % i, uit)
	for i in 7:                                                                              # zeven dunne, langs de rand
		var a := TAU * (i + 0.2) / 7.0
		var uit := Vector3(cos(a), 0, sin(a))
		var dw := Vector3(-uit.z, 0, uit.x)
		var l: Array = []
		for k in 4: l.append(t * (uit * (5.9 + k * 0.5 * wijd - k * 0.2) + dw * sin(golf * 1.3 + i * 0.9 + k * 1.3 + 2.0) * (0.4 + k * 0.55) + Vector3(0, -3.6 - k * (3.3 + (i % 3) * 0.5), 0)))
		_sliert(l, 0.72, 0.42, C["e"], "dun%d" % i, uit)

## Een sliert waar ze iets mee doet: naar `q` [vooruit, omhoog, opzij] vanaf haar rand.
func _arm(t: Transform3D, q: Array, kant: float) -> void:
	var van := Vector3(2.6 if kant < 0.0 or float(q[0]) > 3.0 else -2.6, -3.4, kant * 5.4)          # opzij van haar gezicht, tenzij ze naar voren reikt
	var eind := van + Vector3(q[0], q[1], float(q[2]) * kant)
	var bocht := van.lerp(eind, 0.45) + Vector3(0.6, -1.6, kant * (1.6 if float(q[2]) > 0.0 else 0.8))
	var l: Array = [t * van, t * bocht, t * van.lerp(eind, 0.85), t * (eind + Vector3(0, 0.5, kant * -0.5))]
	_sliert(l, 1.25, 0.85, C["e"], "arm%d" % int(kant), Vector3.ZERO)
	_T = Transform3D.IDENTITY
	_bol(l[3], Vector3.ONE * 1.2, C["e"], "arm%d" % int(kant), 0.3)

# ------------------------------------------------------------------------------ haar licht, en haar gezicht, in pixels

## Het touwtje (achter alles wat er al staat), en streepjes licht om haar koepel heen.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	var st: int = doet["stralen"]
	const R := 26
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	var nul := Vector2(pl.dx - R, pl.dy - R)
	for i in 8:
		var a := _naar(_punt["draad%d" % i], zicht)
		var b := _naar(_punt["draad%d" % (i + 1)], zicht)
		_lijn(img, Vector2(-a.x if spiegel else a.x, a.y) - nul, Vector2(-b.x if spiegel else b.x, b.y) - nul)
	if los:                                     # een lusje om haar aan vast te houden
		var e := _naar(_punt["draad0"], zicht)
		for i in 12:
			var a := TAU * i / 12.0
			_lijn(img, Vector2(-e.x if spiegel else e.x, e.y + 3.0) - nul + Vector2(cos(a), sin(a)) * 3.0, Vector2(-e.x if spiegel else e.x, e.y + 3.0) - nul + Vector2(cos(a + 0.6), sin(a + 0.6)) * 3.0)
	var q := _naar(_punt["lamp"], zicht)
	var c := Vector2(-q.x if spiegel else q.x, q.y - 1.0) - Vector2(pl.dx - R, pl.dy - R)
	for i in (11 if st > 0 else 0):
		var a := -PI + PI * i / 10.0
		var van := 20.0 + (2.0 if i % 2 == 0 else 0.0) + (1.0 if st == 2 else 0.0)
		var lang := (4 if i % 2 == 0 else 2) + st
		for k in lang:
			var px := Vector2i((c + Vector2(cos(a) * 1.12, sin(a) * 0.98) * (van + k)).floor())
			if Rect2i(Vector2i.ZERO, img.get_size()).has_point(px) and img.get_pixelv(px).a == 0.0: img.set_pixelv(px, STRAAL)
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - R + uit.position.x, pl.dy - R + uit.position.y)

func _lijn(img: Image, a: Vector2, b: Vector2) -> void:
	var n := maxi(ceili(maxf(absf(b.x - a.x), absf(b.y - a.y))), 1)
	for i in n + 1:
		var q := Vector2i(a.lerp(b, float(i) / n).floor())
		if Rect2i(Vector2i.ZERO, img.get_size()).has_point(q) and img.get_pixelv(q).a == 0.0: img.set_pixelv(q, TOUW)

const OOG := {
	0: [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."],
	-1: [".....", ".XXX.", "XXXXX", "XXooX", "XXXXX", ".XXX."],
	1: [".....", ".XXX.", "XX.XX", "X...X", "....."],
	2: [".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."],
	3: [".....", ".....", "X...X", "XX.XX", ".XXX."],
	4: ["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."],
}
const MOND_RIJ := {0: ["l...l", ".lll."], 1: ["mmmmm", "mMMMm", ".mtm."], 2: [".lll.", "l...l"], 3: [".mmm.", "mMMMm", "mtttm", ".mmm."]}

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var b: Color = C["b"]
	var K := {"X": Color("#4A3440"), "o": Color.WHITE, "w": Color.WHITE, "r": Color("#F7A99C"), "d": b.darkened(0.16), "l": Color("#A5625C"), "m": Color("#8C3F48"), "M": Color("#6E2D3A"), "t": TONG}
	var oog := int(p["oog"])
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rrr", "rrr"], K, o, spiegel)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel)

## {bek, rug, lamp, touw}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "lamp": [], "touw": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
