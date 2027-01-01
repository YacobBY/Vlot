# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/papegaai.gd"
## Aanhaal op zijn schommelstok in de drukzolder. De stok zelf hoort bij de plek; (0, 0) is de bovenkant van de stok, midden onder zijn poten. Zijn staart hangt erachter.
## In de drukzolder is dat beeldpunt (135, 123), als de stok recht hangt; schommelt de stok, schuif hem dan mee.
##   schommelt (A en B)     hij leunt mee, naar links en naar rechts;  hangt (A en B)  hij hangt voorover en bekijkt je van dichtbij
## Tempo in ms per beeldje (het spel neemt 180 als het niets weet): schommelt 700, hangt 800.
## Springen doet hij hier niet: wat in papegaai.gd een sprong is, is hier rechtop staan.
const HEEFT := ["rust", "knipper", "kijk", "praatA", "praatB", "herhaaltA", "herhaaltB", "luistertA", "luistertB", "luistert_knipper", "stil", "blijA", "blijB", "juichA", "juichB", "sip", "schrikA", "schrikB", "wuifA", "wuifB", "wijs",
	"slaaptA", "slaaptB", "zit", "schommeltA", "schommeltB", "hangtA", "hangtB"]
const LUCHT := 14.0                          ## onder de vloer tekent dier_rond.gd niets: hij wordt zoveel hoger gebouwd, en dan weer omlaag gezet

func _init() -> void:
	super()
	BOUW = BOUW.merged({"hoog": 7.0 + LUCHT, "zit": 5.6 + LUCHT, "helling": 1.02, "kop": Vector3(8.9, 2.8, 0), "voet": Vector3(0.4, 0.7 + LUCHT, 1.9), "heup": Vector3(-0.3, -4.2, 1.8)}, true)

func houdingen() -> Array: return HEEFT
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = {"herhaaltA": {}, "herhaaltB": {}, "luistertA": {"oog": 6}, "luistertB": {"oog": 6}, "luistert_knipper": {"oog": 3}, "stil": {"oog": 6}, "schommeltA": {"oog": 1}, "schommeltB": {"oog": 1}, "hangtA": {"oog": 6}, "hangtB": {"oog": 6}}
	g["ook"] = {"herhaalt": "herhaaltA", "luistert": "luistertA", "schommelt": "schommeltA", "hangt": "hangtA"}
	return g.merged({"plek": "drukzolder"}, true)

func stand(naam: String) -> Dictionary:
	var q := super(naam)
	if naam == "schommeltA": q = q.merged({"rol": 0.20, "scheef": -0.10, "til": 0.8, "staart": [0.0, 0.16, 1.0]}, true)
	if naam == "schommeltB": q = q.merged({"rol": -0.20, "scheef": -0.20, "til": 0.8, "staart": [0.0, -0.16, 1.0]}, true)
	if naam == "hangtA": q = q.merged({"helt": 0.92, "kop": [1.4, -3.4, 0.6], "knik": 0.10, "draai": 0.10, "scheef": -0.30, "staart": [0.5, 0.0, 1.2], "til": 1.4}, true)
	if naam == "hangtB": q = q.merged({"helt": 0.98, "kop": [1.6, -4.0, 0.6], "knik": 0.20, "draai": 0.10, "scheef": 0.16, "staart": [0.56, 0.0, 1.2], "til": 1.4}, true)
	q["koers"] = -0.62                          # de stok hangt van links naar rechts: zo staan zijn poten ernaast, en kijkt hij je aan
	q["draai"] = float(q["draai"]) - 0.30
	q["op"] = 0.0
	q["voetd"] = [0.0, 0.0, 0.0]
	q["voetv"] = [0.0, 0.0, 0.0]
	if str(q["stand"]) in ["zit", "slaapt"]: q["stand"] = "stok_laag"
	return q

func _poten(t: Transform3D, hoog: float) -> void:
	super(t, float(BOUW["zit"]) + 0.6 if str(s["stand"]) == "stok_laag" else hoog)

## Zijn tenen om de stok heen, met inkt eraan.
func _voet(g: String) -> void:
	for i in [-1, 0, 1]:
		_staf(Vector3(-0.2, 0.2, i * 0.4), Vector3(1.5, 0.1, i * 0.95), 0.66, 0.62, TEEN, g, 0.2)
		_staf(Vector3(1.5, 0.1, i * 0.95), Vector3(1.9, -1.5, i * 1.0), 0.62, 0.48, INKTVLEK, g, 0.2)

func model() -> void:
	super()
	if str(s["stand"]) == "stok_laag": Zet.om(self, Transform3D(Basis.IDENTITY, Vector3(0, -1.4, 0)))
	_ruim = [Vector3(0, LUCHT, 0)]

func _omlaag() -> int: return roundi(LUCHT * 2.0 * SY)

func plaat(naam: String, rot: int) -> Art.Plaat:
	var pl := super(naam, rot)
	return Art.Plaat.new(pl.img, pl.dx, pl.dy + _omlaag())

func ankerpunten(naam: String) -> Dictionary:
	var uit := super(naam)
	for k: String in uit: for q: Array in uit[k]: q[1] += _omlaag()
	return uit
