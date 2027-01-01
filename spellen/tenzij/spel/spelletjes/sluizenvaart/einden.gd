# SPDX-License-Identifier: GPL-3.0-or-later
extends RefCounted
## De zes plekken waar de sluizenvaart kan uitkomen. Overal is het leuk.
##   zet(stuk, rivier) zet iedereen neer; daarna om beurten de zinnen uit `zegt` ("wezel" = Puntkomma in de boot, anders het nummer van wie er staat)
const Pop := preload("../gedeeld/pop.gd")
const Spelbasis := preload("../gedeeld/spelbasis.gd")
const LIJST := [
	{"id": "zee", "naam": "zee", "de": "de zee", "beeld": "vaart_zee", "avond": 0.35, "sfeer": "water", "y": 196.0,
		"zegt": [["wezel", "De zee! Hier hangt nergens een bord. Wat moeten we nu doen?"], [0, "Niets. Dat is het mooie ervan."]]},
	{"id": "wei", "naam": "wei", "de": "de wei", "beeld": "vaart_meer1", "avond": 0.3, "sfeer": "wind", "y": 236.0,
		"zegt": [[0, "Welkom in de wei. Het gras is hier uitstekend. Het hek trouwens ook."], ["wezel", "Mag u dat hek wel opeten?"], [0, "Er staat: verboden op het gras te lopen. Over eten staat er niets."]]},
	{"id": "eenden", "naam": "eenden", "de": "de eenden", "beeld": "vaart_meer0", "avond": 0.2, "sfeer": "water", "y": 226.0,
		"zegt": [[0, "Wij varen achter u aan. Of vaart u achter ons aan?"], ["wezel", "In een kring weet je dat nooit."]]},
	{"id": "feest", "naam": "feest", "de": "het feest", "beeld": "vaart_meer1", "avond": 0.86, "sfeer": "nacht", "y": 240.0,
		"zegt": [[0, "U bent precies op tijd! Ik weet alleen niet waarvoor."], ["wezel", "Mag men hier dansen?"], [1, "Er hangt geen bord. Dus wij denken van wel."]]},
	{"id": "kikkers", "naam": "kikkers", "de": "de kikkers", "beeld": "vaart_meer0", "avond": 0.8, "sfeer": "nacht", "y": 236.0,
		"zegt": [[0, "Kwaak. Kwaak kwaak. Kwaak."], ["wezel", "Prachtig. Wat betekent het?"], [0, "Dat weten wij ook niet. Maar het rijmt."]]},
	{"id": "friet", "naam": "friet", "de": "de friet", "beeld": "vaart_meer1", "avond": 0.45, "sfeer": "water", "y": 250.0,
		"zegt": [[0, "Op dit eiland geldt maar één regel: niemand krijgt gratis friet."], ["wezel", "Jammer. Ik ben iemand."], [0, "Dan kost het u een kwartje. Of een goed verhaal."]]},
]

class Kikker extends Node2D:
	var kijkt := 0
	var op_kop := false
	var t := randf() * 3.0
	var zingt := true
	var _s := Spelbasis.plaatje("kikker#0")
	var _keer := 0
	func prik() -> void:
		_keer += 1
		t = 0.0
		Geluid.speel("kwaak", -6.0)
	func grapje() -> String: return ["Kwaak.", "Kwaak kwaak.", "Dat was geen kwaak. Dat was een boer."][(_keer - 1) % 3]
	func _ready() -> void:
		add_to_group("pop")
		add_child(Spelbasis.plaatje("lelie%d" % (randi() % 2), Vector2(0, 2)))
		add_child(_s)
	func _process(delta: float) -> void:
		t += delta
		Spelbasis.wissel(_s, "kikker#%d" % int(zingt and fmod(t, 1.1) < 0.42))
		_s.position.y = -2.0 if zingt and fmod(t, 1.1) < 0.2 else 0.0
		z_index = int(position.y)
	func vlak() -> Rect2: return Rect2(position + Vector2(-16, -26), Vector2(32, 28))
	func doe(_n: String, _ms := 0) -> void: pass

static func zet(nr: int, stuk: Node2D, r: Node2D) -> Array:
	var wie: Array = []
	var pop := func(soort: String, x: float, y: float, kijkt: int, houding := "rust") -> Node2D:
		var p := Pop.maak(soort, Vector2(x, y), kijkt)
		p.houding = houding
		stuk.add_child(p)
		wie.append(p)
		return p
	var ding := func(naam: String, x: float, y: float) -> Sprite2D:
		var s := Spelbasis.plaatje(naam, Vector2(x, y))
		s.z_index = int(y)
		stuk.add_child(s)
		return s
	r.lichten = []
	match LIJST[nr]["id"]:
		"zee":
			pop.call("meeuw", 130, 262, 0)
			for q: Array in [["zeilboot0", 120, 70], ["zeilboot1", 300, 40], ["zeilboot0", 330, 130], ["zeilboot1", 110, 160]]: _dein(ding.call(q[0], q[1], q[2]), q[1] * 0.1)
		"wei":
			pop.call("geit", 306, 222, 3)
			pop.call("haas", 112, 214, 0)
			pop.call("geit", 150, 96, 0, "kauwt")
			pop.call("geit", 322, 130, 3, "lig")
			for q: Array in [["bloem", 124, 250], ["bloem", 300, 262], ["wortel", 96, 226]]: ding.call(q[0], q[1], q[2])
		"eenden":
			for i in 7:
				var e: Node2D = pop.call("eend", 215, 190, 0, "drijft")
				e.schaduw = false
				_kring(e, i)
		"feest":
			ding.call("lampions", 215, 122)
			ding.call("lampions", 215, 330)
			ding.call("orgel#0", 92, 206)
			pop.call("otter", 322, 226, 3, "juich")
			pop.call("haas", 128, 250, 0, "juich")
			pop.call("raaf", 262, 112, 3, "juich")
			pop.call("bever@sluis", 166, 112, 0, "juich")
			pop.call("geit", 316, 160, 3, "juich")
			for rij: float in [78.0, 286.0]: for i in 7: r.lichten.append([stuk.position + Vector2(141 + i * 24.6, rij), 20.0, Color(1.0, 0.72, 0.36)])
		"kikkers":
			for q: Array in [[168, 196], [258, 190], [150, 230], [282, 228], [214, 148], [180, 160], [250, 156]]:
				var k := Kikker.new()
				k.position = Vector2(q[0], q[1])
				stuk.add_child(k)
				wie.append(k)
		"friet":
			ding.call("eiland", 215, 168).z_index = 1
			ding.call("frietkraam", 215, 172)
			pop.call("reiger", 272, 172, 3)
			pop.call("otter", 156, 158, 0, "hap")
			r.lichten.append([stuk.position + Vector2(215, 142), 40.0, Color(1.0, 0.75, 0.4)])
	return wie

static func _dein(s: Node2D, fase: float) -> void:
	var t := s.create_tween().set_loops()
	t.tween_property(s, "position", s.position + Vector2(5, 1), 2.0 + fmod(fase, 1.0)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	t.tween_property(s, "position", s.position, 2.0 + fmod(fase, 1.0)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

## Rondjes om de boot: de ene eend achter de andere aan.
static func _kring(e: Node2D, i: int) -> void:
	var f := func(q: float) -> void:
		if not is_instance_valid(e): return
		var a := q + i * 0.52
		var was: float = e.position.x
		e.position = Vector2(215 + cos(a) * 82.0, 208 + sin(a) * 50.0)
		e.kijkt = 0 if e.position.x > was else 3
	f.call(0.0)
	var t := e.create_tween().set_loops()
	t.tween_method(f, 0.0, TAU, 16.0)
