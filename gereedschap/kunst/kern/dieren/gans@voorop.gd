# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/gans.gd".Gans
## GANS, voor alle spellen: zij loopt altijd voorop, en weet nooit waarheen. Een grijsbruine gans met een padvindershoed, een blauwe halsdoek en een oranje vlaggetje, en achter haar aan drie kleine gansjes, in dezelfde plaat.
##   vooropA en vooropB   haar grapje: met grote stappen die kant op! (A) ... nee, die kant op! (B). De gansjes kijken elke keer de verkeerde kant op
##   zoektA en zoektB     ze houdt de kaart voor zich (A), en draait hem dan om (B): zo klopt hij ook niet. Het vlaggetje staat zolang in de grond
## De drie gansjes: het voorste doet haar precies na, het middelste heeft een hoed die over zijn ogen zakt, en het achterste kijkt altijd ergens anders naar. Waar ze zijn staat in KUIK.
## Haar lijf, hals, kop en vleugels zijn die van de witte gans (gast/gans.gd). Ze heet gans@voorop, want `gans` is in gasten_rollen.gd al vergeven; keur.sh kent haar daarom niet: bak haar met `bak.sh dier gans@voorop` en `bak.sh portret gans@voorop`.
## Maten: vanaf het voetpunt, x naar voren, y omhoog, z opzij (+ = de kant die je ziet); 1 maat is 1,5 kunstpixel.
const HOED := Color("#93A066")
const HOED_D := Color("#6C7A4C")
const RIEM := Color("#8A5A40")
const DOEK := Color("#4F86C6")
const DOEK_L := Color("#BFD9F2")
const ORANJE := Color("#F0744A")
const ORANJE_D := Color("#CC5639")
const GEEL := Color("#FBD673")
const STOK := Color("#A97B55")
const DONS := Color("#F8DD7E")
const DONS_D := Color("#C7A552")
const KAART := ["cccccCccccCccccc", "cggccCcbbcCccxcx", "cgggcCcbbcCcccxc", "cggccCccbbCccxcx", "cccccCcccbCrcccc", "crcrcCrcrbCccccc", "cccccCccccbbcccc", "cccccCccccCbbccc", "cccccCccccCccbcc"]
const VOOR := 4.0                  ## de gans staat zoveel voor het voetpunt: dan ligt het midden van de hele stoet erop

## Wat anders is dan bij de witte gans, per houding. vlag: waar ze haar vlaggetje houdt [vooruit, omhoog, opzij], en hoe schuin de stok staat; wapper: welke kant het doek op waait; kuik: wat de drie gansjes doen (zie KUIK)
const ERBIJ := {
	"rust": {}, "knipper": {}, "kijk": {"kuik": "rond", "wapper": 1}, "praatA": {"vlag": [0.62, 0.80, 0.80, 0.0], "wapper": 1, "kuik": "luistert"}, "praatB": {"kuik": "luistert"},
	"wijs": {"vlag": [1.0, 0.42, 0.55, -1.05], "kuik": "rond"}, "wuifA": {"vlag": [0.45, 1.0, 0.90, -0.05], "kuik": "hupA"}, "wuifB": {"vlag": [0.60, 0.80, 0.95, -0.50], "wapper": 1, "kuik": "hupB"},
	"blijA": {"vlag": [0.50, 0.60, 0.95, 0.0], "kuik": "hupA", "dicht": [-0.55, 0.60, 0.90]}, "blijB": {"vlag": [0.50, 0.80, 0.95, -0.20], "wapper": 1, "kuik": "hupB", "dicht": [-0.50, 0.95, 0.80]}, "juichA": {"vlag": [0.35, 1.0, 0.75, 0.0], "kuik": "juichA"}, "juichB": {"vlag": [0.45, 0.80, 0.95, -0.2], "wapper": 1, "kuik": "hupB", "dicht": [-0.50, 0.75, 0.90]},
	"schrikA": {"vlag": [0.45, 0.75, 1.0, -0.45], "kuik": "schrikA", "wapper": 1}, "schrikB": {"vlag": [0.45, 0.35, 1.0, -0.25], "kuik": "schrikB", "dicht": [-0.55, 0.60, 0.90]},
	"sip": {"vlag": [0.55, -0.45, 0.80, -0.9], "kuik": "sip", "knik": 0.26, "kop": [2.0, -0.6]}, "zit": {"kuik": "zit"}, "slaaptA": {"vlag": [0.45, -0.2, 0.95, 0.15], "kuik": "slaapt"}, "slaaptB": {"vlag": [0.45, -0.2, 0.95, 0.15], "kuik": "slaapt", "wapper": 1},
	"hap1": {"vlag": [0.10, 0.60, 1.0, 0.1], "kuik": "pikA"}, "hap2": {"vlag": [0.10, 0.60, 1.0, 0.1], "kuik": "pikB"},
	"loopA": {"vlag": [0.55, 0.50, 0.90, -0.10], "kuik": "loopA"}, "loopM": {"wapper": 1, "kuik": "loopM"}, "loopB": {"vlag": [0.55, 0.50, 0.90, 0.08], "kuik": "loopB", "wapper": 1},
	"zoektA": {"kop": [1.8, -1.2], "knik": 0.22, "scheef": 0.10, "kaart": 0.0, "kuik": "rond"}, "zoektB": {"kop": [1.4, -0.6], "knik": 0.16, "scheef": -0.20, "kaart": 1.0, "kuik": "luistert", "wapper": 1, "kuif": 2},
	"vooropA": {"helt": -0.10, "kop": [1.4, 1.4], "knik": -0.16, "voetv": [4.6, 3.4, 0.7], "voetd": [-1.2, 0.0, -0.1], "staart": [0.9, -0.3], "kuif": 2, "vlag": [1.0, 0.55, 0.50, -0.85], "kuik": "marsA"},
	"vooropB": {"helt": -0.10, "kop": [-0.6, 1.6], "knik": -0.12, "draai": 1.30, "voetd": [4.2, 3.2, 0.7], "voetv": [-1.2, 0.0, -0.1], "ver": [0.5, -0.1, 1.0], "staart": [0.9, 0.3], "links": true, "vlag": [-0.30, 0.95, 0.85, 0.80], "wapper": 1, "kuik": "marsB"},
}
## Per gansje [vooruit erbij, omhoog, opzij erbij, hoe ver het naar je toe kijkt, scheef, bekje open, stap (-1, 0, 1)]; zit = op de grond.
const KUIK := {
	"rust": [[0, 0, 0, 0.50, 0.0, 0, 0], [0, 0, 0, 0.35, 0.05, 0, 0], [0, 0, 0, -0.75, 0.0, 0, 0]],
	"rond": [[0, 0, 0, -0.60, 0.1, 0, 0], [0, 0, 0, 0.9, 0.0, 0, 0], [0, 0, 0, 0.4, 0.1, 0, 0]],
	"luistert": [[0.6, 0, 0, 0.2, -0.12, 0, 0], [0, 0, 0, 0.45, 0.12, 0, 0], [0, 0, 0, -0.9, 0.0, 0, 0]],
	"hupA": [[0, 1.8, 0, 0.5, 0.1, 1, 0], [0, 0, 0, 0.35, -0.1, 0, 0], [0, 1.2, 0, -0.5, 0.0, 1, 0]], "hupB": [[0, 0, 0, 0.5, -0.1, 0, 0], [0, 1.8, 0, 0.35, 0.1, 1, 0], [0, 0, 0, -0.8, 0.0, 0, 0]],
	"juichA": [[0, 3.0, 0, 0.5, 0.1, 1, 0], [0, 2.0, 0, 0.35, -0.1, 1, 0], [0, 3.4, 0, 0.3, 0.1, 1, 0]],
	"schrikA": [[1.2, 2.6, 0.6, 0.5, 0.0, 1, 0], [-0.4, 3.2, -1.0, 0.4, 0.1, 1, 0], [-0.6, 2.4, 1.2, 0.4, -0.1, 1, 0]], "schrikB": [[1.6, 0, 0.6, 0.5, 0.0, 1, 0], [-0.2, 0.6, -1.0, 0.4, 0.1, 1, 0], [-0.4, 0, 1.2, 0.4, -0.1, 1, 0]],
	"sip": [[0.8, -0.3, 0, 0.3, 0.14, 0, 0], [0.3, -0.3, 0, 0.3, 0.14, 0, 0], [0, -0.3, 0, 0.3, 0.14, 0, 0]], "zit": [[0.6, -1.0, 0, 0.5, 0.0, 0, 9], [0.3, -1.0, 0, 0.35, 0.05, 0, 9], [0, -1.0, 0, -0.75, 0.0, 0, 9]],
	"slaapt": [[2.0, -1.1, 1.2, 0.4, 0.3, 0, 9], [2.6, -1.1, -1.4, 0.4, -0.3, 0, 9], [3.4, -1.1, 1.0, 0.4, 0.3, 0, 9]],
	"pikA": [[0, 0, 0, 0.3, 0.0, 0, 8], [0, 0, 0, 0.35, 0.05, 0, 0], [0, 0, 0, -0.75, 0.0, 0, 0]], "pikB": [[0, 0, 0, 0.3, 0.0, 1, 0], [0, 0, 0, 0.3, 0.0, 0, 8], [0, 0, 0, -0.75, 0.0, 0, 0]],
	"loopA": [[0.4, 0.2, 0, 0.45, 0.10, 0, 1], [0, 0.7, 0, 0.3, -0.10, 0, -1], [-0.4, 0.2, 0, -0.5, 0.10, 0, 1]], "loopM": [[0.2, 0.7, 0, 0.45, 0.0, 0, 0], [0.2, 0.1, 0, 0.3, 0.0, 0, 0], [0, 0.8, 0, -0.5, 0.0, 0, 0]], "loopB": [[0, 0.2, 0, 0.45, -0.10, 0, -1], [0.4, 0.7, 0, 0.3, 0.10, 0, 1], [0.2, 0.2, 0, -0.5, -0.10, 0, -1]],
	"marsA": [[0.4, 1.0, 0, -0.5, 0.0, 1, 1], [0, 0.2, 0, 0.5, 0.0, 0, -1], [-0.6, 1.0, 0.8, 1.1, 0.0, 0, 1]], "marsB": [[0, 0.2, 0, 0.7, 0.0, 0, -1], [0.4, 1.0, -0.6, -0.7, 0.0, 1, 1], [0.2, 0.2, 0, 0.2, 0.0, 0, -1]],
}

var e := {}                        ## wat deze gans erbij doet, uit ERBIJ

func _init() -> void: groot = 0.93

func gegevens() -> Dictionary:
	return {
		"kleuren": {"b": Color("#B7AA9E"), "d": Color("#8D8079"), "e": Color("#F29A55"), "l": Color("#F2EADD")},
		"loop": [1.0, 0.60, 1.4], "staat": "twee", "plek": "beekweg",
		"eigen": {"vooropA": {"mond": 3}, "vooropB": {"mond": 3}, "zoektA": {"oog": -1}, "zoektB": {"oog": -1, "mond": 1}},
		"ook": {"voorop": "vooropA", "zoekt": "zoektA"},
	}

func plaat(naam: String, rot: int) -> Art.Plaat:
	achter = rot in [1, 2]
	return super(naam, rot)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "vlag": []}
	for rot in 4:
		achter = rot in [1, 2]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 1 if achter else 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	return uit

func _punten_opzij(d: float) -> void:
	for n: String in _punt: _punt[n] += Vector3(d, 0, 0)

func model() -> void:
	e = ERBIJ.get(_nu, {})
	s = stand(_nu).merged(e, true)
	var zit: bool = s["stand"] == "zit"
	var op: float = s["op"]
	var lijf := _stelsel(Vector3(-1.4, (4.9 if zit else 8.7 - s["laag"]) + op, -signf(s["rol"]) * 0.5), s["helt"] - (0.10 if zit else 0.17), 0.0, s["rol"])
	_poten(lijf, zit, op)
	_romp(lijf)
	var kop: Vector3 = Vector3(4.6, (17.0 if zit else 20.6) + op, 0) + Vector3(s["kop"][0], s["kop"][1], 0)
	kop.y += 8.0 * clampf((float(s["kop"][1]) + 8.0) / 8.0, 0.0, 1.0)
	if achter: kop += Vector3(-0.8, -2.0 if s["kop"][1] > -3.0 else 0.0, 0)
	if s["kop"][1] < -10.0: kop.y = maxf(kop.y, 5.2)
	_hals(lijf, kop)
	_kop(_stelsel(kop, s["knik"], s["draai"], s["scheef"]))
	_hoed(_stelsel(kop, s["knik"], s["draai"] if not achter else -0.2, s["scheef"]))
	if s.has("kaart"):                                                          # allebei haar vleugels aan de kaart, en de vlag in de grond
		for kant: float in [-1.0, 1.0]: _vleugel_open(lijf, kant, Vector3(1.0, 0.10, 0.34 * kant))
		_vlag(Vector3(0.4, 4.4, -15.6) if not achter else Vector3(-1.0, 4.4, 15.4), -0.06, int(s.get("wapper", 0)))
		_kaart(lijf * Vector3(12.4, 3.4, 0.4), float(s["kaart"]))
	for kant: float in ([-1.0, 1.0] if not s.has("kaart") else []):
		var vlag := ((kant < 0.0) != achter) != (s.has("links") and not achter)        # het vlaggetje zit altijd in de vleugel die naast haar lijf uitkomt
		if vlag:
			var v: Array = s.get("vlag", [0.58, 0.42, 0.90, 0.0]) if not (achter and s.has("links")) else [0.30, 1.0, 0.80, -0.30]
			var w := Vector3(v[0], v[1], float(v[2]) * kant)
			_vleugel_open(lijf, kant, w)
			_vlag(lijf * (Vector3(2.4, 2.6, kant * 4.0) + w.normalized() * 9.4), float(v[3]), int(s.get("wapper", 0)), -1.0 if s.has("links") and not achter else 1.0)
			continue
		var q: Array = s["dicht"] if kant > 0.0 else s["ver"]
		if achter and not q.is_empty(): q = [q[0], q[1], q[2]]
		if q.is_empty(): _vleugel_dicht(lijf, kant)
		else: _vleugel_open(lijf, kant, Vector3(q[0], q[1], q[2] * kant))
	_halsdoek()
	_T = lijf
	_wijs("rug", Vector3(-1.0, 5.6, 0))
	_T = Transform3D.IDENTITY
	# de gans stapt naar voren, en achter haar komen de drie
	for w: Dictionary in _vorm: _schuif(w, VOOR)
	for w: Array in _vlek: w[0] = (Transform3D(Basis.IDENTITY, Vector3(VOOR, 0, 0)) * (w[0] as Transform3D).affine_inverse()).affine_inverse()
	_punten_opzij(VOOR)
	var k: Array = KUIK[s.get("kuik", "rust")]
	for i in 3: _gansje(i, k[i])
	for r: Vector3 in [Vector3(10, 38, -10), Vector3(-20, 0, 4), Vector3(14, 0, 0)]: _ruim.append(r)

static func _schuif(w: Dictionary, d: float) -> void:
	var t := Transform3D(Basis.IDENTITY, Vector3(-d, 0, 0))
	w["m"] += Vector3(d, 0, 0)
	if w.has("a"): w["a"] += Vector3(d, 0, 0); w["b"] += Vector3(d, 0, 0)
	for n: String in ["inv", "bus", "doos"]: if w.has(n): w[n] = (w[n] as Transform3D) * t

# ------------------------------------------------------------------------------ wat een grauwe gans anders heeft

func _romp(t: Transform3D) -> void:
	super(t)
	_T = t
	_kleur(Vector3(4.4, -2.6, 0), Vector3(7.0, 3.6, 4.4), C["l"], "lijf")                             # een lichte buik
	_kleur(Vector3(-7.0, 0.4, 0), Vector3(3.2, 2.2, 3.4), C["l"], "lijf")
	for i in 4: _kleur(Vector3(6.8 - i * 0.7, 2.6 - i * 1.5, 2.0), Vector3(2.6, 0.32, 2.6), C["d"], "lijf")

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	super(t, kant)
	for i in 3: _kleur(Vector3(-2.2 - i * 2.0, 0.6 - i * 0.5, kant * 1.0), Vector3(0.40, 1.9, 2.0), C["l"], "vleugel%d" % kant, Vector3(0, 0, -0.5))      # lichte randjes aan haar veren

func _halsdoek() -> void:
	var q: Vector3 = _halsbocht[1][0]
	var as_: Vector3 = _halsbocht[1][1]
	as_ = as_.lerp(Vector3(0.3, 1.0, 0).normalized(), 0.3).normalized()
	_T = Transform3D(Basis(Vector3.BACK, -atan2(as_.x, as_.y)), q - as_ * 0.6)
	_bol(Vector3(0.2, 0, 0), Vector3(4.1, 1.5, 4.1), DOEK, "doek")
	_kleur(Vector3(0, -1.0, 0), Vector3(9, 0.40, 9), DOEK_L, "doek")
	if achter:
		for i in [-1, 0, 1]: _staf(Vector3(-3.2, -0.2, i * 1.4), Vector3(-4.6, -4.4, 0), 1.1, 0.5, DOEK, "punt", 0.5)
		return
	_bol(Vector3(4.0, -0.9, 0.6), Vector3(1.0, 1.1, 1.1), RIEM, "knoop")
	for k: float in [-1.0, 1.0]: _blad(Vector3(4.7, -3.6, 0.6 + k * 1.1), Vector3(0.22, -1, k * 0.42), Vector3(0, 0, 1), Vector3(2.5, 1.15, 0.5), DOEK, "slip%d" % k)

## Een padvindershoed: een brede platte rand, een deuk in de bol en een riempje.
func _hoed(t: Transform3D) -> void:
	var wip: float = {"schrikA": 2.0, "schrikB": 0.6, "juichA": 1.2}.get(_nu, 0.0)
	var slaapt := _nu.begins_with("slaapt")
	_T = t * _stelsel(Vector3(-1.1, 4.3 + wip, 0), -0.24, 0.0, -0.05) if not slaapt else t * _stelsel(Vector3(-0.2, 3.3, 0), 0.0, 0.0, -0.05)
	_bus(Vector3(0, 0, 0), 0.5, 6.7, 6.4, HOED, "rand", 0.4)
	_bus(Vector3(-0.1, 2.0, 0), 2.1, 3.9, 2.7, HOED, "bol", 0.9)
	_kleur(Vector3(0, 0.8, 0), Vector3(20, 0.65, 20), RIEM, "bol")
	_kleur(Vector3(0.8, 4.4, 0), Vector3(2.0, 0.9, 0.7), HOED_D, "bol")

## Een kaart, een beetje achterover, zodat je ziet wat erop staat (dat zijn pixels, zie _gezicht).
func _kaart(m: Vector3, _om: float) -> void:
	var b := Basis(Vector3(1, 0, -1).normalized(), Vector3(-1, 2, -1).normalized(), Vector3(1, 1, 1).normalized())
	_T = Transform3D(b * Basis(Vector3.RIGHT, -0.15), m)
	_doos(Vector3.ZERO, Vector3(4.9, 3.5, 0.35), Color("#FFF3D2"), "kaart", 0.2)
	_wijs("kaart", Vector3(0, 0, 1.4))
	_T = Transform3D.IDENTITY

## Een oranje vlaggetje aan een stok; `draai` is hoe schuin hij staat, gezien in beeld.
func _vlag(m: Vector3, draai: float, wapper: int, om := 1.0) -> void:
	var b := Basis(Vector3(1, 0, -1).normalized(), Vector3(-1, 2, -1).normalized(), Vector3(1, 1, 1).normalized()) if not achter else Basis(Vector3(1, 0, 1).normalized(), Vector3(1, 2, -1).normalized(), Vector3(-1, 1, 1).normalized())
	_T = Transform3D(b * Basis(Vector3.BACK, draai), m + (Vector3(0.6, 0, 0.6) if not achter else Vector3(-0.6, 0, 0.6)))
	_staf(Vector3(0, -4.0, 0), Vector3(0, 15.0, 0), 0.55, 0.50, STOK, "stok")
	_bol(Vector3(0, 15.4, 0), Vector3.ONE * 0.95, GEEL, "knop")
	# een driehoek in stroken; elke strook hangt een beetje anders
	for i in 7:
		var u := i / 6.0
		var y := 11.6 + sin(u * 4.0 + wapper * 2.6) * 0.75 - u * 0.9
		var h := lerpf(3.1, 0.5, u)
		_staf(Vector3((0.7 + u * 7.2) * om, y - h, 0), Vector3((0.7 + u * 7.2) * om, y + h, 0), 0.85, 0.85, ORANJE if i != 2 else GEEL, "vlag", 0.25)
	_punt["vlag"] = _T * Vector3(0, 14.0, 0)
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ de gansjes

func _gansje(i: int, k: Array) -> void:
	var g := "kuik%d" % i
	var zit: bool = int(k[6]) == 9
	var pikt: bool = int(k[6]) == 8
	var stap: float = float(k[6]) if absi(int(k[6])) < 2 else 0.0
	# van achteren lopen ze recht achter haar; van voren zwaait de rij naar jouw kant, anders zitten ze achter haar lijf
	var waar: Vector3 = [Vector3(-3.0, 0, 9.3), Vector3(-8.8, 0, 10.4), Vector3(-14.2, 0, 8.6)][i] if not achter else [Vector3(-6.6, 0, 1.4), Vector3(-12.4, 0, -1.6), Vector3(-18.0, 0, 1.8)][i]
	var m := waar + Vector3(float(k[0]), float(k[1]), float(k[2]))
	var K := DONS if i != 1 else DONS.lerp(Color("#E9C66A"), 0.5)
	_T = _stelsel(m, 0.0, 0.0, float(k[4]) * 0.6)
	_bol(Vector3(0, 3.1, 0), Vector3(3.1, 2.5, 2.6), K, g)
	_bol(Vector3(-2.5, 3.9, 0), Vector3(1.3, 1.0, 1.1), K, g, 1.0)
	_kleur(Vector3(-1.4, 5.0, 0), Vector3(2.8, 1.3, 1.9), DONS_D, g)
	for z: float in [-1.0, 1.0]:
		_blad(Vector3(-0.4, 3.3, z * 2.3), Vector3(-1, 0.1 + (0.9 if float(k[1]) > 1.5 else 0.0), z * (0.1 if float(k[1]) <= 1.5 else 0.9)), Vector3(0, 1, 0), Vector3(1.6, 1.0, 0.6), K.lerp(DONS_D, 0.35), "%sv%d" % [g, z])
		if zit: continue
		_staf(Vector3(0.1, 1.2, z * 1.1), Vector3(0.3 + stap * z * 1.1, 0.5 - maxf(float(k[1]), 0.0) * 0.6, z * 1.2), 0.5, 0.45, C["e"], "%sp" % g)
		_bol(Vector3(0.9 + stap * z * 1.1, 0.35 - maxf(float(k[1]), 0.0) * 0.6, z * 1.3), Vector3(1.15, 0.42, 0.9), C["e"], "%sp" % g)
	_bol(Vector3(1.3, 4.9, 0), Vector3(1.9, 0.75, 1.9), DOEK, g + "d")
	var draai: float = float(k[3]) * (1.0 if not achter else 0.5)
	var q := _T * Vector3(1.7, 6.9, 0) if not pikt else _T * Vector3(3.6, 3.4, 0)
	var t := _stelsel(q, 0.5 if pikt else 0.0, draai, float(k[4]))
	_T = t
	_bol(Vector3.ZERO, Vector3(2.35, 2.25, 2.35), K, g + "k")
	_kleur(Vector3(-0.9, 1.5, 0), Vector3(1.9, 1.3, 1.7), DONS_D, g + "k")
	_bol(Vector3(2.3, -0.5, 0), Vector3(1.25, 0.55, 1.0), C["e"], g + "b")
	if int(k[5]): _bol(Vector3(2.0, -1.4, 0), Vector3(1.0, 0.55, 0.8), C["e"].darkened(0.18), g + "b")
	_blad(Vector3(-0.3, 2.6, 0), Vector3(-0.5, 1, 0.1), Vector3(0, 0, 1), Vector3(0.9, 0.5, 0.4), K, g + "k", 0.2)
	if i == 1:                                                                  # de hoed die over zijn ogen zakt
		_T = t * _stelsel(Vector3(0.1, 1.1, 0), 0.10, 0.0, 0.10)
		_bus(Vector3(0, 0, 0), 0.4, 3.5, 3.4, HOED, g + "r", 0.3)
		_bus(Vector3(0, 1.2, 0), 1.2, 2.2, 1.5, HOED, g + "h", 0.6)
		_kleur(Vector3(0, 0.6, 0), Vector3(9, 0.45, 9), RIEM, g + "h")
	_T = t
	_wijs("kuik%d_oog" % i, Vector3(1.5, 0.35, 1.5))
	_wijs("kuik%d_ver" % i, Vector3(1.6, 0.35, -1.3))
	_T = Transform3D.IDENTITY

# ------------------------------------------------------------------------------ gezichten, in pixels

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	var K := {"X": INKT, "w": Color.WHITE}
	if s.has("kaart"):
		var kaart: Array = KAART.duplicate()
		if float(s["kaart"]) > 0.5: kaart.reverse(); kaart = kaart.map(func(q: String) -> String: return q.reverse())
		_zet(img, z, "kaart", kaart, {"c": Color("#FFF3D2"), "C": Color("#E2CFA4"), "g": Color("#A9CF8B"), "b": Color("#7DBBDD"), "r": Color("#D9605A"), "x": Color("#D9605A")}, o, spiegel)
	var naam := _nu
	for i in 3:
		if i == 1 and not naam in ["schrikA", "schrikB"]: continue              # die ziet toch niets
		var oogje: Array = ["Xw", "XX"] if not naam.begins_with("slaapt") and not naam in ["blijA", "blijB", "juichA"] else ["XX"]
		for q: String in ["oog", "ver"]: _zet(img, z, "kuik%d_%s" % [i, q], oogje, K, o, spiegel)
