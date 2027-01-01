# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/das.gd"
## DAS IN ZIJN PYJAMA (Hup, verhaal 1, hoofdstukje 5): gestreept, zonder pet, op pantoffels, met een lamp in zijn poot. Hij kwam kijken wie er midden in de nacht belt.
## Bij het fornuis heeft hij een lepel in plaats van de lamp: das@lepel.gd. De rest is das.gd.
const PY := Color("#F8F0E2")
const PY_D := Color("#DCE6F2")
const STREEP := Color("#7FA9DA")
const SLOF := Color("#D9736A")
const LAMP := Color("#C98F45")
const LAMP_D := Color("#8E5F3A")
const LICHT_ := Color("#FFE9A6")
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "blijA", "blijB", "sip", "schrikA", "schrikB", "wijs", "wuifA", "wuifB", "loopA", "loopM", "loopB", "zit", "juichA", "juichB", "hap1", "hap2", "slaaptA", "slaaptB"]
var ding := "lamp"

func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary: return super().merged({"plek": "dashuis", "eigen": {}}, true)

## Zijn verre poot houdt altijd iets vast; de andere doet wat hij wil. [de poot die je ziet, de verre], in het stelsel van zijn lijf.
func houding(naam: String) -> Dictionary:
	var q := super(naam).duplicate()
	var ver := Vector3(5.4, 6.4, -7.4)
	var dicht := Vector3(3.0, 1.6, 7.0)
	match naam:
		"praatA": dicht = Vector3(6.8, 6.6, 6.6)
		"praatB": dicht = Vector3(5.6, 4.2, 7.0)
		"wijs":
			ver = Vector3(10.4, 9.4, -6.4)
			dicht = Vector3(3.2, 2.0, 7.2)
		"wuifA": dicht = Vector3(2.8, 13.4, 11.6)
		"wuifB": dicht = Vector3(4.2, 13.8, 9.4)
		"blijA": dicht = Vector3(5.0, 8.6, 7.4)
		"blijB":
			dicht = Vector3(4.6, 9.4, 7.8)
			ver = Vector3(5.2, 7.6, -7.6)
		"juichA", "juichB":
			ver = Vector3(4.4, 12.4, -9.2)
			dicht = Vector3(2.4, 13.6, 10.6)
		"schrikA", "schrikB":
			ver = Vector3(4.6, 8.4, -8.0)
			dicht = Vector3(5.4, 9.6, 6.6)
		"kijk": ver = Vector3(7.0, 9.6, -7.0)
		"hap1": ver = Vector3(7.4, 7.8, -5.4)
		"hap2": ver = Vector3(8.0, 9.4, -4.6)
		"sip": ver = Vector3(4.2, 3.6, -7.2)
		"loopA": dicht = Vector3(4.2, 1.6, 7.2)
		"loopB": dicht = Vector3(0.6, 1.8, 7.4)
	if not q.get("lig", 0): q["arm"] = [dicht, ver]
	return q

func model() -> void:
	super()
	_vorm = _vorm.filter(func(w: Dictionary) -> bool: return not w["g"] in ["pet", "klep"])
	for w: Dictionary in _vorm:
		if w["k"] == BLAUW: w["k"] = PY
		elif w["k"] == BLAUW_D: w["k"] = STREEP
		elif w["k"] == C["t"] and str(w["g"]).begins_with("been"): w["k"] = SLOF
		elif w["k"] == C["d"] and str(w["g"]).begins_with("been"): w["k"] = PY
	for f: Array in _vlek:
		if f[2] == BLAUW: f[2] = PY
		elif f[2] == BLAUW_D: f[2] = STREEP
	if not p["lig"]: _houdt_vast(_punt["hand_ver"])

func _houdt_vast(h: Vector3) -> void:
	_T = Transform3D(Basis.IDENTITY, h + Vector3(0.9, -0.6, -0.9))
	if ding == "lamp":
		_staf(Vector3(0, 0.4, -1.4), Vector3(0, 1.6, 0), 0.45, 0.45, LAMP_D, "beugel")
		_staf(Vector3(0, 0.4, 1.4), Vector3(0, 1.6, 0), 0.45, 0.45, LAMP_D, "beugel")
		_bus(Vector3(0, -0.6, 0), 0.7, 2.5, 1.5, LAMP, "lampdak", 0.4)
		_bus(Vector3(0, -3.3, 0), 2.0, 2.0, 2.0, LICHT_, "glas", 0.5)
		_bol(Vector3(0.6, -3.2, 0.6), Vector3(1.0, 1.5, 1.0), Color("#FFB95A"), "glas")
		_bus(Vector3(0, -5.6, 0), 0.6, 2.6, 2.4, LAMP, "lampvoet", 0.4)
		_ruim.append(h + Vector3(4, -6, -4))
	else:
		var w := Vector3(0.35, 1.0, -0.25).normalized() if not achter_() else Vector3(-0.1, 1.0, -0.2).normalized()
		_staf(-w * 3.0, w * 6.6, 0.62, 0.55, LAMP, "lepel")
		_bol(w * 8.6, Vector3(1.9, 2.6, 1.5), LAMP, "lepel", 0.6)
		_kleur(w * 8.6 + Vector3(1.2, 0.2, 1.0), Vector3(1.5, 1.9, 1.3), LAMP_D, "lepel")
		_ruim.append(h + w * 13.0)
	_T = Transform3D.IDENTITY

func achter_() -> bool: return false

## De strepen lopen rond zijn lijf en zijn mouwen: per beeldpunt op hoogte.
func _kijk(zicht: int) -> Dictionary:
	var z := super(zicht)
	for y: int in z["h"]:
		for x: int in z["b"]:
			var j: int = y * z["b"] + x
			if z["gr"][j] < 0 or z["kl"][j] != PY: continue
			var i: float = (y + z["y0"] + 0.5) / SY
			var hoog: float = (z["t"][j] * 3.0 - i) / 3.0
			if fposmod(hoog + 0.5, 2.5) < 1.05: z["kl"][j] = STREEP
	return z
