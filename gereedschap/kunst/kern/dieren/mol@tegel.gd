# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/mol@zwart.gd"
## Mol, de tegelzetter (Tenzij, het latere verhaal *Wie A zegt*): dezelfde Mol als mol@zwart, maar aan het werk. Een schort vol cement, een bril met dikke glazen waar hij niets aan heeft, en een troffel. Hij leest nooit wat hij ophangt, hij voelt alleen of het recht hangt.
##   smeert (A en B)    met zijn troffel, heen en weer
##   tegel              hij houdt je een lege tegel voor; het midden staat bij `anker` als `tegel`, het spel zet er letters op. Ook tegel_praatA en tegel_praatB
##   voelt (A en B)     hij voelt met twee handen over de muur
const HEMD := Color("#C5805C")
const HEMD_D := Color("#9F6048")
const SCHORT := Color("#E6D7B4")
const SCHORT_D := Color("#C6B08A")
const CEMENT := Color("#B3AEA8")
const STAAL := Color("#CBD5DB")
const STAAL_D := CEMENT
const HOUT := HEMD_D
const MONTUUR := Color("#8C4B3F")
const GLAS_ := Color("#DDF0EF")
const TEGEL := Color("#FBF7EA")
const TEGEL_D := Color("#8FB0C4")
const ERBIJ := {
	"smeerA": [Vector3(3.2, 6.0, 5.4), Vector3(7.6, 9.0, 5.0)], "smeerB": [Vector3(3.2, 5.0, 5.8), Vector3(7.8, 5.4, 6.4)],
	"tegelD": [Vector3(2.4, 3.8, 6.0), Vector3(6.0, 4.0, 5.6)], "tegelV": [Vector3(2.4, 3.8, 6.0), Vector3(6.0, 4.0, 5.6)],
	"voelA": [Vector3(3.0, 6.0, 5.4), Vector3(7.4, 10.4, 4.6)], "voelB": [Vector3(3.0, 5.0, 5.6), Vector3(7.6, 6.6, 4.8)],
}

func gegevens() -> Dictionary:
	var g := super()
	g["plek"] = "loketten"
	g["eigen"] = {"smeertA": {}, "smeertB": {}, "tegel": {}, "tegel_praatA": {"mond": 3}, "tegel_praatB": {}, "voeltA": {}, "voeltB": {}, "luistertA": {}, "luistertB": {}, "zit_praatA": {"mond": 3}, "zit_praatB": {}}
	g["ook"] = {"smeert": "smeertA", "voelt": "voeltA", "luistert": "luistertA"}
	g["alleen_voor"] = ["tegel", "tegel_praatA", "tegel_praatB", "zit_praatA", "zit_praatB"]
	return g

func doe() -> Dictionary:
	return HOUD.merged({
		"smeertA": {"arm": ["smeerA", "netjes"], "kop": [0.2, 0.4, 0.0], "neus": [-0.6, 0.9], "helt": 0.06}, "smeertB": {"arm": ["smeerB", "netjes"], "kop": [0.3, 0.0, 0.0], "neus": [0.6, 0.0], "helt": 0.10, "zij": 0.03},
		"tegel": {"arm": ["tegelD", "tegelV"], "tegel": 1, "leeg": 1, "kop": [-0.2, 0.9, 0.0], "knik": -0.06}, "tegel_praatA": {"arm": ["tegelD", "tegelV"], "tegel": 1, "leeg": 1, "kop": [-0.1, 1.2, 0.0], "knik": -0.14, "neus": [0.0, 0.6]}, "tegel_praatB": {"arm": ["tegelD", "tegelV"], "tegel": 1, "leeg": 1, "kop": [-0.2, 0.9, 0.0], "knik": -0.04},
		"voeltA": {"arm": ["voelA", "voelB"], "leeg": 1, "helt": 0.08, "kop": [0.1, 0.4, 0.3], "scheef": 0.20, "neus": [-1.0, 0.8]}, "voeltB": {"arm": ["voelB", "voelA"], "leeg": 1, "helt": 0.08, "kop": [0.1, 0.5, -0.2], "scheef": -0.10, "neus": [1.0, 1.0]},
	}, true)

func armen() -> Dictionary: return ARMEN.merged(ERBIJ, true)
func mouw() -> Color: return HEMD

## Een werkhemd, en een schort met klodders.
func _kleed(t: Transform3D, _zit: bool) -> void:
	_T = t
	_bol(Vector3(0, 0.2, 0), Vector3(4.5, 3.7, 4.8), HEMD, "lijf")
	_bol(Vector3(0.1, 3.8, 0), Vector3(4.6, 5.0, 4.9), HEMD, "lijf", 2.0)
	_bol(Vector3(0.1, 7.0, 0), Vector3(3.8, 2.6, 4.2), HEMD, "lijf", 1.6)
	_bol(Vector3(1.0, 2.0, 0), Vector3(4.3, 5.4, 4.3), SCHORT, "schort")
	_kleur(Vector3(0, 3.3, 0), Vector3(9, 0.55, 9), SCHORT_D, "schort")
	for q: Array in [[4.6, 0.2, 1.9, 1.1], [5.0, 5.0, -1.2, 0.9], [4.0, -1.6, -2.2, 1.2], [3.8, 4.4, 3.0, 0.7]]: _kleur(Vector3(q[0], q[1], q[2]), Vector3.ONE * float(q[3]), CEMENT, "schort")
	for kant: float in [-1.0, 1.0]: _staf(Vector3(3.4, 6.6, kant * 2.2), Vector3(0.6, 9.2, kant * 2.9), 0.62, 0.62, SCHORT_D, "band%d" % kant)
	if achter: _staf(Vector3(-4.4, 3.3, -2.4), Vector3(-4.4, 3.3, 2.4), 0.60, 0.60, SCHORT_D, "strik")
	_T = Transform3D.IDENTITY

func _benen(heup: Vector3, zit: bool) -> void:
	super(heup, zit)
	for v: Dictionary in _vorm: if v["k"] == PYJ: v["k"] = HEMD_D
	for v: Array in _vlek: if v[2] == PYJ_L: v[2] = HEMD_D

## Zijn troffel zit in de hand die je ziet; als hij iets met twee handen doet hangt hij aan zijn schort.
func _schep(h: Vector3, r: Vector3, kant: float) -> void:
	super(h, r, kant)
	if kant < 0.0 or s.has("leeg"): return
	var op := (Vector3(-0.30, 1.0, 0.45) + r * 0.25 if not achter else Vector3.UP * 0.8 + r * 0.6 + Vector3(0.2, 0, 0)).normalized()
	_staf(h + op * 0.2, h + op * 3.2, 0.62, 0.56, HOUT, "steel")
	_staf(h + op * 3.2, h + op * 4.2, 0.40, 0.40, STAAL_D, "hals")
	var breed := op.cross(Vector3(0.7, 0.1, 0.7 if not achter else -0.7)).normalized()
	_blad(h + op * 5.9, op, breed, Vector3(1.9, 2.0, 0.42), STAAL, "troffel")
	_blad(h + op * 7.9, op, breed, Vector3(2.1, 0.95, 0.42), STAAL, "troffel", 0.8)                                        # de punt
	_bol(h + op * 6.2, Vector3(1.0, 1.0, 1.0), CEMENT, "klodder")

func _erbij_hem(t: Transform3D) -> void:
	if not s.has("tegel"): return
	_T = Transform3D(Basis(Vector3.UP, PI / 4.0 if not achter else -PI / 4.0) * Basis(Vector3.RIGHT, -0.18), t * Vector3(7.4, 4.6, 0.0))
	_doos(Vector3(0, 0, -0.5), Vector3(4.6, 4.6, 0.5), TEGEL_D, "tegelrand", 0.3)
	_doos(Vector3(0, 0, 0), Vector3(4.1, 4.1, 0.45), TEGEL, "tegel", 0.25)
	_wijs("tegel", Vector3(0, 0, 0.6))
	_T = Transform3D.IDENTITY

## Geen masker, maar een bril: twee dikke ronde glazen, half op zijn neus.
func _op_zijn_kop(t: Transform3D) -> void:
	_T = t
	for kant: float in [-1.0, 1.0]:
		var m := Vector3(4.9 if kant > 0.0 else 5.3, 1.9, kant * 2.7)
		_blad(m, Vector3(0, 1, 0), Vector3(-0.55 * kant, 0, 1), Vector3(2.15, 2.15, 0.75), MONTUUR, "montuur%d" % kant)
		_blad(m + Vector3(0.45, 0.05, 0.1 * kant), Vector3(0, 1, 0), Vector3(-0.55 * kant, 0, 1), Vector3(1.55, 1.55, 0.75), GLAS_, "glas%d" % kant)
		_staf(m + Vector3(-0.6, 0.4, kant * 1.4), Vector3(-1.6, 1.8, kant * 4.9), 0.40, 0.40, MONTUUR, "poot%d" % kant)
		_wijs("glas" if kant > 0.0 else "glas_ver", m + Vector3(1.1, 0.1, 0.3 * kant))
	_staf(Vector3(5.6, 2.2, -1.0), Vector3(5.6, 2.2, 1.2), 0.40, 0.40, MONTUUR, "brug")
	_T = t
	_staf(Vector3(-3.6, 4.0, 3.6), Vector3(1.6, 4.6, 4.4), 0.46, 0.46, Color("#E9B44C"), "potlood")                   # een potlood
	_T = Transform3D.IDENTITY

func _gezicht(img: Image, z: Dictionary, o: Vector2i, spiegel: bool) -> void:
	super(img, z, o, spiegel)
	if achter: return
	var K := {"L": Color("#5B5672"), "w": Color.WHITE, "b": TEGEL_D}
	var oog := int(p["oog"]) if OGEN_M.has(int(p["oog"])) else 0                                             # zijn ogen door het glas: ook dicht
	for q: Array in [["glas_ver", 1], ["glas", 0]]: _rij(img, z, q[0], OGEN_M[oog if oog != 4 else 1][q[1]], K, o, spiegel)
	if s.has("tegel"): _rij(img, z, "tegel", ["b.........b", "...........", "...........", "...........", "...........", "...........", "...........", "...........", "b.........b"], K, o, spiegel)

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	if not naam.begins_with("tegel"): return uit
	uit["tegel"] = []
	for rot in 4:
		achter = rot in [1, 2]
		_kas = ["", {}]
		_bouw(naam)
		var q := _naar(_punt["tegel"], 1 if achter else 0)
		uit["tegel"].append([roundi(-q.x if rot >= 2 else q.x), roundi(q.y)])
	_kas = ["", {}]
	return uit
