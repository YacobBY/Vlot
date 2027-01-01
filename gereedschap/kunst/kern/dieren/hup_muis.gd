# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/gast/muis_rond.gd"
## DE MUIS DIE DE BUS NEEMT (Hup, verhaal 2, hoofdstukje 5). Zandbruin, met een groene sjaal en een grote reistas in zijn poot. Hij wacht bij de eerste paddenstoel; met `wijs` steekt hij zijn poot uit.
## Gebouwd op de muis van Leesspel (kern/gast/muis_rond.gd), maar duidelijk iemand anders. Wat er in zijn tas zit staat los in beeld/hup_spul2: muistas.
const SJAAL_ := Color("#6DB39C")
const TAS := Color("#C07A4A")
const TAS_D := Color("#8F5636")
const GESP := Color("#F4CB58")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "zit", "juichA", "juichB", "slaaptA", "slaaptB", "hap1", "hap2", "kwispelA", "kwispelB", "gaaptA", "gaaptB", "teenA", "teenB"]

##   gaapt (A, B)  hij is moe van de zee     teen (A, B)  hij steekt een teen in zee, en trekt hem terug
const EXTRA := {
	"gaaptA": {"knik": -0.08, "kop": [0.0, 0.2], "ver": [1.8, -0.2, 2.2, 3.8, 1.8, 1.8]},
	"gaaptB": {"knik": -0.34, "kop": [-0.5, 0.8], "schuin": -0.08, "ver": [1.8, 0.4, 2.6, 3.4, 3.2, 3.0]},
	"teenA": {"schuin": -0.10, "zij": -0.05, "voetv": [3.6, 0.9, -0.5], "knik": 0.14, "kop": [0.5, -0.4]},
	"teenB": {"schuin": -0.18, "zij": -0.05, "voetv": [2.6, 2.4, 0.7], "knik": -0.02, "kop": [-0.2, 0.4], "ver": [1.0, -0.8, 3.0, 2.0, 1.8, 5.0], "op": 0.0},
}

func gegevens() -> Dictionary:
	return {"kleuren": {"b": Color("#D2AE86"), "d": Color("#AC855E"), "e": Color("#F3BBB0"), "l": Color("#FBEEDB")}, "ogen": "groot", "staat": "twee", "loop": [1.3, 0.26, 1.6], "plek": "beekweg",
		"eigen": {"kwispelA": Gasten.POSE_EXTRA["kwispelA"], "kwispelB": Gasten.POSE_EXTRA["kwispelB"], "gaaptA": {"oog": 3, "mond": 1}, "gaaptB": {"oog": 1, "mond": 3}, "teenA": {"oog": 0}, "teenB": {"oog": 4, "mond": 1}}}

func houdingen() -> Array: return HEEFT
func _begin(naam: String) -> Dictionary:
	if EXTRA.has(naam): return super("rust").merged(EXTRA[naam], true)
	return super("snuif" if naam.begins_with("hap") else naam)
func _knapzak(_m: Vector3) -> void: pass

func model() -> void:
	super()
	for w: Dictionary in _vorm: if w["k"] == GEEL: w["k"] = SJAAL_
	for f: Array in _vlek: if f[2] == OOR_A: f[2] = Color("#B58C66")

## De tas hangt aan de poot die je ziet.
func _arm(s: Vector3, e: Vector3, h: Vector3, g: String) -> void:
	super(s, e, h, g)
	if g != "arm1" or p["lig"]: return
	var hand := _T * (h + s)
	var was := _T
	_T = Transform3D(Basis(Vector3.UP, 0.25), Vector3(hand.x + 0.4, maxf(hand.y - 4.4, 3.0), hand.z + 1.0))
	_doos(Vector3.ZERO, Vector3(4.0, 2.9, 1.7), TAS, "tas", 1.1)
	_kleur(Vector3(0, 2.4, 0), Vector3(4.6, 1.5, 2.4), TAS_D, "tas")
	for x: float in [-1.6, 1.6]: _staf(Vector3(x, 2.4, 0), Vector3(x * 0.5, 4.0, 0), 0.5, 0.5, TAS_D, "hengsel")
	_staf(Vector3(-0.8, 4.1, 0), Vector3(0.8, 4.1, 0), 0.5, 0.5, TAS_D, "hengsel")
	_wijs("gesp", Vector3(0, 0.9, 2.0))
	_wijs("tas", Vector3(0, 0, 2.0))
	_T = was

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if _punt.has("gesp") and not p["lig"]: _erop(img, z, "gesp", ["gg", "gg"], {"g": GESP}, o, spiegel)
