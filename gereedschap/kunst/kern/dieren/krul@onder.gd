# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/krul.gd"
## KRUL ONDER DE PAN (Hup, verhaal 1, hoofdstukje 2): er viel een grote pan op zijn kop over hem heen. Je ziet alleen de pan, en onder de rand twee ogen. Zo reist hij verder.
## Voor het spel is het een dier als elk ander: hij praat (de pan wipt), knippert, huppelt (hupje A M B) en schuift (loop). In krul@onder4.gd zit de poes erbij, dan zijn het vier ogen.
##   slaapt      alleen de pan, plat op de grond: zo komt hij neer (en zo hangt hij even in de lucht, als losse plaat in beeld/hup_spul: pan_valt)
##   tilt (A, B) hij tilt de rand op en kijkt naar buiten
## Anker `bodem`: het midden van de bodem, die nu bovenop ligt. Daar landt de pet, en daar tikt de regen. Anker `bek`: onder de rand, tussen zijn ogen: daar komen zijn bollen vandaan.
## Onder een pan ziet niemand welke kant hij op kijkt. Dus ook als hij van ons af hupt kijken zijn ogen onder de rand uit, naar het kind; alleen de steel wijst dan de andere kant op (`om`).
const PAN := Color("#A3B2C1")
const PAN_D := Color("#8293A8")
const PAN_L := Color("#E6EDF2")
const STEEL := Color("#5A4A4E")
const DONKER := Color("#54465E")
const R := 11.6
const H := 11.2

## til: hoe hoog de pan van de grond is; kantel: voorover (min = de voorkant omhoog); ogen: [vooruit, omhoog, opzij] van het verre en het nabije oog, of leeg; op: van de vloer; kop: zijn kop is te zien
const PANDOE := {
	"rust": {"til": 2.2, "kantel": -0.09, "ogen": [[12.6, 2.6, -4.4], [12.2, 2.5, 3.6]]},
	"kijk": {"til": 2.5, "kantel": -0.12, "ogen": [[14.0, 4.6, -4.6], [12.0, 2.5, 3.8]]},
	"praatA": {"til": 3.2, "kantel": -0.15, "ogen": [[13.0, 3.2, -4.4], [12.6, 3.1, 3.6]]},
	"praatB": {"til": 2.2, "kantel": -0.07, "ogen": [[12.6, 2.4, -4.4], [12.2, 2.3, 3.6]]},
	"blijA": {"til": 3.4, "kantel": -0.16, "scheef": 0.07, "ogen": [[13.0, 3.6, -4.8], [12.6, 3.4, 4.0]]},
	"blijB": {"til": 2.6, "kantel": -0.08, "scheef": -0.07, "ogen": [[12.8, 2.8, -4.8], [12.4, 2.6, 4.0]]},
	"juichA": {"til": 4.4, "kantel": -0.24, "ogen": [[13.4, 5.2, -4.8], [13.0, 5.0, 4.0]]},
	"juichB": {"til": 3.4, "kantel": -0.16, "scheef": 0.06, "ogen": [[13.0, 3.6, -4.8], [12.6, 3.4, 4.0]]},
	"schrikA": {"til": 0.0, "kantel": 0.0, "ogen": []},
	"schrikB": {"til": 1.4, "kantel": -0.06, "ogen": [[0, -60, 0], [12.0, 1.9, 3.4]]},
	"sip": {"til": 1.5, "kantel": -0.03, "ogen": [[12.8, 1.9, -4.2], [12.4, 1.8, 3.4]]},
	"wijs": {"til": 2.4, "kantel": -0.12, "ogen": [[18.0, 4.4, -4.6], [12.2, 2.5, 3.6]]},
	"wuifA": {"til": 2.4, "kantel": -0.11, "ogen": [[12.6, 2.6, -4.4], [13.4, 5.0, 6.4]]},
	"wuifB": {"til": 2.4, "kantel": -0.11, "ogen": [[12.6, 2.6, -4.4], [13.6, 5.6, 2.6]]},
	"zit": {"til": 1.5, "kantel": -0.05, "ogen": [[12.4, 2.0, -4.4], [12.0, 1.9, 3.6]]},
	"loopA": {"til": 2.0, "kantel": -0.02, "ogen": [[14.4, 2.3, -4.0], [14.0, 2.2, 3.4]]},
	"loopM": {"til": 2.3, "kantel": -0.10, "ogen": [[13.2, 2.6, -4.2], [12.8, 2.5, 3.6]]},
	"loopB": {"til": 2.8, "kantel": -0.18, "ogen": [[12.2, 3.2, -4.4], [11.8, 3.1, 3.6]]},
	"hap1": {"til": 2.0, "kantel": -0.05, "ogen": [[13.2, 2.1, -4.2], [12.8, 2.0, 3.6]]},
	"hap2": {"til": 1.8, "kantel": -0.03, "ogen": [[13.4, 1.9, -4.2], [13.0, 1.8, 3.6]]},
	"slaaptA": {"til": 0.0, "kantel": 0.0, "ogen": []},
	"slaaptB": {"til": 0.5, "kantel": -0.02, "ogen": []},
	"hupjeA": {"til": 1.2, "kantel": 0.02, "ogen": [[13.2, 2.0, -4.2], [12.8, 1.9, 3.6]]},
	"hupjeM": {"til": 3.0, "kantel": -0.14, "ogen": [[13.0, 3.0, -4.6], [12.6, 2.9, 3.8]], "op": 4.6},
	"hupjeB": {"til": 1.4, "kantel": -0.04, "ogen": [[13.0, 2.1, -4.8], [12.6, 2.0, 4.0]]},
	"tiltA": {"til": 2.4, "kantel": -0.40, "ogen": [], "kop": true},
	"tiltB": {"til": 2.6, "kantel": -0.46, "ogen": [], "kop": true},
}

var om := false                    ## hij gaat van ons af

func plaat(naam: String, rot: int) -> Art.Plaat:
	_draai_om(rot in [1, 2])
	return super(naam, [0, 0, 3, 3][rot])

func _draai_om(nu: bool) -> void:
	if om == nu: return
	om = nu
	_kassen.clear()
	_kas = ["", {}]

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"hupjeA": {"oog": 0}, "hupjeM": {"oog": 1, "mond": 1}, "hupjeB": {"oog": 3, "mond": 0}, "tiltA": {"oog": 0}, "tiltB": {"oog": 0, "mond": 1}}
	g["ook"] = {}
	return g

func _begin(naam: String) -> Dictionary:
	if naam == "knipper": naam = "rust"
	return STIL.merged({"til": 2.2, "kantel": -0.09, "scheef": 0.0, "ogen": [], "kop_": false, "op": 0.0}, true).merged(_van(PANDOE.get(naam, PANDOE["rust"])), true)

## `kop` is bij Krul waar zijn kop zit; hier heet het anders.
func _van(d: Dictionary) -> Dictionary:
	var uit := d.duplicate()
	if uit.has("kop"):
		uit.erase("kop")
		uit["kop_"] = true
	return uit

func model() -> void:
	var s := doet
	_T = Transform3D.IDENTITY
	for n: String in ["bek", "wang", "wang_ver", "oog", "oog_ver"]: _wijs(n, Vector3(0, -60, 0))
	_wijs("bek", Vector3(R + 2.0, 2.4, 0))
	_huis = Transform3D.IDENTITY
	if s["kop_"]: _kijkt_uit()
	_ogen_eronder(s)
	_pan(s)
	_erbij(s)
	_wijs("huis", Vector3(0, 8, 11))
	if float(s["op"]) > 0.0: Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(0, s["op"], 0)))
	_ruim.assign([Vector3(16, 26, 0), Vector3(-14, 26, 0), Vector3(14, 0, 8)])

## Wat er nog meer onder zit (krul@onder4.gd).
func _erbij(_s: Dictionary) -> void: pass

func _pan(s: Dictionary) -> void:
	var til: float = s["til"]
	# hij kantelt om de achterrand
	var t := Transform3D(Basis(Vector3.BACK, -float(s["kantel"])) * Basis(Vector3.RIGHT, s["scheef"]), Vector3.ZERO)
	_T = Transform3D(Basis.IDENTITY, Vector3(-R * 0.75, til * 0.55, 0)) * t * Transform3D(Basis.IDENTITY, Vector3(R * 0.75, 0, 0))
	_bus(Vector3(0, 0.7, 0), 0.75, R + 0.7, R + 0.7, PAN_L, "panrand", 0.5)
	_bus(Vector3(0, H * 0.5 + 0.6, 0), H * 0.5, R, R * 0.90, PAN, "pan", 1.6)
	_bus(Vector3(0, H + 0.9, 0), 0.4, R * 0.74, R * 0.72, PAN_L, "bodem", 0.3)
	_kleur(Vector3(0, H + 1.2, 0), Vector3(R * 0.61, 1.2, R * 0.61), PAN, "bodem")
	_wijs("rug", Vector3(0, H + 1.4, 0))
	_wijs("bodem", Vector3(0, H + 1.4, 0))
	var m := _T * Vector3(0, 3.0, 0)
	_T = Transform3D.IDENTITY
	var w := (Vector3(0.55, 0.16, -1.0) if not om else Vector3(-0.85, 0.16, 0.75)).normalized()
	_staf(m + w * (R - 0.4), m + w * (R + 1.8), 1.0, 0.9, PAN_D, "hals")
	_staf(m + w * (R + 1.6), m + w * (R + 10.5), 1.15, 1.55, STEEL, "pansteel")
	_ruim.append(m + w * (R + 13.0))
	# het donker eronder
	if til > 0.6: _bus(Vector3(0.4, til * 0.35, 0), til * 0.35 + 0.3, R - 1.6, R - 1.6, DONKER, "donker", 0.3)

func _ogen_eronder(s: Dictionary) -> void:
	_bol(Vector3(0, -60, 0), Vector3.ONE * 0.1, C["b"], "kop")
	if (s["ogen"] as Array).is_empty(): return
	_T = Transform3D.IDENTITY
	var oog := int(p["oog"])
	for i in 2:
		var q: Array = s["ogen"][i]
		if float(q[1]) < -20.0: continue
		var m := Vector3(q[0], q[1], q[2])
		_staf(Vector3(9.0, 1.4, m.z * 0.8), m, 1.2, 0.95, C["b"], "kop", 0.4)
		var kant := -1.0 if i == 0 else 1.0
		_T = _stelsel(m, 0.0, 0.5)
		_oogbol(Vector3.ZERO, kant, oog)
		_T = Transform3D.IDENTITY

## Hij tilt de rand op: daar is zijn kop, met zijn twee ogen.
func _kijkt_uit() -> void:
	_T = Transform3D.IDENTITY
	_staf(Vector3(4.0, 1.8, 0), Vector3(12.0, 1.7, 0), 2.6, 2.2, C["b"], "lijf", 1.5)
	_staf(Vector3(8.0, 2.4, 0), Vector3(12.6, 4.6, 0), 2.8, 2.8, C["b"], "lijf", 2.0)
	var oud := doet
	doet = STIL.merged({"ver": [2.6, 3.9, 2.6, 0.9], "dicht": [2.4, 3.9, 2.8, 0.9]}, true)
	steelvoet = Vector3(1.6, 1.8, 2.0)
	_kop(_stelsel(Vector3(13.4, 5.4, 0), -0.02, 0.5, 0.0))
	doet = oud

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	var K := {"X": Ogen.OOG, "o": Color.WHITE, "p": Color("#F6B4A2"), "l": Color("#A9785A"), "m": MOND, "M": MOND.darkened(0.2), "t": TONG}
	var oog := int(p["oog"])
	if doet["kop_"]:
		_erop(img, z, "wang", ["ppp", "ppp"], K, o, spiegel)
		_rij(img, z, "bek", MOND_RIJ[str(int(p["mond"]))], K, o, spiegel)
	_rij(img, z, "oog_ver", OOG[oog][1], K, o, spiegel)
	_rij(img, z, "oog", OOG[oog][0], K, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := {"bek": [], "rug": [], "huis": [], "bodem": []}
	achter = false
	for rot in 4:
		_draai_om(rot in [1, 2])
		_kas = ["", {}]
		_bouw(naam)
		for k: String in uit:
			var q := _naar(_punt[k], 0)
			uit[k].append([roundi(-q.x if rot > 1 else q.x), roundi(q.y)])
	_draai_om(false)
	_kas = ["", {}]
	return uit
