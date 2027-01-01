# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/papegaai.gd"
## Aanhaal in de wind (Bron, verhaal 3, hoofdstukje 4 en 5): het raam is open, of hij zit op de kade. Hij heeft nog nooit wind gevoeld, en al zijn veren gaan de verkeerde kant op. Zijn portret is dat van papegaai.gd.
##   waait (A en B)     hij houdt zich vast en zijn veren klapperen;  wijst   een vleugel uit, zoals hij Otter zag doen: die kant
## Alle andere houdingen zijn die van papegaai.gd, met waaiende veren.
func gegevens() -> Dictionary:
	var g := super()
	g["eigen"] = (g["eigen"] as Dictionary).merged({"waaitA": {"oog": 6}, "waaitB": {"oog": 3}})
	g["ook"] = (g["ook"] as Dictionary).merged({"waait": "waaitA"})
	return g

func doe() -> Dictionary:
	var d := super().duplicate(true)
	d["waaitA"] = {"helt": -0.12, "kop": [-0.6, 0.8, 0.0], "scheef": -0.20, "knik": -0.10, "til": 1.6, "bek": 1.2, "staart": [-0.16, 0.0, 1.5]}
	d["waaitB"] = {"helt": -0.20, "kop": [-0.9, 0.2, 0.0], "scheef": -0.36, "knik": 0.06, "til": 2.2, "bek": 0.4, "staart": [0.10, 0.0, 1.6]}
	for h: String in d: if not "als" in d[h]: d[h]["bol"] = maxf(float(d[h].get("bol", 0.0)), 0.5)
	return d

func _romp(t: Transform3D) -> void:
	super(t)
	_T = t
	var fase := 1.0 if str(p.get("naam", "")).ends_with("B") else 0.0
	for i in 20:
		var u := -0.80 + 1.66 * fposmod(i * 0.381, 1.0)                                  # waar langs zijn lijf
		var a := i * 2.4
		var n := Vector3(u * 0.55, cos(a), sin(a)).normalized()
		var m := Vector3(-0.2 + u * 6.4, cos(a) * 4.5 * sqrt(1.0 - u * u * 0.75), sin(a) * 4.5 * sqrt(1.0 - u * u * 0.75))
		var weg := (n * 1.25 + Vector3(0.95, 0.35 - 0.5 * fase, -0.55 + 0.7 * fase)).normalized()      # naar zijn kop toe: de verkeerde kant op
		var k: Color = [GROEN, GROEN_D, GROEN.lightened(0.16)][i % 3]
		if cos(a) < -0.25: k = [GEEL, GEEL_D][i % 2]                                      # zijn borst is geel
		_blad(m + weg * 2.1, weg, weg.cross(n).normalized(), Vector3(3.3 + 0.6 * (i % 3), 1.15, 0.5), k, "pluk%d" % i)

func _vleugel_dicht(t: Transform3D, kant: float) -> void:
	super(t, kant)
	var fase := 1.0 if str(p.get("naam", "")).ends_with("B") else 0.0
	_T = t
	for i in 5:                                                                          # de dekveren staan rechtop
		var m := Vector3(3.0 - i * 2.3, 2.0 - i * 0.35, kant * (4.6 + 0.2 * i))
		var weg := Vector3(0.55 - 0.5 * fase, 0.95 - 0.16 * i, kant * (0.75 + 0.3 * fase)).normalized()
		_blad(m + weg * 1.9, weg, Vector3(1, -0.4, 0), Vector3(3.2, 1.2, 0.5), [GROEN_D, GROEN_DD, GEEL_D][i % 3], "dek%d%d" % [int(kant), i])

func _kop(t: Transform3D) -> void:
	super(t)
	var fase := 1.0 if str(p.get("naam", "")).ends_with("B") else 0.0
	_T = t
	for i in 5:                                                                          # en op zijn kruin en in zijn nek
		var weg := Vector3(0.35 - 0.8 * fase + i * 0.1, 0.9, (i - 2.0) * 0.42).normalized()
		_blad(Vector3(-2.6 + 0.5 * (i % 2), 4.6, (i - 2.0) * 1.3) + weg * 1.0, weg, Vector3(0, 0, 1), Vector3(2.3, 0.85, 0.45), GROEN.lightened(0.12) if i % 2 else GROEN_D, "kruin%d" % i)
