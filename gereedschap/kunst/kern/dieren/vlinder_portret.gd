# SPDX-License-Identifier: GPL-3.0-or-later
extends "res://kern/dieren/rups_portret.gd"
## Het portret van Vlinder, hoort bij vlinder.gd: het hoofd van Rups, met achter haar schouders haar vier vleugels.
const Vlinder := preload("res://kern/dieren/vlinder.gd")

func lijf() -> void:
	var hef: float = {"blij": 6.0, "lacht": 12.0, "schrik": 15.0, "sip": -14.0, "boos": 2.0}.get(gevoel, 0.0)
	for s: float in [-1.0, 1.0]:
		_vleugel(Vector2(44 + s * 29, 84 + hef * 0.2), 19.0, 13.5, s * (24.0 - hef * 0.3), Vlinder.ROZE, Vlinder.ROZE_L, s)
		_vleugel(Vector2(44 + s * (28 - absf(hef) * 0.1), 47 - hef * 0.5), 25.0, 16.5, s * (-52.0 - hef * 0.7), Vlinder.ORANJE, Vlinder.GEEL, s)
	super()

## Een vleugel: een paars blad met een rij stippen langs de rand, en daarin twee kleuren. `hoek` in graden; 0 wijst naar buiten.
func _vleugel(m: Vector2, lang: float, breed: float, hoek: float, mid: Color, hart: Color, s: float) -> void:
	d.bol(m.x, m.y, lang, breed, Vlinder.PAARS, {"hoek": hoek, "e": 2.2, "rand": 0.5})
	var as_ := Vector2(s, 0).rotated(deg_to_rad(hoek))
	var dw := Vector2(-as_.y, as_.x)
	var b := m - as_ * lang * 0.14
	d.bol(b.x, b.y, lang * 0.76, breed * 0.72, mid, {"hoek": hoek, "e": 2.2, "op": true})
	var c := m - as_ * lang * 0.30
	d.bol(c.x, c.y, lang * 0.44, breed * 0.42, hart, {"hoek": hoek, "e": 2.2, "op": true})
	for i in 7:
		var h := deg_to_rad(-66.0 + i * 22.0)
		var q := m + as_ * cos(h) * lang * 0.87 + dw * sin(h) * breed * 0.84
		d.stip(q.x, q.y, 1.5, 1.5, Vlinder.STIPJE)

## Haar voelsprieten zijn langer, en staan dichter bij elkaar.
func _sprieten() -> void:
	for s: float in [-1.0, 1.0]:
		var q: Array = {"perk": [9, 5], "hang": [22, 24], "plat": [20, 15]}.get(oor, [11, 7])
		if oor == "scheef": q = [7, 5] if s > 0.0 else [19, 15]
		if gevoel == "schrik": q = [7, 4]
		_spriet(Vector2(44 + s * 5, 38), Vector2(44 + s * q[0], q[1]), s)
