# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/goudvis.gd"
## Alleen de staart van Oor: hij zit in de bek van de burgemeester, en dit steekt eruit. Het voetpunt is waar de staart uit de snavel komt (bij `reiger` het anker `bek`); hij hangt daar omlaag. Hij wuift: `wuifA` en `wuifB`. Geen portret: dat is goudvis.
const ZWIEP := {"wuifA": 1.0, "wuifB": -1.0, "blijA": 1.0, "blijB": -1.0, "juichA": 1.2, "juichB": -1.2, "praatA": 0.5, "praatB": -0.5, "schrikA": 1.4, "schrikB": -1.4, "loopA": 0.5, "loopB": -0.5, "slaaptB": 0.3, "hap1": 0.3, "hap2": -0.3, "kijk": 0.5}
const HOOG := 12.0                 ## onder de vloer wordt niets getekend: dus hangt hij eerst hoog, en zakt de plaat daarna

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {}
	g["ook"] = {}
	g["alleen_voor"] = []
	return g

func _begin(naam: String) -> Dictionary: return STIL.merged({"zwiep": ZWIEP.get(naam, 0.0), "weg": 1}, true)

func model() -> void:
	_waaiert(Vector3(0, HOOG + 0.4, 0), -1.0, doet["zwiep"], "kop")
	for naam: String in ["kop", "bek", "oog", "oog_ver", "rug"]: _wijs(naam, Vector3(0, HOOG, 0))

func plaat(naam: String, rot: int) -> Art.Plaat:
	var pl := super(naam, rot)
	return Art.Plaat.new(pl.img, pl.dx, pl.dy + roundi(HOOG * 1.5))

func _gezicht(_img: Image, _z: Dictionary, _o: Vector2i, _spiegel: bool) -> void: pass

func ankerpunten(_naam: String) -> Dictionary: return {"bek": [[0, 0], [0, 0], [0, 0], [0, 0]], "rug": [[0, 0], [0, 0], [0, 0], [0, 0]]}
