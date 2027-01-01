# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/_maatje.gd"
## GARNAAL heeft een geheugen als een garnaal: hij vergeet alles. Daarom zitten er lintjes om zijn voelsprieten, en gele briefjes op zijn lijf (leeg, of met streepjes: hij is ook vergeten wat erop moest). Zijn bril zoekt hij de hele dag; die staat op zijn voorhoofd.
## Klein, krom als een komma, zalmroze met witte strepen, en hij zit op zijn eigen staart. Lopen is hupsen.
##   vergeet (A en B)   zijn grapje: "O ja!" Een vinger omhoog, en dan is het weg: er komen alleen wolkjes uit zijn hoofd
##   zoekt (A en B)     hij klopt op zijn buik en kijkt om zich heen: waar is mijn bril?
##   weet (A en B)      hij weet het weer
## Vindt hij zijn bril, dan is hij garnaal@bril (garnaal@bril.gd): dezelfde garnaal, met zijn bril op zijn neus.
## Ankers in de .json: bek, rug en bril. Alles wat een houding anders maakt staat in DOE.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is hier 1,2 kunstpixel.

const STREEP := Color("#D9606C")
const LINT := Color("#4E9FA8")
const BRIEF := Color("#FBE382")
const BRIEF_D := Color("#D9B455")
const BRIL := Color("#6A4A7C")
const GLAS := Color("#E3F4F4")
const SPRIET := Color("#B9505F")
const WOLK := Color("#EEF2F6")
const WOLKJE := [[".ww..", "wwww.", "wwwww", ".ccc."], ["..www...", ".wwwwww.", "wwwwwwww", "wwwwwwww", ".cccccc."]]

## op: van de vloer; laag: hij zakt; helt: voorover; rol: opzij; draai: erbij, naar de kijker; kop: [vooruit, omhoog, opzij] vanaf rust; knik en scheef van de kop; ver en dicht: zijn armpjes [elleboog x y z, hand x y z] vanaf zijn borst, z = naar buiten (gebaren: x+ is rechts voor hem uit, x- is links naast zijn kop; recht omhoog komt zijn armpje voor zijn gezicht);
## staart: hoe ver die uitslaat; spriet: [omhoog, opzij] van zijn voelsprieten; wolk: 1 = er komen wolkjes uit zijn hoofd; ster: 1 = hij weet het.
const LOS := [1.6, -1.6, 3.4, 3.4, -2.6, 3.0]
const STIL := {"op": 0.0, "laag": 0.0, "helt": 0.0, "rol": 0.0, "draai": 0.0, "kop": [0.0, 0.0, 0.0], "knik": 0.0, "scheef": 0.0, "ver": LOS, "dicht": LOS, "staart": 0.0, "spriet": [11.0, 8.0], "wolk": 0, "ster": 0}
const DOE := {
	"kijk": {"draai": -0.24, "scheef": -0.14, "kop": [0.0, 0.5, -0.8], "spriet": [12.0, 6.0]}, "praatA": {"kop": [0.3, 0.6, 0.0], "dicht": [2.8, -0.8, 3.2, 6.4, 1.4, 3.4], "spriet": [12.0, 9.0]}, "praatB": {"kop": [0.1, -0.2, 0.0], "dicht": [2.8, -1.4, 3.2, 6.0, -0.8, 3.4]},
	"blijA": {"rol": 0.08, "scheef": 0.10, "ver": [3.0, 0.6, 4.0, 6.0, 3.0, 4.6], "dicht": [-3.0, 0.4, 3.6, -6.0, 2.6, 3.8], "staart": 0.3}, "blijB": {"rol": -0.08, "op": 1.0, "scheef": -0.10, "ver": [3.0, 1.0, 4.0, 5.8, 4.2, 4.6], "dicht": [-3.0, 0.8, 3.6, -5.8, 3.8, 3.8]},
	"juichA": {"op": 4.6, "kop": [0.0, 0.8, 0.0], "ver": [3.4, 2.4, 4.0, 6.4, 6.8, 4.6], "dicht": [-3.6, 2.2, 3.6, -6.4, 6.4, 3.8], "staart": 0.8, "spriet": [13.0, 9.0]}, "juichB": {"laag": 0.6, "ver": [3.4, 1.0, 4.0, 7.2, 3.8, 4.6], "dicht": [-3.6, 0.8, 3.6, -7.2, 3.4, 3.8]},
	"schrikA": {"op": 3.8, "helt": -0.14, "kop": [-0.4, 1.0, 0.0], "ver": [3.2, 1.0, 4.0, 6.0, 4.2, 4.4], "dicht": [-3.2, 0.8, 3.6, -5.8, 3.8, 3.6], "staart": 1.0, "spriet": [15.0, 4.0]}, "schrikB": {"helt": -0.10, "kop": [-0.4, 0.4, 0.0], "ver": [2.4, 0.0, 2.8, 4.2, 1.8, 1.4], "dicht": [2.4, 0.0, 2.8, 4.2, 1.8, 1.4], "spriet": [13.0, 5.0]},
	"sip": {"laag": 0.8, "helt": 0.16, "kop": [0.8, -1.8, 0.0], "knik": 0.24, "ver": [1.0, -2.4, 2.8, 1.8, -4.6, 2.8], "dicht": [1.0, -2.4, 2.8, 1.8, -4.6, 2.8], "spriet": [2.0, 11.0]},
	"wijs": {"dicht": [3.6, -0.6, 3.4, 9.0, 0.6, 3.0], "helt": 0.06}, "wuifA": {"dicht": [-3.6, 1.8, 3.6, -6.0, 6.2, 3.8], "scheef": 0.08}, "wuifB": {"dicht": [-3.8, 1.2, 3.8, -8.0, 4.0, 4.4], "scheef": 0.03},
	"zit": {"laag": 1.8, "helt": -0.08, "staart": -0.3},
	"loopA": {"laag": 1.0, "helt": 0.14, "staart": -0.4, "kop": [0.4, -0.3, 0.0], "ver": [0.6, -1.6, 3.4, 1.0, -3.0, 3.8], "dicht": [1.8, -1.0, 3.4, 3.8, -1.4, 3.6]}, "loopM": {"op": 4.0, "helt": 0.06, "staart": 0.9, "kop": [0.0, 0.6, 0.0], "ver": [2.8, 0.2, 4.0, 5.6, 1.8, 4.6], "dicht": [-2.8, 0.0, 3.6, -5.6, 1.4, 3.8], "spriet": [8.0, 9.0]}, "loopB": {"op": 1.2, "helt": -0.04, "staart": 0.3, "ver": [1.8, -1.0, 3.4, 3.8, -1.4, 3.6], "dicht": [0.6, -1.6, 3.4, 1.0, -3.0, 3.8]},
	"hap1": {"ver": [2.4, 0.2, 3.0, 5.0, 2.6, 0.8], "kop": [0.3, -0.4, 0.0], "knik": 0.10}, "hap2": {"dicht": [2.4, 0.2, 3.0, 5.0, 2.6, 0.8], "kop": [0.3, 0.0, 0.0]},
	"slaaptA": {"laag": 1.8, "helt": 0.20, "kop": [0.4, -2.4, 1.0], "knik": 0.20, "scheef": 0.22, "ver": [1.8, -2.0, 2.6, 3.2, -3.2, 1.0], "dicht": [1.8, -2.0, 2.6, 3.2, -3.2, 1.0], "spriet": [1.0, 10.0]}, "slaaptB": {"laag": 1.5, "helt": 0.18, "kop": [0.4, -2.0, 1.0], "knik": 0.16, "scheef": 0.22, "ver": [1.8, -2.0, 2.6, 3.2, -3.2, 1.0], "dicht": [1.8, -2.0, 2.6, 3.2, -3.2, 1.0], "spriet": [2.0, 10.0]},
	"vergeetA": {"kop": [0.2, 0.9, 0.0], "scheef": 0.08, "dicht": [-3.4, 2.0, 3.6, -5.2, 7.0, 3.6], "spriet": [14.0, 7.0]}, "vergeetB": {"kop": [0.0, -0.2, 0.0], "scheef": -0.20, "dicht": [-3.6, 1.6, 3.6, -3.8, 5.4, 3.0], "spriet": [6.0, 11.0], "wolk": 1},
	"zoektA": {"draai": -0.30, "kop": [0.4, -0.4, -1.0], "knik": 0.14, "ver": [2.2, -1.6, 3.0, 4.2, -3.0, 1.2], "dicht": [1.6, -1.0, 3.8, 3.0, -2.6, 5.0], "spriet": [9.0, 9.0]}, "zoektB": {"draai": 0.30, "kop": [0.4, -0.2, 1.0], "knik": 0.10, "ver": [1.6, -1.0, 3.8, 3.0, -2.6, 5.0], "dicht": [2.2, -1.6, 3.0, 4.2, -3.0, 1.2], "spriet": [9.0, 9.0]},
	"weetA": {"op": 1.2, "kop": [0.2, 0.9, 0.0], "dicht": [-3.4, 2.0, 3.6, -5.4, 7.2, 3.8], "ver": [3.0, 0.2, 4.2, 6.0, 2.2, 4.6], "spriet": [14.0, 8.0], "ster": 1}, "weetB": {"kop": [0.2, 0.4, 0.0], "dicht": [-3.4, 2.0, 3.6, -6.6, 6.6, 4.2], "ver": [3.0, 0.2, 4.2, 6.4, 1.6, 4.8], "spriet": [13.0, 9.0], "ster": 2},
}

var gevonden := false             ## zijn bril staat op zijn neus (garnaal@bril.gd)

func _init(_pak := "") -> void:
	groot = 0.80
	super()

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#F3A09C"), "d": Color("#CB6E78"), "e": Color("#FFF4EC"), "l": Color("#FFF4EC"), "t": Color("#E98589")},
		"loop": [1.1, 0.22, 3.4],                    # hup, hup
		"staat": "twee",
		"plek": "pontkade",
		"eigen": {"vergeetA": {"oog": 0, "mond": 3}, "vergeetB": {"oog": -2, "mond": 0}, "zoektA": {"oog": -1}, "zoektB": {"oog": -1}, "weetA": {"oog": 1, "mond": 1}, "weetB": {"oog": 0, "mond": 3}},
	}

func _begin(naam: String) -> Dictionary:
	var s: Dictionary = STIL.merged(DOE.get(naam, {}), true)
	return s

# ------------------------------------------------------------------------------ het hele dier

func model() -> void:
	var s := doet
	var om := 1.0 if not achter else -1.0
	var draai: float = (-0.42 + s["draai"]) if not achter else (0.62 - s["draai"])                  # een beetje van opzij: dan zie je hoe krom hij is
	var t := _stelsel(Vector3(-0.6, float(s["op"]) - float(s["laag"]), 0), s["helt"], draai, float(s["rol"]) * om)
	var b: Color = C["b"]
	_T = t
	# zijn lijf: een borst, en een gestreepte staart in ringen, die in een C onder hem door naar voren krult
	_bol(Vector3(1.0, 11.4, 0), Vector3(3.9, 4.4, 3.7), b, "lijf")
	_kleur(Vector3(4.6, 11.0, 0), Vector3(2.0, 4.0, 2.6), C["l"], "lijf")
	var uit: float = s["staart"]
	var laag: float = s["laag"]
	var l: Array = [Vector3(-1.5, 8.8, 0), Vector3(-3.4, 6.2, 0), Vector3(-3.6, 3.7, 0), Vector3(-1.8, 2.2, 0), Vector3(0.9, 1.9 + uit * 0.5, 0), Vector3(3.3, 2.3 + uit * 1.2, 0)]
	var hoek := [0.75, 0.35, -0.35, -1.0, -1.5, -1.8]
	for i in 6:
		var m: Vector3 = l[i]
		m.y = maxf(m.y, laag + 1.6)
		var r := 3.6 - i * 0.36
		_bol(m, Vector3(r * 0.92, r * 0.62, r), C["e"] if i % 2 == 0 else b, "ring%d" % i, 0.0, Vector3(0, 0, hoek[i]))
		_kleur(m + Vector3(0, -r * 0.5, 0).rotated(Vector3.BACK, hoek[i]), Vector3(9, 0.50, 9), STREEP, "ring%d" % i, Vector3(0, 0, hoek[i]))
	var eind := Vector3(4.9, maxf(2.6 + uit * 1.8, laag + 1.2), 0)
	for i: int in [-1, 1, 0]:
		var w := Vector3(0.85, 0.55 + uit * 0.5, i * 0.62).normalized()
		_blad(eind + w * 1.9, w, Vector3(-w.z, 0, w.x), Vector3(2.4, 1.3, 0.55), b, "waaier%d" % absi(i), 0.5)
		_kleur(eind + w * 3.7, Vector3.ONE * 1.2, C["e"], "waaier%d" % absi(i))
	for kant: float in [-1.0, 1.0]:                                                          # pootjes onder zijn buik
		for i in 3: _staf(Vector3(1.8 - i * 0.9, 7.8 - i * 1.5, kant * 1.9), Vector3(4.0 - i * 0.7, 6.0 - i * 1.3, kant * 2.3), 0.62, 0.42, C["d"], "pootje%d" % int(kant))
	# gele briefjes
	_briefje(t, Vector3(1.2, 11.2, 3.5), Vector3(0, -PI * 0.5 + 0.35, -0.10), 1)
	_briefje(t, Vector3(-2.6, 7.0, 3.2), Vector3(0, -PI * 0.5 - 0.1, 0.30), 2)
	if achter: _briefje(t, Vector3(-2.6, 11.6, 0.6), Vector3(0, PI + 0.3, 0.12), 3)
	for kant: float in [-1.0, 1.0]: _arm(t, s["ver"] if kant < 0.0 else s["dicht"], kant)
	var kop := Vector3(2.2 + s["kop"][0], 18.2 + s["kop"][1], float(s["kop"][2]) * om)
	_kop(t * _stelsel(kop, s["knik"], 0.72 if not achter else -0.92, float(s["scheef"]) * om), s)
	_T = t
	_wijs("rug", Vector3(-3.4, 12.0, 0))
	_ruim.assign([Vector3(0, 44, 0), Vector3(-12, 20, 10), Vector3(12, 20, -10), Vector3(8, 0, 8)])

func _briefje(t: Transform3D, m: Vector3, hoek: Vector3, nr: int) -> void:
	_T = t * Transform3D(Basis.from_euler(hoek), m)
	_doos(Vector3(0.5, 0, 0), Vector3(0.30, 1.75, 1.65), BRIEF, "brief%d" % nr, 0.1)
	for y: float in [0.5, -0.5]: _kleur(Vector3(0.9, y, 0), Vector3(0.6, 0.26, 1.05), BRIEF_D, "brief%d" % nr)
	_T = t

func _arm(t: Transform3D, a: Array, kant: float) -> void:
	_T = t
	var van := Vector3(1.6, 12.6, kant * 2.8)
	var e := van + Vector3(a[0], a[1], (float(a[2]) - 2.8) * kant)
	var h := van + Vector3(a[3], a[4], (float(a[5]) - 2.8) * kant)
	var g := "arm%d" % int(kant)
	_staf(van, e, 0.95, 0.85, C["t"], g)
	_staf(e, h, 0.85, 0.80, C["t"], g, 0.3)
	var w := (h - e).normalized()
	var dw := Vector3(0, 0, 1) if absf(w.z) < 0.7 else Vector3(0, 1, 0)
	for i: float in [-1.0, 1.0]: _staf(h, h + w * 2.0 + dw * i * 0.85, 0.80, 0.42, C["t"], g, 0.3)        # een klein knijpertje

func _kop(t: Transform3D, s: Dictionary) -> void:
	_T = t
	var b: Color = C["b"]
	_bol(Vector3(0, 0, 0), Vector3(4.9, 4.7, 5.0), b, "kop")
	_bol(Vector3(1.0, -1.3, 0), Vector3(4.3, 3.2, 4.6), b, "kop", 1.4)
	_staf(Vector3(2.0, 3.8, 0), Vector3(5.2, 4.9, 0), 1.0, 0.35, STREEP, "punt")                 # het puntje op zijn kop
	for q: Array in [[-2.6, 3.6, 1.6], [-3.8, 1.8, -1.6], [-1.4, 4.4, -1.8]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * 0.95, STREEP, "kop")
	_wijs("oog", Vector3(4.0, 0.0, 2.8))
	_wijs("oog_ver", Vector3(4.2, 0.0, -2.6))
	_wijs("bek", Vector3(5.1, -2.2, 0))
	_wijs("wang", Vector3(3.3, -2.0, 4.2))
	_wijs("wang_ver", Vector3(3.7, -2.0, -4.0))
	_wijs("bril", Vector3(3.9, 3.1, 0))
	_wijs("kruin", Vector3(0, 5.2, 0))
	var q: Array = s["spriet"]
	for kant: float in [-1.0, 1.0]:
		var n := "v" if kant < 0.0 else "d"
		_wijs("spriet_%s0" % n, Vector3(1.6, 4.0, kant * 1.6))
		_wijs("spriet_%s1" % n, Vector3(3.0, 4.0 + float(q[0]) * 0.75, kant * (1.6 + float(q[1]) * 0.35)))
		_wijs("spriet_%s2" % n, Vector3(0.6, 4.0 + float(q[0]), kant * (1.6 + float(q[1]))))

# ------------------------------------------------------------------------------ zijn sprieten, zijn gezicht en zijn bril, in pixels

## Zijn voelsprieten, elk met twee knopen: om iets niet te vergeten. En wat er uit zijn hoofd komt.
func _teken(z: Dictionary, zicht: int, spiegel: bool) -> Art.Plaat:
	var pl := super(z, zicht, spiegel)
	const R := 28
	var img := Image.create_empty(pl.img.get_width() + R * 2, pl.img.get_height() + R * 2, false, Image.FORMAT_RGBA8)
	img.blit_rect(pl.img, Rect2i(Vector2i.ZERO, pl.img.get_size()), Vector2i(R, R))
	var nul := Vector2(pl.dx - R, pl.dy - R)
	var naar := func(n: String) -> Vector2:
		var q := _naar(_punt[n], zicht)
		return Vector2(-q.x if spiegel else q.x, q.y) - nul
	var vlak := Rect2i(Vector2i.ZERO, img.get_size())
	for n: String in ["v", "d"]:
		var a: Vector2 = naar.call("spriet_%s0" % n)
		var k: Vector2 = naar.call("spriet_%s1" % n)
		var b: Vector2 = naar.call("spriet_%s2" % n)
		var vorig := a
		for i in 12:
			var u := (i + 1) / 12.0
			var q := a.lerp(k, u).lerp(k.lerp(b, u), u)
			var stap := maxi(ceili(maxf(absf(q.x - vorig.x), absf(q.y - vorig.y))), 1)
			for j in stap + 1:
				var px := Vector2i(vorig.lerp(q, float(j) / stap).floor())
				if vlak.has_point(px) and img.get_pixelv(px).a == 0.0: img.set_pixelv(px, SPRIET)
			if i in [5, 9]:                                                                      # een lintje, hier een rond bolletje: een strikje is op deze maat precies een letter H
				for o: Array in [[0, -1], [1, -1], [-1, 0], [0, 0], [1, 0], [2, 0], [-1, 1], [0, 1], [1, 1], [2, 1], [0, 2], [1, 2]]:
					var px := Vector2i(q.floor()) + Vector2i(o[0], o[1])
					if vlak.has_point(px) and (img.get_pixelv(px).a == 0.0 or img.get_pixelv(px).is_equal_approx(SPRIET)): img.set_pixelv(px, LINT.lightened(0.35) if o == [1, 0] else (LINT.darkened(0.25) if int(o[1]) == 2 or int(o[0]) == -1 else LINT))
			vorig = q
	var kruin := Vector2i((naar.call("kruin") as Vector2).floor())
	if int(doet["wolk"]) > 0:
		for q: Array in [[2, -4, 0], [6, -10, 1], [0, -17, 0]]:
			var rijen: Array = WOLKJE[q[2]]
			for y in rijen.size():
				for x in (rijen[y] as String).length():
					if rijen[y][x] == ".": continue
					var px := kruin + Vector2i((int(q[0]) + x - (rijen[y] as String).length() / 2) * (-1 if spiegel else 1), int(q[1]) + y - rijen.size() / 2)
					if vlak.has_point(px): img.set_pixelv(px, WOLK if rijen[y][x] == "w" else Color("#C3CEDB"))
	if int(doet["ster"]) > 0:
		for q: Array in ([[-11, -6], [12, -9], [1, -15]] if int(doet["ster"]) == 1 else [[-13, -9], [14, -5], [3, -17]]):
			for o: Array in [[0, 0], [1, 0], [-1, 0], [0, 1], [0, -1], [2, 0], [-2, 0], [0, 2], [0, -2]]:
				var px := kruin + Vector2i((int(q[0]) + int(o[0])) * (-1 if spiegel else 1), int(q[1]) + int(o[1]))
				if vlak.has_point(px) and img.get_pixelv(px).a == 0.0: img.set_pixelv(px, Color("#FFF6CF") if absi(o[0]) + absi(o[1]) < 2 else Color("#F2B84B"))
	var uit := img.get_used_rect()
	return Art.Plaat.new(img.get_region(uit), pl.dx - R + uit.position.x, pl.dy - R + uit.position.y)

const OOG := {
	0: [".XXX.", "XXooX", "XXooX", "XXXXX", "XoXXX", ".XXX."],
	-1: [".....", ".XXX.", "XXXXX", "XXooX", "XXooX", ".XXX."],
	-2: [".XooX", "XXooX", "XXXXX", "XXXXX", ".XXX."],      # hij kijkt omhoog: wat was het ook alweer?
	1: [".....", ".XXX.", "XX.XX", "X...X", "....."],
	2: [".....", "ddddd", "XXooX", "XXXXX", "XoXXX", ".XXX."],
	3: [".....", ".....", "X...X", "XX.XX", ".XXX."],
	4: ["..XXX..", ".XwwwX.", "XwwwwwX", "XwwXXwX", "XwwXXwX", ".XwwwX.", "..XXX.."],
}
const MOND_RIJ := {0: ["l..l", ".ll."], 1: ["mmmmm", "mMMMm", ".mtm."], 2: [".ll.", "l..l"], 3: [".mm.", "mMMm", "mttm", ".mm."]}
const BRIL_RIJ := [".bbbb..bbbb.", "bggggbbggggb", "bgwggbbgwggb", ".bbbb..bbbb."]

const NEUSBRIL := [".bbbbb.", "b.....b", "b.....b", "b.....b", "b.....b", "b.....b", "b.....b", ".bbbbb."]

func _rij(img: Image, z: Dictionary, naam: String, rijen: Array, kl: Dictionary, o: Vector2i, spiegel: bool, schuif := Vector2i.ZERO, vrij := false) -> void:
	if spiegel: rijen = rijen.map(func(r: String) -> String: return r.reverse())           # de glans blijft rechtsboven
	_erop(img, z, naam, rijen, kl, o, spiegel, schuif, vrij)

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Color("#4A2F42"), "o": Color.WHITE, "w": Color.WHITE, "d": C["t"], "r": Color("#F08C8C"), "l": Color("#9C5250"), "m": Color("#8C3B48"), "M": Color("#6E2A3A"), "t": TONG, "b": BRIL, "g": GLAS}
	var oog := int(p["oog"])
	for n: String in ["wang", "wang_ver"]: _erop(img, z, n, ["rrr", "rrr"], K, o, spiegel)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, OOG[oog], K, o, spiegel)
	_rij(img, z, "bek", MOND_RIJ[int(p["mond"])], K, o, spiegel)
	if not gevonden: return _rij(img, z, "bril", BRIL_RIJ, K, o, spiegel, Vector2i.ZERO, true)
	for n: String in ["oog_ver", "oog"]: _rij(img, z, n, NEUSBRIL, K, o, spiegel, Vector2i.ZERO, true)
	var a := _pix("oog", z, o, spiegel)
	var b := _pix("oog_ver", z, o, spiegel)
	for x in range(mini(a.x, b.x) + 4, maxi(a.x, b.x) - 3): img.set_pixel(x, roundi((a.y + b.y) * 0.5) - 1, BRIL)        # het bruggetje

## {bek, rug, bril}: per richting [x, y] in kunstpixels vanaf het voetpunt.
func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "bril": []}
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
