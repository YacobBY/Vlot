# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/meeuw.gd"
## Meeuw de fotograaf (Bron), met een camera aan een leren riem om zijn nek. Alle houdingen van meeuw.gd, en:
##   foto (A en B)      A: hij houdt de camera voor zijn oog, met zijn andere oog dicht; B: de flits
##   toont (A en B)     hij laat trots een foto zien, met een wit randje (de foto zelf is leeg: `anker` "foto" zegt waar het spel er iets in kan tekenen)
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): foto 420, toont 500.
const ZWARTJE := Color("#454A60")
const ZILVER := Color("#CDD4DF")
const RING := Color("#8A93A8")
const GLAS := Color("#2F5686")
const RIEM := Color("#B4603F")
const LICHTJE := Color("#FFF6CF")
const PAPIER := Color("#FFFDF6")
const VELD := Color("#BFD3DC")

func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = (g["eigen"] as Dictionary).merged({"fotoA": {}, "fotoB": {"oog": 3}, "toontA": {}, "toontB": {"oog": 1}})
	g["ook"] = (g["ook"] as Dictionary).merged({"foto": "fotoA", "toont": "toontA"})
	return g

func doe() -> Dictionary: return super().merged({
	"fotoA": {"helt": 0.10, "laag": 0.6, "kop": [0.0, 0.0, 0.0], "draai": 0.26, "knik": 0.0, "ver": [0.92, 0.66, 0.16], "oogpunt": true, "voetd": [-0.8, 0.0, 0.0], "voetv": [1.0, 0.0, 0.0]},
	"fotoB": {"als": "fotoA", "flits": true, "kop": [-0.5, 0.3, 0.0]},
	"toontA": {"kop": [-0.4, 0.9, 0.0], "knik": -0.10, "ver": [0.86, 0.42, 0.50], "foto": true}, "toontB": {"kop": [-0.4, 1.3, 0.0], "knik": -0.16, "ver": [0.80, 0.62, 0.50], "foto": true, "bek": 0.9},
}, true)

func _erbij_aan(t: Transform3D, kop: Vector3) -> void:
	_T = Transform3D.IDENTITY
	var los := not s.has("oogpunt")
	var m: Vector3 = t * Vector3(7.2, -1.0, 2.0) if los else kop + Vector3(6.0, 2.2, 3.2)
	if str(s["stand"]) == "lucht": m = t * Vector3(4.4, -5.6, 1.2)
	# de riem: om zijn nek, en dan naar de camera
	for kant: float in [-1.0, 1.0]:
		var weg: Array = [Vector3(-1.2, 5.6, 0), Vector3(0.6, 5.5, kant * 3.5), Vector3(2.9, 4.2, kant * 4.9), Vector3(5.9, 2.6, kant * 4.3)].map(func(q: Vector3) -> Vector3: return t * q)
		if not los: weg = weg.slice(0, 3)
		weg.append(m + Vector3(0.0, 1.0, kant * 2.3))
		for i in weg.size() - 1: _staf(weg[i], weg[i + 1], 0.66, 0.66, RIEM, "riem", 0.2)
	_T = _stelsel(m, -0.14 if los else -0.06, 0.72 if los else 0.70)
	_doos(Vector3(0, 0, 0), Vector3(1.5, 1.9, 2.9), ZWARTJE, "camera", 0.5)
	_doos(Vector3(0, 1.9, 0), Vector3(1.4, 0.7, 2.8), ZILVER, "camera", 0.4)
	_doos(Vector3(0.1, 2.9, -0.2), Vector3(1.0, 0.7, 1.1), ZWARTJE, "camera", 0.3)
	_staf(Vector3(0.6, -0.1, 0), Vector3(1.9, -0.1, 0), 1.85, 1.75, RING, "lens", 0.0)
	_bol(Vector3(3.0, -0.1, 0), Vector3(1.1, 1.35, 1.35), GLAS, "glas")
	_wijs("glas", Vector3(4.1, 0.3, 0.2))
	_wijs("flits", Vector3(1.6, 3.2, -0.4))
	_wijs("knopje", Vector3(0.6, 2.8, 2.0))
	_T = Transform3D.IDENTITY
	if s.has("foto"):
		var w: Array = s["ver"]
		var sm: Vector3 = BOUW["schouder"]
		var h: Vector3 = t * (Vector3(sm.x, sm.y, -sm.z) + Vector3(w[0], w[1], -float(w[2])).normalized() * 11.2)
		_T = Transform3D(Basis(Vector3.UP, PI / 4.0) * Basis(Vector3.RIGHT, -0.5), h + Vector3(1.6, 4.2, 1.6))
		_doos(Vector3.ZERO, Vector3(4.2, 4.4, 0.45), PAPIER, "foto", 0.3)
		_wijs("foto", Vector3(0, 0.7, 0.6))
		_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	_erop(img, z, "glas", [".o", "o."] if not spiegel else ["o.", ".o"], {"o": Color("#BFE0F4")}, o, spiegel)
	_erop(img, z, "knopje", ["rr"], {"r": Color("#E2503E")}, o, spiegel)
	if s.has("foto"): _erop(img, z, "foto", ["vvvvvvvvvv", "vvvvvvvvvv", "vvvvvvvvvv", "vvvvvvvvvv", "vvvvvvvvvv", "vvvvvvvvvv", "vvvvvvvvvv", "vvvvvvvvvv"], {"v": VELD}, o, spiegel)
	if s.has("flits"): _erop(img, z, "flits", ["......y......", "..w...y...w..", "...w.yyy.w...", "....yywyy....", "...yywwwyy...", "yyyywwwwwyyyy", "...yywwwyy...", "....yywyy....", "...w.yyy.w...", "..w...y...w..", "......y......"], {"y": Color("#FFE27A"), "w": Color.WHITE}, o, spiegel, Vector2i.ZERO, true)

## Waar de lege foto is, in de houding `toont`.
func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	_bouw(naam)
	if not _punt.has("foto"): return uit
	uit["foto"] = []
	for r in 4:
		var q := _naar(_punt["foto"], 0 if r in [0, 3] else 1)
		uit["foto"].append([roundi(-q.x if r in [2, 3] else q.x), roundi(q.y)])
	return uit
